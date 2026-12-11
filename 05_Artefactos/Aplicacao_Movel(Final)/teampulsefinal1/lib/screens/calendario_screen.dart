import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

import '../models/jogo.dart';
import '../controllers/jogo_controller.dart';
import '../controllers/acontecimento_controller.dart';
import '../services/jogos_service.dart';
import '../services/sessao_service.dart';

import 'adicionar_jogo_screen.dart';
import 'adicionar_treino_screen.dart';
import 'acontecimentos_jogo_screen.dart';
import 'titulares_screen.dart';
import 'resultado_jogo_screen.dart';
import 'gestao_presencas_screen.dart';
import 'gestao_formularios_screen.dart';

class CalendarioScreen extends StatefulWidget {
  final JogoController jogoController;
  final AcontecimentoController acontecimentoController;
  final bool modoAtleta;

  const CalendarioScreen({
    super.key,
    required this.jogoController,
    required this.acontecimentoController,
    this.modoAtleta = false,
  });

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _Atividade {
  final int id;
  final String tipo;
  final DateTime inicio;
  final DateTime? fim;
  final String local;
  final String? adversario;
  final String? observacoes;
  final int? estadoId;

  // Dados do resultado do jogo
  final bool? emCasa;
  final int? golosMarcados;
  final int? golosSofridos;
  final int? minutoFim;

  const _Atividade({
    required this.id,
    required this.tipo,
    required this.inicio,
    required this.fim,
    required this.local,
    this.adversario,
    this.observacoes,
    this.estadoId,
    this.emCasa,
    this.golosMarcados,
    this.golosSofridos,
    this.minutoFim,
  });

  factory _Atividade.fromJson(Map<String, dynamic> json) {
    // Converter as datas recebidas da API
    DateTime lerData(dynamic valor) {
      if (valor == null) {
        throw const FormatException('Data em falta');
      }

      return DateTime.parse(valor.toString().replaceFirst(' ', 'T'));
    }

    // Converter valores numéricos
    int? lerInt(dynamic valor) {
      if (valor == null) return null;

      return int.tryParse(valor.toString());
    }

    // Converter a condição casa/fora
    bool? lerBool(dynamic valor) {
      if (valor == null) return null;

      if (valor == true || valor == 1 || valor == '1') {
        return true;
      }

      if (valor == false || valor == 0 || valor == '0') {
        return false;
      }

      return null;
    }

    return _Atividade(
      id: int.parse(json['id'].toString()),

      tipo: (json['tipo'] ?? '').toString(),

      inicio: lerData(json['data_inicio']),

      fim: json['data_fim'] == null ? null : lerData(json['data_fim']),

      local: (json['local'] ?? 'Local por definir').toString(),

      adversario: json['adversario']?.toString(),

      observacoes: json['observacoes']?.toString(),

      estadoId: lerInt(json['id_estado_atividade']),

      emCasa: lerBool(json['em_casa']),

      golosMarcados: lerInt(json['golos_marcados']),

      golosSofridos: lerInt(json['golos_sofridos']),

      minutoFim: lerInt(json['minuto_fim']),
    );
  }

  // Identificar o tipo de atividade
  bool get eJogo => tipo.trim().toLowerCase() == 'jogo';

  bool get eTreino => tipo.trim().toLowerCase() == 'treino';

  // Verificar se a atividade foi realizada
  bool get realizada => estadoId == 4;

  // Verificar se existe um resultado guardado
  bool get temResultado =>
      eJogo && realizada && golosMarcados != null && golosSofridos != null;

  // Verificar se existe uma duração guardada
  bool get temDuracao =>
      eJogo && realizada && minutoFim != null && minutoFim! > 0;
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  static const String _urlAtividades =
      '${ApiConfig.baseUrl}/atividades/equipa/2';

  late DateTime mesAtual;
  late DateTime diaSelecionado;

  List<_Atividade> atividades = [];

  bool aCarregar = true;
  bool aAbrirJogo = false;

  String? erro;

  final List<String> meses = const [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];

  @override
  void initState() {
    super.initState();

    final agora = DateTime.now();

    mesAtual = DateTime(agora.year, agora.month);

    diaSelecionado = DateTime(agora.year, agora.month, agora.day);

    carregarAtividades();
  }

  // Consultar as atividades da base de dados
  Future<void> carregarAtividades() async {
    if (!mounted) return;

    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final resposta = await http
          .get(Uri.parse(_urlAtividades), headers: SessaoService.headers)
          .timeout(const Duration(seconds: 10));

      if (resposta.statusCode != 200) {
        throw Exception('A API devolveu ${resposta.statusCode}');
      }

      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is! List) {
        throw const FormatException('Resposta inesperada');
      }

      final lista =
          dados
              .map(
                (item) =>
                    _Atividade.fromJson(Map<String, dynamic>.from(item as Map)),
              )
              .toList()
            ..sort((a, b) => a.inicio.compareTo(b.inicio));

      if (!mounted) return;

      setState(() {
        atividades = lista;
        aCarregar = false;
      });
    } catch (e) {
      debugPrint('Erro ao carregar calendário: $e');

      if (!mounted) return;

      setState(() {
        aCarregar = false;

        erro = 'Não foi possível carregar as atividades. Verifica a API.';
      });
    }
  }

  String formatarData(DateTime data) =>
      '${data.day.toString().padLeft(2, '0')}/'
      '${data.month.toString().padLeft(2, '0')}/'
      '${data.year}';

  String formatarHora(DateTime data) =>
      '${data.hour.toString().padLeft(2, '0')}:'
      '${data.minute.toString().padLeft(2, '0')}';

  bool mesmoDia(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<_Atividade> atividadesDoDia(DateTime dia) =>
      atividades.where((a) => mesmoDia(a.inicio, dia)).toList();

  void mudarMes(int quantidade) {
    setState(() {
      mesAtual = DateTime(mesAtual.year, mesAtual.month + quantidade);

      diaSelecionado = DateTime(mesAtual.year, mesAtual.month, 1);
    });
  }

  // Menu para escolher o tipo de atividade
  Future<void> adicionarAtividade() async {
    if (widget.modoAtleta || aCarregar || aAbrirJogo) {
      return;
    }

    final opcao = await showDialog<String>(
      context: context,
      builder: (contextoDialogo) => AlertDialog(
        backgroundColor: const Color(0xFF300B0E),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

        title: const Text(
          'Adicionar Atividade',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),

        content: SizedBox(
          width: double.maxFinite,

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              opcaoGestao(
                icone: Icons.sports_soccer,
                titulo: 'Adicionar Jogo',
                descricao: 'Criar um novo jogo',
                aoTocar: () => Navigator.pop(contextoDialogo, 'jogo'),
              ),

              opcaoGestao(
                icone: Icons.fitness_center,
                titulo: 'Adicionar Treino',
                descricao: 'Definir data, hora e local',
                aoTocar: () => Navigator.pop(contextoDialogo, 'treino'),
              ),
            ],
          ),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contextoDialogo),

            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );

    if (!mounted || opcao == null) return;

    if (opcao == 'jogo') {
      await adicionarJogo();
    } else if (opcao == 'treino') {
      await adicionarTreino();
    }
  }

  // Adicionar um treino e atualizar o calendário
  Future<void> adicionarTreino() async {
    final idsAnteriores = atividades.map((atividade) => atividade.id).toSet();

    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AdicionarTreinoScreen()),
    );

    if (!mounted) return;

    if (resultado == true) {
      await carregarAtividades();

      if (!mounted || erro != null) return;

      final novosTreinos = atividades
          .where(
            (atividade) =>
                atividade.eTreino && !idsAnteriores.contains(atividade.id),
          )
          .toList();

      novosTreinos.sort((a, b) => b.id.compareTo(a.id));

      if (novosTreinos.isNotEmpty) {
        final data = novosTreinos.first.inicio;

        setState(() {
          mesAtual = DateTime(data.year, data.month);

          diaSelecionado = DateTime(data.year, data.month, data.day);
        });
      }
    }
  }

  // Adicionar um jogo e atualizar o calendário
  Future<void> adicionarJogo() async {
    final idsAnteriores = atividades.map((atividade) => atividade.id).toSet();

    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AdicionarJogoScreen(jogoController: widget.jogoController),
      ),
    );

    if (!mounted) return;

    if (resultado == true) {
      await carregarAtividades();

      if (!mounted || erro != null) return;

      final novosJogos = atividades
          .where(
            (atividade) =>
                atividade.eJogo && !idsAnteriores.contains(atividade.id),
          )
          .toList();

      novosJogos.sort((a, b) => b.id.compareTo(a.id));

      if (novosJogos.isNotEmpty) {
        final data = novosJogos.first.inicio;

        setState(() {
          mesAtual = DateTime(data.year, data.month);

          diaSelecionado = DateTime(data.year, data.month, data.day);
        });
      }
    }
  }

  // Consultar os dados completos de um jogo

  // Consultar os dados completos de um jogo
  Future<void> abrirJogo(_Atividade atividade) async {
    if (aAbrirJogo ||
        widget.modoAtleta ||
        !atividade.eJogo ||
        atividade.estadoId == 3) {
      return;
    }

    setState(() {
      aAbrirJogo = true;
    });

    try {
      final dados = await JogosService.getJogos();

      final jogos = dados.map((item) => Jogo.fromJson(item)).toList();

      final encontrados = jogos.where(
        (jogo) => jogo.id == atividade.id.toString(),
      );

      if (encontrados.isEmpty) {
        throw Exception('Não foi possível encontrar este jogo.');
      }

      final jogo = encontrados.first;

      if (!mounted) return;

      final opcao = await mostrarMenuJogo(jogo);

      if (!mounted || opcao == null) return;

      // Abrir o alinhamento inicial
      if (opcao == 'alinhamento') {
        await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => AlinhamentoInicialScreen(jogo: jogo),
          ),
        );

        // Abrir os acontecimentos do jogo
      } else if (opcao == 'acontecimentos') {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AcontecimentosJogoScreen(
              jogo: jogo,
              acontecimentoController: widget.acontecimentoController,
              modoAtleta: false,
            ),
          ),
        );

        // Abrir o resultado e a duração
      } else if (opcao == 'resultado') {
        await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => ResultadoJogoScreen(jogo: jogo),
          ),
        );
      }

      if (!mounted) return;

      // Atualizar o calendário
      await carregarAtividades();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          aAbrirJogo = false;
        });
      }
    }
  }

  // Abrir a gestão de presenças
  Future<void> abrirGestaoPresencas(_Atividade atividade) async {
    if (!mounted || widget.modoAtleta || aAbrirJogo) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GestaoPresencasScreen(idAtividade: atividade.id),
      ),
    );
  }

  // Abrir a gestão de formulários
  Future<void> abrirGestaoFormularios(_Atividade atividade) async {
    if (!mounted ||
        widget.modoAtleta ||
        aAbrirJogo ||
        (!atividade.eTreino && !atividade.eJogo)) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GestaoFormulariosScreen(
          idAtividade: atividade.id,
          tipoAtividade: atividade.tipo,
          inicio: atividade.inicio,
          fim: atividade.fim,
          estadoId: atividade.estadoId,
          local: atividade.local,
          adversario: atividade.adversario,
        ),
      ),
    );
  }

  // Nome do jogo, respeitando a condição casa/fora
  String tituloJogo(Jogo jogo) {
    if (jogo.emCasa == true) return 'CFB vs ${jogo.adversario}';
    if (jogo.emCasa == false) return '${jogo.adversario} vs CFB';
    return 'CFB — ${jogo.adversario}';
  }

  // Opção do menu de gestão
  Widget opcaoGestao({
    required IconData icone,
    required String titulo,
    required String descricao,
    VoidCallback? aoTocar,
  }) {
    final disponivel = aoTocar != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF702126),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        enabled: disponivel,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: Icon(icone, color: disponivel ? Colors.white : Colors.white38),
        title: Text(
          titulo,
          style: TextStyle(
            color: disponivel ? Colors.white : Colors.white38,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          descricao,
          style: TextStyle(
            color: disponivel ? Colors.white70 : Colors.white38,
            fontSize: 13,
          ),
        ),
        trailing: Icon(
          disponivel ? Icons.chevron_right : Icons.lock_outline,
          color: disponivel ? Colors.white : Colors.white38,
        ),
        onTap: aoTocar,
      ),
    );
  }

  // Menu de gestão do jogo, acessível pelo calendário
  Future<String?> mostrarMenuJogo(Jogo jogo) {
    return showDialog<String>(
      context: context,
      builder: (contextoDialogo) => AlertDialog(
        backgroundColor: const Color(0xFF300B0E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            const Icon(Icons.sports_soccer, color: Colors.white, size: 38),
            const SizedBox(height: 12),
            Text(
              tituloJogo(jogo),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${jogo.data} | ${jogo.hora}',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            Text(
              jogo.local,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                opcaoGestao(
                  icone: Icons.groups_outlined,
                  titulo: 'Alinhamento Inicial',
                  descricao: 'Selecionar ou corrigir titulares',
                  aoTocar: () => Navigator.pop(contextoDialogo, 'alinhamento'),
                ),
                opcaoGestao(
                  icone: Icons.event_note,
                  titulo: 'Acontecimentos do Jogo',
                  descricao: 'Adicionar, editar ou eliminar',
                  aoTocar: () =>
                      Navigator.pop(contextoDialogo, 'acontecimentos'),
                ),
                opcaoGestao(
                  icone: Icons.timer_outlined,
                  titulo: 'Resultado e Duração',
                  descricao: 'Registar ou corrigir o resultado final',
                  aoTocar: () => Navigator.pop(contextoDialogo, 'resultado'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contextoDialogo),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  // Construir o calendário mensal
  Widget construirCalendario() {
    final primeiroDia = DateTime(mesAtual.year, mesAtual.month, 1);

    final diasNoMes = DateTime(mesAtual.year, mesAtual.month + 1, 0).day;

    final diasAntes = primeiroDia.weekday - 1;

    final totalCelulas = ((diasAntes + diasNoMes + 6) ~/ 7) * 7;

    return Container(
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: const Color(0xFF702126),
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              IconButton(
                onPressed: () => mudarMes(-1),

                icon: const Icon(Icons.chevron_left, color: Colors.white),
              ),

              Column(
                children: [
                  Text(
                    meses[mesAtual.month - 1],

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    '${mesAtual.year}',

                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),

              IconButton(
                onPressed: () => mudarMes(1),

                icon: const Icon(Icons.chevron_right, color: Colors.white),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            children: ['S', 'T', 'Q', 'Q', 'S', 'S', 'D']
                .map(
                  (dia) => Expanded(
                    child: Center(
                      child: Text(
                        dia,

                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),

          const SizedBox(height: 10),

          GridView.builder(
            shrinkWrap: true,

            physics: const NeverScrollableScrollPhysics(),

            itemCount: totalCelulas,

            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 0.9,
            ),

            itemBuilder: (context, index) {
              final numeroDia = index - diasAntes + 1;

              if (numeroDia < 1 || numeroDia > diasNoMes) {
                return const SizedBox();
              }

              final data = DateTime(mesAtual.year, mesAtual.month, numeroDia);

              final selecionado = mesmoDia(data, diaSelecionado);

              final doDia = atividadesDoDia(data);

              final existeJogo = doDia.any((a) => a.eJogo);

              final existeTreino = doDia.any((a) => a.eTreino);

              final existeOutro = doDia.any((a) => !a.eJogo && !a.eTreino);

              return InkWell(
                borderRadius: BorderRadius.circular(10),

                onTap: () {
                  setState(() {
                    diaSelecionado = data;
                  });
                },

                child: Container(
                  decoration: BoxDecoration(
                    color: selecionado
                        ? const Color(0xFFE50922)
                        : Colors.transparent,

                    borderRadius: BorderRadius.circular(10),
                  ),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      Text(
                        '$numeroDia',

                        style: TextStyle(
                          color: Colors.white,

                          fontWeight: selecionado
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          if (existeJogo) _ponto(const Color(0xFFE50922)),

                          if (existeTreino) _ponto(Colors.pinkAccent),

                          if (existeOutro) _ponto(Colors.white),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 15),

          const Row(
            children: [
              Icon(Icons.circle, color: Color(0xFFE50922), size: 10),

              SizedBox(width: 5),

              Text('Jogo', style: TextStyle(color: Colors.white70)),

              SizedBox(width: 20),

              Icon(
                Icons.circle,
                color: Color.fromRGBO(255, 64, 129, 1),
                size: 10,
              ),

              SizedBox(width: 5),

              Text('Treino', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ponto(Color cor) {
    return Container(
      width: 6,
      height: 6,

      margin: const EdgeInsets.symmetric(horizontal: 2),

      decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
    );
  }

  // Cartão de cada atividade
  Widget _cartao({
    required IconData icone,
    required Widget conteudo,
    VoidCallback? aoTocar,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),

      onTap: aoTocar,

      child: Container(
        width: double.infinity,

        margin: const EdgeInsets.only(bottom: 12),

        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: const Color(0xFF702126),

          borderRadius: BorderRadius.circular(15),
        ),

        child: Row(
          children: [
            Icon(icone, color: Colors.white, size: 28),

            const SizedBox(width: 12),

            Expanded(child: conteudo),

            if (aoTocar != null)
              const Icon(Icons.chevron_right, color: Colors.white70),
          ],
        ),
      ),
    );
  }

  // Apresentar o resultado de um jogo realizado
  Widget construirResultadoJogo(_Atividade atividade) {
    final adversario = atividade.adversario ?? 'Adversário';

    final bool jogoFora = atividade.emCasa == false;

    final String equipaEsquerda = jogoFora ? adversario : 'CFB';

    final String equipaDireita = jogoFora ? 'CFB' : adversario;

    final int? golosEsquerda = jogoFora
        ? atividade.golosSofridos
        : atividade.golosMarcados;

    final int? golosDireita = jogoFora
        ? atividade.golosMarcados
        : atividade.golosSofridos;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: const Color(0xFF300B0E),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      equipaEsquerda,
                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '$golosEsquerda',

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const Text(
                '–',

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Expanded(
                child: Column(
                  children: [
                    Text(
                      equipaDireita,
                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '$golosDireita',

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (atividade.temDuracao) ...[
            const Divider(color: Colors.white24, height: 22),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                const Icon(
                  Icons.timer_outlined,
                  color: Colors.white70,
                  size: 17,
                ),

                const SizedBox(width: 6),

                Text(
                  '${atividade.minutoFim} minutos',

                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // Apresentar as atividades do dia selecionado

  // Apresentar as atividades do dia selecionado
  Widget construirAtividadesDoDia() {
    final doDia = atividadesDoDia(diaSelecionado);

    if (doDia.isEmpty) {
      return Container(
        width: double.infinity,

        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(
          color: const Color(0xFF702126),

          borderRadius: BorderRadius.circular(15),
        ),

        child: const Text(
          'Não existem atividades registadas neste dia.',

          textAlign: TextAlign.center,

          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return Column(
      children: doDia.map((atividade) {
        final podeAbrir =
            atividade.eJogo &&
            atividade.estadoId != 3 &&
            !widget.modoAtleta &&
            !aAbrirJogo;

        return _cartao(
          icone: atividade.eJogo
              ? Icons.sports_soccer
              : atividade.eTreino
              ? Icons.fitness_center
              : Icons.event,

          aoTocar: podeAbrir ? () => abrirJogo(atividade) : null,

          conteudo: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                atividade.eJogo
                    ? 'Jogo${atividade.adversario?.isNotEmpty == true ? ' · ${atividade.adversario}' : ''}'
                    : atividade.tipo.isEmpty
                    ? 'Atividade'
                    : atividade.tipo,

                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                '${formatarHora(atividade.inicio)}'
                '${atividade.fim != null ? ' - ${formatarHora(atividade.fim!)}' : ''}'
                ' · ${atividade.local}',

                style: const TextStyle(color: Colors.white70),
              ),

              const SizedBox(height: 4),

              Text(
                formatarData(atividade.inicio),

                style: const TextStyle(color: Colors.white70),
              ),

              // Apresentar as observações
              if (atividade.observacoes?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 5),

                Text(
                  atividade.observacoes!,

                  style: const TextStyle(color: Colors.white70),
                ),
              ],

              // Apresentar o resultado do jogo
              if (atividade.temResultado) construirResultadoJogo(atividade),

              // Apresentar o estado de jogo realizado
              if (atividade.eJogo && atividade.realizada) ...[
                const SizedBox(height: 10),

                const Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: Colors.greenAccent,
                      size: 17,
                    ),

                    SizedBox(width: 6),

                    Text(
                      'Realizado',

                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                if (!atividade.temResultado && atividade.temDuracao) ...[
                  const SizedBox(height: 5),

                  Text(
                    '${atividade.minutoFim} minutos',

                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ],

              // Apresentar o estado de atividade cancelada
              if (atividade.estadoId == 3) ...[
                const SizedBox(height: 6),

                const Text(
                  'Cancelado',

                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],

              // Opção exclusiva do treinador
              if (podeAbrir) ...[
                const SizedBox(height: 8),

                const Text(
                  'Gerir jogo',

                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],

              // Gestão de presenças exclusiva do treinador
              // Gestão de presenças exclusiva do treinador
              if (!widget.modoAtleta) ...[
                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: aAbrirJogo
                        ? null
                        : () => abrirGestaoPresencas(atividade),

                    icon: const Icon(Icons.fact_check_outlined, size: 19),

                    label: const Text(
                      'Gerir Presenças',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE50922),
                      foregroundColor: Colors.white,

                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 10,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],

              // Gestão de formulários exclusiva do treinador
              if (!widget.modoAtleta &&
                  (atividade.eTreino || atividade.eJogo)) ...[
                const SizedBox(height: 8),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: aAbrirJogo
                        ? null
                        : () => abrirGestaoFormularios(atividade),

                    icon: const Icon(Icons.assignment_outlined, size: 19),

                    label: const Text(
                      'Gerir Formulários',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE50922),
                      foregroundColor: Colors.white,

                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 10,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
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
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    Image.asset(
                      'assets/imagens/logoPrincipal.png',

                      width: 100,
                      height: 70,
                    ),

                    Row(
                      children: [
                        IconButton(
                          onPressed: aCarregar || aAbrirJogo
                              ? null
                              : carregarAtividades,

                          tooltip: 'Atualizar atividades',

                          icon: const Icon(Icons.refresh, color: Colors.white),
                        ),

                        if (!widget.modoAtleta)
                          IconButton(
                            onPressed: aCarregar || aAbrirJogo
                                ? null
                                : adicionarAtividade,

                            tooltip: 'Adicionar atividade',

                            icon: const Icon(
                              Icons.add_circle,
                              color: Colors.red,
                              size: 32,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                const Text(
                  'Calendário',

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${atividades.length} atividades registadas',

                  style: const TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 20),

                if (aAbrirJogo)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),

                    child: LinearProgressIndicator(color: Color(0xFFE50922)),
                  ),

                Expanded(
                  child: aCarregar
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFE50922),
                          ),
                        )
                      : erro != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,

                            children: [
                              Text(
                                erro!,

                                textAlign: TextAlign.center,

                                style: const TextStyle(color: Colors.white),
                              ),

                              const SizedBox(height: 12),

                              ElevatedButton(
                                onPressed: carregarAtividades,

                                child: const Text('Tentar novamente'),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: carregarAtividades,

                          color: const Color(0xFFE50922),

                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),

                            children: [
                              construirCalendario(),

                              const SizedBox(height: 25),

                              Text(
                                '${diaSelecionado.day} DE '
                                '${meses[diaSelecionado.month - 1].toUpperCase()}',

                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 15),

                              construirAtividadesDoDia(),
                            ],
                          ),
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
