var pool = require('../models/connection');
var express = require('express');
var router = express.Router();

var mEstatisticas = require('../models/estatisticasModel');
var mAtletas = require('../models/atletasModel');

const {
    verificarToken
} = require('../middleware/authMiddleware');


// Consultar as estatísticas individuais da atleta
router.get('/atleta/:id', verificarToken, async function (req, res) {

    try {
        const idAtleta = Number(req.params.id);

        const idUtilizador = req.utilizador.id;
        const tipoUtilizador = req.utilizador.tipo;

        // Validar o ID da atleta
        if (!Number.isInteger(idAtleta) || idAtleta <= 0) {
            return res.status(400).json({
                mensagem: 'ID da atleta inválido.'
            });
        }

        // Verificar as permissões de acesso
        if (tipoUtilizador === 'atleta') {

            // A atleta só pode consultar as próprias estatísticas
            if (idUtilizador !== idAtleta) {
                return res.status(403).json({
                    mensagem: 'Não tens autorização para consultar estas estatísticas.'
                });
            }
            // Confirmar que a atleta pertence atualmente
            // à equipa dos Sub-19

            const pertenceEquipa =
                await mAtletas.atletaPertenceEquipa(
                    idUtilizador,
                    2
                );

            if (!pertenceEquipa) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para consultar esta equipa.'
                });
            }

        } else if (tipoUtilizador === 'treinador') {

            // O treinador só pode consultar atletas da sua equipa
            const temAcesso =
                await mAtletas.treinadorTemAcessoAtleta(
                    idUtilizador,
                    idAtleta
                );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem: 'Não tens acesso a esta atleta.'
                });
            }

        } else {
            return res.status(403).json({
                mensagem: 'Acesso não autorizado.'
            });
        }

        // Confirmar que a atleta pertence aos Sub-19
        const atleta = await mAtletas.getDetalhesAtleta(idAtleta);

        if (!atleta || atleta.length === 0) {
            return res.status(404).json({
                mensagem: 'Atleta não encontrada.'
            });
        }

        // Consultar os dados em simultâneo
        const [
            estatisticas,
            historico,
            assiduidade
        ] = await Promise.all([

            mEstatisticas.getEstatisticasAtleta(idAtleta),

            mEstatisticas.getHistoricoAtleta(idAtleta),

            mEstatisticas.getAssiduidadeAtleta(idAtleta)

        ]);

        // Enviar os dados para o Flutter
        return res.status(200).json({
            id_atleta: idAtleta,
            estatisticas: estatisticas,
            historico: historico,
            assiduidade: assiduidade
        });

    } catch (erro) {

        console.error('Erro ao consultar estatísticas:', erro);

        return res.status(500).json({
            mensagem: 'Erro ao consultar as estatísticas da atleta.'
        });
    }
});


// Consultar as estatísticas coletivas da equipa Sub-19
router.get('/equipa/:idEquipa', verificarToken, async function (req, res) {
    const idEquipa = Number(req.params.idEquipa);
    const { id: idTreinador, tipo } = req.utilizador;

    if (!Number.isSafeInteger(idEquipa) || idEquipa <= 0) {
        return res.status(400).json({ mensagem: 'ID da equipa inválido.' });
    }

    if (tipo !== 'treinador' || idEquipa !== 2) {
        return res.status(403).json({
            mensagem: 'Não tens autorização para consultar esta equipa.'
        });
    }

    try {
        const vinculos = await pool.query(`
            SELECT 1
            FROM equipa_treinador
            WHERE id_treinador = ?
                AND id_equipa = ?
                AND data_inicio <= CURDATE()
                AND (data_fim IS NULL OR data_fim >= CURDATE())
            LIMIT 1
        `, [idTreinador, idEquipa]);

        if (vinculos.length === 0) {
            return res.status(403).json({
                mensagem: 'Não tens autorização para consultar esta equipa.'
            });
        }

        const dados = await mEstatisticas.getEstatisticasEquipa(idEquipa);
        return res.status(200).json({ id_equipa: idEquipa, ...dados });
    } catch (erro) {
        console.error('Erro ao consultar estatísticas da equipa:', erro);
        return res.status(500).json({
            mensagem: 'Erro ao consultar as estatísticas da equipa.'
        });
    }
});

module.exports = router;
