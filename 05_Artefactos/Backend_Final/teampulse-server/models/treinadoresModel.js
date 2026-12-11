
const pool = require('./connection');

// Equipa utilizada no projeto TeamPulse
const EQUIPA_SUB19_ID = 2;

// Obter o resumo da equipa Sub-19 de um treinador
module.exports.getResumoTreinador = async function (id) {
  const sql = `
    SELECT
      e.id_equipa,
      e.nome AS equipa,
      e.escalao,
      e.epoca,
      et.funcao,
      COUNT(DISTINCT i.id_atleta) AS total_atletas
    FROM equipa_treinador et
    INNER JOIN equipa e
      ON e.id_equipa = et.id_equipa
    LEFT JOIN inscricao i
      ON i.id_equipa = e.id_equipa
      AND i.data_saida IS NULL
    WHERE et.id_treinador = ?
      AND e.id_equipa = ?
      AND et.data_inicio <= CURDATE()
      AND (
        et.data_fim IS NULL
        OR et.data_fim >= CURDATE()
      )
    GROUP BY
      e.id_equipa,
      e.nome,
      e.escalao,
      e.epoca,
      et.funcao
    ORDER BY e.nome
  `;

  return await pool.query(sql, [id, EQUIPA_SUB19_ID]);
};
