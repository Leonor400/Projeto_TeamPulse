import 'package:flutter/material.dart';

import '../services/atividades_service.dart';
import '../services/jogos_service.dart';

class AdicionarTreinoScreen extends StatefulWidget {
  const AdicionarTreinoScreen({super.key});

  @override
  State<AdicionarTreinoScreen> createState() => _AdicionarTreinoScreenState();
}

class _AdicionarTreinoScreenState extends State<AdicionarTreinoScreen> {
  final formKey = GlobalKey<FormState>();

  final dataController = TextEditingController();
  final horaController = TextEditingController();
  final observacoesController = TextEditingController();

  DateTime? dataSelecionada;
  TimeOfDay? horaSelecionada;
  int? idLocal;

  List<Map<String, dynamic>> locais = [];

  bool aCarregar = true;
  bool aGuardar = false;
  String? erro;

  @override
  void initState() {
    super.initState();
    carregarLocais();
  }

  @override
  void dispose() {
    dataController.dispose();
    horaController.dispose();
    observacoesController.dispose();
    super.dispose();
  }

  // Consultar os locais existentes na base de dados
  Future<void> carregarLocais() async {
    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final dados = await JogosService.getLocais();

      if (!mounted) return;

      setState(() {
        locais = dados;
        aCarregar = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erro = e.toString().replaceFirst('Exception: ', '');
        aCarregar = false;
      });
    }
  }

  // Selecionar a data do treino
  Future<void> selecionarData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: dataSelecionada ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (data != null && mounted) {
      setState(() {
        dataSelecionada = data;

        dataController.text =
            '${data.day.toString().padLeft(2, '0')}/'
            '${data.month.toString().padLeft(2, '0')}/'
            '${data.year}';
      });
    }
  }

  // Selecionar a hora do treino
  Future<void> selecionarHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: horaSelecionada ?? const TimeOfDay(hour: 19, minute: 0),

      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (hora != null && mounted) {
      setState(() {
        horaSelecionada = hora;

        horaController.text =
            '${hora.hour.toString().padLeft(2, '0')}:'
            '${hora.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  // Guardar o treino na base de dados
  Future<void> guardarTreino() async {
    if (aGuardar || aCarregar || erro != null) return;

    if (!formKey.currentState!.validate()) return;

    if (dataSelecionada == null || horaSelecionada == null || idLocal == null) {
      return;
    }

    setState(() {
      aGuardar = true;
    });

    try {
      final data = dataSelecionada!;
      final hora = horaSelecionada!;

      final dataHoraInicio =
          '${data.year}-'
          '${data.month.toString().padLeft(2, '0')}-'
          '${data.day.toString().padLeft(2, '0')} '
          '${hora.hour.toString().padLeft(2, '0')}:'
          '${hora.minute.toString().padLeft(2, '0')}:00';

      await AtividadesService.adicionarTreino(
        dataHoraInicio: dataHoraInicio,
        idLocal: idLocal!,
        observacoes: observacoesController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Treino adicionado com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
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
        title: const Text('Adicionar Treino'),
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
                    'Novo Treino',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Preenche os dados do treino.',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),

                  const SizedBox(height: 25),

                  // DATA DO TREINO
                  TextFormField(
                    controller: dataController,
                    readOnly: true,
                    style: const TextStyle(color: Colors.white),

                    decoration: _decoracao(
                      'Data do treino',
                      Icons.calendar_today,
                    ),

                    onTap: aGuardar ? null : selecionarData,

                    validator: (valor) {
                      if (dataSelecionada == null) {
                        return 'Seleciona a data do treino';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // HORA DO TREINO
                  TextFormField(
                    controller: horaController,
                    readOnly: true,
                    style: const TextStyle(color: Colors.white),

                    decoration: _decoracao('Hora do treino', Icons.access_time),

                    onTap: aGuardar ? null : selecionarHora,

                    validator: (valor) {
                      if (horaSelecionada == null) {
                        return 'Seleciona a hora do treino';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // LOCAL DO TREINO
                  if (aCarregar)
                    const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  else if (erro != null)
                    Column(
                      children: [
                        Text(
                          erro!,
                          style: const TextStyle(color: Colors.white),
                        ),

                        TextButton(
                          onPressed: carregarLocais,
                          child: const Text(
                            'Tentar novamente',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    )
                  else
                    DropdownButtonFormField<int>(
                      initialValue: idLocal,
                      isExpanded: true,

                      dropdownColor: const Color(0xFF702126),

                      style: const TextStyle(color: Colors.white),

                      decoration: _decoracao(
                        'Local do treino',
                        Icons.location_on_outlined,
                      ),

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
                                idLocal = valor;
                              });
                            },

                      validator: (valor) {
                        if (valor == null) {
                          return 'Seleciona o local do treino';
                        }

                        return null;
                      },
                    ),

                  const SizedBox(height: 20),

                  // OBSERVAÇÕES
                  TextFormField(
                    controller: observacoesController,
                    enabled: !aGuardar,
                    maxLines: 4,

                    style: const TextStyle(color: Colors.white),

                    decoration: _decoracao(
                      'Observações (opcional)',
                      Icons.notes,
                    ),
                  ),

                  const SizedBox(height: 35),

                  // BOTÃO GUARDAR TREINO
                  SizedBox(
                    width: double.infinity,
                    height: 50,

                    child: ElevatedButton(
                      onPressed:
                          aGuardar ||
                              aCarregar ||
                              erro != null ||
                              locais.isEmpty
                          ? null
                          : guardarTreino,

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
                              'Guardar Treino',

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
