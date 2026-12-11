const express = require('express');
const router = express.Router();

const presencasModel = require('../models/presencasModel');

const {
    verificarToken,
    verificarTreinador,
    verificarAtleta
} = require('../middleware/authMiddleware');

// Todas as rotas exigem autenticação
router.use(verificarToken);

// ==========================================
// CONSULTAR QR CODE DE UMA ATIVIDADE
// GET /api/presencas/qrcode/:idAtividade
// ==========================================

router.get(
    '/qrcode/:idAtividade',
    verificarTreinador,
    async (req, res) => {

        try {

            const idAtividade = Number(
                req.params.idAtividade
            );

            const idTreinador = req.utilizador.id;

            if (
                !Number.isSafeInteger(idAtividade) ||
                idAtividade <= 0
            ) {
                return res.status(400).json({
                    mensagem: 'ID da atividade inválido.'
                });
            }

            const temAcesso =
                await presencasModel.treinadorTemAcesso(
                    idTreinador,
                    idAtividade
                );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem: 'Não tens autorização para consultar esta atividade.'
                });
            }

            const atividade =
                await presencasModel.obterQRCode(
                    idAtividade
                );

            if (!atividade) {
                return res.status(404).json({
                    mensagem: 'Atividade indisponível para gerar QR Code.'
                });
            }

            return res.status(200).json(atividade);

        } catch (erro) {

            console.error(
                'Erro ao consultar QR Code:',
                erro
            );

            return res.status(500).json({
                mensagem: 'Erro ao consultar QR Code.'
            });
        }
    }
);

// ==========================================
// REGISTAR PRESENÇA ATRAVÉS DO QR CODE
// POST /api/presencas/registar
// ==========================================

router.post(
    '/registar',
    verificarAtleta,
    async (req, res) => {

        try {

            const idAtleta = req.utilizador.id;

            const { codigoQR } = req.body || {};

            // Validar o código QR
            if (
                typeof codigoQR !== 'string' ||
                !/^[a-fA-F0-9]{12}$/.test(
                    codigoQR.trim()
                )
            ) {
                return res.status(400).json({
                    mensagem: 'Código QR inválido.'
                });
            }

            const codigo = codigoQR.trim();

            // Procurar a atividade
            const atividade =
                await presencasModel.obterAtividadePorQR(
                    codigo
                );

            if (!atividade) {
                return res.status(404).json({
                    mensagem: 'Código QR não reconhecido.'
                });
            }

            const idAtividade =
                atividade.id_atividade;

            // Verificar se a atleta pertence à equipa
            const temAcesso =
                await presencasModel.atletaTemAcesso(
                    idAtleta,
                    idAtividade
                );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem: 'Não estás autorizada a registar presença nesta atividade.'
                });
            }

            // Verificar se já existe uma presença
            const presenca =
                await presencasModel.consultarPresenca(
                    idAtividade,
                    idAtleta
                );

            if (presenca) {

                if (
                    Number(
                        presenca.id_estado_presenca
                    ) === 1
                ) {
                    return res.status(409).json({
                        mensagem: 'A tua presença já foi registada.'
                    });
                }

                return res.status(409).json({
                    mensagem: 'Já existe um registo para esta atividade. Contacta o treinador.'
                });
            }

            // Verificar o estado da atividade
            if (
                ![1, 2].includes(
                    Number(
                        atividade.id_estado_atividade
                    )
                )
            ) {
                return res.status(400).json({
                    mensagem: 'Esta atividade não permite o registo de presenças.'
                });
            }

            // Registar presença
            const idPresenca =
                await presencasModel.registarPresencaQR(
                    idAtividade,
                    idAtleta,
                    codigo
                );

            if (!idPresenca) {
                return res.status(400).json({
                    mensagem: 'O período de registo de presenças não está disponível ou a atividade deixou de ser válida.'
                });
            }

            return res.status(201).json({
                mensagem: 'Presença registada com sucesso.',
                id_presenca: idPresenca,
                id_atividade: idAtividade,
                id_atleta: idAtleta,
                id_estado_presenca: 1,
                metodo: 'QR'
            });

        } catch (erro) {

            // Impedir duplicação de presenças
            if (erro.code === 'ER_DUP_ENTRY') {
                return res.status(409).json({
                    mensagem: 'Já existe um registo de presença para esta atividade.'
                });
            }

            console.error(
                'Erro ao registar presença:',
                erro
            );

            return res.status(500).json({
                mensagem: 'Erro ao registar presença.'
            });
        }
    }
);

// ==========================================
// CONSULTAR PRESENÇAS DE UMA ATIVIDADE
// GET /api/presencas/atividade/:idAtividade
// ==========================================

router.get(
    '/atividade/:idAtividade',
    verificarTreinador,
    async (req, res) => {

        try {

            const idAtividade = Number(
                req.params.idAtividade
            );

            const idTreinador = req.utilizador.id;

            // Validar ID da atividade
            if (
                !Number.isSafeInteger(idAtividade) ||
                idAtividade <= 0
            ) {
                return res.status(400).json({
                    mensagem: 'ID da atividade inválido.'
                });
            }

            // Verificar autorização do treinador
            const temAcesso =
                await presencasModel.treinadorTemAcesso(
                    idTreinador,
                    idAtividade
                );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem: 'Não tens autorização para consultar esta atividade.'
                });
            }

            // Consultar informações da atividade
            const atividade =
                await presencasModel.obterAtividadePresencas(
                    idAtividade
                );

            if (!atividade) {
                return res.status(404).json({
                    mensagem: 'Atividade não encontrada.'
                });
            }

            // Consultar todas as atletas e presenças
            const atletas =
                await presencasModel.obterPresencasAtividade(
                    idAtividade
                );

            // Calcular resumo das presenças
            const resumo = {
                total_atletas: atletas.length,

                presentes: atletas.filter(
                    atleta =>
                        Number(atleta.id_estado_presenca) === 1
                ).length,

                ausentes: atletas.filter(
                    atleta =>
                        Number(atleta.id_estado_presenca) === 2
                ).length,

                justificadas: atletas.filter(
                    atleta =>
                        Number(atleta.id_estado_presenca) === 3
                ).length,

                sem_registo: atletas.filter(
                    atleta =>
                        atleta.id_presenca == null
                ).length
            };

            return res.status(200).json({
                atividade,
                resumo,
                atletas
            });

        } catch (erro) {

            console.error(
                'Erro ao consultar presenças:',
                erro
            );

            return res.status(500).json({
                mensagem: 'Erro ao consultar as presenças da atividade.'
            });
        }
    }
);

// ==========================================
// REGISTAR OU CORRIGIR PRESENÇA MANUALMENTE
// PUT /api/presencas/atividade/:idAtividade
//     /atleta/:idAtleta
// ==========================================

router.put(
    '/atividade/:idAtividade/atleta/:idAtleta',
    verificarTreinador,
    async (req, res) => {

        try {

            const idAtividade = Number(
                req.params.idAtividade
            );

            const idAtleta = Number(
                req.params.idAtleta
            );

            const idTreinador = req.utilizador.id;

            // Validar identificadores
            if (
                !Number.isSafeInteger(idAtividade) ||
                idAtividade <= 0 ||
                !Number.isSafeInteger(idAtleta) ||
                idAtleta <= 0
            ) {
                return res.status(400).json({
                    mensagem: 'ID da atividade ou da atleta inválido.'
                });
            }

            const {
                id_estado_presenca,
                justificacao
            } = req.body || {};

            // Validar estado da presença
            if (
                ![1, 2, 3].includes(id_estado_presenca)
            ) {
                return res.status(400).json({
                    mensagem: 'Estado de presença inválido.'
                });
            }

            const idEstadoPresenca =
                id_estado_presenca;

            // Validar justificação
            if (
                justificacao != null &&
                typeof justificacao !== 'string'
            ) {
                return res.status(400).json({
                    mensagem: 'Justificação inválida.'
                });
            }

            let textoJustificacao =
                justificacao?.trim() || null;

            if (
                textoJustificacao !== null &&
                textoJustificacao.length > 255
            ) {
                return res.status(400).json({
                    mensagem: 'A justificação não pode ultrapassar 255 caracteres.'
                });
            }

            // Exigir justificação para faltas justificadas
            if (
                idEstadoPresenca === 3 &&
                !textoJustificacao
            ) {
                return res.status(400).json({
                    mensagem: 'É obrigatório indicar uma justificação.'
                });
            }

            // Uma presença não necessita de justificação
            if (idEstadoPresenca === 1) {
                textoJustificacao = null;
            }

            // Verificar autorização do treinador
            const temAcesso =
                await presencasModel.treinadorTemAcesso(
                    idTreinador,
                    idAtividade
                );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem: 'Não tens autorização para gerir esta atividade.'
                });
            }

            // Consultar atividade
            const atividade =
                await presencasModel.obterAtividadePresencas(
                    idAtividade
                );

            if (!atividade) {
                return res.status(404).json({
                    mensagem: 'Atividade não encontrada.'
                });
            }

            // Verificar se a atividade permite edição
            if (
                Number(atividade.permite_edicao) !== 1
            ) {
                return res.status(400).json({
                    mensagem: 'Esta atividade não permite alterações de presenças.'
                });
            }

            // Consultar atletas inscritas à data da atividade
            const atletas =
                await presencasModel.obterPresencasAtividade(
                    idAtividade
                );

            const atletaExiste = atletas.some(
                atleta =>
                    Number(atleta.id_atleta) === idAtleta
            );

            if (!atletaExiste) {
                return res.status(403).json({
                    mensagem: 'A atleta não pertence à equipa à data desta atividade.'
                });
            }

            // Registar ou atualizar presença
            const resultado =
                await presencasModel.registarPresencaManual(
                    idAtividade,
                    idAtleta,
                    idEstadoPresenca,
                    textoJustificacao,
                    idTreinador
                );

            // Confirmar que existe o registo pretendido
            const presenca =
                await presencasModel.consultarPresenca(
                    idAtividade,
                    idAtleta
                );

            if (
                !presenca ||
                Number(presenca.id_estado_presenca) !==
                idEstadoPresenca ||
                presenca.metodo !== 'manual' ||
                (presenca.justificacao ?? null) !==
                textoJustificacao
            ) {
                return res.status(409).json({
                    mensagem: 'Não foi possível confirmar a atualização da presença.'
                });
            }

            return res.status(200).json({
                mensagem: 'Presença guardada com sucesso.',
                presenca
            });

        } catch (erro) {

            console.error(
                'Erro ao registar presença manual:',
                erro
            );

            return res.status(500).json({
                mensagem: 'Erro ao guardar a presença.'
            });
        }
    }
);

module.exports = router