import 'package:flutter/material.dart';

import '../services/atletas_service.dart';

class AdicionarAtletaScreen extends StatefulWidget {
  const AdicionarAtletaScreen({super.key});

  @override
  State<AdicionarAtletaScreen> createState() => _AdicionarAtletaScreenState();
}

class _AdicionarAtletaScreenState extends State<AdicionarAtletaScreen> {
  final formKey = GlobalKey<FormState>();

  final nomeController = TextEditingController();
  final numeroController = TextEditingController();
  final dataNascimentoController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String posicao = 'Defesa';
  bool aGuardar = false;
  bool esconderPassword = true;

  DateTime? dataNascimento;

  @override
  void dispose() {
    nomeController.dispose();
    numeroController.dispose();
    dataNascimentoController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> selecionarDataNascimento() async {
    final data = await showDatePicker(
      context: context,
      initialDate: dataNascimento ?? DateTime(2008, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (data != null && mounted) {
      setState(() {
        dataNascimento = data;

        dataNascimentoController.text =
            '${data.day.toString().padLeft(2, '0')}/'
            '${data.month.toString().padLeft(2, '0')}/'
            '${data.year}';
      });
    }
  }

  Future<void> guardarAtleta() async {
    if (aGuardar || !formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      aGuardar = true;
    });

    try {
      final dataFormatada = dataNascimento!.toIso8601String().split('T').first;

      await AtletasService.adicionarAtleta({
        'nome': nomeController.text.trim(),
        'numero': int.parse(numeroController.text.trim()),
        'dataNascimento': dataFormatada,
        'email': emailController.text.trim(),
        'password': passwordController.text,
        'posicao': posicao,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Atleta adicionada com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(erro.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          aGuardar = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF200607),

      appBar: AppBar(
        title: const Text('Adicionar Atleta'),
        backgroundColor: const Color(0xFF300B0E),
        foregroundColor: Colors.white,
      ),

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

            child: Form(
              key: formKey,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    'Nova Atleta',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // NOME COMPLETO
                  TextFormField(
                    controller: nomeController,
                    style: const TextStyle(color: Colors.white),

                    decoration: _decoracao(
                      'Nome completo',
                      Icons.person_outline,
                    ),

                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return 'Introduz o nome da atleta';
                      }

                      if (valor.trim().length > 100) {
                        return 'O nome é demasiado longo';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // NÚMERO DA CAMISOLA
                  TextFormField(
                    controller: numeroController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),

                    decoration: _decoracao('Número da camisola', Icons.numbers),

                    validator: (valor) {
                      final numero = int.tryParse(valor?.trim() ?? '');

                      if (numero == null || numero < 1 || numero > 127) {
                        return 'Introduz um número válido';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // DATA DE NASCIMENTO
                  TextFormField(
                    controller: dataNascimentoController,
                    readOnly: true,
                    style: const TextStyle(color: Colors.white),

                    decoration: _decoracao(
                      'Data de nascimento',
                      Icons.calendar_today,
                    ),

                    onTap: selecionarDataNascimento,

                    validator: (valor) {
                      if (dataNascimento == null) {
                        return 'Seleciona a data de nascimento';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // EMAIL
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: Colors.white),

                    decoration: _decoracao('Email', Icons.email_outlined),

                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return 'Introduz o email';
                      }

                      if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                          .hasMatch(valor.trim())) {
                        return 'Introduz um email válido';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // PALAVRA-PASSE
                  TextFormField(
                    controller: passwordController,
                    obscureText: esconderPassword,
                    style: const TextStyle(color: Colors.white),

                    decoration:
                        _decoracao(
                          'Palavra-passe inicial',
                          Icons.lock_outline,
                        ).copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(
                              esconderPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.white70,
                            ),

                            onPressed: () {
                              setState(() {
                                esconderPassword = !esconderPassword;
                              });
                            },
                          ),
                        ),

                    validator: (valor) {
                      if (valor == null || valor.length < 8) {
                        return 'Introduz pelo menos 8 caracteres';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // POSIÇÃO
                  DropdownButtonFormField<String>(
                    initialValue: posicao,
                    dropdownColor: const Color(0xFF702126),
                    style: const TextStyle(color: Colors.white),

                    decoration: _decoracao('Posição', Icons.sports_soccer),

                    items: const [
                      DropdownMenuItem(
                        value: 'Guarda-redes',
                        child: Text('Guarda-redes'),
                      ),

                      DropdownMenuItem(value: 'Defesa', child: Text('Defesa')),

                      DropdownMenuItem(value: 'Médio', child: Text('Médio')),

                      DropdownMenuItem(
                        value: 'Avançado',
                        child: Text('Avançada'),
                      ),
                    ],

                    onChanged: (valor) {
                      if (valor != null) {
                        setState(() {
                          posicao = valor;
                        });
                      }
                    },
                  ),

                  const SizedBox(height: 35),

                  // BOTÃO GUARDAR ATLETA
                  SizedBox(
                    width: double.infinity,
                    height: 50,

                    child: ElevatedButton(
                      onPressed: aGuardar ? null : guardarAtleta,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE50922),
                        foregroundColor: Colors.white,
                      ),

                      child: aGuardar
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Guardar Atleta',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoracao(String titulo, IconData icone) {
    return InputDecoration(
      labelText: titulo,
      labelStyle: const TextStyle(color: Colors.white70),

      prefixIcon: Icon(icone, color: Colors.white70),

      filled: true,
      fillColor: const Color(0xFF702126),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),

      errorStyle: const TextStyle(color: Colors.white),
    );
  }
}
