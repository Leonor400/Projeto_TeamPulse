
const express = require('express');
const router = express.Router();

const mAtletas = require('../models/atletasModel');

const {
    verificarToken,
    verificarTreinador
} = require('../middleware/authMiddleware');

// Todas as rotas exigem autenticação JWT
router.use(verificarToken);

// ==========================================
// VERIFICAR PERMISSÕES DE ACESSO À EQUIPA
// ==========================================

async function temAcessoEquipa(utilizador, idEquipa) {

    if (utilizador.tipo === 'treinador') {
        return await mAtletas.treinadorTemAcessoEquipa(
            utilizador.id,
            idEquipa
        );
    }

    if (utilizador.tipo === 'atleta') {
        return await mAtletas.atletaPertenceEquipa(
            utilizador.id,
            idEquipa
        );
    }

    return false;
}

// ==========================================
// VERIFICAR PERMISSÕES DE ACESSO À ATLETA
// ==========================================

async function temAcessoAtleta(utilizador, idAtleta) {

    // Uma atleta só pode consultar os próprios dados
    if (utilizador.tipo === 'atleta') {

        if (utilizador.id !== idAtleta) {
            return false;
        }

        return await mAtletas.atletaPertenceEquipa(
            utilizador.id,
            2
        );
    }

    // O treinador só pode consultar atletas
    // da equipa à qual está associado
    if (utilizador.tipo === 'treinador') {

        return await mAtletas.treinadorTemAcessoAtleta(
            utilizador.id,
            idAtleta
        );
    }

    return false;
}

// ==========================================
// CONSULTAR TODAS AS ATLETAS DOS SUB-19
// GET /api/atletas
// Acesso reservado ao treinador
// ==========================================

router.get(
    '/',
    verificarTreinador,
    async function (req, res) {

        try {

            const temAcesso = await temAcessoEquipa(
                req.utilizador,
                2
            );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem: 'Não tens acesso a esta equipa.'
                });
            }

            const atletas =
                await mAtletas.getAllAtletas();

            return res.status(200).json(atletas);

        } catch (erro) {

            console.error(
                'Erro ao consultar atletas:',
                erro
            );

            return res.status(500).json({
                mensagem: 'Erro ao carregar atletas.'
            });
        }
    }
);

// ==========================================
// CONSULTAR A LISTA DA EQUIPA
// GET /api/atletas/equipa/2
// Acesso ao treinador e às atletas da equipa
// ==========================================

router.get(
    '/equipa/:idEquipa',
    async function (req, res) {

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

            // O projeto utiliza apenas os Sub-19
            if (idEquipa !== 2) {
                return res.status(404).json({
                    mensagem: 'Equipa não disponível.'
                });
            }

            const temAcesso = await temAcessoEquipa(
                req.utilizador,
                idEquipa
            );

            if (!temAcesso) {
                return res.status(403).json({
                    mensagem: 'Não tens acesso a esta equipa.'
                });
            }

            const atletas =
                await mAtletas.getAtletasEquipa(
                    idEquipa
                );

            return res.status(200).json(atletas);

        } catch (erro) {

            console.error(
                'Erro ao consultar equipa:',
                erro
            );

            return res.status(500).json({
                mensagem: 'Erro ao carregar atletas.'
            });
        }
    }
);

// ==========================================
// CONSULTAR OS DADOS INDIVIDUAIS
// ==========================================

async function consultarDetalhesAtleta(req, res) {

    try {

        const idAtleta = Number(req.params.id);

        if (
            !Number.isSafeInteger(idAtleta) ||
            idAtleta <= 0
        ) {
            return res.status(400).json({
                mensagem: 'ID da atleta inválido.'
            });
        }

        const temAcesso = await temAcessoAtleta(
            req.utilizador,
            idAtleta
        );

        if (!temAcesso) {
            return res.status(403).json({
                mensagem: 'Não tens autorização para consultar esta atleta.'
            });
        }

        const atleta =
            await mAtletas.getDetalhesAtleta(
                idAtleta
            );

        if (!atleta) {
            return res.status(404).json({
                mensagem: 'Atleta não encontrada nos Sub-19.'
            });
        }

        return res.status(200).json(atleta);

    } catch (erro) {

        console.error(
            'Erro ao consultar atleta:',
            erro
        );

        return res.status(500).json({
            mensagem: 'Erro ao carregar os dados da atleta.'
        });
    }
}

// ==========================================
// CONSULTAR OS DETALHES DE UMA ATLETA
// GET /api/atletas/:id/detalhes
// ==========================================

router.get(
    '/:id/detalhes',
    consultarDetalhesAtleta
);

// ==========================================
// CONSULTAR UMA ATLETA PELO ID
// GET /api/atletas/:id
// Mantida por compatibilidade
// ==========================================

router.get(
    '/:id',
    consultarDetalhesAtleta
);

// ==========================================
// ADICIONAR UMA NOVA ATLETA
// POST /api/atletas
// ==========================================

router.post('/', verificarTreinador, async (req, res) => {

    try {

        const temAcesso = await temAcessoEquipa(
            req.utilizador, 2
        );

        if (!temAcesso) {
            return res.status(403).json({
                mensagem: 'Sem autorização.'
            });
        }

        const {
            nome,
            numero,
            dataNascimento,
            email,
            password,
            posicao
        } = req.body;

        if (
            typeof nome !== 'string' ||
            !nome.trim() ||
            nome.length > 100 ||
            !Number.isInteger(numero) ||
            numero < 1 ||
            numero > 127 ||
            typeof email !== 'string' ||
            email.length > 150 ||
            !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) ||
            typeof password !== 'string' ||
            password.length < 8 ||
            Buffer.byteLength(password) > 72 ||
            !['Guarda-redes', 'Defesa', 'Médio', 'Avançado']
                .includes(posicao) ||
            typeof dataNascimento !== 'string' ||
            !/^\d{4}-\d{2}-\d{2}$/.test(dataNascimento)
        ) {
            return res.status(400).json({
                mensagem: 'Dados da atleta inválidos.'
            });
        }

        const data = new Date(
            dataNascimento + 'T00:00:00Z'
        );

        if (
            isNaN(data.getTime()) ||
            data.toISOString().slice(0, 10) !== dataNascimento ||
            data > new Date()
        ) {
            return res.status(400).json({
                mensagem: 'Data de nascimento inválida.'
            });
        }

        const id = await mAtletas.adicionarAtleta({
            nome,
            numero,
            dataNascimento,
            email,
            password,
            posicao
        });

        return res.status(201).json({ id });

    } catch (erro) {

        if (
            erro.code === 'ER_DUP_ENTRY' ||
            erro.code === 'NUMERO_OCUPADO'
        ) {
            return res.status(409).json({
                mensagem: 'Email ou número de camisola já utilizado.'
            });
        }

        console.error(erro);

        return res.status(500).json({
            mensagem: 'Erro ao guardar atleta.'
        });
    }
});

module.exports = router;