
const pool = require('./connection');

// ==========================================
// CONSULTAR TODOS OS ATLETAS
// ==========================================

module.exports.getAllAtletas = async function () {
    const sql = `
        SELECT
            a.id_utilizador AS id,
            u.nome AS nome,
            DATE_FORMAT(
                a.data_nascimento,
                '%Y-%m-%d'
            ) AS data_nascimento,
            TIMESTAMPDIFF(
                YEAR,
                a.data_nascimento,
                CURDATE()
            ) AS idade,
            a.genero AS genero,
            a.posicao_preferida AS posicao,
            a.altura_cm,
            a.peso_kg,
            i.numero_camisola,
            e.id_equipa,
            e.nome AS equipa,
            e.escalao
        FROM atleta a
        INNER JOIN utilizador u
            ON u.id_utilizador = a.id_utilizador
        INNER JOIN inscricao i
            ON i.id_atleta = a.id_utilizador
        INNER JOIN equipa e
            ON e.id_equipa = i.id_equipa
        WHERE i.data_entrada <= CURDATE()
          AND i.data_saida IS NULL
          AND e.id_equipa = 2
        ORDER BY e.id_equipa, i.numero_camisola
    `;

    return await pool.query(sql);
};

// ==========================================
// CONSULTAR UMA ATLETA PELO ID
// ==========================================

module.exports.getAtleta = async function (id) {

    return await module.exports.getDetalhesAtleta(id);
};

// ==========================================
// CONSULTAR OS DETALHES DE UMA ATLETA
// ==========================================

module.exports.getDetalhesAtleta = async function (id) {
    const sql = `
        SELECT
            a.id_utilizador AS id,
            u.nome,
            DATE_FORMAT(
                a.data_nascimento,
                '%Y-%m-%d'
            ) AS data_nascimento,
            TIMESTAMPDIFF(
                YEAR,
                a.data_nascimento,
                CURDATE()
            ) AS idade,
            a.genero,
            COALESCE(
                a.posicao_preferida,
                '-'
            ) AS posicao,
            a.altura_cm,
            a.peso_kg,
            i.numero_camisola,
            e.id_equipa,
            e.nome AS equipa,
            e.escalao
        FROM atleta a
        INNER JOIN utilizador u
            ON u.id_utilizador = a.id_utilizador
        INNER JOIN inscricao i
            ON i.id_atleta = a.id_utilizador
        INNER JOIN equipa e
            ON e.id_equipa = i.id_equipa
        WHERE a.id_utilizador = ?
          AND e.id_equipa = 2
          AND i.data_entrada <= CURDATE()
          AND i.data_saida IS NULL
        LIMIT 1
    `;

    const atletas = await pool.query(sql, [id]);

    return atletas.length > 0
        ? atletas[0]
        : null;
};

// ==========================================
// VERIFICAR O ACESSO DO TREINADOR À ATLETA
// ==========================================

module.exports.treinadorTemAcessoAtleta = async function (
    idTreinador,
    idAtleta
) {
    const sql = `
        SELECT 1
        FROM equipa_treinador et
        INNER JOIN inscricao i
            ON i.id_equipa = et.id_equipa
        WHERE et.id_treinador = ?
          AND i.id_atleta = ?
          AND et.id_equipa = 2
          AND i.data_entrada <= CURDATE()
          AND i.data_saida IS NULL
          AND et.data_inicio <= CURDATE()
          AND (
              et.data_fim IS NULL
              OR et.data_fim >= CURDATE()
          )
        LIMIT 1
    `;

    const resultado = await pool.query(sql, [
        idTreinador,
        idAtleta
    ]);

    return resultado.length > 0;
};

// ==========================================
// VERIFICAR O ACESSO DO TREINADOR À EQUIPA
// ==========================================

module.exports.treinadorTemAcessoEquipa = async function (
    idTreinador,
    idEquipa
) {
    const sql = `
        SELECT 1
        FROM equipa_treinador
        WHERE id_treinador = ?
          AND id_equipa = ?
          AND id_equipa = 2
          AND data_inicio <= CURDATE()
          AND (
              data_fim IS NULL
              OR data_fim >= CURDATE()
          )
        LIMIT 1
    `;

    const resultado = await pool.query(sql, [
        idTreinador,
        idEquipa
    ]);

    return resultado.length > 0;
};

// ==========================================
// VERIFICAR SE A ATLETA PERTENCE À EQUIPA
// ==========================================

module.exports.atletaPertenceEquipa = async function (
    idAtleta,
    idEquipa
) {
    const sql = `
        SELECT 1
        FROM inscricao
        WHERE id_atleta = ?
          AND id_equipa = ?
          AND id_equipa = 2
          AND data_entrada <= CURDATE()
          AND data_saida IS NULL
        LIMIT 1
    `;

    const resultado = await pool.query(sql, [
        idAtleta,
        idEquipa
    ]);

    return resultado.length > 0;
};

// ==========================================
// CONSULTAR AS ATLETAS DA EQUIPA
// ==========================================

module.exports.getAtletasEquipa = async function (idEquipa) {
    const sql = `
        SELECT
            a.id_utilizador AS id,
            u.nome,
            COALESCE(
                a.posicao_preferida,
                '-'
            ) AS posicao,
            TIMESTAMPDIFF(
                YEAR,
                a.data_nascimento,
                CURDATE()
            ) AS idade,
            i.numero_camisola,
            e.id_equipa,
            e.nome AS equipa
        FROM inscricao i
        INNER JOIN atleta a
            ON a.id_utilizador = i.id_atleta
        INNER JOIN utilizador u
            ON u.id_utilizador = a.id_utilizador
        INNER JOIN equipa e
            ON e.id_equipa = i.id_equipa
        WHERE e.id_equipa = ?
          AND e.id_equipa = 2
          AND i.data_entrada <= CURDATE()
          AND i.data_saida IS NULL
        ORDER BY i.numero_camisola
    `;

    return await pool.query(sql, [idEquipa]);
};

module.exports.adicionarAtleta = async function (dados) {

    const util = require('util');
    const bcrypt = require('bcrypt');

    const hash = await bcrypt.hash(dados.password, 10);

    const conn = await util.promisify(
        pool.getConnection
    ).call(pool);

    const query = util.promisify(conn.query).bind(conn);

    try {

        await util.promisify(
            conn.beginTransaction
        ).call(conn);

        await query(
            'SELECT id_equipa FROM equipa WHERE id_equipa = 2 FOR UPDATE'
        );

        const existentes = await query(
            `SELECT id_inscricao FROM inscricao
             WHERE id_equipa = 2
             AND data_saida IS NULL
             AND numero_camisola = ?`,
            [dados.numero]
        );

        if (existentes.length > 0) {
            const erro = new Error('Número ocupado');
            erro.code = 'NUMERO_OCUPADO';
            throw erro;
        }

        const utilizador = await query(
            `INSERT INTO utilizador
             (nome, email, password_hash, data_registo)
             VALUES (?, ?, ?, NOW())`,
            [dados.nome.trim(), dados.email.trim(), hash]
        );

        await query(
            `INSERT INTO atleta
             (id_utilizador, data_nascimento, genero, posicao_preferida)
             VALUES (?, ?, ?, ?)`,
            [
                utilizador.insertId,
                dados.dataNascimento,
                'F',
                dados.posicao
            ]
        );

        await query(
            `INSERT INTO inscricao
             (id_equipa, id_atleta, data_entrada, numero_camisola)
             VALUES (2, ?, CURDATE(), ?)`,
            [utilizador.insertId, dados.numero]
        );

        await util.promisify(conn.commit).call(conn);

        return utilizador.insertId;

    } catch (erro) {

        await util.promisify(conn.rollback).call(conn);
        throw erro;

    } finally {

        conn.release();
    }
};
