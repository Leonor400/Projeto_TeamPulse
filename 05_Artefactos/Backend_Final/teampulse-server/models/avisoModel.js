
const pool = require('./connection');

// ==========================================
// VERIFICAR ACESSO À EQUIPA
// ==========================================

async function temAcessoEquipa(idEquipa, utilizador) {

    if (utilizador.tipo === 'treinador') {

        const resultado = await pool.query(`
            SELECT id_equipa
            FROM equipa_treinador
            WHERE id_equipa = ?
              AND id_treinador = ?
              AND data_inicio <= CURDATE()
              AND (
                  data_fim IS NULL
                  OR data_fim >= CURDATE()
              )
            LIMIT 1
        `, [idEquipa, utilizador.id]);

        return resultado.length > 0;
    }

    if (utilizador.tipo === 'atleta') {

        const resultado = await pool.query(`
            SELECT id_equipa
            FROM inscricao
            WHERE id_equipa = ?
              AND id_atleta = ?
              AND data_entrada <= CURDATE()
              AND (
                  data_saida IS NULL
                  OR data_saida >= CURDATE()
              )
            LIMIT 1
        `, [idEquipa, utilizador.id]);

        return resultado.length > 0;
    }

    return false;
}

// ==========================================
// CONSULTAR AVISOS DA EQUIPA
// ==========================================

async function obterAvisosEquipa(idEquipa) {

    return await pool.query(`
        SELECT
            a.id_aviso,
            a.id_equipa,
            a.id_treinador,
            u.nome AS nome_treinador,
            a.titulo,
            a.mensagem,
            a.fixado,
            a.data_publicacao
        FROM aviso a
        INNER JOIN utilizador u
            ON u.id_utilizador = a.id_treinador
        WHERE a.id_equipa = ?
        ORDER BY
            CASE WHEN a.fixado = 'S'
                THEN 0 ELSE 1
            END,
            a.data_publicacao DESC,
            a.id_aviso DESC
    `, [idEquipa]);
}

// ==========================================
// CONSULTAR UM AVISO
// ==========================================

async function obterAviso(idAviso) {

    const resultado = await pool.query(`
        SELECT *
        FROM aviso
        WHERE id_aviso = ?
        LIMIT 1
    `, [idAviso]);

    return resultado[0] || null;
}

// ==========================================
// CRIAR AVISO
// ==========================================

async function criarAviso(
    idEquipa,
    idTreinador,
    titulo,
    mensagem,
    fixado
) {

    const resultado = await pool.query(`
        INSERT INTO aviso (
            id_equipa,
            id_treinador,
            titulo,
            mensagem,
            fixado,
            data_publicacao
        )
        VALUES (?, ?, ?, ?, ?, NOW())
    `, [
        idEquipa,
        idTreinador,
        titulo,
        mensagem,
        fixado
    ]);

    return resultado.insertId;
}

// ==========================================
// EDITAR AVISO
// ==========================================

async function editarAviso(
    idAviso,
    idTreinador,
    titulo,
    mensagem,
    fixado
) {

    const resultado = await pool.query(`
        UPDATE aviso
        SET titulo = ?,
            mensagem = ?,
            fixado = ?
        WHERE id_aviso = ?
          AND id_treinador = ?
    `, [
        titulo,
        mensagem,
        fixado,
        idAviso,
        idTreinador
    ]);

    return resultado.affectedRows;
}

// ==========================================
// ELIMINAR AVISO
// ==========================================

async function eliminarAviso(
    idAviso,
    idTreinador
) {

    const resultado = await pool.query(`
        DELETE FROM aviso
        WHERE id_aviso = ?
          AND id_treinador = ?
    `, [idAviso, idTreinador]);

    return resultado.affectedRows;
}

// ==========================================
// EXPORTAR FUNÇÕES
// ==========================================

module.exports = {
    temAcessoEquipa,
    obterAvisosEquipa,
    obterAviso,
    criarAviso,
    editarAviso,
    eliminarAviso
};
