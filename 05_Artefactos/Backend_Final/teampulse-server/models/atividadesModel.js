const pool = require('./connection');
const crypto = require('crypto');

// Consultar atividades de uma equipa
module.exports.getAtividadesEquipa = async function (idEquipa) {
  const sql = `
    SELECT
      a.id_atividade AS id,
      a.id_equipa,
      t.nome AS tipo,
      DATE_FORMAT(
        a.data_hora_inicio,
        '%Y-%m-%d %H:%i:%s'
      ) AS data_inicio,
      DATE_FORMAT(
        a.data_hora_fim,
        '%Y-%m-%d %H:%i:%s'
      ) AS data_fim,
      l.nome AS local,
      l.morada,
      a.adversario,
      a.observacoes,
      a.id_estado_atividade,
      a.em_casa,
      a.golos_marcados,
      a.golos_sofridos,
      a.minuto_fim
    FROM atividade a
    INNER JOIN tipo_atividade t
      ON t.id_tipo_atividade = a.id_tipo_atividade
    INNER JOIN local l
      ON l.id_local = a.id_local
    WHERE a.id_equipa = ?
    ORDER BY a.data_hora_inicio ASC
  `;

  return await pool.query(sql, [idEquipa]);
};

// Adicionar um novo treino
module.exports.adicionarTreino = async function (dados) {

  // Consultar o identificador do tipo Treino
  const tipos = await pool.query(`
    SELECT id_tipo_atividade
    FROM tipo_atividade
    WHERE LOWER(nome) = 'treino'
    LIMIT 1
  `);

  if (tipos.length === 0) {
    throw new Error('Tipo de atividade Treino não encontrado.');
  }

  const idTipoTreino = tipos[0].id_tipo_atividade;

  // Gerar código QR para o treino
  const codigoQR = crypto
    .randomBytes(6)
    .toString('hex');

  const sql = `
    INSERT INTO atividade (
      id_equipa,
      id_tipo_atividade,
      data_hora_inicio,
      id_local,
      observacoes,
      codigo_qr,
      id_estado_atividade
    )
    VALUES (2, ?, ?, ?, ?, ?, 1)
  `;

  const resultado = await pool.query(sql, [
    idTipoTreino,
    dados.dataHoraInicio,
    dados.idLocal,
    dados.observacoes || null,
    codigoQR
  ]);

  return resultado.insertId;
};