const express = require('express');
const router = express.Router();

const pool = require('../models/connection');

const notificacoesModel =
  require('../models/notificacoesModel');

const {
  verificarToken,
  verificarTreinador
} = require('../middleware/authMiddleware');

// GET /api/notificacoes/equipa/:idEquipa

router.get(
  '/equipa/:idEquipa',
  verificarToken,
  verificarTreinador,
  async (req, res) => {
    try {
      const idEquipa = Number(req.params.idEquipa);
      const idTreinador = req.utilizador.id;

      if (!Number.isSafeInteger(idEquipa) || idEquipa <= 0) {
        return res.status(400).json({
          mensagem: 'ID da equipa inválido.'
        });
      }

      // Verificar se o treinador pertence à equipa
      const acesso = await pool.query(`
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
      `, [idEquipa, idTreinador]);

      if (acesso.length === 0) {
        return res.status(403).json({
          mensagem:
            'Não tens autorização para consultar esta equipa.'
        });
      }

      // Consultar as notificações
      const notificacoes =
        await notificacoesModel.getNotificacoesEquipa(
          idEquipa
        );

      return res.status(200).json(notificacoes);

    } catch (erro) {
      console.error(
        'Erro ao carregar notificações:',
        erro
      );

      return res.status(500).json({
        mensagem: 'Erro ao carregar notificações.'
      });
    }
  }
);

module.exports = router;