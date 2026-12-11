import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

import '../config/api_config.dart';

import 'atleta_equipa_screen.dart';
import '../controllers/jogo_controller.dart';
import '../controllers/acontecimento_controller.dart';
import 'calendario_screen.dart';
import '../models/atleta.dart';
import '../services/atletas_service.dart';
import '../services/sessao_service.dart';
import 'estatisticas_atleta_screen.dart';
import 'perfil_atleta_screen.dart';
import 'formulario_pre_screen.dart';
import '../widgets/bottom_navegation.dart';
import 'formulario_pos_screen.dart';
import 'ler_qr_code_screen.dart';
import '../services/formularios_service.dart';
import '../services/avisos_service.dart';

class AtletaPrincipalScreen extends StatefulWidget {
  const AtletaPrincipalScreen({
    super.key,
    required this.atletaId,
    required this.nomeAtleta,
  });

  final int atletaId;
  final String nomeAtleta;

  @override
  State<AtletaPrincipalScreen> createState() => _AtletaPrincipalScreenState();
}

class _AtletaPrincipalScreenState extends State<AtletaPrincipalScreen> {
  static const Color fundo = Color(0xFF200607);
  static const Color cartao = Color(0xFF702126);
  static const Color vermelho = Color(0xFFE50922);

  int paginaSelecionada = 0;

  final JogoController jogoController = JogoController();

  final AcontecimentoController acontecimentoController =
      AcontecimentoController();

  // Dados da atleta autenticada
  Atleta? atletaAutenticada;
  bool aCarregarAtleta = true;
  String? erroAtleta;

  // Estado dos formulários
  bool aConsultarFormularios = false;

  List<Map<String, dynamic>> estadosFormularios = [];

  bool aCarregarEstado = true;
  bool erroEstado = false;
  int pedidoEstado = 0;

  Map<String, dynamic>? estatisticasInicio;
  Map<String, dynamic>? assiduidadeInicio;
  Map<String, dynamic>? proximoEvento;
  bool aCarregarResumo = true;
  bool aCarregarEvento = true;
  bool erroResumo = false;
  bool erroEvento = false;
  int pedidoInicio = 0;
  List<Map<String, dynamic>> avisos = [];
  bool aCarregarAvisos = true;
  String? erroAvisos;
  int pedidoAvisos = 0;

  Future<void> carregarAvisos() async {
    if (!mounted) return;
    final pedido = ++pedidoAvisos;
    setState(() {
      aCarregarAvisos = true;
      erroAvisos = null;
    });
    try {
      final dados = await AvisosService.obterAvisosEquipa(2);
      if (!mounted || pedido != pedidoAvisos) return;
      setState(() {
        avisos = dados;
        aCarregarAvisos = false;
      });
    } catch (e) {
      if (!mounted || pedido != pedidoAvisos) return;
      setState(() {
        erroAvisos = e.toString().replaceFirst('Exception: ', '');
        aCarregarAvisos = false;
      });
    }
  }

  List<Widget> construirAvisos() {
    return [
      Row(
        children: [
          const Expanded(
            child: Text(
              'Avisos da equipa',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Atualizar avisos',
            onPressed: aCarregarAvisos ? null : carregarAvisos,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      const SizedBox(height: 10),
      if (aCarregarAvisos)
        const Center(child: CircularProgressIndicator(color: Colors.white))
      else if (erroAvisos != null)
        cartaoNotificacao(Icons.refresh, erroAvisos!, onTap: carregarAvisos)
      else if (avisos.isEmpty)
        cartaoNotificacao(Icons.info_outline, 'Não existem avisos da equipa.')
      else
        ...avisos.map((aviso) {
          final fixado = aviso['fixado'] == 'S';
          final data = lerData(aviso['data_publicacao']);
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cartao,
              borderRadius: BorderRadius.circular(14),
              border: fixado ? Border.all(color: Colors.white38) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (fixado) ...[
                  const Row(
                    children: [
                      Icon(Icons.push_pin, color: Colors.white70, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'Anúncio fixado',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  aviso['titulo']?.toString() ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  aviso['mensagem']?.toString() ?? '',
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                const SizedBox(height: 12),
                Text(
                  '${aviso['nome_treinador'] ?? 'Treinador'}'
                  '${data == null ? '' : ' · ${formatarDataFormulario(aviso['data_publicacao'])}'}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          );
        }),
    ];
  }

  Future<void> atualizarInicio() async {
    if (!mounted) return;
    final pedido = ++pedidoInicio;
    setState(() {
      aCarregarResumo = true;
      aCarregarEvento = true;
      erroResumo = false;
      erroEvento = false;
    });
    await Future.wait([
      carregarResumoInicio(pedido),
      carregarProximoEvento(pedido),
      atualizarFormularios(),
      carregarAvisos(),
    ]);
  }

  Future<void> carregarResumoInicio(int pedido) async {
    try {
      final resposta = await http
          .get(
            Uri.parse(
              '${ApiConfig.baseUrl}/estatisticas/atleta/${widget.atletaId}',
            ),
            headers: SessaoService.headers,
          )
          .timeout(const Duration(seconds: 10));
      if (resposta.statusCode != 200) {
        throw Exception('Erro ao consultar estatísticas.');
      }
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes)) as Map;
      final estatisticas = Map<String, dynamic>.from(
        dados['estatisticas'] as Map,
      );
      final assiduidade = Map<String, dynamic>.from(
        dados['assiduidade'] as Map,
      );
      if (!mounted || pedido != pedidoInicio) return;
      setState(() {
        estatisticasInicio = estatisticas;
        assiduidadeInicio = assiduidade;
        aCarregarResumo = false;
      });
    } catch (_) {
      if (!mounted || pedido != pedidoInicio) return;
      setState(() {
        estatisticasInicio = null;
        assiduidadeInicio = null;
        erroResumo = true;
        aCarregarResumo = false;
      });
    }
  }

  Future<void> carregarProximoEvento(int pedido) async {
    try {
      final atividades = await consultarLista('atividades/equipa/2');
      final agora = DateTime.now();
      final futuras = atividades
          .whereType<Map>()
          .map((a) => Map<String, dynamic>.from(a))
          .where((a) {
            final inicio = lerData(a['data_inicio']);
            return ['1', '2'].contains(a['id_estado_atividade'].toString()) &&
                inicio != null &&
                !inicio.isBefore(agora);
          })
          .toList();
      futuras.sort(
        (a, b) =>
            lerData(a['data_inicio'])!.compareTo(lerData(b['data_inicio'])!),
      );
      if (!mounted || pedido != pedidoInicio) return;
      setState(() {
        proximoEvento = futuras.isEmpty ? null : futuras.first;
        aCarregarEvento = false;
      });
    } catch (_) {
      if (!mounted || pedido != pedidoInicio) return;
      setState(() {
        proximoEvento = null;
        erroEvento = true;
        aCarregarEvento = false;
      });
    }
  }

  String valorResumo(dynamic valor, {bool percentagem = false}) {
    if (aCarregarResumo || valor == null) return '—';
    return percentagem ? '$valor%' : valor.toString();
  }

  String get tituloProximoEvento {
    if (aCarregarEvento) return 'A carregar...';
    if (erroEvento) return 'Evento indisponível';
    final evento = proximoEvento;
    if (evento == null) return 'Sem eventos agendados';
    final tipo = evento['tipo']?.toString() ?? 'Atividade';
    final adversario = evento['adversario']?.toString().trim() ?? '';
    return tipo.toLowerCase() == 'jogo' && adversario.isNotEmpty
        ? '$tipo — $adversario'
        : tipo;
  }

  String get detalhesProximoEvento {
    final evento = proximoEvento;
    if (aCarregarEvento || erroEvento || evento == null) return '—';
    return "${formatarDataFormulario(evento['data_inicio'])} — ${evento['local'] ?? 'Local não indicado'}";
  }

  @override
  void initState() {
    super.initState();

    carregarAtletaAutenticada();
    atualizarInicio();
  }

  @override
  void dispose() {
    jogoController.dispose();
    acontecimentoController.dispose();

    super.dispose();
  }

  // ==========================================
  // ATLETA AUTENTICADA
  // ==========================================

  Future<void> carregarAtletaAutenticada() async {
    if (!mounted) return;

    setState(() {
      aCarregarAtleta = true;
      erroAtleta = null;
      atletaAutenticada = null;
    });

    try {
      final dados = await AtletasService.obterDetalhesAtleta(widget.atletaId);

      final atleta = Atleta.fromMap(dados);

      // Confirmar que os dados recebidos pertencem
      // à atleta que iniciou sessão
      if (atleta.id != widget.atletaId) {
        throw Exception(
          'Os dados recebidos não correspondem '
          'à atleta autenticada.',
        );
      }

      if (!mounted) return;

      setState(() {
        atletaAutenticada = atleta;
        aCarregarAtleta = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erroAtleta = e.toString().replaceFirst('Exception: ', '');

        aCarregarAtleta = false;
      });
    }
  }

  // Apresentar mensagens
  void mostrarMensagem(String mensagem) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  // ==========================================
  // CONSULTAR A API
  // ==========================================

  Future<List<dynamic>> consultarLista(String caminho) async {
    final resposta = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/$caminho'),
          headers: SessaoService.headers,
        )
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 401) {
      throw Exception('Sessão expirada. Inicia sessão novamente.');
    }

    if (resposta.statusCode == 403) {
      throw Exception('Não tens autorização para consultar estes dados.');
    }

    if (resposta.statusCode != 200) {
      throw Exception('Erro ao consultar a API.');
    }

    return jsonDecode(utf8.decode(resposta.bodyBytes)) as List<dynamic>;
  }

  // ==========================================
  // FORMULÁRIOS
  // ==========================================

  Future<void> atualizarFormularios() async {
    final pedido = ++pedidoEstado;

    if (!mounted) return;

    setState(() {
      aCarregarEstado = true;
      erroEstado = false;
    });

    try {
      final estados = await FormulariosService.obterEstadoFormulariosAtleta(
        widget.atletaId,
      );

      final atividades = await consultarLista('atividades/equipa/2');

      final atividadesValidas = <String, Map<String, dynamic>>{
        for (final a in atividades)
          if (['treino', 'jogo'].contains(a['tipo'].toString().toLowerCase()) &&
              a['id_estado_atividade'].toString() != '3')
            a['id'].toString(): Map<String, dynamic>.from(a as Map),
      };

      final lista = <Map<String, dynamic>>[];

      for (final f in estados) {
        final atividade = atividadesValidas[f['id_atividade'].toString()];

        if (f['id_equipa'].toString() != '2' ||
            atividade == null ||
            !['Pre', 'Pos'].contains(f['tipo_formulario'])) {
          continue;
        }

        lista.add({...f, 'atividade': atividade});
      }

      // Apresentar primeiro os formulários
      // disponíveis para preenchimento.

      lista.sort((a, b) {
        final prioridadeA = permiteResposta(a) ? 0 : 1;
        final prioridadeB = permiteResposta(b) ? 0 : 1;

        final comparacao = prioridadeA.compareTo(prioridadeB);

        if (comparacao != 0) {
          return comparacao;
        }

        final dataA = lerData(a['data_limite']);
        final dataB = lerData(b['data_limite']);

        if (dataA == null && dataB == null) return 0;
        if (dataA == null) return 1;
        if (dataB == null) return -1;

        return dataA.compareTo(dataB);
      });

      if (!mounted || pedido != pedidoEstado) return;

      setState(() {
        estadosFormularios = lista;
        aCarregarEstado = false;
      });
    } catch (_) {
      if (!mounted || pedido != pedidoEstado) return;

      setState(() {
        erroEstado = true;
        aCarregarEstado = false;
      });
    }
  }

  // ==========================================
  // INTERPRETAR ESTADO DO FORMULÁRIO
  // ==========================================

  bool valorVerdadeiro(dynamic valor) {
    return valor == true || valor.toString() == '1';
  }

  bool preenchido(Map<String, dynamic> f) {
    return valorVerdadeiro(f['preenchido']);
  }

  DateTime? lerData(dynamic valor) {
    if (valor == null) return null;

    return DateTime.tryParse(valor.toString().replaceFirst(' ', 'T'))
        ?.toLocal();
  }

  String formatarDataFormulario(dynamic valor) {
    final data = lerData(valor);

    if (data == null) {
      return 'Sem prazo definido';
    }

    String doisDigitos(int numero) {
      return numero.toString().padLeft(2, '0');
    }

    return '${doisDigitos(data.day)}/'
        '${doisDigitos(data.month)}/'
        '${data.year} às '
        '${doisDigitos(data.hour)}:'
        '${doisDigitos(data.minute)}';
  }

  bool prazoTerminado(Map<String, dynamic> f) {
    if (valorVerdadeiro(f['prazo_terminado'])) {
      return true;
    }

    final prazo = lerData(f['data_limite']);

    return prazo != null && DateTime.now().isAfter(prazo);
  }

  bool permiteResposta(Map<String, dynamic> f) {
    if (preenchido(f) || prazoTerminado(f)) {
      return false;
    }

    if (!valorVerdadeiro(f['permite_resposta'])) {
      return false;
    }

    final atividade = f['atividade'] as Map<String, dynamic>;

    final estado = atividade['id_estado_atividade'].toString();

    if (estado == '3') {
      return false;
    }

    final inicio = lerData(atividade['data_inicio']);

    final fim = lerData(atividade['data_fim']);

    if (f['tipo_formulario'] == 'Pre') {
      return estado != '4' && inicio != null && DateTime.now().isBefore(inicio);
    }

    if (f['tipo_formulario'] == 'Pos') {
      final fimAtividade = fim ?? inicio;

      return estado == '4' &&
          fimAtividade != null &&
          !DateTime.now().isBefore(fimAtividade);
    }

    return false;
  }

  // ==========================================
  // ABRIR FORMULÁRIO PRÉ OU PÓS
  // ==========================================

  Future<void> abrirFormulario(Map<String, dynamic> f) async {
    if (!mounted || aConsultarFormularios) {
      return;
    }

    if (preenchido(f)) {
      mostrarMensagem('Já preencheste este formulário.');
      return;
    }

    if (prazoTerminado(f)) {
      mostrarMensagem('O prazo de resposta terminou.');
      return;
    }

    if (!permiteResposta(f)) {
      mostrarMensagem('Este formulário ainda não está disponível.');
      return;
    }

    final atividade = f['atividade'] as Map<String, dynamic>;

    final tipoAtividade = atividade['tipo'].toString().toLowerCase() == 'jogo'
        ? 'Jogo'
        : 'Treino';

    aConsultarFormularios = true;

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => f['tipo_formulario'] == 'Pre'
              ? FormularioPreScreen(
                  tipoAtividade: tipoAtividade,
                  atletaId: widget.atletaId.toString(),
                  atividadeId: f['id_atividade'].toString(),
                )
              : FormularioPosScreen(
                  tipoAtividade: tipoAtividade,
                  atletaId: widget.atletaId.toString(),
                  atividadeId: f['id_atividade'].toString(),
                ),
        ),
      );

      if (mounted) {
        await atualizarFormularios();
      }
    } catch (_) {
      if (mounted) {
        mostrarMensagem('Não foi possível abrir o formulário.');
      }
    } finally {
      aConsultarFormularios = false;
    }
  }

  // ==========================================
  // NOTIFICAÇÕES DOS FORMULÁRIOS
  // ==========================================

  List<Widget> notificacoesFormularios() {
    if (aCarregarEstado) {
      return [
        const Center(child: CircularProgressIndicator(color: Colors.white)),
      ];
    }

    if (erroEstado) {
      return [
        cartaoNotificacao(
          Icons.refresh,
          'Erro ao consultar formulários. '
          'Tentar novamente',
          onTap: atualizarFormularios,
        ),
      ];
    }

    if (estadosFormularios.isEmpty) {
      return [
        cartaoNotificacao(
          Icons.info_outline,
          'Não existem formulários disponíveis '
          'para esta equipa.',
        ),
      ];
    }

    return estadosFormularios.map((f) {
      final feito = preenchido(f);
      final expirado = prazoTerminado(f);
      final disponivel = permiteResposta(f);

      final atividade = f['atividade'] as Map<String, dynamic>;

      final eJogo = atividade['tipo'].toString().toLowerCase() == 'jogo';

      final tipoAtividade = eJogo ? 'Jogo' : 'Treino';

      final tipoFormulario = f['tipo_formulario'] == 'Pre' ? 'Pré' : 'Pós';

      final nomeFormulario = 'Formulário $tipoFormulario-$tipoAtividade';

      final adversario = atividade['adversario']?.toString();

      final nomeAtividade = eJogo && adversario != null
          ? 'Jogo — $adversario'
          : tipoAtividade;

      String titulo;
      String estado;
      IconData icone;
      Color corIcone;

      if (feito) {
        titulo = '$nomeFormulario preenchido';
        estado = 'Resposta registada';
        icone = Icons.check_circle;
        corIcone = const Color(0xFF81C784);
      } else if (expirado) {
        titulo = nomeFormulario;
        estado = 'Prazo de resposta terminado';
        icone = Icons.event_busy;
        corIcone = Colors.orangeAccent;
      } else if (disponivel) {
        titulo = 'Preencher $nomeFormulario';
        estado = 'Pendente';
        icone = Icons.assignment_outlined;
        corIcone = Colors.white;
      } else {
        titulo = nomeFormulario;

        estado = tipoFormulario == 'Pós'
            ? 'A aguardar a conclusão da atividade'
            : 'Formulário indisponível';

        icone = Icons.lock_outline;
        corIcone = Colors.white54;
      }

      final dataAtividade = formatarDataFormulario(atividade['data_inicio']);

      final prazo = formatarDataFormulario(f['data_limite']);

      return cartaoNotificacao(
        icone,

        '$titulo\n'
        '$nomeAtividade\n'
        '$dataAtividade — ${atividade['local']}\n'
        'Prazo: $prazo\n'
        '$estado',

        corIcone: corIcone,

        onTap: disponivel ? () => abrirFormulario(f) : null,
      );
    }).toList();
  }

  // ==========================================
  // CARTÕES DE ESTATÍSTICAS
  // ==========================================

  Widget cartaoEstatistica(String valor, String descricao) {
    return Expanded(
      child: Container(
        height: 108,

        padding: const EdgeInsets.all(8),

        decoration: BoxDecoration(
          color: cartao,
          borderRadius: BorderRadius.circular(14),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Text(
              valor,

              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              descricao,

              textAlign: TextAlign.center,

              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // CARTÕES DE NOTIFICAÇÕES
  // ==========================================

  Widget cartaoNotificacao(
    IconData icone,
    String mensagem, {
    VoidCallback? onTap,
    Color corIcone = Colors.white,
  }) {
    return InkWell(
      onTap: onTap,

      borderRadius: BorderRadius.circular(14),

      child: Container(
        width: double.infinity,

        margin: const EdgeInsets.only(bottom: 10),

        padding: const EdgeInsets.all(15),

        decoration: BoxDecoration(
          color: cartao,
          borderRadius: BorderRadius.circular(14),
        ),

        child: Row(
          children: [
            Icon(icone, color: corIcone, size: 23),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                mensagem,

                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),

            if (onTap != null)
              const Icon(Icons.chevron_right, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // PÁGINA INICIAL
  // ==========================================

  Widget paginaInicio() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // LOGÓTIPO
          Center(
            child: Image.asset(
              'assets/imagens/logoBranco.png',
              width: 230,
              height: 70,
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(height: 25),

          // SAUDAÇÃO
          const Text(
            'Atleta',
            style: TextStyle(color: Colors.white70, fontSize: 17),
          ),

          const SizedBox(height: 5),

          Text(
            'Olá, ${widget.nomeAtleta.trim().split(RegExp(r'\s+')).first}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 25),

          // ESTATÍSTICAS
          Row(
            children: [
              cartaoEstatistica(
                valorResumo(
                  assiduidadeInicio?['percentagem'],
                  percentagem: true,
                ),
                'Presenças',
              ),

              const SizedBox(width: 10),

              cartaoEstatistica(
                valorResumo(estatisticasInicio?['golos']),
                'Golos',
              ),

              const SizedBox(width: 10),

              cartaoEstatistica(
                valorResumo(estatisticasInicio?['jogos']),
                'Jogos\nEsta época',
              ),
            ],
          ),

          const SizedBox(height: 30),

          if (erroResumo)
            TextButton(
              onPressed: atualizarInicio,
              child: const Text(
                'Erro nas estatísticas. Tentar novamente',
                style: TextStyle(color: Colors.white70),
              ),
            ),

          // PRÓXIMO EVENTO
          const Text(
            'Próximo Evento',

            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(
              color: cartao,
              borderRadius: BorderRadius.circular(16),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    Text(
                      'Atividade da equipa',

                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      proximoEvento != null && !aCarregarEvento && !erroEvento
                          ? 'Em breve'
                          : '—',

                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Text(
                  tituloProximoEvento,

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      color: Colors.white70,
                      size: 19,
                    ),

                    const SizedBox(width: 9),

                    Expanded(
                      child: Text(
                        detalhesProximoEvento,

                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ),
                  ],
                ),
                if (erroEvento)
                  TextButton(
                    onPressed: atualizarInicio,
                    child: const Text(
                      'Tentar novamente',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            paginaSelecionada = 2;
                          });
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: vermelho,
                          foregroundColor: Colors.white,
                        ),

                        child: const Text('Ver detalhes'),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          await Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (context) => const LerQrCodeScreen(),
                            ),
                          );
                          if (mounted) await atualizarInicio();
                        },

                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,

                          side: const BorderSide(color: Colors.white70),
                        ),

                        child: const Text('Ler QR Code'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          ...construirAvisos(),

          const SizedBox(height: 30),

          // NOTIFICAÇÕES
          const Text(
            'Notificações',

            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          ...notificacoesFormularios(),
        ],
      ),
    );
  }

  // ==========================================
  // PÁGINA TEMPORÁRIA
  // ==========================================

  Widget paginaTemporaria(String titulo, IconData icone) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(icone, color: Colors.white, size: 75),

            const SizedBox(height: 20),

            Text(
              titulo,

              style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Página em desenvolvimento',

              style: TextStyle(color: Colors.white70, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // CARREGAMENTO DOS DADOS DA ATLETA
  // ==========================================

  Widget estadoCarregamentoAtleta() {
    if (aCarregarAtleta) {
      return const Center(child: CircularProgressIndicator(color: vermelho));
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            const Icon(Icons.error_outline, color: Colors.white70, size: 50),

            const SizedBox(height: 16),

            Text(
              erroAtleta ??
                  'Não foi possível carregar '
                      'os dados da atleta.',

              textAlign: TextAlign.center,

              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: carregarAtletaAutenticada,

              icon: const Icon(Icons.refresh),

              label: const Text('Tentar novamente'),

              style: ElevatedButton.styleFrom(
                backgroundColor: vermelho,
                foregroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 10),

            // Permitir terminar sessão mesmo quando
            // não é possível carregar o perfil
            TextButton(
              onPressed: () {
                SessaoService.terminarSessao();

                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
              },

              child: const Text(
                'Terminar sessão',

                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // NAVEGAÇÃO ENTRE PÁGINAS
  // ==========================================

  Widget construirPagina() {
    switch (paginaSelecionada) {
      // INÍCIO
      case 0:
        return paginaInicio();

      // EQUIPA
      case 1:
        return const AtletaEquipaScreen();

      // CALENDÁRIO
      case 2:
        return CalendarioScreen(
          jogoController: jogoController,

          acontecimentoController: acontecimentoController,

          modoAtleta: true,
        );

      // ESTATÍSTICAS INDIVIDUAIS
      case 3:
        if (aCarregarAtleta || atletaAutenticada == null) {
          return estadoCarregamentoAtleta();
        }

        return EstatisticasAtletaScreen(
          atleta: atletaAutenticada!,

          jogoController: jogoController,

          acontecimentoController: acontecimentoController,

          modoAtleta: true,
        );

      // PERFIL INDIVIDUAL
      case 4:
        if (aCarregarAtleta || atletaAutenticada == null) {
          return estadoCarregamentoAtleta();
        }

        return PerfilAtletaScreen(atleta: atletaAutenticada!);

      default:
        return paginaInicio();
    }
  }

  // ==========================================
  // CONSTRUÇÃO DO ECRÃ PRINCIPAL
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,

      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/imagens/FundoApp.png'),

            fit: BoxFit.cover,
          ),
        ),

        child: SafeArea(child: construirPagina()),
      ),

      bottomNavigationBar: BottomNavigationWidget(
        currentIndex: paginaSelecionada,

        onTap: (index) {
          setState(() {
            paginaSelecionada = index;
          });

          if (index == 0) {
            atualizarInicio();
          }
        },
      ),
    );
  }
}
