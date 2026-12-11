const pool = require('./connection');

// ==========================================
// VERIFICAR ACESSO DO TREINADOR À ATIVIDADE
// ==========================================

async function treinadorTemAcesso(idTreinador, idAtividade) {

    const sql = `
        SELECT a.id_atividade
        FROM atividade a
        INNER JOIN equipa_treinador et
            ON et.id_equipa = a.id_equipa
        WHERE a.id_atividade = ?
          AND a.id_equipa = 2
          AND et.id_treinador = ?
          AND et.data_inicio <= CURDATE()
          AND (
              et.data_fim IS NULL
              OR et.data_fim >= CURDATE()
          )
        LIMIT 1
    `;

    const resultado = await pool.query(
        sql,
        [idAtividade, idTreinador]
    );

    return resultado.length > 0;
}

// ==========================================
// CONSULTAR O QR CODE DE UMA ATIVIDADE
// ==========================================

async function obterQRCode(idAtividade) {

    const sql = `
        SELECT
            a.id_atividade,
            a.id_equipa,
            a.codigo_qr,
            a.adversario,
            a.id_estado_atividade,
            t.nome AS tipo,
            l.nome AS local,
            DATE_FORMAT(
                a.data_hora_inicio,
                '%Y-%m-%d %H:%i:%s'
            ) AS data_inicio,
            DATE_FORMAT(
                a.data_hora_fim,
                '%Y-%m-%d %H:%i:%s'
            ) AS data_fim
        FROM atividade a
        INNER JOIN tipo_atividade t
            ON t.id_tipo_atividade = a.id_tipo_atividade
        INNER JOIN local l
            ON l.id_local = a.id_local
        WHERE a.id_atividade = ?
          AND a.id_equipa = 2
          AND a.id_estado_atividade IN (1, 2)
        LIMIT 1
    `;

    const resultado = await pool.query(
        sql,
        [idAtividade]
    );

    return resultado[0] || null;
}

// ==========================================
// CONSULTAR ATIVIDADE ATRAVÉS DO QR CODE
// ==========================================

async function obterAtividadePorQR(codigoQR) {

    const sql = `
        SELECT
            id_atividade,
            id_equipa,
            id_estado_atividade,
            data_hora_inicio,
            data_hora_fim
        FROM atividade
        WHERE BINARY codigo_qr = ?
          AND id_equipa = 2
        LIMIT 1
    `;

    const resultado = await pool.query(
        sql,
        [codigoQR]
    );

    return resultado[0] || null;
}

// ==========================================
// VERIFICAR SE A ATLETA PERTENCE À EQUIPA
// ==========================================

async function atletaTemAcesso(idAtleta, idAtividade) {

    const sql = `
        SELECT i.id_inscricao
        FROM inscricao i
        INNER JOIN atividade a
            ON a.id_equipa = i.id_equipa
        WHERE a.id_atividade = ?
          AND a.id_equipa = 2
          AND i.id_atleta = ?
          AND i.data_entrada <= CURDATE()
          AND i.data_entrada <= DATE(a.data_hora_inicio)
          AND (
              i.data_saida IS NULL
              OR (
                  i.data_saida >= CURDATE()
                  AND i.data_saida >= DATE(a.data_hora_inicio)
              )
          )
        LIMIT 1
    `;

    const resultado = await pool.query(
        sql,
        [idAtividade, idAtleta]
    );

    return resultado.length > 0;
}

// ==========================================
// CONSULTAR PRESENÇA EXISTENTE
// ==========================================

async function consultarPresenca(idAtividade, idAtleta) {

    const sql = `
        SELECT
            id_presenca,
            id_atividade,
            id_atleta,
            id_estado_presenca,
            metodo,
            data_hora_registo,
            justificacao
        FROM presenca
        WHERE id_atividade = ?
          AND id_atleta = ?
        LIMIT 1
    `;

    const resultado = await pool.query(
        sql,
        [idAtividade, idAtleta]
    );

    return resultado[0] || null;
}

// ==========================================
// REGISTAR PRESENÇA ATRAVÉS DO QR CODE
// ==========================================

async function registarPresencaQR(
    idAtividade,
    idAtleta,
    codigoQR
) {

    const sql = `
        INSERT INTO presenca (
            id_atividade,
            id_atleta,
            id_estado_presenca,
            metodo,
            data_hora_registo,
            justificacao
        )
        SELECT
            a.id_atividade,
            ?,
            1,
            'QR',
            NOW(),
            NULL
        FROM atividade a
        WHERE a.id_atividade = ?
          AND a.id_equipa = 2
          AND BINARY a.codigo_qr = ?
          AND a.id_estado_atividade IN (1, 2)
          AND NOW() BETWEEN
              DATE_SUB(
                  a.data_hora_inicio,
                  INTERVAL 60 MINUTE
              )
              AND COALESCE(
                  a.data_hora_fim,
                  DATE_ADD(
                      a.data_hora_inicio,
                      INTERVAL 120 MINUTE
                  )
              )
          AND EXISTS (
              SELECT 1
              FROM inscricao i
              WHERE i.id_equipa = a.id_equipa
                AND i.id_atleta = ?
                AND i.data_entrada <= CURDATE()
                AND i.data_entrada <= DATE(a.data_hora_inicio)
                AND (
                    i.data_saida IS NULL
                    OR (
                        i.data_saida >= CURDATE()
                        AND i.data_saida >= DATE(a.data_hora_inicio)
                    )
                )
          )
    `;

    const resultado = await pool.query(
        sql,
        [
            idAtleta,
            idAtividade,
            codigoQR,
            idAtleta
        ]
    );

    if (resultado.affectedRows !== 1) {
        return null;
    }

    return resultado.insertId;
}

// ==========================================
// CONSULTAR INFORMAÇÕES DA ATIVIDADE
// GESTÃO DE PRESENÇAS
// ==========================================

async function obterAtividadePresencas(idAtividade) {

    const sql = `
        SELECT
            a.id_atividade,
            a.id_equipa,
            a.id_estado_atividade,
            a.adversario,
            t.nome AS tipo,
            l.nome AS local,

            DATE_FORMAT(
                a.data_hora_inicio,
                '%Y-%m-%d %H:%i:%s'
            ) AS data_inicio,

            DATE_FORMAT(
                a.data_hora_fim,
                '%Y-%m-%d %H:%i:%s'
            ) AS data_fim,

            CASE
                WHEN a.id_estado_atividade IN (1, 2, 4)
                 AND a.data_hora_inicio <= NOW()
                THEN 1
                ELSE 0
            END AS permite_edicao

        FROM atividade a

        INNER JOIN tipo_atividade t
            ON t.id_tipo_atividade = a.id_tipo_atividade

        INNER JOIN local l
            ON l.id_local = a.id_local

        WHERE a.id_atividade = ?
          AND a.id_equipa = 2

        LIMIT 1
    `;

    const resultado = await pool.query(
        sql,
        [idAtividade]
    );

    return resultado[0] || null;
}

// ==========================================
// CONSULTAR TODAS AS PRESENÇAS DA ATIVIDADE
// ==========================================

async function obterPresencasAtividade(idAtividade) {

    const sql = `
        SELECT
            at.id_utilizador AS id_atleta,
            u.nome,
            i.numero_camisola,
            at.posicao_preferida AS posicao,

            p.id_presenca,
            p.id_estado_presenca,

            COALESCE(
                ep.nome,
                'Sem registo'
            ) AS estado_presenca,

            p.metodo,

            DATE_FORMAT(
                p.data_hora_registo,
                '%Y-%m-%d %H:%i:%s'
            ) AS data_hora_registo,

            p.justificacao

        FROM atividade a

        INNER JOIN inscricao i
            ON i.id_equipa = a.id_equipa

        INNER JOIN atleta at
            ON at.id_utilizador = i.id_atleta

        INNER JOIN utilizador u
            ON u.id_utilizador = at.id_utilizador

        LEFT JOIN presenca p
            ON p.id_atividade = a.id_atividade
            AND p.id_atleta = at.id_utilizador

        LEFT JOIN estado_presenca ep
            ON ep.id_estado_presenca = p.id_estado_presenca

        WHERE a.id_atividade = ?
          AND a.id_equipa = 2

          AND i.data_entrada <= DATE(a.data_hora_inicio)

          AND (
              i.data_saida IS NULL
              OR i.data_saida >= DATE(a.data_hora_inicio)
          )

          AND i.id_inscricao = (
              SELECT i2.id_inscricao
              FROM inscricao i2
              WHERE i2.id_equipa = a.id_equipa
                AND i2.id_atleta = at.id_utilizador
                AND i2.data_entrada <= DATE(a.data_hora_inicio)
                AND (
                    i2.data_saida IS NULL
                    OR i2.data_saida >= DATE(a.data_hora_inicio)
                )
              ORDER BY
                  i2.data_entrada DESC,
                  i2.id_inscricao DESC
              LIMIT 1
          )

        ORDER BY
            i.numero_camisola IS NULL,
            i.numero_camisola ASC,
            u.nome ASC
    `;

    const resultado = await pool.query(
        sql,
        [idAtividade]
    );

    return resultado;
}

// ==========================================
// REGISTAR OU CORRIGIR PRESENÇA MANUALMENTE
// ==========================================

async function registarPresencaManual(
    idAtividade,
    idAtleta,
    idEstadoPresenca,
    justificacao,
    idTreinador
) {

    if (![1, 2, 3].includes(idEstadoPresenca)) {
        throw new Error('Estado de presença inválido.');
    }

    if (
        justificacao !== null &&
        (
            typeof justificacao !== 'string' ||
            justificacao.length > 255
        )
    ) {
        throw new Error('Justificação inválida.');
    }

    if (
        idEstadoPresenca === 3 &&
        !justificacao?.trim()
    ) {
        throw new Error('A justificação é obrigatória.');
    }

    const sql = `
        INSERT INTO presenca (
            id_atividade,
            id_atleta,
            id_estado_presenca,
            metodo,
            data_hora_registo,
            justificacao
        )

        SELECT
            a.id_atividade,
            ?,
            ?,
            'manual',
            NOW(),
            ?

        FROM atividade a

        WHERE a.id_atividade = ?
          AND a.id_equipa = 2

          AND a.id_estado_atividade IN (1, 2, 4)

          AND a.data_hora_inicio <= NOW()

          AND EXISTS (
              SELECT 1
              FROM equipa_treinador et
              WHERE et.id_equipa = a.id_equipa
                AND et.id_treinador = ?
                AND et.data_inicio <= CURDATE()
                AND (
                    et.data_fim IS NULL
                    OR et.data_fim >= CURDATE()
                )
          )

          AND EXISTS (
              SELECT 1
              FROM inscricao i
              WHERE i.id_equipa = a.id_equipa
                AND i.id_atleta = ?
                AND i.data_entrada <= DATE(a.data_hora_inicio)
                AND (
                    i.data_saida IS NULL
                    OR i.data_saida >= DATE(a.data_hora_inicio)
                )
          )

        ON DUPLICATE KEY UPDATE

            id_estado_presenca =
                VALUES(id_estado_presenca),

            metodo = 'manual',

            data_hora_registo = NOW(),

            justificacao = VALUES(justificacao)
    `;

    const resultado = await pool.query(
        sql,
        [
            idAtleta,
            idEstadoPresenca,
            idEstadoPresenca === 1
                ? null
                : justificacao,
            idAtividade,
            idTreinador,
            idAtleta
        ]
    );

    return resultado;
}

// ==========================================
// EXPORTAR FUNÇÕES
// ==========================================

module.exports = {
    treinadorTemAcesso,
    obterQRCode,
    obterAtividadePorQR,
    atletaTemAcesso,
    consultarPresenca,
    registarPresencaQR,
    obterAtividadePresencas,
    obterPresencasAtividade,
    registarPresencaManual
};