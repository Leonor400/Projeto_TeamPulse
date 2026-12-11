const jwt = require('jsonwebtoken');

// ==========================================
// VERIFICAR SE O UTILIZADOR ESTÁ AUTENTICADO
// ==========================================

function verificarToken(req, res, next) {

    const authorization = req.headers.authorization;

    if (!authorization) {
        return res.status(401).json({
            mensagem: 'Token de autenticação não fornecido.'
        });
    }

    const partes = authorization.split(' ');

    if (
        partes.length !== 2 ||
        partes[0] !== 'Bearer' ||
        !partes[1]
    ) {
        return res.status(401).json({
            mensagem: 'Formato de autenticação inválido.'
        });
    }

    const token = partes[1];

    // Verificar configuração do servidor

    if (!process.env.JWT_SECRET) {
        return res.status(500).json({
            mensagem: 'Erro na configuração do servidor.'
        });
    }

    try {

        // Validar o token JWT

        const dados = jwt.verify(
            token,
            process.env.JWT_SECRET,
            { algorithms: ['HS256'] }
        );

        // Validar os dados do utilizador

        if (
            !Number.isInteger(dados.id) ||
            dados.id <= 0 ||
            !['atleta', 'treinador'].includes(dados.tipo)
        ) {
            return res.status(401).json({
                mensagem: 'Token inválido.'
            });
        }

        // Disponibilizar o utilizador às rotas

        req.utilizador = {
            id: dados.id,
            tipo: dados.tipo
        };

    } catch (erro) {

        // Apresentar o motivo do erro no terminal

        console.error(
            'Erro na validação JWT:',
            erro.name,
            erro.message
        );

        // Verificar se o token expirou

        if (erro.name === 'TokenExpiredError') {
            return res.status(401).json({
                mensagem:
                    'Sessão expirada. Inicia sessão novamente.'
            });
        }

        return res.status(401).json({
            mensagem: 'Token de autenticação inválido.'
        });
    }

    next();
}

// ==========================================
// VERIFICAR SE O UTILIZADOR É TREINADOR
// ==========================================

function verificarTreinador(req, res, next) {

    if (
        !req.utilizador ||
        req.utilizador.tipo !== 'treinador'
    ) {
        return res.status(403).json({
            mensagem: 'Acesso reservado a treinadores.'
        });
    }

    next();
}

// ==========================================
// VERIFICAR SE O UTILIZADOR É ATLETA
// ==========================================

function verificarAtleta(req, res, next) {

    if (
        !req.utilizador ||
        req.utilizador.tipo !== 'atleta'
    ) {
        return res.status(403).json({
            mensagem: 'Acesso reservado a atletas.'
        });
    }

    next();
}

// ==========================================
// EXPORTAR FUNÇÕES
// ==========================================

module.exports = {
    verificarToken,
    verificarTreinador,
    verificarAtleta
};