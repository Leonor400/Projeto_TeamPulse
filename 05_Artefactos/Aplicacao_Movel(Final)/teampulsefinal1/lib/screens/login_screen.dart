import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/sessao_service.dart';
import '../config/api_config.dart';

import 'criar_conta_screen.dart';
import 'treinador_principal_screen.dart';
import 'atleta_principal_screen.dart';
import 'Welcome_screen.dart';

class LoginScreen extends StatefulWidget {
  final String perfil;

  const LoginScreen({super.key, required this.perfil});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  bool mostrarPassword = false;
  bool aEntrar = false;

  static const String urlLogin = '${ApiConfig.baseUrl}/login';

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> iniciarSessao() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      mostrarMensagem('Preencha o email e a palavra-passe.');
      return;
    }

    if (aEntrar) return;

    SessaoService.terminarSessao();

    setState(() => aEntrar = true);

    try {
      final resposta = await http
          .post(
            Uri.parse(urlLogin),

            headers: {'Content-Type': 'application/json'},

            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;

      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is! Map<String, dynamic>) {
        mostrarMensagem('Resposta inesperada do servidor.');
        return;
      }

      if (resposta.statusCode != 200) {
        mostrarMensagem(
          dados['mensagem']?.toString() ?? 'Não foi possível iniciar sessão.',
        );
        return;
      }

      final utilizador = dados['utilizador'];

      if (utilizador is! Map<String, dynamic>) {
        mostrarMensagem('Dados do utilizador inválidos.');
        return;
      }

      final tipo = utilizador['tipo']?.toString().toLowerCase();

      final perfilEscolhido = widget.perfil.toLowerCase();

      if (tipo != perfilEscolhido) {
        mostrarMensagem('Esta conta não pertence ao perfil $perfilEscolhido.');
        return;
      }

      // Validar o token recebido da API
      final token = dados['token'];

      if (token is! String || token.trim().isEmpty) {
        mostrarMensagem('Token de autenticação inválido.');
        return;
      }

      // Login do treinador
      if (tipo == 'treinador') {
        final id = utilizador['id'];
        final nome = utilizador['nome'];

        if (id is! int || nome is! String || nome.trim().isEmpty) {
          mostrarMensagem('Dados do treinador incompletos.');
          return;
        }

        SessaoService.guardarToken(token);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                TreinadorPrincipalScreen(treinadorId: id, nomeTreinador: nome),
          ),
        );

        // Login da atleta
      } else if (tipo == 'atleta') {
        final id = utilizador['id'];
        final nome = utilizador['nome'];

        if (id is! int || nome is! String || nome.trim().isEmpty) {
          mostrarMensagem('Dados da atleta incompletos.');
          return;
        }

        SessaoService.guardarToken(token);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                AtletaPrincipalScreen(atletaId: id, nomeAtleta: nome),
          ),
        );
      } else {
        mostrarMensagem('Perfil de utilizador não reconhecido.');
      }
    } catch (erro) {
      if (!mounted) return;

      mostrarMensagem(
        'Não foi possível contactar o servidor. '
        'Verifica a ligação.',
      );
    } finally {
      if (mounted) {
        setState(() => aEntrar = false);
      }
    }
  }

  void voltarInicio() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      (route) => false,
    );
  }

  void alternarPassword() {
    setState(() {
      mostrarPassword = !mostrarPassword;
    });
  }

  InputDecoration decoracaoCampo({
    required String titulo,
    required IconData icone,
    Widget? sufixo,
  }) {
    return InputDecoration(
      labelText: titulo,

      labelStyle: const TextStyle(color: Colors.white70),

      prefixIcon: Icon(icone, color: Colors.white70),

      suffixIcon: sufixo,

      filled: true,

      fillColor: Colors.white.withValues(alpha: 0.12),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),

        borderSide: const BorderSide(color: Colors.white, width: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Apenas o treinador pode criar a própria conta
    final bool eTreinador = widget.perfil.toLowerCase() == 'treinador';

    return Scaffold(
      backgroundColor: const Color(0xFF200607),

      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/imagens/FundoApp.png'),
            fit: BoxFit.cover,
          ),
        ),

        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),

            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    // Logótipo
                    Image.asset(
                      'assets/imagens/logoPrincipal.png',
                      width: 230,
                      height: 180,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Bem-Vindo!',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Inicie sessão para continuar como '
                      '${widget.perfil.toLowerCase()}',

                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Email
                    TextField(
                      controller: emailController,

                      keyboardType: TextInputType.emailAddress,

                      textInputAction: TextInputAction.next,

                      enabled: !aEntrar,

                      style: const TextStyle(color: Colors.white, fontSize: 16),

                      decoration: decoracaoCampo(
                        titulo: 'Email',
                        icone: Icons.email_outlined,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Palavra-passe
                    TextField(
                      controller: passwordController,

                      obscureText: !mostrarPassword,

                      textInputAction: TextInputAction.done,

                      onSubmitted: (_) => iniciarSessao(),

                      enabled: !aEntrar,

                      style: const TextStyle(color: Colors.white, fontSize: 16),

                      decoration: decoracaoCampo(
                        titulo: 'Palavra-passe',
                        icone: Icons.lock_outline,

                        sufixo: IconButton(
                          icon: Icon(
                            mostrarPassword
                                ? Icons.visibility
                                : Icons.visibility_off,

                            color: Colors.white70,
                          ),

                          onPressed: alternarPassword,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Criar conta:
                    // Apenas aparece no login do treinador
                    if (eTreinador)
                      TextButton(
                        onPressed: aEntrar
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const CriarContaScreen(),
                                  ),
                                );
                              },

                        child: const Text(
                          'Ainda não tem conta? Criar Conta',

                          style: TextStyle(color: Colors.white, fontSize: 15),
                        ),
                      ),

                    const SizedBox(height: 30),

                    // Botão Entrar
                    ElevatedButton(
                      onPressed: aEntrar ? null : iniciarSessao,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD71932),

                        foregroundColor: Colors.white,

                        padding: const EdgeInsets.all(16),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),

                      child: aEntrar
                          ? const SizedBox(
                              width: 20,
                              height: 20,

                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Entrar',

                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),

                    const SizedBox(height: 50),

                    // Botão Voltar
                    Align(
                      alignment: Alignment.centerLeft,

                      child: TextButton.icon(
                        onPressed: aEntrar ? null : voltarInicio,

                        icon: const Icon(
                          Icons.arrow_back_ios,
                          color: Colors.white,
                          size: 18,
                        ),

                        label: const Text(
                          'Voltar',

                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
