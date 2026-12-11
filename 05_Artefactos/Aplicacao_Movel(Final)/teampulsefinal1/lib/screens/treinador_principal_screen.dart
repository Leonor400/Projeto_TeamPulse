import 'package:flutter/material.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

import '../services/jogos_service.dart';
import '../services/sessao_service.dart';
import '../controllers/equipa_controller.dart';
import '../controllers/jogo_controller.dart';
import '../controllers/acontecimento_controller.dart';

import 'equipa_screen.dart';
import 'formulario_treinador_screen.dart';
import 'calendario_screen.dart';
import 'gerar_qr_code_screen.dart';
import 'estatistica_equipa_screen.dart';
import 'perfil_screen.dart';
import 'avisos_treinador_screen.dart';
import '../widgets/bottom_navegation.dart';

class TreinadorPrincipalScreen extends StatefulWidget {
  final int treinadorId;
  final String nomeTreinador;

  const TreinadorPrincipalScreen({
    super.key,
    required this.treinadorId,
    required this.nomeTreinador,
  });

  @override
  State<TreinadorPrincipalScreen> createState() =>
      _TreinadorPrincipalScreenState();
}

class _TreinadorPrincipalScreenState extends State<TreinadorPrincipalScreen> {
  int? totalAtletasSub19;
  int? totalJogosRealizados;

  String? erroJogos;
  String? erroResumo;

  // Dados do próximo evento
  Map<String, dynamic>? proximoEvento;
  bool aCarregarEvento = true;
  String? erroEvento;

  List<Map<String, dynamic>> notificacoes = [];
  bool aCarregarNotificacoes = true;
  String? erroNotificacoes;

  final Equipacontroller equipaController = Equipacontroller();

  final JogoController jogoController = JogoController();

  final AcontecimentoController acontecimentoController =
      AcontecimentoController();

  int paginaSelecionada = 0;

  @override
  void initState() {
    super.initState();

    carregarAtletas();
    carregarResumoTreinador();
    carregarJogosRealizados();
    carregarProximoEvento();
    carregarNotificacoes();
  }

  // ==========================================
  // CARREGAR ATLETAS
  // ==========================================

  Future<void> carregarAtletas() async {
    try {
      await equipaController.carregar();
    } catch (erro) {
      if (!mounted) return;

      mostrarMensagem('Não foi possível ligar ao servidor.');
    }
  }

  // ==========================================
  // CARREGAR RESUMO DO TREINADOR
  // ==========================================

  Future<void> carregarResumoTreinador() async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/treinadores/'
      '${widget.treinadorId}/resumo',
    );

    try {
      final resposta = await http
          .get(uri, headers: SessaoService.headers)
          .timeout(const Duration(seconds: 10));

      if (resposta.statusCode != 200) {
        throw Exception('HTTP ${resposta.statusCode}');
      }

      final dados =
          jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;

      final equipas = dados['equipas'] as List<dynamic>? ?? [];

      final sub19 = equipas.where(
        (equipa) => equipa is Map && equipa['id_equipa'].toString() == '2',
      );

      if (!mounted) return;

      setState(() {
        totalAtletasSub19 = sub19.isEmpty
            ? 0
            : int.tryParse(sub19.first['total_atletas'].toString()) ?? 0;

        erroResumo = null;
      });
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        erroResumo = 'Não foi possível carregar o total de atletas.';
      });
    }
  }

  // ==========================================
  // CARREGAR JOGOS REALIZADOS
  // ==========================================

  Future<void> carregarJogosRealizados() async {
    try {
      final jogos = await JogosService.getJogos().timeout(
        const Duration(seconds: 10),
      );

      final total = jogos
          .where((jogo) => jogo['id_estado_atividade'].toString() == '4')
          .length;

      if (!mounted) return;

      setState(() {
        totalJogosRealizados = total;
        erroJogos = null;
      });
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        erroJogos = 'Não foi possível carregar os jogos.';
      });
    }
  }

  // ==========================================
  // CARREGAR PRÓXIMO EVENTO
  // ==========================================

  Future<void> carregarProximoEvento() async {
    if (!mounted) return;

    setState(() {
      aCarregarEvento = true;
      erroEvento = null;
    });

    final uri = Uri.parse('${ApiConfig.baseUrl}/atividades/equipa/2');

    try {
      final resposta = await http
          .get(uri, headers: SessaoService.headers)
          .timeout(const Duration(seconds: 10));

      if (resposta.statusCode != 200) {
        throw Exception('HTTP ${resposta.statusCode}');
      }

      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is! List) {
        throw const FormatException('Formato das atividades inválido.');
      }

      final agora = DateTime.now();

      // Selecionar apenas atividades futuras,
      // agendadas ou alteradas.
      final atividades = dados.whereType<Map<String, dynamic>>().where((
        atividade,
      ) {
        final estado = int.tryParse(
          atividade['id_estado_atividade'].toString(),
        );

        final data = DateTime.tryParse(
          atividade['data_inicio']?.toString() ?? '',
        );

        return (estado == 1 || estado == 2) &&
            data != null &&
            data.isAfter(agora);
      }).toList();

      // Ordenar da atividade mais próxima
      // para a atividade mais distante.
      atividades.sort((a, b) {
        final dataA = DateTime.parse(a['data_inicio'].toString());

        final dataB = DateTime.parse(b['data_inicio'].toString());

        return dataA.compareTo(dataB);
      });

      if (!mounted) return;

      setState(() {
        proximoEvento = atividades.isEmpty ? null : atividades.first;

        aCarregarEvento = false;
        erroEvento = null;
      });
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        proximoEvento = null;
        aCarregarEvento = false;

        erroEvento = 'Não foi possível carregar o próximo evento.';
      });
    }
  }

  // ==========================================
  // TÍTULO DO PRÓXIMO EVENTO
  // ==========================================

  String tituloProximoEvento() {
    final evento = proximoEvento;

    if (evento == null) return '';

    final tipo = evento['tipo']?.toString().trim().toLowerCase() ?? '';

    if (tipo == 'jogo') {
      final adversario = evento['adversario']?.toString().trim() ?? '';

      return adversario.isEmpty ? 'Jogo' : 'Jogo — $adversario';
    }

    if (tipo == 'treino') {
      return 'Treino';
    }

    if (tipo == 'torneio') {
      return 'Torneio';
    }

    return 'Atividade';
  }

  // ==========================================
  // FORMATAR DATA DO PRÓXIMO EVENTO
  // ==========================================

  String dataProximoEvento() {
    final data = DateTime.tryParse(
      proximoEvento?['data_inicio']?.toString() ?? '',
    );

    if (data == null) {
      return 'Data não definida';
    }

    const dias = [
      'Segunda-feira',
      'Terça-feira',
      'Quarta-feira',
      'Quinta-feira',
      'Sexta-feira',
      'Sábado',
      'Domingo',
    ];

    const meses = [
      'janeiro',
      'fevereiro',
      'março',
      'abril',
      'maio',
      'junho',
      'julho',
      'agosto',
      'setembro',
      'outubro',
      'novembro',
      'dezembro',
    ];

    return '${dias[data.weekday - 1]}, '
        '${data.day} de ${meses[data.month - 1]}';
  }

  // ==========================================
  // FORMATAR HORA E LOCAL
  // ==========================================

  String horaLocalProximoEvento() {
    final data = DateTime.tryParse(
      proximoEvento?['data_inicio']?.toString() ?? '',
    );

    if (data == null) {
      return 'Hora não definida';
    }

    final hora = data.hour.toString().padLeft(2, '0');

    final minutos = data.minute.toString().padLeft(2, '0');

    final local = proximoEvento?['local']?.toString() ?? 'Local não definido';

    return '$hora:$minutos - $local';
  }

  // ==========================================
  // LIBERTAR CONTROLADORES
  // ==========================================

  @override
  void dispose() {
    equipaController.dispose();
    jogoController.dispose();
    acontecimentoController.dispose();

    super.dispose();
  }

  // ==========================================
  // MOSTRAR MENSAGEM
  // ==========================================

  void mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  // ==========================================
  // CARTÃO DE ESTATÍSTICAS
  // ==========================================

  Widget cartaoEstatistica(String titulo, String valor, IconData icone) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF702126),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icone, color: Colors.white, size: 28),

            const SizedBox(height: 10),

            Text(
              valor,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  // Carregar notificações reais da equipa Sub-19
  Future<void> carregarNotificacoes() async {
    if (!mounted) return;
    setState(() {
      aCarregarNotificacoes = true;
      erroNotificacoes = null;
    });
    try {
      final resposta = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/notificacoes/equipa/2'),
            headers: SessaoService.headers,
          )
          .timeout(const Duration(seconds: 10));
      if (resposta.statusCode != 200) {
        throw Exception('HTTP ${resposta.statusCode}');
      }
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
      if (dados is! List) {
        throw const FormatException('Formato das notificações inválido.');
      }
      final lista = dados
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      if (!mounted) return;
      setState(() {
        notificacoes = lista;
        aCarregarNotificacoes = false;
      });
    } catch (erro) {
      if (!mounted) return;
      setState(() {
        aCarregarNotificacoes = false;
        erroNotificacoes = 'Não foi possível carregar as notificações.';
      });
    }
  }

  String textoNotificacao(Map<String, dynamic> item) {
    final mensagem = item['mensagem']?.toString().trim() ?? '';
    final titulo = item['titulo']?.toString().trim() ?? '';
    return mensagem.isNotEmpty
        ? mensagem
        : (titulo.isNotEmpty ? titulo : 'Notificação');
  }

  // ==========================================
  // CARTÃO DE NOTIFICAÇÃO
  // ==========================================

  Widget notificacao(String mensagem) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF702126),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        mensagem,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
    );
  }

  // ==========================================
  // CARTÃO DO PRÓXIMO EVENTO
  // ==========================================

  Widget cartaoProximoEvento() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF702126),
        borderRadius: BorderRadius.circular(18),
      ),

      child: aCarregarEvento
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : erroEvento != null
          ? Column(
              children: [
                Text(
                  erroEvento!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 10),

                TextButton(
                  onPressed: carregarProximoEvento,
                  child: const Text(
                    'Tentar novamente',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            )
          : proximoEvento == null
          ? const Text(
              'Não existem eventos agendados.',
              style: TextStyle(color: Colors.white70),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // Título do evento
                Text(
                  tituloProximoEvento(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // Data do evento
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: Colors.white70,
                      size: 18,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        dataProximoEvento(),
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Hora e local do evento
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      color: Colors.white70,
                      size: 18,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        horaLocalProximoEvento(),
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    // Botão Ver detalhes
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          final tipo = proximoEvento?['tipo']
                              ?.toString()
                              .trim()
                              .toLowerCase();

                          if (tipo == 'treino') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FormulariosTreinadorScreen(
                                  treinadorId: widget.treinadorId,
                                ),
                              ),
                            );
                          } else {
                            setState(() {
                              paginaSelecionada = 2;
                            });
                          }
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD71932),
                          foregroundColor: Colors.white,
                        ),

                        child: const Text('Ver detalhes'),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Botão Gerar QR
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          final idAtividade = int.tryParse(
                            proximoEvento?['id']?.toString() ?? '',
                          );

                          if (idAtividade == null || idAtividade <= 0) {
                            mostrarMensagem('ID da atividade inválido.');
                            return;
                          }

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  GerarQrCodeScreen(idAtividade: idAtividade),
                            ),
                          );
                        },

                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white),
                        ),

                        child: const Text('Gerar QR'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  // ==========================================
  // NAVEGAÇÃO ENTRE PÁGINAS
  // ==========================================

  Widget construirPagina() {
    switch (paginaSelecionada) {
      case 1:
        return EquipasScreen(
          jogoController: jogoController,
          acontecimentoController: acontecimentoController,
          equipaController: equipaController,
        );

      case 2:
        return CalendarioScreen(
          jogoController: jogoController,
          acontecimentoController: acontecimentoController,
        );

      case 3:
        return EstatisticasEquipaScreen(
          jogoController: jogoController,
          acontecimentoController: acontecimentoController,
          equipacontroller: equipaController,
        );

      case 4:
        return PerfilScreen(
          jogoController: jogoController,
          acontecimentoController: acontecimentoController,
        );

      default:
        return construirInicio();
    }
  }

  // ==========================================
  // CONSTRUIR ECRÃ INICIAL
  // ==========================================

  Widget construirInicio() {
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
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // Logótipo
                Center(
                  child: Image.asset(
                    'assets/imagens/logoBranco.png',
                    width: 230,
                    height: 70,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Treinador',
                  style: TextStyle(color: Colors.white70, fontSize: 17),
                ),

                const SizedBox(height: 5),

                // Nome do treinador
                Text(
                  'Olá, ${widget.nomeTreinador.trim().split(RegExp(r'\s+')).first}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 25),

                // Estatísticas da equipa
                Row(
                  children: [
                    cartaoEstatistica(
                      'Atletas',
                      erroResumo != null
                          ? '—'
                          : (totalAtletasSub19?.toString() ?? '…'),
                      Icons.groups_outlined,
                    ),

                    const SizedBox(width: 12),

                    cartaoEstatistica(
                      'Jogos',
                      erroJogos != null
                          ? '—'
                          : (totalJogosRealizados?.toString() ?? '…'),
                      Icons.sports_soccer,
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Próximo evento
                const Text(
                  'Próximo Evento',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                cartaoProximoEvento(),

                const SizedBox(height: 20),

                // GERIR ANÚNCIOS
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AvisosTreinadorScreen(
                            treinadorId: widget.treinadorId,
                            idEquipa: 2,
                          ),
                        ),
                      );
                      if (!mounted) return;
                      carregarNotificacoes();
                    },
                    icon: const Icon(Icons.campaign_outlined),
                    label: const Text(
                      'Gerir anúncios',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE50922),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Notificações
                const Text(
                  'Notificações',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                if (aCarregarNotificacoes)
                  const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                else if (erroNotificacoes != null) ...[
                  notificacao(erroNotificacoes!),
                  TextButton(
                    onPressed: carregarNotificacoes,
                    child: const Text(
                      'Tentar novamente',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ] else if (notificacoes.isEmpty)
                  notificacao('Sem notificações recentes.')
                else
                  ...notificacoes.map(
                    (item) => notificacao(textoNotificacao(item)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // CONSTRUIR PÁGINA PRINCIPAL
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF200607),

      body: construirPagina(),

      bottomNavigationBar: BottomNavigationWidget(
        currentIndex: paginaSelecionada,

        onTap: (index) {
          setState(() {
            paginaSelecionada = index;
          });

          if (index == 0) {
            carregarJogosRealizados();
            carregarResumoTreinador();
            carregarProximoEvento();
            carregarNotificacoes();
          }
        },
      ),
    );
  }
}
