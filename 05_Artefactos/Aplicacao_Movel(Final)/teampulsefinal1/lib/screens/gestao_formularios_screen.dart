import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/sessao_service.dart';
import 'formulario_treinador_screen.dart';
import 'analise_coletiva_screen.dart';

import '../services/formularios_service.dart';

class GestaoFormulariosScreen extends StatefulWidget {
  final int idAtividade;
  final String tipoAtividade;
  final DateTime inicio;
  final DateTime? fim;
  final int? estadoId;
  final String local;
  final String? adversario;

  const GestaoFormulariosScreen({
    super.key,
    required this.idAtividade,
    required this.tipoAtividade,
    required this.inicio,
    required this.fim,
    required this.estadoId,
    required this.local,
    this.adversario,
  });

  @override
  State<GestaoFormulariosScreen> createState() =>
      _GestaoFormulariosScreenState();
}

class _GestaoFormulariosScreenState extends State<GestaoFormulariosScreen> {
  static const Color vermelho = Color(0xFFE50922);
  static const Color cartaoCor = Color(0xFF702126);
  static const Color fundo = Color(0xFF200607);
  static const Color fundoEscuro = Color(0xFF300B0E);

  bool aCarregar = true;
  bool aCriar = false;

  String? erro;

  List<Map<String, dynamic>> formularios = [];

  bool get eJogo => widget.tipoAtividade.toLowerCase() == 'jogo';

  bool get cancelada => widget.estadoId == 3;

  bool get realizada => widget.estadoId == 4;

  String get nomeAtividade => eJogo ? 'Jogo' : 'Treino';

  @override
  void initState() {
    super.initState();
    carregarFormularios();
  }

  // ==========================================
  // CONSULTAR FORMULÁRIOS DA ATIVIDADE
  // ==========================================

  Future<void> carregarFormularios() async {
    if (!mounted) return;

    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final dados = await FormulariosService.obterFormulariosAtividade(
        widget.idAtividade,
      );

      if (!mounted) return;

      setState(() {
        formularios = dados;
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
  // FORMATAR DATAS
  // ==========================================

  String formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  String formatarHora(DateTime data) {
    return '${data.hour.toString().padLeft(2, '0')}:'
        '${data.minute.toString().padLeft(2, '0')}';
  }

  String formatarDataHora(DateTime data) {
    return '${formatarData(data)} às '
        '${formatarHora(data)}';
  }

  DateTime? lerData(dynamic valor) {
    if (valor == null) return null;

    return DateTime.tryParse(valor.toString().replaceFirst(' ', 'T'))
        ?.toLocal();
  }

  // ==========================================
  // PROCURAR FORMULÁRIO EXISTENTE
  // ==========================================

  Map<String, dynamic>? obterFormulario(String tipo) {
    for (final formulario in formularios) {
      if (formulario['tipo_formulario'] == tipo) {
        return formulario;
      }
    }

    return null;
  }

  // ==========================================
  // VERIFICAR SE É POSSÍVEL CRIAR
  // ==========================================

  bool permiteCriar(String tipo) {
    if (cancelada || aCriar || aCarregar) {
      return false;
    }

    if (obterFormulario(tipo) != null) {
      return false;
    }

    if (tipo == 'Pre') {
      return !realizada && DateTime.now().isBefore(widget.inicio);
    }

    return tipo == 'Pos';
  }

  // ==========================================
  // PRAZO PREDEFINIDO
  // ==========================================

  DateTime prazoPredefinido(String tipo) {
    if (tipo == 'Pre') {
      return widget.inicio;
    }

    final fimAtividade =
        widget.fim ?? widget.inicio.add(const Duration(hours: 2));

    final prazo = fimAtividade.add(const Duration(hours: 24));

    if (prazo.isAfter(DateTime.now())) {
      return prazo;
    }

    return DateTime.now().add(const Duration(hours: 24));
  }

  // ==========================================
  // VALIDAR PRAZO
  // ==========================================

  String? validarPrazo(String tipo, DateTime prazo) {
    if (!prazo.isAfter(DateTime.now())) {
      return 'O prazo tem de ser posterior à data atual.';
    }

    if (tipo == 'Pre' && prazo.isAfter(widget.inicio)) {
      return 'O prazo do formulário Pré não pode '
          'ultrapassar o início da atividade.';
    }

    if (tipo == 'Pos') {
      final fimAtividade = widget.fim ?? widget.inicio;

      if (!prazo.isAfter(fimAtividade)) {
        return 'O prazo do formulário Pós tem de ser '
            'posterior ao fim da atividade.';
      }
    }

    return null;
  }

  // ==========================================
  // ESCOLHER PRAZO E CONFIRMAR CRIAÇÃO
  // ==========================================

  Future<void> confirmarCriacao(String tipo) async {
    if (!permiteCriar(tipo)) return;

    DateTime prazo = prazoPredefinido(tipo);

    String? erroPrazo;

    final nomeFormulario = tipo == 'Pre' ? 'Pré' : 'Pós';

    final prazoEscolhido = await showDialog<DateTime>(
      context: context,
      builder: (contextoDialogo) {
        return StatefulBuilder(
          builder: (contexto, atualizarDialogo) {
            return AlertDialog(
              backgroundColor: fundoEscuro,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),

              title: Text(
                'Criar formulário $nomeFormulario',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Será criado o formulário '
                      '$nomeFormulario-$nomeAtividade '
                      'com as perguntas predefinidas.',
                      style: const TextStyle(color: Colors.white70),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Prazo de resposta',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    ListTile(
                      contentPadding: EdgeInsets.zero,

                      leading: const Icon(
                        Icons.calendar_today,
                        color: Colors.white,
                      ),

                      title: Text(
                        formatarData(prazo),
                        style: const TextStyle(color: Colors.white),
                      ),

                      trailing: const Icon(Icons.edit, color: Colors.white70),

                      onTap: () async {
                        final agora = DateTime.now();

                        final hoje = DateTime(
                          agora.year,
                          agora.month,
                          agora.day,
                        );

                        final ultimoDia = tipo == 'Pre'
                            ? DateTime(
                                widget.inicio.year,
                                widget.inicio.month,
                                widget.inicio.day,
                              )
                            : prazo.isAfter(hoje.add(const Duration(days: 365)))
                            ? prazo
                            : hoje.add(const Duration(days: 365));

                        final data = await showDatePicker(
                          context: contexto,
                          initialDate: prazo,
                          firstDate: hoje,
                          lastDate: ultimoDia,
                        );

                        if (data == null || !contexto.mounted) {
                          return;
                        }

                        atualizarDialogo(() {
                          prazo = DateTime(
                            data.year,
                            data.month,
                            data.day,
                            prazo.hour,
                            prazo.minute,
                          );

                          erroPrazo = null;
                        });
                      },
                    ),

                    ListTile(
                      contentPadding: EdgeInsets.zero,

                      leading: const Icon(
                        Icons.access_time,
                        color: Colors.white,
                      ),

                      title: Text(
                        formatarHora(prazo),
                        style: const TextStyle(color: Colors.white),
                      ),

                      trailing: const Icon(Icons.edit, color: Colors.white70),

                      onTap: () async {
                        final hora = await showTimePicker(
                          context: contexto,
                          initialTime: TimeOfDay.fromDateTime(prazo),
                        );

                        if (hora == null || !contexto.mounted) {
                          return;
                        }

                        atualizarDialogo(() {
                          prazo = DateTime(
                            prazo.year,
                            prazo.month,
                            prazo.day,
                            hora.hour,
                            hora.minute,
                          );

                          erroPrazo = null;
                        });
                      },
                    ),

                    if (tipo == 'Pre')
                      const Text(
                        'O formulário Pré deve ser '
                        'respondido antes do início '
                        'da atividade.',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),

                    if (tipo == 'Pos')
                      const Text(
                        'O formulário Pós só poderá '
                        'ser respondido depois de a '
                        'atividade estar realizada '
                        'e terminada.',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),

                    if (erroPrazo != null) ...[
                      const SizedBox(height: 12),

                      Text(
                        erroPrazo!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ],
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(contextoDialogo);
                  },

                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),

                ElevatedButton(
                  onPressed: () {
                    final mensagem = validarPrazo(tipo, prazo);

                    if (mensagem != null) {
                      atualizarDialogo(() {
                        erroPrazo = mensagem;
                      });

                      return;
                    }

                    Navigator.pop(contextoDialogo, prazo);
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: vermelho,
                    foregroundColor: Colors.white,
                  ),

                  child: const Text('Criar formulário'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || prazoEscolhido == null) {
      return;
    }

    await criarFormulario(tipo, prazoEscolhido);
  }

  // ==========================================
  // CRIAR FORMULÁRIO NA BASE DE DADOS
  // ==========================================

  Future<void> criarFormulario(String tipo, DateTime prazo) async {
    if (!permiteCriar(tipo)) return;

    setState(() {
      aCriar = true;
    });

    try {
      final resultado = await FormulariosService.criarFormulario(
        idAtividade: widget.idAtividade,
        tipoFormulario: tipo,
        dataLimite: prazo,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultado['mensagem']?.toString() ??
                'Formulário criado com sucesso!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      await carregarFormularios();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: vermelho,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          aCriar = false;
        });
      }
    }
  }

  // ==========================================
  // INFORMAÇÕES DA ATIVIDADE
  // ==========================================

  Widget construirAtividade() {
    final titulo = eJogo
        ? 'Jogo — ${widget.adversario ?? 'Adversário'}'
        : nomeAtividade;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: cartaoCor,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(
                eJogo ? Icons.sports_soccer : Icons.fitness_center,
                color: Colors.white,
                size: 30,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Text(
            formatarData(widget.inicio),
            style: const TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 5),

          Text(
            '${formatarHora(widget.inicio)}'
            '${widget.fim != null ? ' - ${formatarHora(widget.fim!)}' : ''}',
            style: const TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 5),

          Text(widget.local, style: const TextStyle(color: Colors.white70)),

          if (cancelada) ...[
            const SizedBox(height: 10),

            const Text(
              'Atividade cancelada',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],

          if (realizada) ...[
            const SizedBox(height: 10),

            const Text(
              'Atividade realizada',
              style: TextStyle(
                color: Colors.greenAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // CARTÃO DO FORMULÁRIO PRÉ OU PÓS
  // ==========================================

  Future<void> consultarRespostas(String tipo) async {
    if (!mounted || cancelada || obterFormulario(tipo) == null) return;

    int? idTreinador;
    try {
      final autorizacao = SessaoService.headers['Authorization'] ?? '';
      if (!autorizacao.startsWith('Bearer ')) {
        throw const FormatException('Sessão inválida');
      }
      final partes = autorizacao.substring(7).split('.');
      if (partes.length != 3) {
        throw const FormatException('Sessão inválida');
      }
      final dados = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(partes[1]))),
      );
      if (dados is Map && dados['tipo'] == 'treinador') {
        idTreinador = int.tryParse(dados['id'].toString());
      }
    } catch (_) {
      // A API continua responsável por validar a assinatura do JWT.
    }

    if (idTreinador == null || idTreinador <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Inicia sessão como treinador novamente.'),
        ),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormulariosTreinadorScreen(
          treinadorId: idTreinador!,
          idAtividadeInicial: widget.idAtividade,
          tipoFormularioInicial: tipo,
        ),
      ),
    );
  }

  Future<void> abrirAnaliseColetiva(String tipo) async {
    if (!mounted ||
        cancelada ||
        aCriar ||
        aCarregar ||
        obterFormulario(tipo) == null) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AnaliseColetivaScreen(
          idAtividade: widget.idAtividade,
          tipoFormulario: tipo,
        ),
      ),
    );
  }

  Widget construirFormulario(String tipo) {
    final formulario = obterFormulario(tipo);

    final nome = tipo == 'Pre' ? 'Pré' : 'Pós';

    final existe = formulario != null;

    final prazo = lerData(formulario?['data_limite']);

    final prazoTerminado = prazo != null && DateTime.now().isAfter(prazo);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 16),

      decoration: BoxDecoration(
        color: cartaoCor,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(
                tipo == 'Pre'
                    ? Icons.assignment_outlined
                    : Icons.assignment_turned_in_outlined,
                color: Colors.white,
                size: 28,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  'Formulário $nome-$nomeAtividade',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          if (existe) ...[
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Colors.greenAccent,
                  size: 19,
                ),

                const SizedBox(width: 8),

                const Expanded(
                  child: Text(
                    'Formulário criado',
                    style: TextStyle(
                      color: Colors.greenAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (prazo != null)
              Text(
                'Prazo: ${formatarDataHora(prazo)}',
                style: const TextStyle(color: Colors.white70),
              ),

            if (prazoTerminado) ...[
              const SizedBox(height: 8),

              const Text(
                'Prazo de resposta terminado',
                style: TextStyle(
                  color: Colors.orangeAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],

            if (tipo == 'Pos' &&
                !prazoTerminado &&
                !cancelada &&
                (!realizada ||
                    DateTime.now().isBefore(widget.fim ?? widget.inicio))) ...[
              const SizedBox(height: 8),

              const Text(
                'A aguardar a conclusão da atividade.',
                style: TextStyle(color: Colors.white70),
              ),
            ],

            if (cancelada) ...[
              const SizedBox(height: 8),

              const Text(
                'Respostas indisponíveis: atividade cancelada.',
                style: TextStyle(color: Colors.redAccent),
              ),
            ],

            if (!cancelada) ...[
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: aCriar || aCarregar
                      ? null
                      : () => consultarRespostas(tipo),
                  icon: const Icon(Icons.assignment_outlined),
                  label: const Text('Consultar respostas'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: vermelho,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: aCriar || aCarregar
                      ? null
                      : () => abrirAnaliseColetiva(tipo),
                  icon: const Icon(Icons.bar_chart),
                  label: const Text('Análise coletiva'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: vermelho,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ] else ...[
            const Text(
              'Ainda não disponibilizado',
              style: TextStyle(color: Colors.white70),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton.icon(
                onPressed: permiteCriar(tipo)
                    ? () => confirmarCriacao(tipo)
                    : null,

                icon: const Icon(Icons.add),

                label: Text('Criar formulário $nome'),

                style: ElevatedButton.styleFrom(
                  backgroundColor: vermelho,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.white12,
                  disabledForegroundColor: Colors.white38,

                  padding: const EdgeInsets.symmetric(vertical: 13),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

            if (cancelada) ...[
              const SizedBox(height: 10),

              const Text(
                'Não é possível criar formulários '
                'para uma atividade cancelada.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ] else if (tipo == 'Pre' &&
                (realizada || !DateTime.now().isBefore(widget.inicio))) ...[
              const SizedBox(height: 10),

              const Text(
                'O formulário Pré só pode ser '
                'criado antes do início da atividade.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ],
        ],
      ),
    );
  }

  // ==========================================
  // APRESENTAR ERROS
  // ==========================================

  Widget construirErro() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(Icons.error_outline, color: Colors.white70, size: 45),

            const SizedBox(height: 15),

            Text(
              erro ?? 'Ocorreu um erro.',
              textAlign: TextAlign.center,

              style: const TextStyle(color: Colors.white),
            ),

            const SizedBox(height: 15),

            ElevatedButton.icon(
              onPressed: carregarFormularios,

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

  // ==========================================
  // INTERFACE PRINCIPAL
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,

      appBar: AppBar(
        title: const Text('Gerir Formulários'),

        backgroundColor: fundoEscuro,
        foregroundColor: Colors.white,

        actions: [
          IconButton(
            onPressed: aCarregar || aCriar ? null : carregarFormularios,

            tooltip: 'Atualizar formulários',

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
              if (aCarregar)
                const Center(child: CircularProgressIndicator(color: vermelho))
              else if (erro != null)
                construirErro()
              else
                RefreshIndicator(
                  color: vermelho,

                  onRefresh: carregarFormularios,

                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),

                    padding: const EdgeInsets.all(20),

                    children: [
                      construirAtividade(),

                      const SizedBox(height: 25),

                      const Text(
                        'Formulários da atividade',

                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Disponibiliza os formulários '
                        'predefinidos às atletas.',
                        style: TextStyle(color: Colors.white70),
                      ),

                      const SizedBox(height: 20),

                      construirFormulario('Pre'),

                      construirFormulario('Pos'),
                    ],
                  ),
                ),

              if (aCriar) ...[
                const ModalBarrier(dismissible: false, color: Colors.black54),

                const Center(child: CircularProgressIndicator(color: vermelho)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
