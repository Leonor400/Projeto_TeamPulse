
require('dotenv').config({ quiet: true });

const util = require('util');
const mysql = require('mysql');

const pool = mysql.createPool({
    connectionLimit: 10,
    host: process.env.DB_HOST,
    port: process.env.DB_PORT,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME
});

// Verificar a ligação à base de dados
pool.getConnection((err, connection) => {
    if (err) {
        console.error(
            'Erro na ligação à base de dados:',
            err.message
        );

        return;
    }

    console.log('Ligação ao MySQL estabelecida com sucesso.');

    if (connection) {
        connection.release();
    }
});

// Permitir a utilização de async/await
pool.query = util.promisify(pool.query).bind(pool);

// Exportar o pool de ligações
module.exports = pool;
