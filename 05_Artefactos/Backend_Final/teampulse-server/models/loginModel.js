const pool = require('./connection');
const bcrypt = require('bcrypt');
const crypto = require('crypto');
const util = require('util');

// Procurar um utilizador através do email
module.exports.getUtilizadorPorEmail = async function (email) {
    const sql = `
        SELECT
            u.id_utilizador AS id,
            u.nome,
            u.email,
            u.password_hash,
            CASE
                WHEN a.id_utilizador IS NOT NULL THEN 'atleta'
                WHEN t.id_utilizador IS NOT NULL THEN 'treinador'
                ELSE 'sem_perfil'
            END AS tipo
        FROM utilizador u
        LEFT JOIN atleta a
            ON a.id_utilizador = u.id_utilizador
        LEFT JOIN treinador t
            ON t.id_utilizador = u.id_utilizador
        WHERE u.email = ?
    `;

    const utilizadores = await pool.query(sql, [email]);

    if (utilizadores.length > 0) {
        return utilizadores[0];
    }

    return null;
};

// Criar uma nova conta de treinador
module.exports.criarTreinador = async function (dados) {

    // Proteger a palavra-passe
    const passwordHash = await bcrypt.hash(
        dados.password,
        10
    );

    // Obter o hash do código de convite
    const codigoHash = crypto
        .createHash('sha256')
        .update(dados.codigoConvite.trim())
        .digest('hex');

    // Obter ligação à base de dados
    const conn = await util.promisify(
        pool.getConnection
    ).call(pool);

    const query = util.promisify(conn.query).bind(conn);

    try {

        // Iniciar transação
        await util.promisify(
            conn.beginTransaction
        ).call(conn);

        // Verificar se o convite é válido
        const convites = await query(
            `SELECT id_convite, id_equipa
             FROM convite_treinador
             WHERE codigo_hash = ?
             AND utilizado = FALSE
             AND validade > NOW()
             AND id_equipa = 2
             FOR UPDATE`,
            [codigoHash]
        );

        if (convites.length === 0) {
            const erro = new Error(
                'Código de convite inválido, expirado ou utilizado.'
            );

            erro.code = 'CONVITE_INVALIDO';
            throw erro;
        }

        const convite = convites[0];

        // Verificar se o email já está registado
        const existentes = await query(
            `SELECT id_utilizador
             FROM utilizador
             WHERE email = ?`,
            [dados.email.trim()]
        );

        if (existentes.length > 0) {
            const erro = new Error(
                'Este email já está registado.'
            );

            erro.code = 'EMAIL_EXISTENTE';
            throw erro;
        }

        // Criar utilizador
        const utilizador = await query(
            `INSERT INTO utilizador (
                nome,
                email,
                password_hash,
                data_registo
             )
             VALUES (?, ?, ?, NOW())`,
            [
                dados.nome.trim(),
                dados.email.trim(),
                passwordHash
            ]
        );

        const idUtilizador = utilizador.insertId;

        // Criar perfil de treinador
        await query(
            `INSERT INTO treinador (
                id_utilizador
             )
             VALUES (?)`,
            [idUtilizador]
        );

        // Associar treinador à equipa
        await query(
            `INSERT INTO equipa_treinador (
                id_equipa,
                id_treinador,
                funcao,
                data_inicio
             )
             VALUES (?, ?, ?, CURDATE())`,
            [
                convite.id_equipa,
                idUtilizador,
                'Treinador'
            ]
        );

        // Marcar o convite como utilizado
        await query(
            `UPDATE convite_treinador
             SET utilizado = TRUE
             WHERE id_convite = ?`,
            [convite.id_convite]
        );

        // Confirmar todas as alterações
        await util.promisify(
            conn.commit
        ).call(conn);

        return idUtilizador;

    } catch (erro) {

        // Anular alterações em caso de erro
        await util.promisify(
            conn.rollback
        ).call(conn);

        throw erro;

    } finally {

        conn.release();
    }
};