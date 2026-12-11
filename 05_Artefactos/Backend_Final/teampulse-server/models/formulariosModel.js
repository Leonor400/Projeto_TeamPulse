const pool = require('./connection');
const util = require('util');
const {
    obterFormularioPredefinido
} = require('./formulariospredefinidosModel');

// ==========================================
// VERIFICAR ACESSO DO TREINADOR À ATIVIDADE
// ==========================================

async function treinadorTemAcesso(
    idTreinador,
    idAtividade
) {
    const resultado = await pool.query(`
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
    `, [idAtividade, idTreinador]);

    return resultado.length > 0;
}

// ==========================================
// VERIFICAR ACESSO DA ATLETA À ATIVIDADE
// ==========================================

async function atletaTemAcesso(
    idAtleta,
    idAtividade
) {
    const resultado = await pool.query(`
        SELECT i.id_inscricao

        FROM atividade a

        INNER JOIN inscricao i
            ON i.id_equipa = a.id_equipa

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
    `, [idAtividade, idAtleta]);

    return resultado.length > 0;
}

// ==========================================
// CONSULTAR FORMULÁRIOS DE UMA ATIVIDADE
// ==========================================

async function getFormularios(idAtividade) {
    const sql = `
        SELECT
            f.id_formulario,
            f.id_atividade,
            f.id_treinador,
            f.titulo,
            f.descricao,
            f.data_criacao,
            f.data_limite,
            f.tipo_formulario

        FROM formulario f

        INNER JOIN atividade a
            ON a.id_atividade = f.id_atividade

        WHERE f.id_atividade = ?
          AND a.id_equipa = 2
          AND f.tipo_formulario IS NOT NULL

        ORDER BY f.id_formulario
    `;

    return await pool.query(sql, [idAtividade]);
}

// ==========================================
// CONSULTAR UM FORMULÁRIO PELO ID
// ==========================================

async function getFormulario(id) {
    const sql = `
        SELECT f.*

        FROM formulario f

        INNER JOIN atividade a
            ON a.id_atividade = f.id_atividade

        WHERE f.id_formulario = ?
          AND a.id_equipa = 2
          AND f.tipo_formulario IS NOT NULL

        LIMIT 1
    `;

    const formularios = await pool.query(sql, [id]);

    return formularios[0] || null;
}

// ==========================================
// CONSULTAR PERGUNTAS
// ==========================================

async function getPerguntas(idFormulario) {
    const sql = `
        SELECT
            id_pergunta,
            id_formulario,
            ordem,
            texto,
            tipo_resposta,
            chave,
            obrigatoria,
            valor_minimo,
            valor_maximo,
            opcoes,
            condicao

        FROM pergunta

        WHERE id_formulario = ?

        ORDER BY ordem, id_pergunta
    `;

    return await pool.query(sql, [idFormulario]);
}

// ==========================================
// INTERPRETAR CAMPOS JSON
// ==========================================

function interpretarJSON(valor) {
    if (valor === null || valor === undefined) {
        return null;
    }

    if (typeof valor === 'string') {
        return JSON.parse(valor);
    }

    return valor;
}

// ==========================================
// CRIAR ERRO DE VALIDAÇÃO
// ==========================================

function erroValidacao(mensagem, status = 400) {
    const erro = new Error(mensagem);

    erro.status = status;

    return erro;
}

// ==========================================
// VALIDAR NÚMEROS INTEIROS
// ==========================================

function numeroValido(valor) {
    return Number.isInteger(valor)
        && valor >= -128
        && valor <= 127;
}

// ==========================================
// GUARDAR RESPOSTAS DE UM FORMULÁRIO
// ==========================================

async function guardarRespostas(
    idFormulario,
    idAtleta,
    respostas
) {
    if (
        !Number.isInteger(idFormulario) ||
        idFormulario <= 0 ||
        !Number.isInteger(idAtleta) ||
        idAtleta <= 0 ||
        !respostas ||
        typeof respostas !== 'object' ||
        Array.isArray(respostas)
    ) {
        throw erroValidacao(
            'Dados do formulário inválidos.'
        );
    }

    const getConnection = util.promisify(
        pool.getConnection
    ).bind(pool);

    const connection = await getConnection();

    const query = util.promisify(
        connection.query
    ).bind(connection);

    const beginTransaction = util.promisify(
        connection.beginTransaction
    ).bind(connection);

    const commit = util.promisify(
        connection.commit
    ).bind(connection);

    const rollback = util.promisify(
        connection.rollback
    ).bind(connection);

    let transacaoIniciada = false;

    try {
        await beginTransaction();

        transacaoIniciada = true;

        // ==================================
        // VERIFICAR FORMULÁRIO E PERMISSÕES
        // ==================================

        const formularios = await query(`
            SELECT
                f.id_formulario,
                f.tipo_formulario,
                f.data_limite,
                a.id_estado_atividade,

                CASE
                    WHEN f.data_limite IS NOT NULL
                     AND NOW() > f.data_limite
                    THEN 1
                    ELSE 0
                END AS prazo_terminado,

                CASE
                    WHEN f.tipo_formulario = 'Pre'
                     AND NOW() < a.data_hora_inicio
                    THEN 1

                    WHEN f.tipo_formulario = 'Pos'
                     AND a.id_estado_atividade = 4
                     AND NOW() >= COALESCE(
                         a.data_hora_fim,
                         a.data_hora_inicio
                     )
                    THEN 1

                    ELSE 0
                END AS periodo_valido

            FROM formulario f

            INNER JOIN atividade a
                ON a.id_atividade = f.id_atividade

            WHERE f.id_formulario = ?
              AND a.id_equipa = 2
              AND f.tipo_formulario IN ('Pre', 'Pos')

              AND EXISTS (
                  SELECT 1

                  FROM inscricao i

                  WHERE i.id_equipa = a.id_equipa
                    AND i.id_atleta = ?
                    AND i.data_entrada <= CURDATE()
                    AND i.data_entrada <=
                        DATE(a.data_hora_inicio)

                    AND (
                        i.data_saida IS NULL
                        OR (
                            i.data_saida >= CURDATE()
                            AND i.data_saida >=
                                DATE(a.data_hora_inicio)
                        )
                    )
              )

            LIMIT 1
            FOR UPDATE

        `, [idFormulario, idAtleta]);

        if (formularios.length === 0) {
            throw erroValidacao(
                'Formulário não disponível para esta atleta.',
                403
            );
        }

        const formulario = formularios[0];

        if (formulario.id_estado_atividade === 3) {
            throw erroValidacao(
                'A atividade foi cancelada.',
                409
            );
        }

        if (formulario.prazo_terminado === 1) {
            throw erroValidacao(
                'O prazo de resposta terminou.',
                409
            );
        }

        if (formulario.periodo_valido !== 1) {
            throw erroValidacao(
                formulario.tipo_formulario === 'Pre'
                    ? 'O formulário pré-atividade só pode ser preenchido antes da atividade.'
                    : 'O formulário pós-atividade só pode ser preenchido após a realização da atividade.',
                409
            );
        }

        // ==================================
        // OBTER PERGUNTAS
        // ==================================

        const perguntas = await query(`
            SELECT *

            FROM pergunta

            WHERE id_formulario = ?

            ORDER BY ordem, id_pergunta

        `, [idFormulario]);

        if (perguntas.length === 0) {
            throw erroValidacao(
                'Formulário sem perguntas.',
                409
            );
        }

        // ==================================
        // VALIDAR CHAVES DAS PERGUNTAS
        // ==================================

        const chaves = new Set();

        for (const pergunta of perguntas) {
            if (
                !pergunta.chave ||
                chaves.has(pergunta.chave)
            ) {
                throw erroValidacao(
                    'O formulário contém perguntas mal configuradas.',
                    409
                );
            }

            chaves.add(pergunta.chave);
        }

        for (const chave of Object.keys(respostas)) {
            if (!chaves.has(chave)) {
                throw erroValidacao(
                    'Foi enviada uma resposta a uma pergunta desconhecida.'
                );
            }
        }

        // ==================================
        // VALIDAR E PREPARAR RESPOSTAS
        // ==================================

        const valores = [];

        const respostasValidadas =
            Object.create(null);

        for (const pergunta of perguntas) {
            const valor =
                Object.prototype.hasOwnProperty.call(
                    respostas,
                    pergunta.chave
                )
                    ? respostas[pergunta.chave]
                    : undefined;

            const condicao =
                interpretarJSON(pergunta.condicao);

            if (condicao) {
                if (
                    typeof condicao !== 'object' ||
                    Array.isArray(condicao)
                ) {
                    throw erroValidacao(
                        'Condição de pergunta inválida.',
                        409
                    );
                }

                const aplicavel =
                    Object.entries(condicao).every(
                        ([chave, esperado]) =>
                            Object.prototype.hasOwnProperty.call(
                                respostasValidadas,
                                chave
                            ) &&
                            respostasValidadas[chave] === esperado
                    );

                if (!aplicavel) {
                    continue;
                }
            }

            const semResposta =
                valor === undefined ||
                valor === null ||
                (
                    typeof valor === 'string' &&
                    valor.trim().length === 0
                ) ||
                (
                    Array.isArray(valor) &&
                    valor.length === 0
                );

            if (semResposta) {
                if (pergunta.obrigatoria) {
                    throw erroValidacao(
                        'Resposta obrigatória: ' +
                        pergunta.texto
                    );
                }

                continue;
            }

            let valorNumero = null;
            let valorTexto = null;

            const opcoes =
                interpretarJSON(pergunta.opcoes);

            switch (pergunta.tipo_resposta) {

                // ==========================
                // SIM OU NÃO
                // ==========================

                case 'sim_nao':

                    if (typeof valor !== 'boolean') {
                        throw erroValidacao(
                            'Resposta inválida: ' +
                            pergunta.texto
                        );
                    }

                    valorNumero = valor ? 1 : 0;

                    break;

                // ==========================
                // ESCALA NUMÉRICA
                // ==========================

                case 'escala':

                    if (
                        !numeroValido(valor) ||
                        pergunta.valor_minimo === null ||
                        pergunta.valor_maximo === null ||
                        valor < pergunta.valor_minimo ||
                        valor > pergunta.valor_maximo
                    ) {
                        throw erroValidacao(
                            'Valor inválido: ' +
                            pergunta.texto
                        );
                    }

                    valorNumero = valor;

                    break;

                // ==========================
                // ESCOLHA ÚNICA
                // ==========================

                case 'escolha':

                    if (
                        !Array.isArray(opcoes) ||
                        !opcoes.includes(valor)
                    ) {
                        throw erroValidacao(
                            'Opção inválida: ' +
                            pergunta.texto
                        );
                    }

                    if (typeof valor === 'number') {
                        if (!numeroValido(valor)) {
                            throw erroValidacao(
                                'Valor numérico inválido.'
                            );
                        }

                        valorNumero = valor;

                    } else if (
                        typeof valor === 'string' &&
                        valor.length <= 1000
                    ) {
                        valorTexto = valor;

                    } else {
                        throw erroValidacao(
                            'Opção inválida: ' +
                            pergunta.texto
                        );
                    }

                    break;

                // ==========================
                // ESCOLHA MÚLTIPLA
                // ==========================

                case 'multipla':

                    if (
                        !Array.isArray(valor) ||
                        !Array.isArray(opcoes) ||
                        !valor.every(
                            v => opcoes.includes(v)
                        ) ||
                        new Set(valor).size !== valor.length
                    ) {
                        throw erroValidacao(
                            'Opções inválidas: ' +
                            pergunta.texto
                        );
                    }

                    valorTexto = JSON.stringify(valor);

                    if (valorTexto.length > 1000) {
                        throw erroValidacao(
                            'A resposta excede o tamanho permitido.'
                        );
                    }

                    break;

                // ==========================
                // RESPOSTA DE TEXTO
                // ==========================

                case 'texto':

                    if (
                        typeof valor !== 'string' ||
                        valor.trim().length === 0 ||
                        valor.length > 1000
                    ) {
                        throw erroValidacao(
                            'Texto inválido: ' +
                            pergunta.texto
                        );
                    }

                    valorTexto = valor.trim();

                    break;

                default:

                    throw erroValidacao(
                        'Tipo de resposta inválido.',
                        409
                    );
            }

            respostasValidadas[pergunta.chave] =
                valor;

            valores.push([
                pergunta.id_pergunta,
                idAtleta,
                valorNumero,
                valorTexto
            ]);
        }

        if (valores.length === 0) {
            throw erroValidacao(
                'O formulário não contém respostas válidas.'
            );
        }

        // ==================================
        // REMOVER RESPOSTAS ANTERIORES
        // ==================================

        await query(`
            DELETE r

            FROM resposta r

            INNER JOIN pergunta p
                ON r.id_pergunta = p.id_pergunta

            WHERE p.id_formulario = ?
              AND r.id_atleta = ?

        `, [idFormulario, idAtleta]);

        // ==================================
        // GUARDAR NOVAS RESPOSTAS
        // ==================================

        for (const valor of valores) {
            await query(`
                INSERT INTO resposta (
                    id_pergunta,
                    id_atleta,
                    valor_numero,
                    valor_texto,
                    data_submissao
                )

                VALUES (?, ?, ?, ?, NOW())

            `, valor);
        }

        await commit();

        transacaoIniciada = false;

        return {
            mensagem:
                'Formulário submetido com sucesso.',

            totalRespostas: valores.length
        };

    } catch (erro) {
        if (transacaoIniciada) {
            await rollback();
        }

        throw erro;

    } finally {
        connection.release();
    }
}

// ==========================================
// CONSULTAR ESTADO DOS FORMULÁRIOS DA ATLETA
// ==========================================

async function getEstadoFormularios(idAtleta) {
    const sql = `
        SELECT
            f.id_formulario,
            f.id_atividade,
            f.titulo,
            f.tipo_formulario,
            f.data_limite,
            a.id_equipa,

            CASE
                WHEN EXISTS (
                    SELECT 1

                    FROM resposta r

                    INNER JOIN pergunta p
                        ON r.id_pergunta = p.id_pergunta

                    WHERE p.id_formulario = f.id_formulario
                      AND r.id_atleta = ?
                )

                THEN 1
                ELSE 0
            END AS preenchido,

            CASE
                WHEN f.data_limite IS NOT NULL
                 AND NOW() > f.data_limite

                THEN 1
                ELSE 0
            END AS prazo_terminado,

            CASE
                WHEN a.id_estado_atividade = 3
                THEN 0

                WHEN f.data_limite IS NOT NULL
                 AND NOW() > f.data_limite
                THEN 0

                WHEN f.tipo_formulario = 'Pre'
                 AND NOW() < a.data_hora_inicio
                THEN 1

                WHEN f.tipo_formulario = 'Pos'
                 AND a.id_estado_atividade = 4
                 AND NOW() >= COALESCE(
                     a.data_hora_fim,
                     a.data_hora_inicio
                 )
                THEN 1

                ELSE 0
            END AS permite_resposta

        FROM formulario f

        INNER JOIN atividade a
            ON f.id_atividade = a.id_atividade

        WHERE a.id_equipa = 2
          AND f.tipo_formulario IS NOT NULL

          AND EXISTS (
              SELECT 1

              FROM inscricao i

              WHERE i.id_equipa = a.id_equipa
                AND i.id_atleta = ?
                AND i.data_entrada <= CURDATE()
                AND i.data_entrada <=
                    DATE(a.data_hora_inicio)

                AND (
                    i.data_saida IS NULL
                    OR (
                        i.data_saida >= CURDATE()
                        AND i.data_saida >=
                            DATE(a.data_hora_inicio)
                    )
                )
          )

        ORDER BY
            a.data_hora_inicio,
            f.id_formulario
    `;

    return await pool.query(sql, [
        idAtleta,
        idAtleta
    ]);
}

// ==========================================
// CONSULTAR ESTADO DOS FORMULÁRIOS
// ÁREA DO TREINADOR
// ==========================================

async function getEstadoFormulariosTreinador(
    idTreinador,
    idAtividade
) {
    const sql = `
        SELECT
            u.id_utilizador AS id_atleta,
            u.nome,

            MAX(
                CASE
                    WHEN f.tipo_formulario = 'Pre'
                     AND r.id_resposta IS NOT NULL
                    THEN 1
                    ELSE 0
                END
            ) AS pre_preenchido,

            MAX(
                CASE
                    WHEN f.tipo_formulario = 'Pos'
                     AND r.id_resposta IS NOT NULL
                    THEN 1
                    ELSE 0
                END
            ) AS pos_preenchido,

            MAX(
                CASE
                    WHEN f.tipo_formulario = 'Pre'
                    THEN 1
                    ELSE 0
                END
            ) AS existe_pre,

            MAX(
                CASE
                    WHEN f.tipo_formulario = 'Pos'
                    THEN 1
                    ELSE 0
                END
            ) AS existe_pos

        FROM atividade a

        INNER JOIN inscricao i
            ON a.id_equipa = i.id_equipa

        INNER JOIN utilizador u
            ON i.id_atleta = u.id_utilizador

        LEFT JOIN formulario f
            ON f.id_atividade = a.id_atividade
            AND f.tipo_formulario IN ('Pre', 'Pos')

        LEFT JOIN pergunta p
            ON f.id_formulario = p.id_formulario

        LEFT JOIN resposta r
            ON p.id_pergunta = r.id_pergunta
            AND r.id_atleta = i.id_atleta

        WHERE a.id_atividade = ?
          AND a.id_equipa = 2

          AND i.data_entrada <=
              DATE(a.data_hora_inicio)

          AND (
              i.data_saida IS NULL
              OR i.data_saida >=
                  DATE(a.data_hora_inicio)
          )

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

        GROUP BY
            u.id_utilizador,
            u.nome

        ORDER BY u.nome
    `;

    return await pool.query(sql, [
        idAtividade,
        idTreinador
    ]);
}

// ==========================================
// CONSULTAR RESPOSTAS INDIVIDUAIS
// ==========================================

async function getRespostasAtleta(
    idTreinador,
    idAtleta,
    idAtividade,
    tipoFormulario
) {
    const sql = `
        SELECT
            u.id_utilizador AS id_atleta,
            u.nome,
            f.id_formulario,
            f.tipo_formulario,
            p.id_pergunta,
            p.ordem,
            p.texto AS pergunta,
            p.chave,
            p.tipo_resposta,
            p.valor_minimo,
            p.valor_maximo,
            p.opcoes,
            r.valor_numero,
            r.valor_texto,
            r.data_submissao

        FROM resposta r

        INNER JOIN pergunta p
            ON r.id_pergunta = p.id_pergunta

        INNER JOIN formulario f
            ON p.id_formulario = f.id_formulario

        INNER JOIN utilizador u
            ON r.id_atleta = u.id_utilizador

        INNER JOIN atividade a
            ON f.id_atividade = a.id_atividade

        WHERE r.id_atleta = ?
          AND f.id_atividade = ?
          AND f.tipo_formulario = ?
          AND a.id_equipa = 2

          AND EXISTS (
              SELECT 1

              FROM inscricao i

              WHERE i.id_atleta = r.id_atleta
                AND i.id_equipa = a.id_equipa
                AND i.data_entrada <=
                    DATE(a.data_hora_inicio)

                AND (
                    i.data_saida IS NULL
                    OR i.data_saida >=
                        DATE(a.data_hora_inicio)
                )
          )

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

        ORDER BY
            f.id_formulario,
            p.ordem
    `;

    return await pool.query(sql, [
        idAtleta,
        idAtividade,
        tipoFormulario,
        idTreinador
    ]);
}

// ==========================================
// EXPORTAR FUNÇÕES
// ==========================================
// ==========================================
// CRIAR FORMULÁRIO PREDEFINIDO
// ==========================================

async function criarFormulario(
    idTreinador,
    idAtividade,
    tipoFormulario,
    dataLimite = null
) {

    if (
        !Number.isInteger(idTreinador) ||
        idTreinador <= 0 ||
        !Number.isInteger(idAtividade) ||
        idAtividade <= 0 ||
        !['Pre', 'Pos'].includes(tipoFormulario)
    ) {
        throw erroValidacao(
            'Dados do formulário inválidos.'
        );
    }

    // Validar data limite personalizada

    if (dataLimite !== null) {

        if (
            typeof dataLimite !== 'string' ||
            !/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$/.test(dataLimite)
        ) {
            throw erroValidacao(
                'Formato da data limite inválido.'
            );
        }

        const data = new Date(
            dataLimite.replace(' ', 'T') + 'Z'
        );

        if (
            Number.isNaN(data.getTime()) ||
            data.toISOString()
                .slice(0, 19)
                .replace('T', ' ') !== dataLimite
        ) {
            throw erroValidacao(
                'Data limite inválida.'
            );
        }
    }

    const getConnection = util.promisify(
        pool.getConnection
    ).bind(pool);

    const connection = await getConnection();

    const query = util.promisify(
        connection.query
    ).bind(connection);

    const beginTransaction = util.promisify(
        connection.beginTransaction
    ).bind(connection);

    const commit = util.promisify(
        connection.commit
    ).bind(connection);

    const rollback = util.promisify(
        connection.rollback
    ).bind(connection);

    let transacaoIniciada = false;

    try {

        await beginTransaction();

        transacaoIniciada = true;

        // ==================================
        // CONSULTAR ATIVIDADE E PERMISSÕES
        // ==================================

        const atividades = await query(`
            SELECT
                a.id_atividade,
                a.id_equipa,
                a.id_tipo_atividade,
                a.id_estado_atividade,

                CASE
                    WHEN NOW() >= a.data_hora_inicio
                    THEN 1
                    ELSE 0
                END AS atividade_iniciada

            FROM atividade a

            WHERE a.id_atividade = ?
              AND a.id_equipa = 2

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

            LIMIT 1
            FOR UPDATE

        `, [idAtividade, idTreinador]);

        if (atividades.length === 0) {
            throw erroValidacao(
                'Não tens autorização para criar formulários nesta atividade.',
                403
            );
        }

        const atividade = atividades[0];

        // ==================================
        // VALIDAR ESTADO DA ATIVIDADE
        // ==================================

        if (atividade.id_estado_atividade === 3) {
            throw erroValidacao(
                'A atividade foi cancelada.',
                409
            );
        }

        if (
            tipoFormulario === 'Pre' &&
            (
                atividade.atividade_iniciada === 1 ||
                atividade.id_estado_atividade === 4
            )
        ) {
            throw erroValidacao(
                'Não é possível criar um formulário Pré depois do início da atividade.',
                409
            );
        }

        // ==================================
        // IDENTIFICAR TREINO OU JOGO
        // ==================================

        let tipoAtividade;

        if (atividade.id_tipo_atividade === 1) {

            tipoAtividade = 'Treino';

        } else if (atividade.id_tipo_atividade === 2) {

            tipoAtividade = 'Jogo';

        } else {

            throw erroValidacao(
                'Os formulários estão disponíveis apenas para treinos e jogos.',
                409
            );
        }

        // ==================================
        // VERIFICAR DUPLICADOS
        // ==================================

        const existentes = await query(`
            SELECT id_formulario

            FROM formulario

            WHERE id_atividade = ?
              AND tipo_formulario = ?

            LIMIT 1
            FOR UPDATE

        `, [idAtividade, tipoFormulario]);

        if (existentes.length > 0) {
            throw erroValidacao(
                'Já existe um formulário deste tipo para esta atividade.',
                409
            );
        }

        // ==================================
        // DEFINIR PRAZO AUTOMÁTICO
        // ==================================

        let prazo = dataLimite;

        if (prazo === null) {

            const datas = await query(`
                SELECT

                    DATE_FORMAT(
                        data_hora_inicio,
                        '%Y-%m-%d %H:%i:%s'
                    ) AS prazo_pre,

                    DATE_FORMAT(
                        DATE_ADD(
                            COALESCE(
                                data_hora_fim,
                                DATE_ADD(
                                    data_hora_inicio,
                                    INTERVAL 2 HOUR
                                )
                            ),
                            INTERVAL 24 HOUR
                        ),
                        '%Y-%m-%d %H:%i:%s'
                    ) AS prazo_pos

                FROM atividade

                WHERE id_atividade = ?

            `, [idAtividade]);

            prazo = tipoFormulario === 'Pre'
                ? datas[0].prazo_pre
                : datas[0].prazo_pos;
        }

        // ==================================
        // VALIDAR PRAZO
        // ==================================

        const validacaoPrazo = await query(`
            SELECT

                CASE
                    WHEN ? > NOW()
                    THEN 1
                    ELSE 0
                END AS prazo_futuro,

                CASE
                    WHEN ? <= data_hora_inicio
                    THEN 1
                    ELSE 0
                END AS prazo_pre_valido,

                CASE
                    WHEN ? > COALESCE(
                        data_hora_fim,
                        data_hora_inicio
                    )
                    THEN 1
                    ELSE 0
                END AS prazo_pos_valido

            FROM atividade

            WHERE id_atividade = ?

        `, [
            prazo,
            prazo,
            prazo,
            idAtividade
        ]);

        const validacao = validacaoPrazo[0];

        if (validacao.prazo_futuro !== 1) {
            throw erroValidacao(
                'A data limite tem de ser posterior à data atual.'
            );
        }

        if (
            tipoFormulario === 'Pre' &&
            validacao.prazo_pre_valido !== 1
        ) {
            throw erroValidacao(
                'O prazo do formulário Pré não pode ultrapassar o início da atividade.'
            );
        }

        if (
            tipoFormulario === 'Pos' &&
            validacao.prazo_pos_valido !== 1
        ) {
            throw erroValidacao(
                'O prazo do formulário Pós tem de ser posterior ao fim previsto da atividade.'
            );
        }

        // ==================================
        // OBTER FORMULÁRIO PREDEFINIDO
        // ==================================

        const modelo = obterFormularioPredefinido(
            tipoFormulario,
            tipoAtividade
        );

        // ==================================
        // INSERIR FORMULÁRIO
        // ==================================

        const resultado = await query(`
            INSERT INTO formulario (
                id_atividade,
                id_treinador,
                titulo,
                descricao,
                data_criacao,
                data_limite,
                tipo_formulario
            )

            VALUES (?, ?, ?, ?, NOW(), ?, ?)

        `, [
            idAtividade,
            idTreinador,
            modelo.titulo,
            modelo.descricao,
            prazo,
            tipoFormulario
        ]);

        const idFormulario = resultado.insertId;

        // ==================================
        // INSERIR PERGUNTAS
        // ==================================

        for (const pergunta of modelo.perguntas) {

            await query(`
                INSERT INTO pergunta (
                    id_formulario,
                    ordem,
                    texto,
                    tipo_resposta,
                    chave,
                    obrigatoria,
                    valor_minimo,
                    valor_maximo,
                    opcoes,
                    condicao
                )

                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)

            `, [
                idFormulario,
                pergunta.ordem,
                pergunta.texto,
                pergunta.tipo_resposta,
                pergunta.chave,
                pergunta.obrigatoria,
                pergunta.valor_minimo ?? null,
                pergunta.valor_maximo ?? null,

                pergunta.opcoes
                    ? JSON.stringify(pergunta.opcoes)
                    : null,

                pergunta.condicao
                    ? JSON.stringify(pergunta.condicao)
                    : null
            ]);
        }

        // ==================================
        // CONFIRMAR TRANSAÇÃO
        // ==================================

        await commit();

        transacaoIniciada = false;

        return {
            mensagem:
                'Formulário criado com sucesso.',

            id_formulario: idFormulario,

            id_atividade: idAtividade,

            titulo: modelo.titulo,

            tipo_formulario: tipoFormulario,

            data_limite: prazo,

            total_perguntas:
                modelo.perguntas.length
        };

    } catch (erro) {

        if (transacaoIniciada) {
            await rollback();
        }

        throw erro;

    } finally {

        connection.release();
    }
}

// ==========================================
// ANÁLISE COLETIVA DOS FORMULÁRIOS
// ==========================================

async function getAnaliseColetiva(
    idTreinador,
    idAtividade,
    tipoFormulario
) {
    if (
        !Number.isInteger(idTreinador) ||
        idTreinador <= 0 ||
        !Number.isInteger(idAtividade) ||
        idAtividade <= 0 ||
        !['Pre', 'Pos'].includes(tipoFormulario)
    ) {
        throw erroValidacao('Dados inválidos.');
    }

    const temAcesso = await treinadorTemAcesso(
        idTreinador,
        idAtividade
    );

    if (!temAcesso) {
        throw erroValidacao(
            'Não tens autorização para consultar esta atividade.',
            403
        );
    }

    // Consultar o formulário selecionado

    const formularios = await getFormularios(idAtividade);

    const encontrados = formularios.filter(
        f => f.tipo_formulario === tipoFormulario
    );

    if (encontrados.length === 0) {
        throw erroValidacao(
            'Formulário não encontrado.',
            404
        );
    }

    if (encontrados.length > 1) {
        throw erroValidacao(
            'Existem formulários duplicados.',
            409
        );
    }

    const formulario = encontrados[0];

    // Consultar as atletas da atividade

    const atletas = await getEstadoFormulariosTreinador(
        idTreinador,
        idAtividade
    );

    const totalAtletas = atletas.length;

    const chaveEstado = tipoFormulario === 'Pre'
        ? 'pre_preenchido'
        : 'pos_preenchido';

    const totalPreenchidos = atletas.filter(
        atleta => Number(atleta[chaveEstado]) === 1
    ).length;

    const totalPendentes =
        totalAtletas - totalPreenchidos;

    const percentagem = totalAtletas > 0
        ? Number(
            (
                totalPreenchidos / totalAtletas * 100
            ).toFixed(1)
        )
        : 0;

    // Indicadores permitidos na análise coletiva

    const chaves = tipoFormulario === 'Pre'
        ? [
            'vaiParticipar',
            'qualidadeSono',
            'nivelStress',
            'cansaco',
            'doresMusculares',
            'nivelProntidao'
        ]
        : [
            'gostouTreino',
            'desempenho',
            'percecaoEsforco',
            'contraiuLesao'
        ];

    // Calcular indicadores na base de dados

    const indicadores = await pool.query(`
        SELECT
            p.chave,
            p.texto,
            p.tipo_resposta,
            p.valor_minimo,
            p.valor_maximo,

            COUNT(r.valor_numero) AS total_respostas,

            ROUND(
                AVG(r.valor_numero),
                2
            ) AS media,

            SUM(
                CASE
                    WHEN r.valor_numero = 1
                    THEN 1
                    ELSE 0
                END
            ) AS total_sim,

            SUM(
                CASE
                    WHEN r.valor_numero = 0
                    THEN 1
                    ELSE 0
                END
            ) AS total_nao

        FROM pergunta p

        INNER JOIN formulario f
            ON f.id_formulario = p.id_formulario

        INNER JOIN atividade a
            ON a.id_atividade = f.id_atividade

        LEFT JOIN resposta r
            ON r.id_pergunta = p.id_pergunta

            AND EXISTS (
                SELECT 1

                FROM inscricao i

                WHERE i.id_atleta = r.id_atleta
                  AND i.id_equipa = a.id_equipa

                  AND i.data_entrada <=
                      DATE(a.data_hora_inicio)

                  AND (
                      i.data_saida IS NULL
                      OR i.data_saida >=
                          DATE(a.data_hora_inicio)
                  )
            )

        WHERE p.id_formulario = ?
          AND a.id_equipa = 2
          AND p.chave IN (?)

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

        GROUP BY
            p.id_pergunta,
            p.chave,
            p.texto,
            p.tipo_resposta,
            p.valor_minimo,
            p.valor_maximo,
            p.ordem

        ORDER BY p.ordem

    `, [
        formulario.id_formulario,
        chaves,
        idTreinador
    ]);

    // ==========================================
    // ORGANIZAR E PROTEGER OS RESULTADOS
    // ==========================================

    const MINIMO_RESPOSTAS = 5;

    const resultados = {};

    for (const indicador of indicadores) {

        const total = Number(
            indicador.total_respostas
        );

        // A participação prevista não necessita
        // do mínimo de cinco respostas.

        const minimoRespostas =
            indicador.chave === 'vaiParticipar'
                ? 1
                : MINIMO_RESPOSTAS;

        const bloqueado =
            total < minimoRespostas;

        if (indicador.tipo_resposta === 'sim_nao') {

            resultados[indicador.chave] = {

                pergunta: indicador.texto,

                tipo: 'sim_nao',

                total_respostas: total,

                bloqueado: bloqueado,

                minimo_respostas: minimoRespostas,

                sim: bloqueado
                    ? null
                    : Number(indicador.total_sim),

                nao: bloqueado
                    ? null
                    : Number(indicador.total_nao)
            };

        } else {

            resultados[indicador.chave] = {

                pergunta: indicador.texto,

                tipo: 'escala',

                total_respostas: total,

                bloqueado: bloqueado,

                minimo_respostas: minimoRespostas,

                media: bloqueado ||
                    indicador.media === null
                    ? null
                    : Number(indicador.media),

                minimo: indicador.valor_minimo,

                maximo: indicador.valor_maximo
            };
        }
    }
    return {
        id_formulario: formulario.id_formulario,
        id_atividade: idAtividade,
        titulo: formulario.titulo,
        tipo_formulario: tipoFormulario,

        resumo: {
            total_atletas: totalAtletas,
            preenchidos: totalPreenchidos,
            pendentes: totalPendentes,
            percentagem: percentagem
        },

        indicadores: resultados
    };
}

// ==========================================
// EXPORTAR FUNÇÕES
// ==========================================
module.exports = {
    treinadorTemAcesso,
    atletaTemAcesso,
    getFormularios,
    getFormulario,
    getPerguntas,
    guardarRespostas,
    getEstadoFormularios,
    getEstadoFormulariosTreinador,
    getRespostasAtleta,
    criarFormulario,
    getAnaliseColetiva
};