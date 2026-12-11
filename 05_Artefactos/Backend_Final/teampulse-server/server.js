
require('dotenv').config({ quiet: true });

const express = require('express');
const cors = require('cors');

const app = express();

// ==========================================
// VERIFICAR CONFIGURAÇÃO
// ==========================================

if (!process.env.JWT_SECRET) {
    console.error('JWT_SECRET não configurado.');
    process.exit(1);
}

// ==========================================
// CONFIGURAÇÃO DO SERVIDOR
// ==========================================

app.disable('x-powered-by');

app.use(cors());

app.use(express.json({
    limit: '100kb'
}));

// ==========================================
// ROTAS PÚBLICAS
// ==========================================

app.get('/api', (req, res) => {
    res.json({
        nome: 'API Team Pulse',
        versao: '1.0.0',
        mensagem: 'Bem-vindo à API REST do Team Pulse.'
    });
});

app.get('/api/health', (req, res) => {
    res.json({
        estado: 'ok',
        mensagem: 'O servidor está a funcionar.',
        data: new Date().toISOString()
    });
});

// ==========================================
// IMPORTAR ROTAS
// ==========================================

const atletasRouter =
    require('./routes/atletasRoutes');

const treinadoresRouter =
    require('./routes/treinadoresRoutes');

const atividadesRouter =
    require('./routes/atividadesRoutes');

const loginRouter =
    require('./routes/loginRoutes');

const formulariosRouter =
    require('./routes/formulariosRoutes');

const estatisticasRouter =
    require('./routes/estatisticasRoutes');

const jogosRouter =
    require('./routes/jogosRoutes');

const notificacoesRouter =
    require('./routes/notificacoesRoutes');

const presencasRouter =
    require('./routes/presencasRoutes');

// NOVO: ROTAS DOS AVISOS

const avisosRouter =
    require('./routes/avisosRoutes');

// ==========================================
// REGISTAR ROTAS
// ==========================================

app.use('/api/login', loginRouter);

app.use('/api/atletas', atletasRouter);

app.use('/api/treinadores', treinadoresRouter);

app.use('/api/atividades', atividadesRouter);

app.use('/api/formularios', formulariosRouter);

app.use('/api/estatisticas', estatisticasRouter);

app.use('/api/jogos', jogosRouter);

app.use('/api/notificacoes', notificacoesRouter);

app.use('/api/presencas', presencasRouter);

// NOVO: REGISTAR ENDPOINT DOS AVISOS

app.use('/api/avisos', avisosRouter);

// ==========================================
// ENDPOINT NÃO ENCONTRADO
// ==========================================

app.use((req, res) => {
    res.status(404).json({
        mensagem: 'Endpoint não encontrado.'
    });
});

// ==========================================
// TRATAMENTO GLOBAL DE ERROS
// ==========================================

app.use((erro, req, res, next) => {

    if (res.headersSent) {
        return next(erro);
    }

    if (erro.type === 'entity.parse.failed') {
        return res.status(400).json({
            mensagem: 'Formato JSON inválido.'
        });
    }

    if (erro.type === 'entity.too.large') {
        return res.status(413).json({
            mensagem: 'Pedido demasiado grande.'
        });
    }

    console.error(
        'Erro interno:',
        erro.message
    );

    return res.status(500).json({
        mensagem: 'Erro interno do servidor.'
    });
});

// ==========================================
// INICIAR SERVIDOR
// ==========================================

const PORT = Number(process.env.PORT) || 3000;

app.listen(PORT, () => {
    console.log(
        `Servidor Team Pulse a correr na porta ${PORT}`
    );

    console.log(
        `Teste: http://localhost:${PORT}/api/health`
    );
});
