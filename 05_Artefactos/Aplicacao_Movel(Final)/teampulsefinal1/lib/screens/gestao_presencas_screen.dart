import 'package:flutter/material.dart';

import '../services/presencas_service.dart';

class GestaoPresencasScreen extends StatefulWidget {
  final int idAtividade;

  const GestaoPresencasScreen({super.key, required this.idAtividade});

  @override
  State<GestaoPresencasScreen> createState() => _GestaoPresencasScreenState();
}

class _GestaoPresencasScreenState extends State<GestaoPresencasScreen> {
  static const Color cartao = Color(0xFF702126);
  static const Color vermelho = Color(0xFFE50922);
  static const Color fundo = Color(0xFF200607);

  bool aCarregar = true;
  bool aGuardar = false;
  String? erro;

  Map<String, dynamic> atividade = {};
  Map<String, dynamic> resumo = {};
  List<Map<String, dynamic>> atletas = [];

  String filtro = 'Todas';

  @override
  void initState() {
    super.initState();
    carregarPresencas();
  }

  // ==========================================
  // CARREGAR PRESENÇAS
  // ==========================================

  Future<void> carregarPresencas() async {
    if (!mounted) return;

    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final dados = await PresencasService.obterPresencasAtividade(
        widget.idAtividade,
      );

      if (!mounted) return;

      setState(() {
        atividade = Map<String, dynamic>.from(dados['atividade']);

        resumo = Map<String, dynamic>.from(dados['resumo']);

        atletas = (dados['atletas'] as List)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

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

  // ==========================================
  // PERMISSÃO DE EDIÇÃO
  // ==========================================

  bool get permiteEdicao {
    return atividade['permite_edicao'].toString() == '1';
  }

  // ==========================================
  // ESTADOS DAS PRESENÇAS
  // ==========================================

  int? obterEstado(Map<String, dynamic> atleta) {
    return int.tryParse(atleta['id_estado_presenca'].toString());
  }

  String nomeEstado(int? estado) {
    switch (estado) {
      case 1:
        return 'Presente';
      case 2:
        return 'Ausente';
      case 3:
        return 'Justificada';
      default:
        return 'Sem registo';
    }
  }

  Color corEstado(int? estado) {
    switch (estado) {
      case 1:
        return Colors.greenAccent;
      case 2:
        return Colors.redAccent;
      case 3:
        return Colors.orangeAccent;
      default:
        return Colors.white54;
    }
  }

  IconData iconeEstado(int? estado) {
    switch (estado) {
      case 1:
        return Icons.check_circle_outline;
      case 2:
        return Icons.cancel_outlined;
      case 3:
        return Icons.info_outline;
      default:
        return Icons.pending_outlined;
    }
  }

  // ==========================================
  // FILTRAR ATLETAS
  // ==========================================

  List<Map<String, dynamic>> get atletasFiltradas {
    return atletas.where((atleta) {
      final estado = obterEstado(atleta);

      switch (filtro) {
        case 'Presentes':
          return estado == 1;
        case 'Ausentes':
          return estado == 2;
        case 'Justificadas':
          return estado == 3;
        case 'Sem registo':
          return estado == null;
        default:
          return true;
      }
    }).toList();
  }

  // ==========================================
  // FORMATAR DATA
  // ==========================================

  String formatarData(dynamic valor) {
    if (valor == null) return '—';

    final data = DateTime.tryParse(valor.toString().replaceFirst(' ', 'T'));

    if (data == null) return valor.toString();

    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');

    return '$dia/$mes/${data.year} · $hora:$minuto';
  }

  void mostrarMensagem(String mensagem) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  // ==========================================
  // EDITAR PRESENÇA
  // ==========================================

  Future<void> editarPresenca(Map<String, dynamic> atleta) async {
    if (!permiteEdicao || aGuardar) return;

    final idAtleta = int.tryParse(atleta['id_atleta'].toString());

    if (idAtleta == null || idAtleta <= 0) {
      mostrarMensagem('ID da atleta inválido.');
      return;
    }

    int? estadoSelecionado = obterEstado(atleta);

    String justificacao = atleta['justificacao']?.toString() ?? '';

    String? erroDialogo;

    final resultado = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, atualizarDialogo) {
            return AlertDialog(
              backgroundColor: cartao,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),

              title: Text(
                atleta['nome']?.toString() ?? 'Atleta',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Seleciona o estado da presença',
                      style: TextStyle(color: Colors.white70),
                    ),

                    const SizedBox(height: 15),

                    ...[1, 2, 3].map((estado) {
                      return RadioListTile<int>(
                        value: estado,
                        groupValue: estadoSelecionado,
                        activeColor: corEstado(estado),
                        contentPadding: EdgeInsets.zero,

                        title: Text(
                          nomeEstado(estado),
                          style: TextStyle(color: corEstado(estado)),
                        ),

                        onChanged: (valor) {
                          atualizarDialogo(() {
                            estadoSelecionado = valor;
                            erroDialogo = null;
                          });
                        },
                      );
                    }),

                    if (estadoSelecionado != null &&
                        estadoSelecionado != 1) ...[
                      const SizedBox(height: 12),

                      TextFormField(
                        initialValue: justificacao,
                        maxLength: 255,
                        maxLines: 3,

                        style: const TextStyle(color: Colors.white),

                        onChanged: (valor) {
                          justificacao = valor;
                        },

                        decoration: InputDecoration(
                          labelText: estadoSelecionado == 3
                              ? 'Justificação obrigatória'
                              : 'Justificação opcional',

                          labelStyle: const TextStyle(color: Colors.white70),

                          counterStyle: const TextStyle(color: Colors.white54),

                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.white38),
                          ),

                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.white),
                          ),
                        ),
                      ),
                    ],

                    if (erroDialogo != null)
                      Text(
                        erroDialogo!,
                        style: const TextStyle(color: Colors.orangeAccent),
                      ),
                  ],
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
                    final texto = justificacao.trim();

                    if (estadoSelecionado == null) {
                      atualizarDialogo(() {
                        erroDialogo = 'Seleciona um estado.';
                      });
                      return;
                    }

                    if (estadoSelecionado == 3 && texto.isEmpty) {
                      atualizarDialogo(() {
                        erroDialogo =
                            'É obrigatório indicar uma '
                            'justificação.';
                      });
                      return;
                    }

                    Navigator.pop(dialogContext, {
                      'estado': estadoSelecionado,
                      'justificacao': estadoSelecionado == 1 ? null : texto,
                    });
                  },

                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (resultado == null || !mounted) return;

    setState(() {
      aGuardar = true;
    });

    try {
      final resposta = await PresencasService.registarPresencaManual(
        idAtividade: widget.idAtividade,
        idAtleta: idAtleta,
        idEstadoPresenca: resultado['estado'] as int,
        justificacao: resultado['justificacao'] as String?,
      );

      if (!mounted) return;

      mostrarMensagem(
        resposta['mensagem']?.toString() ?? 'Presença guardada com sucesso.',
      );

      await carregarPresencas();
    } catch (e) {
      if (!mounted) return;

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
  // CARTÃO DE RESUMO
  // ==========================================

  Widget construirCartaoResumo(String titulo, dynamic valor, Color cor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),

      decoration: BoxDecoration(
        color: cartao,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: [
          Text(
            '${valor ?? 0}',
            style: TextStyle(
              color: cor,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // INFORMAÇÕES DA ATIVIDADE
  // ==========================================

  Widget construirAtividade() {
    final tipo = atividade['tipo']?.toString() ?? 'Atividade';

    final adversario = atividade['adversario']?.toString() ?? '';

    final titulo = adversario.isNotEmpty ? '$tipo — $adversario' : tipo;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: cartao,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            titulo.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Icon(Icons.calendar_today, color: Colors.white70, size: 18),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  formatarData(atividade['data_inicio']),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Colors.white70,
                size: 20,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  atividade['local']?.toString() ?? '—',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            '${resumo['total_atletas'] ?? 0} atletas',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),

          if (!permiteEdicao) ...[
            const SizedBox(height: 12),

            const Text(
              'Esta atividade não permite alterações '
              'de presenças.',
              style: TextStyle(color: Colors.orangeAccent, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // RESUMO DAS PRESENÇAS
  // ==========================================

  Widget construirResumo() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: construirCartaoResumo(
                'Presentes',
                resumo['presentes'],
                Colors.greenAccent,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: construirCartaoResumo(
                'Ausentes',
                resumo['ausentes'],
                Colors.redAccent,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: construirCartaoResumo(
                'Justificadas',
                resumo['justificadas'],
                Colors.orangeAccent,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: construirCartaoResumo(
                'Sem registo',
                resumo['sem_registo'],
                Colors.white70,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // FILTROS
  // ==========================================

  Widget construirFiltros() {
    const filtros = [
      'Todas',
      'Presentes',
      'Ausentes',
      'Justificadas',
      'Sem registo',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,

      child: Row(
        children: filtros.map((opcao) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),

            child: ChoiceChip(
              label: Text(opcao),
              selected: filtro == opcao,
              selectedColor: vermelho,
              backgroundColor: cartao,
              checkmarkColor: Colors.white,

              labelStyle: const TextStyle(color: Colors.white, fontSize: 12),

              side: BorderSide.none,

              onSelected: (_) {
                setState(() {
                  filtro = opcao;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  // ==========================================
  // CARTÃO INDIVIDUAL DA ATLETA
  // ==========================================

  Widget construirAtleta(Map<String, dynamic> atleta) {
    final estado = obterEstado(atleta);
    final cor = corEstado(estado);

    final nome = atleta['nome']?.toString() ?? 'Atleta';

    final numero = atleta['numero_camisola']?.toString() ?? '—';

    final metodo = atleta['metodo']?.toString();

    final justificacao = atleta['justificacao']?.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: cartao,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,

            decoration: BoxDecoration(
              color: vermelho,
              borderRadius: BorderRadius.circular(12),
            ),

            alignment: Alignment.center,

            child: Text(
              '#$numero',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  nome,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    Icon(iconeEstado(estado), color: cor, size: 16),

                    const SizedBox(width: 6),

                    Flexible(
                      child: Text(
                        nomeEstado(estado),
                        style: TextStyle(
                          color: cor,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                if (metodo != null) ...[
                  const SizedBox(height: 5),

                  Text(
                    'Método: ${metodo.toUpperCase() == 'QR' ? 'QR Code' : 'Manual'}',
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],

                if (justificacao != null && justificacao.isNotEmpty) ...[
                  const SizedBox(height: 5),

                  Text(
                    'Justificação: $justificacao',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),

          if (permiteEdicao)
            IconButton(
              tooltip: 'Editar presença',

              onPressed: aGuardar ? null : () => editarPresenca(atleta),

              icon: const Icon(Icons.edit_outlined, color: Colors.white),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // CONTEÚDO DO ECRÃ
  // ==========================================

  Widget construirConteudo() {
    if (aCarregar) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 55),

              const SizedBox(height: 15),

              Text(
                erro!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: vermelho,
                  foregroundColor: Colors.white,
                ),

                onPressed: carregarPresencas,

                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final lista = atletasFiltradas;

    return RefreshIndicator(
      color: vermelho,
      onRefresh: carregarPresencas,

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),

        children: [
          construirAtividade(),

          const SizedBox(height: 20),

          const Text(
            'Resumo das presenças',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          construirResumo(),

          const SizedBox(height: 24),

          const Text(
            'Atletas',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          construirFiltros(),

          const SizedBox(height: 16),

          if (lista.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),

              child: Text(
                'Não existem atletas neste estado.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ),

          ...lista.map(construirAtleta),
        ],
      ),
    );
  }

  // ==========================================
  // ECRÃ PRINCIPAL
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,

      appBar: AppBar(
        title: const Text('Gestão de Presenças'),
        backgroundColor: const Color(0xFF300B0E),
        foregroundColor: Colors.white,

        actions: [
          IconButton(
            tooltip: 'Atualizar presenças',

            onPressed: aCarregar || aGuardar ? null : carregarPresencas,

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

        child: SafeArea(
          child: Stack(
            children: [
              construirConteudo(),

              if (aGuardar)
                const Positioned.fill(
                  child: ModalBarrier(
                    dismissible: false,
                    color: Colors.black54,
                  ),
                ),

              if (aGuardar)
                const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
