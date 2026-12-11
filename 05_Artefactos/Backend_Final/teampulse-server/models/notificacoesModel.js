const pool = require('./connection');

// Consultar as notificações recentes de uma equipa
async function getNotificacoesEquipa(idEquipa) {
  const sql = `
    SELECT *
    FROM (

      SELECT
        'formulario' AS tipo,
        CONCAT(
          u.nome,
          ' respondeu ao formulário ',
          CASE
            WHEN f.tipo_formulario = 'Pre'
              THEN 'pré-treino'
            ELSE 'pós-treino'
          END
        ) AS mensagem,
        MAX(r.data_submissao) AS data_notificacao

      FROM resposta r

      INNER JOIN pergunta p
        ON p.id_pergunta = r.id_pergunta

      INNER JOIN formulario f
        ON f.id_formulario = p.id_formulario

      INNER JOIN atividade a
        ON a.id_atividade = f.id_atividade

      INNER JOIN utilizador u
        ON u.id_utilizador = r.id_atleta

      WHERE a.id_equipa = ?
        AND a.id_tipo_atividade = 1
        AND f.tipo_formulario IN ('Pre', 'Pos')

      GROUP BY
        r.id_atleta,
        f.id_formulario,
        u.nome,
        f.tipo_formulario

      UNION ALL

      SELECT
        'presenca' AS tipo,
        CONCAT(
          u.nome,
          ' registou a presença no treino'
        ) AS mensagem,
        p.data_hora_registo AS data_notificacao

      FROM presenca p

      INNER JOIN atividade a
        ON a.id_atividade = p.id_atividade

      INNER JOIN utilizador u
        ON u.id_utilizador = p.id_atleta

      WHERE a.id_equipa = ?
        AND a.id_tipo_atividade = 1
        AND p.id_estado_presenca = 1
        AND LOWER(p.metodo) = 'qr'
        AND p.data_hora_registo IS NOT NULL

      UNION ALL

      SELECT
        'disponibilidade' AS tipo,
        CONCAT(
          u.nome,
          ' respondeu à disponibilidade: ',
          d.resposta
        ) AS mensagem,
        d.data_resposta AS data_notificacao

      FROM disponibilidade d

      INNER JOIN atividade a
        ON a.id_atividade = d.id_atividade

      INNER JOIN utilizador u
        ON u.id_utilizador = d.id_atleta

      WHERE a.id_equipa = ?

    ) AS notificacoes

    ORDER BY data_notificacao DESC

    LIMIT 10
  `;

  return await pool.query(sql, [
    idEquipa,
    idEquipa,
    idEquipa
  ]);
}

module.exports = {
  getNotificacoesEquipa
};