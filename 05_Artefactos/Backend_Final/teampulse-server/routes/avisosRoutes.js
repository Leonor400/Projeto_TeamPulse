
const express = require('express');
const router = express.Router();

const avisoModel = require('../models/avisoModel');

const {
    verificarToken,
    verificarTreinador
} = require('../middleware/authMiddleware');

// Todas as rotas exigem autenticação

router.use(verificarToken);

// ==========================================
// VALIDAR IDENTIFICADORES
// ==========================================

function idValido(id) {
    return Number.isSafeInteger(id) && id > 0;
}

// ==========================================
// VALIDAR DADOS DO AVISO
// ==========================================

function validarDados(body) {

    const {
        titulo,
        mensagem,
        fixado = 'N'
    } = body || {};

    if (
        typeof titulo !== 'string' ||
        titulo.trim().length === 0 ||
        titulo.trim().length > 100
    ) {
        return null;
    }

    if (
        typeof mensagem !== 'string' ||
        mensagem.trim().length === 0 ||
        mensagem.trim().length > 1000
    ) {
        return null;
    }

    if (!['S', 'N'].includes(fixado)) {
        return null;
    }

    return {
        titulo: titulo.trim(),
        mensagem: mensagem.trim(),
        fixado
    };
}

// ==========================================
// CONSULTAR AVISOS DA EQUIPA
// GET /api/avisos/equipa/:idEquipa
// ==========================================

router.get('/equipa/:idEquipa', async (req, res) => {

    try {

        const idEquipa = Number(req.params.idEquipa);

        if (!idValido(idEquipa)) {
            return res.status(400).json({
                mensagem: 'ID da equipa inválido.'
            });
        }

        const acesso = await avisoModel.temAcessoEquipa(
            idEquipa,
            req.utilizador
        );

        if (!acesso) {
            return res.status(403).json({
                mensagem:
                    'Não tens autorização para consultar esta equipa.'
            });
        }

        const avisos = await avisoModel.obterAvisosEquipa(
            idEquipa
        );

        return res.status(200).json(avisos);

    } catch (erro) {

        console.error('Erro ao consultar avisos:', erro);

        return res.status(500).json({
            mensagem: 'Erro ao consultar os avisos.'
        });
    }
});

// ==========================================
// PUBLICAR AVISO
// POST /api/avisos/equipa/:idEquipa
// ==========================================

router.post(
    '/equipa/:idEquipa',
    verificarTreinador,
    async (req, res) => {

        try {

            const idEquipa = Number(req.params.idEquipa);
            const idTreinador = req.utilizador.id;

            if (!idValido(idEquipa)) {
                return res.status(400).json({
                    mensagem: 'ID da equipa inválido.'
                });
            }

            const dados = validarDados(req.body);

            if (!dados) {
                return res.status(400).json({
                    mensagem: 'Os dados do aviso são inválidos.'
                });
            }

            const acesso = await avisoModel.temAcessoEquipa(
                idEquipa,
                req.utilizador
            );

            if (!acesso) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para publicar nesta equipa.'
                });
            }

            const idAviso = await avisoModel.criarAviso(
                idEquipa,
                idTreinador,
                dados.titulo,
                dados.mensagem,
                dados.fixado
            );

            return res.status(201).json({
                mensagem: 'Aviso publicado com sucesso.',
                id_aviso: idAviso
            });

        } catch (erro) {

            console.error('Erro ao publicar aviso:', erro);

            return res.status(500).json({
                mensagem: 'Erro ao publicar o aviso.'
            });
        }
    }
);

// ==========================================
// EDITAR AVISO
// PUT /api/avisos/:idAviso
// ==========================================

router.put(
    '/:idAviso',
    verificarTreinador,
    async (req, res) => {

        try {

            const idAviso = Number(req.params.idAviso);
            const idTreinador = req.utilizador.id;

            if (!idValido(idAviso)) {
                return res.status(400).json({
                    mensagem: 'ID do aviso inválido.'
                });
            }

            const dados = validarDados(req.body);

            if (!dados) {
                return res.status(400).json({
                    mensagem: 'Os dados do aviso são inválidos.'
                });
            }

            const aviso = await avisoModel.obterAviso(
                idAviso
            );

            if (!aviso) {
                return res.status(404).json({
                    mensagem: 'Aviso não encontrado.'
                });
            }

            const acesso = await avisoModel.temAcessoEquipa(
                aviso.id_equipa,
                req.utilizador
            );

            if (
                !acesso ||
                Number(aviso.id_treinador) !== idTreinador
            ) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para editar este aviso.'
                });
            }

            const alterados = await avisoModel.editarAviso(
                idAviso,
                idTreinador,
                dados.titulo,
                dados.mensagem,
                dados.fixado
            );

            if (alterados === 0) {
                return res.status(404).json({
                    mensagem: 'Não foi possível atualizar o aviso.'
                });
            }

            return res.status(200).json({
                mensagem: 'Aviso atualizado com sucesso.'
            });

        } catch (erro) {

            console.error('Erro ao editar aviso:', erro);

            return res.status(500).json({
                mensagem: 'Erro ao editar o aviso.'
            });
        }
    }
);

// ==========================================
// ELIMINAR AVISO
// DELETE /api/avisos/:idAviso
// ==========================================

router.delete(
    '/:idAviso',
    verificarTreinador,
    async (req, res) => {

        try {

            const idAviso = Number(req.params.idAviso);
            const idTreinador = req.utilizador.id;

            if (!idValido(idAviso)) {
                return res.status(400).json({
                    mensagem: 'ID do aviso inválido.'
                });
            }

            const aviso = await avisoModel.obterAviso(
                idAviso
            );

            if (!aviso) {
                return res.status(404).json({
                    mensagem: 'Aviso não encontrado.'
                });
            }

            const acesso = await avisoModel.temAcessoEquipa(
                aviso.id_equipa,
                req.utilizador
            );

            if (
                !acesso ||
                Number(aviso.id_treinador) !== idTreinador
            ) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para eliminar este aviso.'
                });
            }

            const eliminados = await avisoModel.eliminarAviso(
                idAviso,
                idTreinador
            );

            if (eliminados === 0) {
                return res.status(404).json({
                    mensagem: 'Aviso não encontrado.'
                });
            }

            return res.status(200).json({
                mensagem: 'Aviso eliminado com sucesso.'
            });

        } catch (erro) {

            console.error('Erro ao eliminar aviso:', erro);

            return res.status(500).json({
                mensagem: 'Erro ao eliminar o aviso.'
            });
        }
    }
);

module.exports = router;
