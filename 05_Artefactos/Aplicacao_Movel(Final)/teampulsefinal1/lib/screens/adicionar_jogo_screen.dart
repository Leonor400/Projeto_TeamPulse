import 'package:flutter/material.dart';

import '../controllers/jogo_controller.dart';
import '../services/jogos_service.dart';

class AdicionarJogoScreen extends StatefulWidget {
  final JogoController jogoController;

  const AdicionarJogoScreen({super.key, required this.jogoController});

  @override
  State<AdicionarJogoScreen> createState() => _AdicionarJogoScreenState();
}

class _AdicionarJogoScreenState extends State<AdicionarJogoScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController adversarioController = TextEditingController();

  final TextEditingController dataController = TextEditingController();

  final TextEditingController horaController = TextEditingController();

  bool emCasa = true;

  bool aCarregarLocais = true;
  bool aGuardar = false;

  String? erroLocais;

  DateTime? dataSelecionada;
  TimeOfDay? horaSelecionada;

  int? idLocalSelecionado;

  List<Map<String, dynamic>> locais = [];

  @override
  void initState() {
    super.initState();
    carregarLocais();
  }

  @override
  void dispose() {
    adversarioController.dispose();
    dataController.dispose();
    horaController.dispose();
    super.dispose();
  }

  // Consultar os locais da base de dados
  Future<void> carregarLocais() async {
    setState(() {
      aCarregarLocais = true;
      erroLocais = null;
    });

    try {
      final dados = await JogosService.getLocais();

      if (!mounted) return;

      setState(() {
        locais = dados;
        aCarregarLocais = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erroLocais = e.toString().replaceFirst('Exception: ', '');

        aCarregarLocais = false;
      });
    }
  }

  String doisDigitos(int valor) {
    return valor.toString().padLeft(2, '0');
  }

  // Selecionar a data
  Future<void> selecionarData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: dataSelecionada ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (data == null || !mounted) return;

    setState(() {
      dataSelecionada = data;

      dataController.text =
          '${doisDigitos(data.day)}/'
          '${doisDigitos(data.month)}/'
          '${data.year}';
    });
  }

  // Selecionar a hora
  Future<void> selecionarHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: horaSelecionada ?? TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (hora == null || !mounted) return;

    setState(() {
      horaSelecionada = hora;

      horaController.text =
          '${doisDigitos(hora.hour)}:'
          '${doisDigitos(hora.minute)}';
    });
  }

  // Guardar o jogo na base de dados
  Future<void> guardarJogo() async {
    if (aGuardar || aCarregarLocais) return;

    if (!_formKey.currentState!.validate()) return;

    if (dataSelecionada == null ||
        horaSelecionada == null ||
        idLocalSelecionado == null) {
      return;
    }

    final data = dataSelecionada!;
    final hora = horaSelecionada!;

    // Formato utilizado pelo MySQL
    final dataHoraInicio =
        '${data.year}-'
        '${doisDigitos(data.month)}-'
        '${doisDigitos(data.day)} '
        '${doisDigitos(hora.hour)}:'
        '${doisDigitos(hora.minute)}:00';

    setState(() {
      aGuardar = true;
    });

    try {
      await JogosService.adicionarJogo(
        adversario: adversarioController.text.trim(),
        dataHoraInicio: dataHoraInicio,
        idLocal: idLocalSelecionado!,
        emCasa: emCasa,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: const Color(0xFF800020),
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

  // Estilo dos campos
  InputDecoration decoracaoCampo(String titulo, IconData icone) {
    return InputDecoration(
      labelText: titulo,
      labelStyle: const TextStyle(color: Colors.white70),
      prefixIcon: Icon(icone, color: Colors.white),
      filled: true,
      fillColor: const Color(0xFF702126),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      errorStyle: const TextStyle(color: Colors.redAccent),
    );
  }

  // Campo de seleção do local
  Widget campoLocal() {
    if (aCarregarLocais) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (erroLocais != null) {
      return Column(
        children: [
          Text(
            erroLocais!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),

          TextButton.icon(
            onPressed: carregarLocais,
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text(
              'Tentar novamente',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      );
    }

    if (locais.isEmpty) {
      return const Text(
        'Não existem locais disponíveis.',
        style: TextStyle(color: Colors.white),
      );
    }

    return DropdownButtonFormField<int>(
      value: idLocalSelecionado,
      isExpanded: true,

      dropdownColor: const Color(0xFF702126),

      style: const TextStyle(color: Colors.white, fontSize: 16),

      iconEnabledColor: Colors.white,

      decoration: decoracaoCampo('Local', Icons.location_on),

      items: locais.map((local) {
        return DropdownMenuItem<int>(
          value: int.parse(local['id_local'].toString()),
          child: Text(
            local['nome'].toString(),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),

      onChanged: aGuardar
          ? null
          : (valor) {
              setState(() {
                idLocalSelecionado = valor;
              });
            },

      validator: (valor) {
        if (valor == null) {
          return 'Seleciona o local do jogo.';
        }

        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF200607),

      appBar: AppBar(
        title: const Text('Adicionar Jogo'),
        backgroundColor: const Color(0xFF800020),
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
            padding: const EdgeInsets.all(20),

            child: Form(
              key: _formKey,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    'Dados do Jogo',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Adversário
                  TextFormField(
                    controller: adversarioController,
                    enabled: !aGuardar,
                    maxLength: 100,

                    style: const TextStyle(color: Colors.white),

                    decoration: decoracaoCampo(
                      'Adversário',
                      Icons.sports_soccer,
                    ).copyWith(counterText: ''),

                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return 'Indica o adversário.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Data
                  TextFormField(
                    controller: dataController,
                    readOnly: true,
                    enabled: !aGuardar,

                    style: const TextStyle(color: Colors.white),

                    decoration: decoracaoCampo('Data', Icons.calendar_today),

                    onTap: selecionarData,

                    validator: (valor) {
                      if (dataSelecionada == null) {
                        return 'Seleciona a data.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Hora
                  TextFormField(
                    controller: horaController,
                    readOnly: true,
                    enabled: !aGuardar,

                    style: const TextStyle(color: Colors.white),

                    decoration: decoracaoCampo('Hora', Icons.access_time),

                    onTap: selecionarHora,

                    validator: (valor) {
                      if (horaSelecionada == null) {
                        return 'Seleciona a hora.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Local
                  campoLocal(),

                  const SizedBox(height: 16),

                  // Casa ou fora
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF702126),
                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: SwitchListTile(
                      title: const Text(
                        'Jogo em casa',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      subtitle: Text(
                        emCasa ? 'Casa' : 'Fora',
                        style: const TextStyle(color: Colors.white70),
                      ),

                      value: emCasa,

                      activeColor: const Color(0xFFE50922),

                      onChanged: aGuardar
                          ? null
                          : (valor) {
                              setState(() {
                                emCasa = valor;
                              });
                            },
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Botão Guardar
                  SizedBox(
                    width: double.infinity,
                    height: 50,

                    child: ElevatedButton(
                      onPressed:
                          aGuardar ||
                              aCarregarLocais ||
                              erroLocais != null ||
                              locais.isEmpty
                          ? null
                          : guardarJogo,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE50922),

                        foregroundColor: Colors.white,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
                              'Guardar Jogo',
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
}
