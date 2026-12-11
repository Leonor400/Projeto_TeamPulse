
var pool = require("./connection");
const crypto = require("crypto");
const util = require("util");

// Verificar se o treinador pertence aos Sub-19
async function treinadorTemAcesso(idTreinador) {
    const sql = `
        SELECT 1
        FROM equipa_treinador
        WHERE id_treinador = ?
          AND id_equipa = 2
          AND data_inicio <= CURDATE()
          AND (
              data_fim IS NULL
              OR data_fim >= CURDATE()
          )
        LIMIT 1
    `;

    const resultado = await pool.query(sql, [idTreinador]);

    return resultado.length > 0;
}

// Consultar os jogos dos Sub-19
async function getJogos() {
    const sql = `
        SELECT
            a.id_atividade AS id,
            a.adversario,
            DATE_FORMAT(
                a.data_hora_inicio,
                '%d/%m/%Y'
            ) AS data,
            DATE_FORMAT(
                a.data_hora_inicio,
                '%H:%i'
            ) AS hora,
            a.id_local,
            l.nome AS local,
            a.em_casa,
            a.golos_marcados,
            a.golos_sofridos,
            a.minuto_fim,
            a.id_estado_atividade
        FROM atividade a
        INNER JOIN local l
            ON a.id_local = l.id_local
        WHERE a.id_equipa = 2
          AND a.id_tipo_atividade = 2
          AND a.id_estado_atividade != 3
        ORDER BY a.data_hora_inicio DESC
    `;

    return await pool.query(sql);
}

// Consultar os locais existentes
async function getLocais() {
    const sql = `
        SELECT id_local, nome, morada
        FROM local
        ORDER BY nome
    `;

    return await pool.query(sql);
}

// Consultar as atletas dos Sub-19
async function getAtletas() {
    const sql = `
        SELECT DISTINCT
            u.id_utilizador AS id_atleta,
            u.nome,
            i.numero_camisola
        FROM inscricao i
        INNER JOIN utilizador u
            ON i.id_atleta = u.id_utilizador
        WHERE i.id_equipa = 2
          AND i.data_entrada <= CURDATE()
          AND i.data_saida IS NULL
        ORDER BY u.nome
    `;

    return await pool.query(sql);
}

// Consultar as atletas inscritas na data do jogo
async function getAtletasDoJogo(idJogo) {
    const sql = `
        SELECT DISTINCT
            u.id_utilizador AS id_atleta,
            u.nome,
            i.numero_camisola
        FROM atividade a
        INNER JOIN inscricao i
            ON a.id_equipa = i.id_equipa
        INNER JOIN utilizador u
            ON i.id_atleta = u.id_utilizador
        WHERE a.id_atividade = ?
          AND a.id_equipa = 2
          AND a.id_tipo_atividade = 2
          AND a.id_estado_atividade != 3
          AND i.data_entrada <= DATE(a.data_hora_inicio)
          AND (
              i.data_saida IS NULL
              OR i.data_saida >= DATE(a.data_hora_inicio)
          )
        ORDER BY u.nome
    `;

    return await pool.query(sql, [idJogo]);
}

// Verificar se o local existe
async function localExiste(idLocal) {
    const sql = `
        SELECT id_local
        FROM local
        WHERE id_local = ?
        LIMIT 1
    `;

    const resultado = await pool.query(sql, [idLocal]);

    return resultado.length > 0;
}

// Adicionar um novo jogo
async function adicionarJogo(dados) {
    const codigoQR = crypto
        .randomBytes(6)
        .toString("hex");

    const sql = `
        INSERT INTO atividade (
            id_equipa,
            id_tipo_atividade,
            data_hora_inicio,
            id_local,
            adversario,
            codigo_qr,
            id_estado_atividade,
            em_casa
        )
        VALUES (2, 2, ?, ?, ?, ?, 1, ?)
    `;

    const resultado = await pool.query(sql, [
        dados.dataHoraInicio,
        dados.idLocal,
        dados.adversario,
        codigoQR,
        dados.emCasa ? 1 : 0
    ]);

    return resultado.insertId;
}

// Consultar um jogo específico dos Sub-19
async function getJogoPorId(idJogo) {
    const sql = `
        SELECT
            id_atividade,
            id_equipa,
            minuto_fim,
            id_estado_atividade,
            data_hora_inicio
        FROM atividade
        WHERE id_atividade = ?
          AND id_equipa = 2
          AND id_tipo_atividade = 2
          AND id_estado_atividade != 3
        LIMIT 1
    `;

    const resultado = await pool.query(sql, [idJogo]);

    return resultado.length > 0
        ? resultado[0]
        : null;
}

// Verificar se a atleta pertencia à equipa
// na data do jogo
async function atletaPertenceAoJogo(idAtleta, idJogo) {
    const sql = `
        SELECT 1
        FROM inscricao i
        INNER JOIN atividade a
            ON a.id_equipa = i.id_equipa
        WHERE i.id_atleta = ?
          AND a.id_atividade = ?
          AND a.id_equipa = 2
          AND a.id_tipo_atividade = 2
          AND a.id_estado_atividade != 3
          AND i.data_entrada <= DATE(a.data_hora_inicio)
          AND (
              i.data_saida IS NULL
              OR i.data_saida >= DATE(a.data_hora_inicio)
          )
        LIMIT 1
    `;

    const resultado = await pool.query(sql, [
        idAtleta,
        idJogo
    ]);

    return resultado.length > 0;
}

// ==========================================
// ALINHAMENTO INICIAL
// ==========================================

// Consultar o alinhamento inicial de um jogo
async function getAlinhamento(idJogo) {
    const sql = `
        SELECT
            aj.id_alinhamento,
            aj.id_atividade,
            aj.id_atleta,
            u.nome,
            aj.titular
        FROM alinhamento_jogo aj
        INNER JOIN atividade a
            ON aj.id_atividade = a.id_atividade
        INNER JOIN utilizador u
            ON aj.id_atleta = u.id_utilizador
        WHERE aj.id_atividade = ?
          AND a.id_equipa = 2
          AND a.id_tipo_atividade = 2
          AND a.id_estado_atividade != 3
        ORDER BY aj.titular DESC, u.nome
    `;

    return await pool.query(sql, [idJogo]);
}

// Guardar ou corrigir o alinhamento inicial
async function guardarAlinhamento(idJogo, titulares) {

    // Validar o identificador do jogo
    if (!Number.isSafeInteger(idJogo) || idJogo <= 0) {
        throw new Error(
            "Identificador do jogo inválido."
        );
    }

    // Validar a lista de titulares
    if (
        !Array.isArray(titulares) ||
        titulares.length === 0 ||
        titulares.length > 11 ||
        titulares.some(
            id => !Number.isSafeInteger(id) || id <= 0
        )
    ) {
        throw new Error(
            "O alinhamento deve conter entre 1 e 11 titulares válidas."
        );
    }

    // Impedir atletas duplicadas
    if (new Set(titulares).size !== titulares.length) {
        throw new Error(
            "O alinhamento contém atletas duplicadas."
        );
    }

    // Obter uma ligação exclusiva do pool
    const getConnection = util
        .promisify(pool.getConnection)
        .bind(pool);

    const connection = await getConnection();

    // Preparar as funções para async/await
    const query = util
        .promisify(connection.query)
        .bind(connection);

    const beginTransaction = util
        .promisify(connection.beginTransaction)
        .bind(connection);

    const commit = util
        .promisify(connection.commit)
        .bind(connection);

    const rollback = util
        .promisify(connection.rollback)
        .bind(connection);

    let transacaoIniciada = false;
    let ligacaoDestruida = false;

    try {

        // Iniciar a transação
        await beginTransaction();

        transacaoIniciada = true;

        // Verificar o jogo e bloquear alterações
        // concorrentes ao alinhamento
        const jogos = await query(`
            SELECT id_atividade
            FROM atividade
            WHERE id_atividade = ?
              AND id_equipa = 2
              AND id_tipo_atividade = 2
              AND id_estado_atividade != 3
            FOR UPDATE
        `, [idJogo]);

        if (jogos.length === 0) {
            throw new Error(
                "Jogo não encontrado."
            );
        }

        // Consultar as atletas inscritas na data do jogo
        const atletas = await query(`
            SELECT DISTINCT i.id_atleta
            FROM inscricao i
            INNER JOIN atividade a
                ON i.id_equipa = a.id_equipa
            WHERE a.id_atividade = ?
              AND i.data_entrada <= DATE(a.data_hora_inicio)
              AND (
                  i.data_saida IS NULL
                  OR i.data_saida >= DATE(a.data_hora_inicio)
              )
        `, [idJogo]);

        const idsValidos = new Set(
            atletas.map(
                atleta => Number(atleta.id_atleta)
            )
        );

        // Verificar se todas as titulares
        // pertenciam à equipa na data do jogo
        for (const idAtleta of titulares) {
            if (!idsValidos.has(idAtleta)) {
                throw new Error(
                    "Uma das atletas não pertence à equipa na data do jogo."
                );
            }
        }

        // Remover o alinhamento anterior
        await query(`
            DELETE FROM alinhamento_jogo
            WHERE id_atividade = ?
        `, [idJogo]);

        const idsTitulares = new Set(titulares);

        // Preparar o novo alinhamento
        const valores = [...idsValidos].map(
            idAtleta => [
                idJogo,
                idAtleta,
                idsTitulares.has(idAtleta) ? 1 : 0
            ]
        );

        // Guardar titulares e não titulares
        await query(`
            INSERT INTO alinhamento_jogo (
                id_atividade,
                id_atleta,
                titular
            )
            VALUES ?
        `, [valores]);

        // Confirmar todas as alterações
        await commit();

        transacaoIniciada = false;

        return {
            idJogo: idJogo,
            totalAtletas: valores.length,
            totalTitulares: titulares.length
        };

    } catch (erro) {

        // Anular as alterações em caso de erro
        if (transacaoIniciada) {
            try {
                await rollback();

            } catch (erroRollback) {
                console.error(
                    "Erro ao anular a transação:",
                    erroRollback
                );

                ligacaoDestruida = true;

                connection.destroy();
            }
        }

        throw erro;

    } finally {

        // Libertar a ligação se não foi destruída
        if (!ligacaoDestruida) {
            connection.release();
        }
    }
}

// ==========================================
// ACONTECIMENTOS DO JOGO
// ==========================================

// Consultar os acontecimentos de um jogo
async function getAcontecimentos(idJogo) {
    const sql = `
        SELECT
            ac.id_acontecimento,
            ac.id_atividade,
            ac.id_atleta,
            u.nome AS atleta,
            ac.tipo,
            ac.minuto,
            ac.descricao,
            ac.id_atleta_entra,
            ue.nome AS atleta_entra
        FROM acontecimento_jogo ac
        INNER JOIN atividade a
            ON ac.id_atividade = a.id_atividade
        INNER JOIN utilizador u
            ON ac.id_atleta = u.id_utilizador
        LEFT JOIN utilizador ue
            ON ac.id_atleta_entra = ue.id_utilizador
        WHERE ac.id_atividade = ?
          AND a.id_equipa = 2
          AND a.id_tipo_atividade = 2
          AND a.id_estado_atividade != 3
        ORDER BY
            ac.minuto ASC,
            ac.id_acontecimento ASC
    `;

    return await pool.query(sql, [idJogo]);
}

// Guardar um acontecimento na base de dados
async function adicionarAcontecimento(dados) {
    const sql = `
        INSERT INTO acontecimento_jogo (
            id_atividade,
            id_atleta,
            tipo,
            minuto,
            descricao,
            id_atleta_entra
        )
        VALUES (?, ?, ?, ?, ?, ?)
    `;

    const resultado = await pool.query(sql, [
        dados.idJogo,
        dados.idAtleta,
        dados.tipo,
        dados.minuto,
        dados.descricao || null,
        dados.idAtletaEntra ?? null
    ]);

    return resultado.insertId;
}

// Consultar um acontecimento específico
async function getAcontecimentoPorId(
    idJogo,
    idAcontecimento
) {
    const sql = `
        SELECT ac.*
        FROM acontecimento_jogo ac
        INNER JOIN atividade a
            ON ac.id_atividade = a.id_atividade
        WHERE ac.id_acontecimento = ?
          AND ac.id_atividade = ?
          AND a.id_equipa = 2
          AND a.id_tipo_atividade = 2
          AND a.id_estado_atividade != 3
        LIMIT 1
    `;

    const resultado = await pool.query(sql, [
        idAcontecimento,
        idJogo
    ]);

    return resultado.length > 0
        ? resultado[0]
        : null;
}

// Editar um acontecimento existente
async function editarAcontecimento(
    idJogo,
    idAcontecimento,
    dados
) {
    const sql = `
        UPDATE acontecimento_jogo ac
        INNER JOIN atividade a
            ON ac.id_atividade = a.id_atividade
        SET
            ac.id_atleta = ?,
            ac.tipo = ?,
            ac.minuto = ?,
            ac.descricao = ?,
            ac.id_atleta_entra = ?
        WHERE ac.id_acontecimento = ?
          AND ac.id_atividade = ?
          AND a.id_equipa = 2
          AND a.id_tipo_atividade = 2
          AND a.id_estado_atividade != 3
    `;

    const resultado = await pool.query(sql, [
        dados.idAtleta,
        dados.tipo,
        dados.minuto,
        dados.descricao || null,
        dados.idAtletaEntra ?? null,
        idAcontecimento,
        idJogo
    ]);

    return resultado.affectedRows > 0;
}

// Eliminar um acontecimento
async function eliminarAcontecimento(
    idJogo,
    idAcontecimento
) {
    const sql = `
        DELETE ac
        FROM acontecimento_jogo ac
        INNER JOIN atividade a
            ON ac.id_atividade = a.id_atividade
        WHERE ac.id_acontecimento = ?
          AND ac.id_atividade = ?
          AND a.id_equipa = 2
          AND a.id_tipo_atividade = 2
          AND a.id_estado_atividade != 3
    `;

    const resultado = await pool.query(sql, [
        idAcontecimento,
        idJogo
    ]);

    return resultado.affectedRows > 0;
}

// ==========================================
// RESULTADO E DURAÇÃO DO JOGO
// ==========================================

// Consultar o resultado e a duração
async function getResultadoJogo(idJogo) {
    const resultado = await pool.query(`
        SELECT
            id_atividade,
            golos_marcados,
            golos_sofridos,
            minuto_fim,
            id_estado_atividade
        FROM atividade
        WHERE id_atividade = ?
          AND id_equipa = 2
          AND id_tipo_atividade = 2
          AND id_estado_atividade != 3
        LIMIT 1
    `, [idJogo]);

    return resultado[0] || null;
}

// Guardar ou corrigir o resultado do jogo
async function guardarResultadoJogo(idJogo, dados) {

    const {
        golosMarcados,
        golosSofridos,
        minutoFim
    } = dados;

    // Validar os dados recebidos
    if (
        !Number.isSafeInteger(idJogo) ||
        idJogo <= 0 ||
        ![golosMarcados, golosSofridos].every(
            n => Number.isInteger(n) &&
                n >= 0 &&
                n <= 2147483647
        ) ||
        !Number.isInteger(minutoFim) ||
        minutoFim < 1 ||
        minutoFim > 130
    ) {
        throw Object.assign(
            new Error("Resultado ou duração inválidos."),
            { status: 400 }
        );
    }

    // Obter uma ligação exclusiva
    const getConnection = util
        .promisify(pool.getConnection)
        .bind(pool);

    const connection = await getConnection();

    // Preparar as funções para async/await
    const query = util
        .promisify(connection.query)
        .bind(connection);

    const beginTransaction = util
        .promisify(connection.beginTransaction)
        .bind(connection);

    const commit = util
        .promisify(connection.commit)
        .bind(connection);

    const rollback = util
        .promisify(connection.rollback)
        .bind(connection);

    let transacaoIniciada = false;
    let ligacaoDestruida = false;

    try {

        // Iniciar a transação
        await beginTransaction();

        transacaoIniciada = true;

        // Verificar se o jogo existe
        // e pertence aos Sub-19
        const jogos = await query(`
            SELECT id_atividade
            FROM atividade
            WHERE id_atividade = ?
              AND id_equipa = 2
              AND id_tipo_atividade = 2
              AND id_estado_atividade != 3
            FOR UPDATE
        `, [idJogo]);

        if (jogos.length === 0) {
            throw Object.assign(
                new Error("Jogo não encontrado."),
                { status: 404 }
            );
        }

        // Consultar o minuto do último acontecimento
        const eventos = await query(`
            SELECT MAX(minuto) AS ultimo_minuto
            FROM acontecimento_jogo
            WHERE id_atividade = ?
        `, [idJogo]);

        const ultimoMinuto = eventos[0].ultimo_minuto;

        // Impedir uma duração inferior ao minuto
        // do último acontecimento registado
        if (
            ultimoMinuto !== null &&
            ultimoMinuto > minutoFim
        ) {
            throw Object.assign(
                new Error(
                    "A duração não pode ser inferior ao minuto do último acontecimento."
                ),
                { status: 400 }
            );
        }

        // Atualizar o resultado e a duração
        // O estado 4 corresponde a jogo realizado
        await query(`
            UPDATE atividade
            SET
                golos_marcados = ?,
                golos_sofridos = ?,
                minuto_fim = ?,
                id_estado_atividade = 4
            WHERE id_atividade = ?
              AND id_equipa = 2
              AND id_tipo_atividade = 2
              AND id_estado_atividade != 3
        `, [
            golosMarcados,
            golosSofridos,
            minutoFim,
            idJogo
        ]);

        // Confirmar todas as alterações
        await commit();

        transacaoIniciada = false;

        // Devolver os dados atualizados
        return {
            id_atividade: idJogo,
            golos_marcados: golosMarcados,
            golos_sofridos: golosSofridos,
            minuto_fim: minutoFim,
            id_estado_atividade: 4
        };

    } catch (erro) {

        // Anular as alterações em caso de erro
        if (transacaoIniciada) {
            try {
                await rollback();

            } catch (erroRollback) {
                console.error(
                    "Erro ao anular a transação:",
                    erroRollback
                );

                ligacaoDestruida = true;

                connection.destroy();
            }
        }

        throw erro;

    } finally {

        // Libertar a ligação se não foi destruída
        if (!ligacaoDestruida) {
            connection.release();
        }
    }
}

// ==========================================
// EXPORTAR TODAS AS FUNÇÕES
// ==========================================

module.exports = {
    treinadorTemAcesso,
    getJogos,
    getLocais,
    getAtletas,
    getAtletasDoJogo,
    localExiste,
    adicionarJogo,
    getJogoPorId,
    atletaPertenceAoJogo,
    getAlinhamento,
    guardarAlinhamento,
    getAcontecimentos,
    adicionarAcontecimento,
    getAcontecimentoPorId,
    editarAcontecimento,
    eliminarAcontecimento,
    getResultadoJogo,
    guardarResultadoJogo
};
