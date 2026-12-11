import 'package:flutter/material.dart';

import '../models/jogo.dart';
import '../models/acontecimento.dart';
import '../controllers/acontecimento_controller.dart';
import '../services/jogos_service.dart';

class AdicionarAcontecimentoScreen extends StatefulWidget {
  final Jogo jogo;
  final AcontecimentoController acontecimentoController;

  // Acontecimento existente, quando estamos a editar
  final Acontecimento? acontecimentoEditar;

  const AdicionarAcontecimentoScreen({
    super.key,
    required this.jogo,
    required this.acontecimentoController,
    this.acontecimentoEditar,
  });

  @override
  State<AdicionarAcontecimentoScreen> createState() =>
      _AdicionarAcontecimentoScreenState();
}

class _AdicionarAcontecimentoScreenState
    extends State<AdicionarAcontecimentoScreen> {
  final formKey = GlobalKey<FormState>();

  final minutoController = TextEditingController();
  final descricaoController = TextEditingController();

  String tipoSelecionado = 'Golo';

  int? atletaSelecionada;
  int? atletaEntraSelecionada;

  List<Map<String, dynamic>> atletas = [];

  bool aCarregar = true;
  bool aGuardar = false;

  String? erro;

  static const Color corCampo = Color(0xFF702126);
  static const Color corBotao = Color(0xFFE50922);

  final List<String> tipos = [
    'Golo',
    'Assistência',
    'Cartão amarelo',
    'Cartão vermelho',
    'Substituição',
  ];

  // Verificar se estamos a adicionar ou editar
  bool get modoEdicao => widget.acontecimentoEditar != null;

  @override
  void initState() {
    super.initState();

    // Preencher os campos quando estamos a editar
    final acontecimento = widget.acontecimentoEditar;

    if (acontecimento != null) {
      tipoSelecionado = acontecimento.tipo;

      atletaSelecionada = acontecimento.idAtleta;

      atletaEntraSelecionada = acontecimento.idAtletaEntra;

      minutoController.text = acontecimento.minuto.toString();

      descricaoController.text = acontecimento.descricao;
    }

    carregarAtletas();
  }

  // Consultar as atletas da base de dados
  Future<void> carregarAtletas() async {
    if (!mounted) return;

    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final dados = await JogosService.getAtletas();

      // Evitar identificadores duplicados na lista
      final atletasPorId = <int, Map<String, dynamic>>{};

      for (final atleta in dados) {
        atletasPorId[obterId(atleta)] = atleta;
      }

      // Preservar as atletas do acontecimento original,
      // mesmo que já não estejam na lista atual da equipa.
      final acontecimento = widget.acontecimentoEditar;

      if (acontecimento != null) {
        final idAtleta = acontecimento.idAtleta;

        if (idAtleta != null) {
          atletasPorId.putIfAbsent(
            idAtleta,
            () => {'id_atleta': idAtleta, 'nome': acontecimento.atleta},
          );
        }

        final idAtletaEntra = acontecimento.idAtletaEntra;

        if (idAtletaEntra != null) {
          atletasPorId.putIfAbsent(
            idAtletaEntra,
            () => {
              'id_atleta': idAtletaEntra,
              'nome': acontecimento.atletaEntra ?? 'Atleta $idAtletaEntra',
            },
          );
        }
      }

      if (!mounted) return;

      setState(() {
        atletas = atletasPorId.values.toList();

        atletas.sort(
          (a, b) => a['nome'].toString().compareTo(b['nome'].toString()),
        );

        if (!atletasPorId.containsKey(atletaSelecionada)) {
          atletaSelecionada = null;
        }

        if (!atletasPorId.containsKey(atletaEntraSelecionada) ||
            atletaEntraSelecionada == atletaSelecionada ||
            tipoSelecionado != 'Substituição') {
          atletaEntraSelecionada = null;
        }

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

  @override
  void dispose() {
    minutoController.dispose();
    descricaoController.dispose();
    super.dispose();
  }

  int obterId(Map<String, dynamic> atleta) {
    return int.parse(atleta['id_atleta'].toString());
  }

  String tituloJogo() {
    if (widget.jogo.emCasa == true) {
      return 'CFB vs ${widget.jogo.adversario}';
    }

    if (widget.jogo.emCasa == false) {
      return '${widget.jogo.adversario} vs CFB';
    }

    return 'CFB — ${widget.jogo.adversario}';
  }

  void mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  // Adicionar ou editar um acontecimento através da API
  Future<void> guardarAcontecimento() async {
    if (aGuardar || aCarregar) return;

    if (formKey.currentState?.validate() != true) {
      return;
    }

    final minuto = int.parse(minutoController.text.trim());

    if (widget.jogo.minutoFim != null && minuto > widget.jogo.minutoFim!) {
      mostrarErro('O minuto ultrapassa o fim do jogo.');

      return;
    }

    if (tipoSelecionado == 'Substituição' &&
        atletaSelecionada == atletaEntraSelecionada) {
      mostrarErro('As duas atletas têm de ser diferentes.');

      return;
    }

    final idAcontecimento = widget.acontecimentoEditar?.idAcontecimento;

    if (modoEdicao && idAcontecimento == null) {
      mostrarErro('Não foi possível identificar o acontecimento.');

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      aGuardar = true;
    });

    try {
      if (modoEdicao) {
        // Editar o acontecimento existente — PUT
        await JogosService.editarAcontecimento(
          idJogo: widget.jogo.id,

          idAcontecimento: idAcontecimento!,

          idAtleta: atletaSelecionada!,

          tipo: tipoSelecionado,

          minuto: minuto,

          descricao: descricaoController.text.trim(),

          idAtletaEntra: tipoSelecionado == 'Substituição'
              ? atletaEntraSelecionada
              : null,
        );
      } else {
        // Adicionar um novo acontecimento — POST
        await JogosService.adicionarAcontecimento(
          idJogo: widget.jogo.id,

          idAtleta: atletaSelecionada!,

          tipo: tipoSelecionado,

          minuto: minuto,

          descricao: descricaoController.text.trim(),

          idAtletaEntra: tipoSelecionado == 'Substituição'
              ? atletaEntraSelecionada
              : null,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            modoEdicao
                ? 'Acontecimento atualizado com sucesso.'
                : 'Acontecimento guardado com sucesso.',
          ),

          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          aGuardar = false;
        });
      }
    }
  }

  InputDecoration decoracao(String titulo, IconData icone) {
    return InputDecoration(
      labelText: titulo,

      labelStyle: const TextStyle(color: Colors.white70),

      prefixIcon: Icon(icone, color: Colors.white70),

      filled: true,
      fillColor: corCampo,

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),

      errorStyle: const TextStyle(color: Colors.white),
    );
  }

  // Criar as opções da lista de atletas
  List<DropdownMenuItem<int>> opcoesAtletas({int? excluirId}) {
    return atletas.where((atleta) => obterId(atleta) != excluirId).map((
      atleta,
    ) {
      return DropdownMenuItem<int>(
        value: obterId(atleta),

        child: Text(atleta['nome'].toString(), overflow: TextOverflow.ellipsis),
      );
    }).toList();
  }

  Widget conteudo() {
    if (aCarregar) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Text(
                erro!,
                textAlign: TextAlign.center,

                style: const TextStyle(color: Colors.white),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: carregarAtletas,

                icon: const Icon(Icons.refresh),

                label: const Text('Tentar novamente'),

                style: ElevatedButton.styleFrom(
                  backgroundColor: corBotao,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (atletas.isEmpty) {
      return const Center(
        child: Text(
          'Não existem atletas disponíveis.',

          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Form(
          key: formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                modoEdicao ? 'Editar Acontecimento' : 'Novo Acontecimento',

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Jogo: ${tituloJogo()}',

                style: const TextStyle(color: Colors.white70, fontSize: 15),
              ),

              const SizedBox(height: 25),

              // Tipo de acontecimento
              DropdownButtonFormField<String>(
                initialValue: tipoSelecionado,
                dropdownColor: corCampo,
                isExpanded: true,

                style: const TextStyle(color: Colors.white),

                decoration: decoracao(
                  'Tipo de acontecimento',
                  Icons.sports_soccer,
                ),

                items: tipos.map((tipo) {
                  return DropdownMenuItem<String>(
                    value: tipo,
                    child: Text(tipo),
                  );
                }).toList(),

                onChanged: aGuardar
                    ? null
                    : (valor) {
                        if (valor != null) {
                          setState(() {
                            tipoSelecionado = valor;

                            if (valor != 'Substituição') {
                              atletaEntraSelecionada = null;
                            }
                          });
                        }
                      },
              ),

              const SizedBox(height: 20),

              // Selecionar a atleta
              DropdownButtonFormField<int>(
                key: ValueKey('jogadora-$tipoSelecionado'),

                initialValue: atletaSelecionada,

                isExpanded: true,
                dropdownColor: corCampo,

                style: const TextStyle(color: Colors.white),

                decoration: decoracao(
                  tipoSelecionado == 'Substituição'
                      ? 'Jogadora que sai'
                      : 'Jogadora',

                  Icons.person_outline,
                ),

                items: opcoesAtletas(),

                onChanged: aGuardar
                    ? null
                    : (valor) {
                        setState(() {
                          atletaSelecionada = valor;

                          if (atletaEntraSelecionada == valor) {
                            atletaEntraSelecionada = null;
                          }
                        });
                      },

                validator: (valor) {
                  if (valor == null) {
                    return 'Seleciona uma jogadora.';
                  }

                  return null;
                },
              ),

              // Jogadora que entra
              if (tipoSelecionado == 'Substituição') ...[
                const SizedBox(height: 20),

                DropdownButtonFormField<int>(
                  key: ValueKey('entra-$atletaSelecionada'),

                  initialValue: atletaEntraSelecionada,

                  isExpanded: true,
                  dropdownColor: corCampo,

                  style: const TextStyle(color: Colors.white),

                  decoration: decoracao(
                    'Jogadora que entra',
                    Icons.person_add_alt_1,
                  ),

                  items: opcoesAtletas(excluirId: atletaSelecionada),

                  onChanged: aGuardar
                      ? null
                      : (valor) {
                          setState(() {
                            atletaEntraSelecionada = valor;
                          });
                        },

                  validator: (valor) {
                    if (valor == null) {
                      return 'Seleciona quem entra.';
                    }

                    return null;
                  },
                ),
              ],

              const SizedBox(height: 20),

              // Minuto do acontecimento
              TextFormField(
                controller: minutoController,

                readOnly: aGuardar,

                keyboardType: TextInputType.number,

                style: const TextStyle(color: Colors.white),

                decoration: decoracao(
                  'Minuto do acontecimento',
                  Icons.timer_outlined,
                ),

                validator: (valor) {
                  final minuto = int.tryParse(valor?.trim() ?? '');

                  if (minuto == null || minuto < 0 || minuto > 130) {
                    return 'Introduz um minuto entre 0 e 130.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Descrição
              TextFormField(
                controller: descricaoController,

                readOnly: aGuardar,

                maxLines: 2,

                style: const TextStyle(color: Colors.white),

                decoration: decoracao(
                  'Descrição (opcional)',
                  Icons.notes_outlined,
                ),

                validator: (valor) {
                  if ((valor?.trim().length ?? 0) > 500) {
                    return 'Máximo de 500 caracteres.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 35),

              // Guardar acontecimento ou alterações
              SizedBox(
                width: double.infinity,
                height: 50,

                child: ElevatedButton.icon(
                  onPressed: aGuardar ? null : guardarAcontecimento,

                  icon: aGuardar
                      ? const SizedBox(
                          width: 20,
                          height: 20,

                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save_outlined),

                  label: Text(
                    aGuardar
                        ? 'A guardar...'
                        : modoEdicao
                        ? 'Guardar Alterações'
                        : 'Guardar Acontecimento',
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: corBotao,
                    foregroundColor: Colors.white,

                    disabledBackgroundColor: corBotao,
                    disabledForegroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !aGuardar,

      child: Scaffold(
        backgroundColor: const Color(0xFF200607),

        appBar: AppBar(
          title: Text(
            modoEdicao ? 'Editar Acontecimento' : 'Adicionar Acontecimento',
          ),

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

          child: conteudo(),
        ),
      ),
    );
  }
}
