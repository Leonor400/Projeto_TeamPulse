const express = require('express');
const router = express.Router();

const treinadoresModel = require('../models/treinadoresModel');

const {
    verificarToken,
    verificarTreinador
} = require('../middleware/authMiddleware');

// Todas as rotas exigem autenticação
router.use(verificarToken);

// GET /api/treinadores/:id/resumo

router.get(
    '/:id/resumo',
    verificarTreinador,
    async (req, res) => {

        try {

            const id = Number(req.params.id);

            // Validar o ID
            if (!Number.isSafeInteger(id) || id <= 0) {
                return res.status(400).json({
                    mensagem: 'ID do treinador inválido.'
                });
            }

            // O treinador só pode consultar
            // o próprio resumo
            if (req.utilizador.id !== id) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para consultar este treinador.'
                });
            }

            const equipas =
                await treinadoresModel.getResumoTreinador(id);

            const totalAtletas = equipas.reduce(
                (total, equipa) =>
                    total + Number(equipa.total_atletas),
                0
            );

            return res.status(200).json({
                treinadorId: id,
                totalAtletas: totalAtletas,
                equipas: equipas
            });

        } catch (erro) {

            console.error(
                'Erro ao obter resumo:',
                erro
            );

            return res.status(500).json({
                mensagem:
                    'Erro ao obter dados do treinador.'
            });
        }
    }
);

module.exports = router;