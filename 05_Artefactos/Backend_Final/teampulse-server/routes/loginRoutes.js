const express = require('express');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

const router = express.Router();
const loginModel = require('../models/loginModel');

// POST /api/login
router.post('/', async (req, res) => {
  try {
    const { email, password } = req.body || {};

    // Verificar se os campos foram preenchidos
    if (
      typeof email !== 'string' ||
      typeof password !== 'string' ||
      !email.trim() ||
      !password
    ) {
      return res.status(400).json({
        mensagem: 'Preenche o email e a palavra-passe.'
      });
    }

    // Procurar o utilizador na base de dados
    const utilizador =
      await loginModel.getUtilizadorPorEmail(
        email.trim()
      );

    if (!utilizador) {
      return res.status(401).json({
        mensagem: 'Email ou palavra-passe incorretos.'
      });
    }

    // Verificar a palavra-passe com bcrypt
    const passwordValida = await bcrypt.compare(
      password,
      utilizador.password_hash
    );

    if (!passwordValida) {
      return res.status(401).json({
        mensagem: 'Email ou palavra-passe incorretos.'
      });
    }

    // Verificar se tem perfil de atleta ou treinador
    if (
      !['atleta', 'treinador'].includes(utilizador.tipo)
    ) {
      return res.status(403).json({
        mensagem: 'Utilizador sem perfil associado.'
      });
    }

    // Verificar a configuração da chave secreta
    if (!process.env.JWT_SECRET) {
      return res.status(500).json({
        mensagem: 'Erro na configuração do servidor.'
      });
    }

    // Gerar o token de autenticação JWT
    const token = jwt.sign(
      {
        id: utilizador.id,
        tipo: utilizador.tipo
      },
      process.env.JWT_SECRET,
      {
        algorithm: 'HS256',
        expiresIn: process.env.JWT_EXPIRES_IN || '8h'
      }
    );

    // Login validado
    return res.status(200).json({
      mensagem: 'Login efetuado com sucesso.',
      token: token,
      utilizador: {
        id: utilizador.id,
        nome: utilizador.nome,
        email: utilizador.email,
        tipo: utilizador.tipo
      }
    });

  } catch (erro) {
    console.error('Erro no login:', erro);

    return res.status(500).json({
      mensagem: 'Erro interno do servidor.'
    });
  }
});

// ==========================================
// CRIAR CONTA DE TREINADOR
// POST /api/login/registar
// ==========================================

router.post('/registar', async (req, res) => {

  try {

    const {
      nome,
      email,
      password,
      codigoConvite,
      tipo
    } = req.body || {};

    // Impedir o registo público de atletas
    if (tipo != null && tipo !== 'treinador') {
      return res.status(403).json({
        mensagem:
          'As contas das atletas são criadas pelo treinador.'
      });
    }

    // Validar o nome
    if (
      typeof nome !== 'string' ||
      !nome.trim() ||
      nome.trim().length > 100
    ) {
      return res.status(400).json({
        mensagem: 'Introduz um nome válido.'
      });
    }

    // Validar o email
    if (
      typeof email !== 'string' ||
      email.trim().length > 150 ||
      !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())
    ) {
      return res.status(400).json({
        mensagem: 'Introduz um email válido.'
      });
    }

    // Validar a palavra-passe
    if (
      typeof password !== 'string' ||
      password.length < 8 ||
      Buffer.byteLength(password, 'utf8') > 72
    ) {
      return res.status(400).json({
        mensagem:
          'A palavra-passe deve ter pelo menos 8 caracteres e não exceder 72 bytes.'
      });
    }

    // Validar o código de convite
    if (
      typeof codigoConvite !== 'string' ||
      !/^[a-f0-9]{32}$/.test(codigoConvite.trim())
    ) {
      return res.status(400).json({
        mensagem: 'Introduz um código de convite válido.'
      });
    }

    // Criar a conta do treinador
    const id = await loginModel.criarTreinador({
      nome: nome.trim(),
      email: email.trim(),
      password,
      codigoConvite: codigoConvite.trim()
    });

    return res.status(201).json({
      mensagem: 'Conta de treinador criada com sucesso.',
      id: id
    });

  } catch (erro) {

    // Código de convite inválido
    if (erro.code === 'CONVITE_INVALIDO') {
      return res.status(403).json({
        mensagem:
          'Código de convite inválido, expirado ou utilizado.'
      });
    }

    // Email já registado
    if (
      erro.code === 'EMAIL_EXISTENTE' ||
      erro.code === 'ER_DUP_ENTRY'
    ) {
      return res.status(409).json({
        mensagem: 'Este email já está registado.'
      });
    }

    console.error('Erro ao criar treinador:', erro);

    return res.status(500).json({
      mensagem: 'Erro ao criar conta de treinador.'
    });
  }
});

module.exports = router;