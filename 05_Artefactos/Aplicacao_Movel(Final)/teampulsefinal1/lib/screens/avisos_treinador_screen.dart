import 'package:flutter/material.dart';

import '../services/avisos_service.dart';

class AvisosTreinadorScreen extends StatefulWidget {
  final int treinadorId;
  final int idEquipa;

  const AvisosTreinadorScreen({
    super.key,
    required this.treinadorId,
    this.idEquipa = 2,
  });

  @override
  State<AvisosTreinadorScreen> createState() => _AvisosTreinadorScreenState();
}

class _AvisosTreinadorScreenState extends State<AvisosTreinadorScreen> {
  static const Color fundo = Color(0xFF200607);
  static const Color cartao = Color(0xFF702126);
  static const Color vermelho = Color(0xFFE50922);

  List<Map<String, dynamic>> avisos = [];

  bool aCarregar = true;
  bool aGuardar = false;
  String? erro;

  @override
  void initState() {
    super.initState();
    carregarAvisos();
  }

  // ==========================================
  // CARREGAR AVISOS
  // ==========================================

  Future<void> carregarAvisos() async {
    if (!mounted) return;

    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final dados = await AvisosService.obterAvisosEquipa(widget.idEquipa);

      if (!mounted) return;

      setState(() {
        avisos = dados;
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

  void mostrarMensagem(String mensagem) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  // ==========================================
  // FORMATAR DATA
  // ==========================================

  String formatarData(dynamic valor) {
    if (valor == null) return '';

    final data = DateTime.tryParse(valor.toString().replaceFirst(' ', 'T'))
        ?.toLocal();

    if (data == null) return '';

    String dois(int n) => n.toString().padLeft(2, '0');

    return '${dois(data.day)}/${dois(data.month)}/'
        '${data.year} às ${dois(data.hour)}:'
        '${dois(data.minute)}';
  }

  // ==========================================
  // VERIFICAR AUTOR DO AVISO
  // ==========================================

  bool avisoProprio(Map<String, dynamic> aviso) {
    return aviso['id_treinador'].toString() == widget.treinadorId.toString();
  }

  // ==========================================
  // CRIAR OU EDITAR AVISO
  // ==========================================

  Future<void> abrirFormulario({Map<String, dynamic>? aviso}) async {
    if (aGuardar) return;

    final editar = aviso != null;

    final tituloController = TextEditingController(
      text: aviso?['titulo']?.toString() ?? '',
    );

    final mensagemController = TextEditingController(
      text: aviso?['mensagem']?.toString() ?? '',
    );

    final chaveFormulario = GlobalKey<FormState>();

    bool fixado = aviso?['fixado'] == 'S';

    Map<String, dynamic>? dados;

    try {
      dados = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, atualizarDialogo) {
              return AlertDialog(
                backgroundColor: cartao,
                title: Text(
                  editar ? 'Editar anúncio' : 'Criar anúncio',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: SingleChildScrollView(
                  child: Form(
                    key: chaveFormulario,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: tituloController,
                          maxLength: 100,
                          style: const TextStyle(color: Colors.white),
                          decoration: decoracaoCampo('Título'),
                          validator: (valor) {
                            if (valor == null || valor.trim().isEmpty) {
                              return 'Introduz um título.';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        TextFormField(
                          controller: mensagemController,
                          maxLength: 1000,
                          minLines: 4,
                          maxLines: 7,
                          style: const TextStyle(color: Colors.white),
                          decoration: decoracaoCampo('Mensagem'),
                          validator: (valor) {
                            if (valor == null || valor.trim().isEmpty) {
                              return 'Introduz uma mensagem.';
                            }
                            return null;
                          },
                        ),

                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Fixar anúncio',
                            style: TextStyle(color: Colors.white),
                          ),
                          subtitle: const Text(
                            'Apresentar no topo dos avisos',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          value: fixado,
                          onChanged: (valor) {
                            atualizarDialogo(() {
                              fixado = valor;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: vermelho,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (!chaveFormulario.currentState!.validate()) {
                        return;
                      }

                      Navigator.pop(dialogContext, {
                        'titulo': tituloController.text.trim(),
                        'mensagem': mensagemController.text.trim(),
                        'fixado': fixado,
                      });
                    },
                    child: Text(editar ? 'Guardar' : 'Publicar'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        tituloController.dispose();
        mensagemController.dispose();
      });
    }

    if (dados == null || !mounted) return;

    setState(() {
      aGuardar = true;
    });

    try {
      if (aviso != null) {
        await AvisosService.editarAviso(
          idAviso: int.parse(aviso['id_aviso'].toString()),
          titulo: dados['titulo'] as String,
          mensagem: dados['mensagem'] as String,
          fixado: dados['fixado'] as bool,
        );
      } else {
        await AvisosService.criarAviso(
          idEquipa: widget.idEquipa,
          titulo: dados['titulo'] as String,
          mensagem: dados['mensagem'] as String,
          fixado: dados['fixado'] as bool,
        );
      }

      if (!mounted) return;

      mostrarMensagem(
        editar
            ? 'Anúncio atualizado com sucesso.'
            : 'Anúncio publicado com sucesso.',
      );

      await carregarAvisos();
    } catch (e) {
      mostrarMensagem(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          aGuardar = false;
        });
      }
    }
  }

  // ==========================================
  // DECORAÇÃO DOS CAMPOS
  // ==========================================

  InputDecoration decoracaoCampo(String titulo) {
    return InputDecoration(
      labelText: titulo,
      labelStyle: const TextStyle(color: Colors.white70),
      counterStyle: const TextStyle(color: Colors.white70),
      errorStyle: const TextStyle(color: Colors.orangeAccent),
      filled: true,
      fillColor: Colors.black26,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white38),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white),
      ),
    );
  }

  // ==========================================
  // ELIMINAR AVISO
  // ==========================================

  Future<void> eliminarAviso(Map<String, dynamic> aviso) async {
    if (aGuardar) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cartao,
          title: const Text(
            'Eliminar anúncio',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Tens a certeza de que pretendes eliminar '
            'este anúncio? Esta ação não pode ser desfeita.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.white70),
              ),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: vermelho,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    setState(() {
      aGuardar = true;
    });

    try {
      await AvisosService.eliminarAviso(
        int.parse(aviso['id_aviso'].toString()),
      );

      if (!mounted) return;

      mostrarMensagem('Anúncio eliminado com sucesso.');

      await carregarAvisos();
    } catch (e) {
      mostrarMensagem(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          aGuardar = false;
        });
      }
    }
  }

  // ==========================================
  // CARTÃO DO AVISO
  // ==========================================

  Widget cartaoAviso(Map<String, dynamic> aviso) {
    final fixado = aviso['fixado'] == 'S';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cartao,
        borderRadius: BorderRadius.circular(16),
        border: fixado ? Border.all(color: Colors.white38) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (fixado) ...[
            const Row(
              children: [
                Icon(Icons.push_pin, color: Colors.white70, size: 17),
                SizedBox(width: 6),
                Text(
                  'Anúncio fixado',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],

          Text(
            aviso['titulo']?.toString() ?? '',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            aviso['mensagem']?.toString() ?? '',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 15),

          Text(
            '${aviso['nome_treinador'] ?? 'Treinador'}'
            ' · ${formatarData(aviso['data_publicacao'])}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),

          if (avisoProprio(aviso)) ...[
            const Divider(color: Colors.white24),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Editar anúncio',
                  onPressed: aGuardar
                      ? null
                      : () => abrirFormulario(aviso: aviso),
                  icon: const Icon(Icons.edit_outlined, color: Colors.white),
                ),

                IconButton(
                  tooltip: 'Eliminar anúncio',
                  onPressed: aGuardar ? null : () => eliminarAviso(aviso),
                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // CONTEÚDO DO ECRÃ
  // ==========================================

  Widget construirConteudo() {
    if (aCarregar) {
      return const Center(child: CircularProgressIndicator(color: vermelho));
    }

    if (erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.white70, size: 45),

              const SizedBox(height: 12),

              Text(
                erro!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),

              const SizedBox(height: 15),

              ElevatedButton.icon(
                onPressed: carregarAvisos,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: vermelho,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: vermelho,
      onRefresh: carregarAvisos,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: aGuardar ? null : () => abrirFormulario(),
              icon: const Icon(Icons.add),
              label: const Text(
                'Criar anúncio',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: vermelho,
                foregroundColor: Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 20),

          if (aGuardar) ...[
            const LinearProgressIndicator(color: vermelho),
            const SizedBox(height: 15),
          ],

          if (avisos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(25),
              child: Text(
                'Ainda não existem anúncios para esta equipa.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ),

          ...avisos.map(cartaoAviso),
        ],
      ),
    );
  }

  // ==========================================
  // CONSTRUÇÃO DO ECRÃ
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        backgroundColor: fundo,
        foregroundColor: Colors.white,
        title: const Text(
          'Avisos da equipa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Atualizar avisos',
            onPressed: aCarregar || aGuardar ? null : carregarAvisos,
            icon: const Icon(Icons.refresh),
          ),
        ],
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
        child: SafeArea(child: construirConteudo()),
      ),
    );
  }
}
