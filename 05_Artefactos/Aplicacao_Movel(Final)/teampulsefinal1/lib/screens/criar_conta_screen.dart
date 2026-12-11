import 'package:flutter/material.dart';

import '../services/registo_service.dart';
import 'login_screen.dart';

class CriarContaScreen extends StatefulWidget {
  const CriarContaScreen({super.key});

  @override
  State<CriarContaScreen> createState() => _CriarContaScreenState();
}

class _CriarContaScreenState extends State<CriarContaScreen> {
  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmarPasswordController = TextEditingController();
  final codigoConviteController = TextEditingController();

  bool mostrarPassword = false;
  bool mostrarConfirmarPassword = false;
  bool aProcessar = false;

  static const Color vermelho = Color(0xFFD71932);

  @override
  void dispose() {
    nomeController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmarPasswordController.dispose();
    codigoConviteController.dispose();
    super.dispose();
  }

  void mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: const Color(0xFF702126),
      ),
    );
  }

  // Criar conta de treinador
  Future<void> criarConta() async {
    if (aProcessar) return;

    final nome = nomeController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmarPassword = confirmarPasswordController.text;
    final codigoConvite = codigoConviteController.text.trim();

    // Validar os campos obrigatórios
    if (nome.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmarPassword.isEmpty ||
        codigoConvite.isEmpty) {
      mostrarErro('Preencha todos os campos.');
      return;
    }

    if (nome.length > 100) {
      mostrarErro('O nome é demasiado longo.');
      return;
    }

    final emailValido = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);

    if (!emailValido || email.length > 150) {
      mostrarErro('Introduza um email válido.');
      return;
    }

    if (password.length < 8) {
      mostrarErro('A palavra-passe deve ter pelo menos 8 caracteres.');
      return;
    }

    if (password != confirmarPassword) {
      mostrarErro('As palavras-passe não coincidem.');
      return;
    }

    if (!RegExp(r'^[a-f0-9]{32}$').hasMatch(codigoConvite)) {
      mostrarErro('Introduza um código de convite válido.');
      return;
    }

    setState(() {
      aProcessar = true;
    });

    try {
      // Enviar os dados para o backend
      await RegistoService.registarTreinador(
        nome: nome,
        email: email,
        password: password,
        codigoConvite: codigoConvite,
      );

      if (!mounted) return;

      // Confirmar a criação da conta
      await showDialog<void>(
        context: context,
        barrierDismissible: false,

        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: const Color(0xFF54262A),

            title: const Text(
              'Conta criada com sucesso!',
              style: TextStyle(color: Colors.white),
            ),

            content: Text(
              'Bem-vindo à TeamPulse, $nome!\n\n'
              'A tua conta de treinador foi criada. '
              'Já podes iniciar sessão.',
              style: const TextStyle(color: Colors.white70),
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },

                child: const Text(
                  'Ir para o Login',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      // Encaminhar para o login do treinador
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => LoginScreen(perfil: 'Treinador'),
        ),
      );
    } catch (erro) {
      if (!mounted) return;

      mostrarErro(erro.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          aProcessar = false;
        });
      }
    }
  }

  InputDecoration decoracaoCampo({
    required String label,
    required IconData icone,
    Widget? sufixo,
  }) {
    return InputDecoration(
      labelText: label,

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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                // Botão voltar
                Align(
                  alignment: Alignment.centerLeft,

                  child: IconButton(
                    onPressed: aProcessar
                        ? null
                        : () {
                            Navigator.pop(context);
                          },

                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                ),

                const SizedBox(height: 10),

                // Logótipo
                Image.asset(
                  'assets/imagens/logoPrincipal.png',
                  height: 130,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 15),

                const Text(
                  'Junta-te à TeamPulse!',
                  textAlign: TextAlign.center,

                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Criar conta de treinador',
                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                // Nome completo
                TextField(
                  controller: nomeController,
                  enabled: !aProcessar,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,

                  style: const TextStyle(color: Colors.white),

                  decoration: decoracaoCampo(
                    label: 'Nome completo',
                    icone: Icons.person_outlined,
                  ),
                ),

                const SizedBox(height: 18),

                // Email
                TextField(
                  controller: emailController,
                  enabled: !aProcessar,
                  keyboardType: TextInputType.emailAddress,

                  style: const TextStyle(color: Colors.white),

                  decoration: decoracaoCampo(
                    label: 'Email',
                    icone: Icons.email_outlined,
                  ),
                ),

                const SizedBox(height: 18),

                // Palavra-passe
                TextField(
                  controller: passwordController,
                  enabled: !aProcessar,
                  obscureText: !mostrarPassword,

                  style: const TextStyle(color: Colors.white),

                  decoration: decoracaoCampo(
                    label: 'Palavra-passe',
                    icone: Icons.lock_outlined,

                    sufixo: IconButton(
                      onPressed: () {
                        setState(() {
                          mostrarPassword = !mostrarPassword;
                        });
                      },

                      icon: Icon(
                        mostrarPassword
                            ? Icons.visibility
                            : Icons.visibility_off,

                        color: Colors.white70,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Confirmar palavra-passe
                TextField(
                  controller: confirmarPasswordController,
                  enabled: !aProcessar,
                  obscureText: !mostrarConfirmarPassword,

                  style: const TextStyle(color: Colors.white),

                  decoration: decoracaoCampo(
                    label: 'Confirmar palavra-passe',
                    icone: Icons.lock_outlined,

                    sufixo: IconButton(
                      onPressed: () {
                        setState(() {
                          mostrarConfirmarPassword = !mostrarConfirmarPassword;
                        });
                      },

                      icon: Icon(
                        mostrarConfirmarPassword
                            ? Icons.visibility
                            : Icons.visibility_off,

                        color: Colors.white70,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Código de convite
                TextField(
                  controller: codigoConviteController,
                  enabled: !aProcessar,
                  autocorrect: false,
                  enableSuggestions: false,

                  style: const TextStyle(color: Colors.white),

                  decoration: decoracaoCampo(
                    label: 'Código de convite',
                    icone: Icons.vpn_key_outlined,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'O código de convite é fornecido '
                  'pela administração do clube.',

                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),

                const SizedBox(height: 30),

                // Botão criar conta
                ElevatedButton(
                  onPressed: aProcessar ? null : criarConta,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: vermelho,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  child: aProcessar
                      ? const SizedBox(
                          width: 24,
                          height: 24,

                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Criar Conta',

                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),

                const SizedBox(height: 15),

                // Voltar ao login
                TextButton(
                  onPressed: aProcessar
                      ? null
                      : () {
                          Navigator.pop(context);
                        },

                  child: const Text(
                    'Já tens conta? Inicia sessão',

                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
