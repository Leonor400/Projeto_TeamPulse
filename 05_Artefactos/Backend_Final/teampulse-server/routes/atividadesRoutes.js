const express = require('express');
const router = express.Router();

const atividadesModel =
    require('../models/atividadesModel');

const mAtletas =
    require('../models/atletasModel');

const mJogos =
    require('../models/jogosModel');

const {
    verificarToken
} = require('../middleware/authMiddleware');

// Todas as rotas exigem autenticação
router.use(verificarToken);

// GET /api/atividades/equipa/:idEquipa

router.get(
    '/equipa/:idEquipa',
    async (req, res) => {

        try {

            const idEquipa = Number(
                req.params.idEquipa
            );

            if (
                !Number.isSafeInteger(idEquipa) ||
                idEquipa <= 0
            ) {
                return res.status(400).json({
                    mensagem: 'ID da equipa inválido.'
                });
            }

            // A aplicação utiliza apenas os Sub-19
            if (idEquipa !== 2) {
                return res.status(404).json({
                    mensagem: 'Equipa não disponível.'
                });
            }

            const utilizador = req.utilizador;

            let temAcesso = false;

            // Verificar associação do treinador
            if (utilizador.tipo === 'treinador') {

                temAcesso =
                    await mAtletas.treinadorTemAcessoEquipa(
                        utilizador.id,
                        idEquipa
                    );
            }

            // Verificar associação da atleta
            if (utilizador.tipo === 'atleta') {

                temAcesso =
                    await mAtletas.atletaPertenceEquipa(
                        utilizador.id,
                        idEquipa
                    );
            }

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para consultar esta equipa.'
                });
            }

            const atividades =
                await atividadesModel.getAtividadesEquipa(
                    idEquipa
                );

            return res.status(200).json(atividades);

        } catch (erro) {

            console.error(
                'Erro ao carregar atividades:',
                erro
            );

            return res.status(500).json({
                mensagem:
                    'Erro ao carregar atividades.'
            });
        }
    }
);

// ==========================================
// ADICIONAR UM NOVO TREINO
// POST /api/atividades/treinos
// ==========================================

router.post('/treinos', async (req, res) => {

    try {

        const utilizador = req.utilizador;

        // Apenas o treinador pode criar treinos
        if (utilizador.tipo !== 'treinador') {
            return res.status(403).json({
                mensagem:
                    'Apenas o treinador pode adicionar treinos.'
            });
        }

        // Verificar acesso à equipa Sub-19
        const temAcesso =
            await mAtletas.treinadorTemAcessoEquipa(
                utilizador.id,
                2
            );

        if (!temAcesso) {
            return res.status(403).json({
                mensagem:
                    'Não tens autorização para esta equipa.'
            });
        }

        // Receber os dados do formulário
        const {
            dataHoraInicio,
            idLocal,
            observacoes
        } = req.body;

        // Validar os dados obrigatórios
        if (
            typeof dataHoraInicio !== 'string' ||
            !/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$/
                .test(dataHoraInicio) ||
            !Number.isSafeInteger(idLocal) ||
            idLocal <= 0
        ) {
            return res.status(400).json({
                mensagem:
                    'Introduz uma data, hora e local válidos.'
            });
        }

        // Validar a data e a hora
        const data = new Date(
            dataHoraInicio.replace(' ', 'T') + 'Z'
        );

        if (
            isNaN(data.getTime()) ||
            data.toISOString().slice(0, 19)
                .replace('T', ' ') !== dataHoraInicio
        ) {
            return res.status(400).json({
                mensagem: 'Data ou hora inválida.'
            });
        }

        // Validar observações
        if (
            observacoes != null &&
            typeof observacoes !== 'string'
        ) {
            return res.status(400).json({
                mensagem: 'Observações inválidas.'
            });
        }

        // Verificar se o local existe na base de dados
        const localExiste =
            await mJogos.localExiste(idLocal);

        if (!localExiste) {
            return res.status(400).json({
                mensagem: 'O local selecionado não existe.'
            });
        }

        // Guardar o treino na base de dados
        const idTreino =
            await atividadesModel.adicionarTreino({
                dataHoraInicio,
                idLocal,
                observacoes: observacoes?.trim() || null
            });

        return res.status(201).json({
            mensagem: 'Treino adicionado com sucesso.',
            id: idTreino
        });

    } catch (erro) {

        console.error(
            'Erro ao adicionar treino:',
            erro
        );

        return res.status(500).json({
            mensagem: 'Erro ao adicionar treino.'
        });
    }
});

module.exports = router;