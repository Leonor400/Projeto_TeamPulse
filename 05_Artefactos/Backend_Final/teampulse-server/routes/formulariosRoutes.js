const express = require('express');
const router = express.Router();

const mFormularios = require('../models/formulariosModel');

const {
    verificarToken,
    verificarTreinador,
    verificarAtleta
} = require('../middleware/authMiddleware');

// ==========================================
// PROTEGER TODAS AS ROTAS COM JWT
// ==========================================

router.use(verificarToken);

// ==========================================
// VALIDAR IDENTIFICADORES
// ==========================================

function idValido(id) {
    return Number.isInteger(id) && id > 0;
}

// ==========================================
// VERIFICAR ACESSO À ATIVIDADE
// ==========================================

async function utilizadorTemAcesso(
    utilizador,
    idAtividade
) {
    if (utilizador.tipo === 'treinador') {
        return await mFormularios.treinadorTemAcesso(
            utilizador.id,
            idAtividade
        );
    }

    if (utilizador.tipo === 'atleta') {
        return await mFormularios.atletaTemAcesso(
            utilizador.id,
            idAtividade
        );
    }

    return false;
}

// ==========================================
// CONSULTAR ESTADO DOS FORMULÁRIOS
// DA PRÓPRIA ATLETA
// ==========================================

// GET /api/formularios/atleta/:id/estado

router.get(
    '/atleta/:id/estado',
    verificarAtleta,
    async function (req, res) {
        try {
            const idAtleta = Number(req.params.id);

            if (!idValido(idAtleta)) {
                return res.status(400).json({
                    mensagem: 'ID da atleta inválido.'
                });
            }

            // A atleta só pode consultar
            // os seus próprios formulários.

            if (idAtleta !== req.utilizador.id) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para consultar estes formulários.'
                });
            }

            const formularios =
                await mFormularios.getEstadoFormularios(
                    idAtleta
                );

            return res.status(200).json(formularios);

        } catch (erro) {
            console.error(
                'Erro ao consultar estado dos formulários:',
                erro
            );

            return res.status(500).json({
                mensagem:
                    'Erro ao consultar estado dos formulários.'
            });
        }
    }
);

// ==========================================
// CONSULTAR FORMULÁRIOS DE UMA ATIVIDADE
// ==========================================

// GET /api/formularios/atividade/:id

router.get(
    '/atividade/:id',
    async function (req, res) {
        try {
            const idAtividade = Number(req.params.id);

            if (!idValido(idAtividade)) {
                return res.status(400).json({
                    mensagem: 'ID da atividade inválido.'
                });
            }

            const temAcesso =
                await utilizadorTemAcesso(
                    req.utilizador,
                    idAtividade
                );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para consultar esta atividade.'
                });
            }

            const formularios =
                await mFormularios.getFormularios(
                    idAtividade
                );

            return res.status(200).json(formularios);

        } catch (erro) {
            console.error(
                'Erro ao carregar formulários:',
                erro
            );

            return res.status(500).json({
                mensagem: 'Erro ao carregar formulários.'
            });
        }
    }
);

// ==========================================
// CONSULTAR ESTADO DOS FORMULÁRIOS
// ÁREA DO TREINADOR
// ==========================================

// GET /api/formularios/treinador/:id/atividade/:idAtividade

router.get(
    '/treinador/:id/atividade/:idAtividade',
    verificarTreinador,
    async function (req, res) {
        try {
            const idTreinador = req.utilizador.id;

            const idTreinadorURL =
                Number(req.params.id);

            const idAtividade =
                Number(req.params.idAtividade);

            if (
                !idValido(idTreinadorURL) ||
                !idValido(idAtividade)
            ) {
                return res.status(400).json({
                    mensagem: 'Identificadores inválidos.'
                });
            }

            // Impedir a utilização do ID
            // de outro treinador.

            if (idTreinadorURL !== idTreinador) {
                return res.status(403).json({
                    mensagem:
                        'Não podes consultar formulários em nome de outro treinador.'
                });
            }

            const temAcesso =
                await mFormularios.treinadorTemAcesso(
                    idTreinador,
                    idAtividade
                );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para consultar esta atividade.'
                });
            }

            const atletas =
                await mFormularios
                    .getEstadoFormulariosTreinador(
                        idTreinador,
                        idAtividade
                    );

            return res.status(200).json(atletas);

        } catch (erro) {
            console.error(
                'Erro ao consultar formulários das atletas:',
                erro
            );

            return res.status(500).json({
                mensagem:
                    'Erro ao consultar formulários das atletas.'
            });
        }
    }
);

// ==========================================
// CONSULTAR RESPOSTAS INDIVIDUAIS
// ==========================================

// GET /api/formularios/atividade/:idAtividade/atleta/:idAtleta/:tipo

router.get(
    '/atividade/:idAtividade/atleta/:idAtleta/:tipo',
    verificarTreinador,
    async function (req, res) {
        try {
            const idTreinador = req.utilizador.id;

            const idAtividade =
                Number(req.params.idAtividade);

            const idAtleta =
                Number(req.params.idAtleta);

            const tipoFormulario = req.params.tipo;

            if (
                !idValido(idAtividade) ||
                !idValido(idAtleta) ||
                !['Pre', 'Pos'].includes(tipoFormulario)
            ) {
                return res.status(400).json({
                    mensagem: 'Dados inválidos.'
                });
            }

            // Verificar se o treinador pertence
            // à equipa da atividade.

            const temAcesso =
                await mFormularios.treinadorTemAcesso(
                    idTreinador,
                    idAtividade
                );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para consultar estas respostas.'
                });
            }

            const respostas =
                await mFormularios.getRespostasAtleta(
                    idTreinador,
                    idAtleta,
                    idAtividade,
                    tipoFormulario
                );

            if (respostas.length === 0) {
                return res.status(404).json({
                    mensagem:
                        'Não existem respostas disponíveis para esta consulta.'
                });
            }

            return res.status(200).json(respostas);

        } catch (erro) {
            console.error(
                'Erro ao consultar respostas:',
                erro
            );

            return res.status(500).json({
                mensagem:
                    'Erro ao consultar as respostas da atleta.'
            });
        }
    }
);

// ==========================================
// SUBMETER RESPOSTAS DE UM FORMULÁRIO
// ==========================================

// POST /api/formularios/:id/respostas

router.post(
    '/:id/respostas',
    verificarAtleta,
    async function (req, res) {
        try {
            const idFormulario =
                Number(req.params.id);

            // O ID da atleta é obtido através
            // do token JWT e não do body.

            const idAtleta = req.utilizador.id;

            const {
                idAtleta: idAtletaBody,
                respostas
            } = req.body || {};

            if (
                !idValido(idFormulario) ||
                !idValido(idAtleta) ||
                !respostas ||
                typeof respostas !== 'object' ||
                Array.isArray(respostas)
            ) {
                return res.status(400).json({
                    mensagem:
                        'Dados do formulário inválidos.'
                });
            }

            // Manter compatibilidade com o Flutter
            // existente, sem permitir a utilização
            // do ID de outra atleta.

            if (
                idAtletaBody !== undefined &&
                idAtletaBody !== idAtleta
            ) {
                return res.status(403).json({
                    mensagem:
                        'Não podes submeter respostas em nome de outra atleta.'
                });
            }

            const formulario =
                await mFormularios.getFormulario(
                    idFormulario
                );

            if (!formulario) {
                return res.status(404).json({
                    mensagem:
                        'Formulário não encontrado.'
                });
            }

            const temAcesso =
                await mFormularios.atletaTemAcesso(
                    idAtleta,
                    formulario.id_atividade
                );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para responder a este formulário.'
                });
            }

            const resultado =
                await mFormularios.guardarRespostas(
                    idFormulario,
                    idAtleta,
                    respostas
                );

            return res.status(200).json(resultado);

        } catch (erro) {
            console.error(
                'Erro ao guardar formulário:',
                erro
            );

            if ([400, 403, 404, 409].includes(erro.status)) {
                return res.status(erro.status).json({
                    mensagem: erro.message
                });
            }

            return res.status(500).json({
                mensagem:
                    'Erro ao guardar formulário.'
            });
        }
    }
);

// ==========================================
// CONSULTAR FORMULÁRIO E RESPETIVAS PERGUNTAS
// ==========================================

// GET /api/formularios/:id

router.get(
    '/:id',
    async function (req, res) {
        try {
            const idFormulario =
                Number(req.params.id);

            if (!idValido(idFormulario)) {
                return res.status(400).json({
                    mensagem:
                        'ID do formulário inválido.'
                });
            }

            const formulario =
                await mFormularios.getFormulario(
                    idFormulario
                );

            if (!formulario) {
                return res.status(404).json({
                    mensagem:
                        'Formulário não encontrado.'
                });
            }

            const temAcesso =
                await utilizadorTemAcesso(
                    req.utilizador,
                    formulario.id_atividade
                );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para consultar este formulário.'
                });
            }

            const perguntas =
                await mFormularios.getPerguntas(
                    idFormulario
                );

            return res.status(200).json({
                formulario: formulario,
                perguntas: perguntas
            });

        } catch (erro) {
            console.error(
                'Erro ao carregar formulário:',
                erro
            );

            return res.status(500).json({
                mensagem:
                    'Erro ao carregar formulário.'
            });
        }
    }
);

// ==========================================
// CRIAR FORMULÁRIO PREDEFINIDO
// ==========================================

// POST /api/formularios/atividade/:id/criar

router.post(
    '/atividade/:id/criar',
    verificarTreinador,
    async function (req, res) {

        try {

            const idTreinador = req.utilizador.id;

            const idAtividade = Number(req.params.id);

            const {
                tipoFormulario,
                dataLimite
            } = req.body || {};

            // Validar identificadores

            if (
                !idValido(idTreinador) ||
                !idValido(idAtividade)
            ) {
                return res.status(400).json({
                    mensagem: 'Identificadores inválidos.'
                });
            }

            // Validar tipo de formulário

            if (
                !['Pre', 'Pos'].includes(tipoFormulario)
            ) {
                return res.status(400).json({
                    mensagem:
                        'O tipo de formulário deve ser Pre ou Pos.'
                });
            }

            // Verificar permissões do treinador

            const temAcesso =
                await mFormularios.treinadorTemAcesso(
                    idTreinador,
                    idAtividade
                );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem:
                        'Não tens autorização para criar formulários nesta atividade.'
                });
            }

            // Criar formulário e respetivas perguntas

            const resultado =
                await mFormularios.criarFormulario(
                    idTreinador,
                    idAtividade,
                    tipoFormulario,
                    dataLimite ?? null
                );

            return res.status(201).json(resultado);

        } catch (erro) {

            if (
                [400, 403, 404, 409].includes(erro.status)
            ) {
                return res.status(erro.status).json({
                    mensagem: erro.message
                });
            }

            console.error(
                'Erro ao criar formulário:',
                erro
            );

            return res.status(500).json({
                mensagem:
                    'Erro ao criar formulário.'
            });
        }
    }
);

// ==========================================
// CONSULTAR ANÁLISE COLETIVA
// ==========================================

// GET /api/formularios/atividade/:id/analise/:tipo

router.get(
    '/atividade/:id/analise/:tipo',
    verificarTreinador,

    async function (req, res) {

        try {

            const idTreinador = req.utilizador.id;

            const idAtividade = Number(req.params.id);

            const tipoFormulario = req.params.tipo;

            if (
                !idValido(idTreinador) ||
                !idValido(idAtividade) ||
                !['Pre', 'Pos'].includes(tipoFormulario)
            ) {
                return res.status(400).json({
                    mensagem: 'Dados inválidos.'
                });
            }

            const analise =
                await mFormularios.getAnaliseColetiva(
                    idTreinador,
                    idAtividade,
                    tipoFormulario
                );

            return res.status(200).json(analise);

        } catch (erro) {

            if (
                [400, 403, 404, 409].includes(erro.status)
            ) {
                return res.status(erro.status).json({
                    mensagem: erro.message
                });
            }

            console.error(
                'Erro ao consultar análise coletiva:',
                erro
            );

            return res.status(500).json({
                mensagem:
                    'Erro ao consultar análise coletiva.'
            });
        }
    }
);

module.exports = router;