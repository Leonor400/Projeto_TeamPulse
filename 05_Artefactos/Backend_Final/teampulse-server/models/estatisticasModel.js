var pool = require("./connection");

// Consultar as estatísticas individuais da atleta
module.exports.getEstatisticasAtleta = async function (idAtleta) {

    const sql = `
        SELECT
            COUNT(DISTINCT CASE
                WHEN e.minutos_jogados > 0
                THEN e.id_atividade
            END) AS jogos,

            COALESCE(SUM(e.minutos_jogados), 0) AS minutos,
            COALESCE(SUM(e.golos), 0) AS golos,
            COALESCE(SUM(e.assistencias), 0) AS assistencias,
            COALESCE(SUM(e.cartoes_amarelos), 0) AS cartoes_amarelos,
            COALESCE(SUM(e.cartoes_vermelhos), 0) AS cartoes_vermelhos

        FROM estatistica_jogo e

        INNER JOIN atividade a
            ON e.id_atividade = a.id_atividade

        WHERE e.id_atleta = ?
            AND a.id_equipa = 2
            AND a.id_tipo_atividade = 2
            AND a.id_estado_atividade = 4
    `;

    const resultado = await pool.query(sql, [idAtleta]);

    return resultado[0];
};


// Consultar o histórico de jogos da atleta
module.exports.getHistoricoAtleta = async function (idAtleta) {

    const sql = `
        SELECT
            a.id_atividade,
            a.data_hora_inicio AS data,
            a.adversario,
            a.id_local,
            e.minutos_jogados,
            e.golos,
            e.assistencias,
            e.cartoes_amarelos,
            e.cartoes_vermelhos,
            e.distancia_km,
            e.velocidade_max_kmh

        FROM estatistica_jogo e

        INNER JOIN atividade a
            ON e.id_atividade = a.id_atividade

        WHERE e.id_atleta = ?
            AND a.id_equipa = 2
            AND a.id_tipo_atividade = 2
            AND a.id_estado_atividade = 4
            AND e.minutos_jogados > 0

        ORDER BY a.data_hora_inicio DESC
    `;

    return await pool.query(sql, [idAtleta]);
};


// Consultar a assiduidade aos treinos
module.exports.getAssiduidadeAtleta = async function (idAtleta) {

    const sql = `
        SELECT
            COUNT(DISTINCT p.id_atividade) AS total_registados,

            COUNT(DISTINCT CASE
                WHEN p.id_estado_presenca = 1
                THEN p.id_atividade
            END) AS presencas,

            COUNT(DISTINCT CASE
                WHEN p.id_estado_presenca = 2
                THEN p.id_atividade
            END) AS ausencias,

            COUNT(DISTINCT CASE
                WHEN p.id_estado_presenca = 3
                THEN p.id_atividade
            END) AS justificadas

        FROM presenca p

        INNER JOIN atividade a
            ON p.id_atividade = a.id_atividade

        WHERE p.id_atleta = ?
            AND a.id_equipa = 2
            AND a.id_tipo_atividade = 1
            AND a.id_estado_atividade = 4
    `;

    const resultado = await pool.query(sql, [idAtleta]);

    const dados = resultado[0];

    const total = Number(dados.total_registados);
    const presencas = Number(dados.presencas);

    const percentagem = total > 0
        ? Math.round((presencas / total) * 100)
        : null;

    return {
        total_registados: total,
        presencas: presencas,
        ausencias: Number(dados.ausencias),
        justificadas: Number(dados.justificadas),
        percentagem: percentagem
    };
};

// Consultar a classificação, as melhores marcadoras e os resultados recentes
module.exports.getEstatisticasEquipa = async function (idEquipa) {
    const filtroJogos = `
        WHERE a.id_equipa = ?
            AND a.id_tipo_atividade = 2
            AND a.id_estado_atividade = 4
            AND a.golos_marcados IS NOT NULL
            AND a.golos_sofridos IS NOT NULL
    `;

    const [classificacao, marcadoras, resultados] = await Promise.all([
        pool.query(`
            SELECT
                COUNT(*) AS jogos,
                COUNT(CASE WHEN a.golos_marcados > a.golos_sofridos THEN 1 END) AS vitorias,
                COUNT(CASE WHEN a.golos_marcados = a.golos_sofridos THEN 1 END) AS empates,
                COUNT(CASE WHEN a.golos_marcados < a.golos_sofridos THEN 1 END) AS derrotas
            FROM atividade a
            ${filtroJogos}
        `, [idEquipa]),
        pool.query(`
            SELECT
                e.id_atleta,
                u.nome,
                SUM(e.golos) AS golos,
                SUM(e.assistencias) AS assistencias
            FROM estatistica_jogo e
            INNER JOIN atividade a ON a.id_atividade = e.id_atividade
            INNER JOIN utilizador u ON u.id_utilizador = e.id_atleta
            ${filtroJogos}
            GROUP BY e.id_atleta, u.nome
            HAVING SUM(e.golos) > 0 OR SUM(e.assistencias) > 0
            ORDER BY golos DESC, assistencias DESC, e.id_atleta ASC
            LIMIT 4
        `, [idEquipa]),
        pool.query(`
            SELECT
                a.id_atividade,
                DATE_FORMAT(a.data_hora_inicio, '%Y-%m-%dT%H:%i:%s') AS data,
                a.adversario,
                a.golos_marcados,
                a.golos_sofridos
            FROM atividade a
            ${filtroJogos}
            ORDER BY a.data_hora_inicio DESC, a.id_atividade DESC
            LIMIT 4
        `, [idEquipa])
    ]);

    const resumo = classificacao[0];
    return {
        classificacao: {
            jogos: Number(resumo.jogos),
            vitorias: Number(resumo.vitorias),
            empates: Number(resumo.empates),
            derrotas: Number(resumo.derrotas)
        },
        marcadoras: marcadoras.map(atleta => ({
            ...atleta,
            golos: Number(atleta.golos),
            assistencias: Number(atleta.assistencias)
        })),
        resultados
    };
};
