import 'package:flutter/material.dart';

import '../services/formularios_service.dart';

class AnaliseColetivaScreen extends StatefulWidget {
  final int idAtividade;
  final String tipoFormulario;

  const AnaliseColetivaScreen({
    super.key,
    required this.idAtividade,
    required this.tipoFormulario,
  });

  @override
  State<AnaliseColetivaScreen> createState() => _AnaliseColetivaScreenState();
}

class _AnaliseColetivaScreenState extends State<AnaliseColetivaScreen> {
  static const Color vermelho = Color(0xFFE50922);
  static const Color cartaoCor = Color(0xFF702126);
  static const Color fundo = Color(0xFF200607);
  static const Color fundoEscuro = Color(0xFF300B0E);

  bool aCarregar = true;

  String? erro;

  Map<String, dynamic> analise = {};

  bool get ePre => widget.tipoFormulario == 'Pre';

  @override
  void initState() {
    super.initState();
    carregarAnalise();
  }

  // ==========================================
  // CONSULTAR ANÁLISE COLETIVA NA API
  // ==========================================

  Future<void> carregarAnalise() async {
    if (!mounted) return;

    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final dados = await FormulariosService.obterAnaliseColetiva(
        idAtividade: widget.idAtividade,
        tipoFormulario: widget.tipoFormulario,
      );

      if (!mounted) return;

      setState(() {
        analise = dados;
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
  // INTERPRETAR DADOS RECEBIDOS
  // ==========================================

  Map<String, dynamic> obterMapa(dynamic valor) {
    if (valor is Map) {
      return Map<String, dynamic>.from(valor);
    }

    return {};
  }

  int obterInteiro(dynamic valor) {
    return int.tryParse(valor?.toString() ?? '') ?? 0;
  }

  double? obterDecimal(dynamic valor) {
    if (valor == null) return null;

    return double.tryParse(valor.toString());
  }

  String formatarDecimal(double valor) {
    return valor.toStringAsFixed(1).replaceAll('.', ',');
  }

  Map<String, dynamic> get resumo => obterMapa(analise['resumo']);

  Map<String, dynamic> get indicadores => obterMapa(analise['indicadores']);

  Map<String, dynamic> obterIndicador(String chave) {
    return obterMapa(indicadores[chave]);
  }

  int get totalAtletas => obterInteiro(resumo['total_atletas']);

  int get preenchidos => obterInteiro(resumo['preenchidos']);

  int get pendentes => obterInteiro(resumo['pendentes']);

  double get percentagem => obterDecimal(resumo['percentagem']) ?? 0;

  double get progresso {
    if (totalAtletas == 0) return 0;

    return (preenchidos / totalAtletas).clamp(0.0, 1.0).toDouble();
  }

  String get tituloFormulario =>
      analise['titulo']?.toString() ??
      (ePre ? 'Formulário Pré' : 'Formulário Pós');

  // ==========================================
  // CONSTRUIR CARTÃO BASE
  // ==========================================

  Widget construirCartao({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,

      decoration: BoxDecoration(
        color: cartaoCor,
        borderRadius: BorderRadius.circular(15),
      ),

      child: child,
    );
  }

  // ==========================================
  // INDICADOR DE ESTADO
  // ==========================================

  Widget construirEstado(IconData icone, Color cor, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        Icon(icone, color: cor, size: 18),

        const SizedBox(width: 6),

        Text(texto, style: const TextStyle(color: Colors.white, fontSize: 13)),
      ],
    );
  }

  // ==========================================
  // RESUMO DO PREENCHIMENTO
  // ==========================================

  Widget construirResumo() {
    return construirCartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            tituloFormulario,

            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'Taxa de preenchimento',

            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Text(
                '$preenchidos/$totalAtletas',

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                '${formatarDecimal(percentagem)}%',

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),

            child: LinearProgressIndicator(
              value: progresso,
              minHeight: 8,
              backgroundColor: Colors.white24,

              valueColor: const AlwaysStoppedAnimation<Color>(
                Colors.greenAccent,
              ),
            ),
          ),

          const SizedBox(height: 18),

          Wrap(
            spacing: 16,
            runSpacing: 10,

            children: [
              construirEstado(
                Icons.check_circle,
                Colors.greenAccent,
                '$preenchidos preenchidos',
              ),

              construirEstado(
                Icons.access_time,
                Colors.orangeAccent,
                '$pendentes pendentes',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CARTÃO COM VALOR NUMÉRICO
  // ==========================================

  Widget construirValor({
    required String titulo,
    required String valor,
    required IconData icone,
    Color cor = Colors.white,
  }) {
    return construirCartao(
      padding: const EdgeInsets.all(15),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(icone, color: cor, size: 25),

          const SizedBox(height: 12),

          Text(
            valor,

            style: TextStyle(
              color: cor,
              fontSize: 29,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            titulo,

            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PARTICIPAÇÃO PREVISTA
  // FORMULÁRIO PRÉ
  // ==========================================

  Widget construirParticipacao() {
    final participacao = obterIndicador('vaiParticipar');

    final total = obterInteiro(participacao['total_respostas']);

    final sim = obterInteiro(participacao['sim']);

    final nao = obterInteiro(participacao['nao']);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const Text(
          'Participação prevista',

          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Expanded(
              child: construirValor(
                titulo: 'Vão participar',
                valor: total == 0 ? '—' : '$sim',
                icone: Icons.check_circle_outline,
                cor: Colors.greenAccent,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: construirValor(
                titulo: 'Não vão participar',
                valor: total == 0 ? '—' : '$nao',
                icone: Icons.cancel_outlined,
                cor: Colors.orangeAccent,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Text(
          '$total respostas sobre participação',

          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  // ==========================================
  // CARTÃO DE INDICADOR MÉDIO
  // ==========================================

  Widget construirIndicadorProtegido({
    required String titulo,
    required IconData icone,
    required int total,
    required int minimoRespostas,
    required bool bloqueado,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: construirCartao(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icone, color: Colors.white70, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(
                  bloqueado ? Icons.lock_outline : Icons.remove,
                  color: bloqueado ? Colors.orangeAccent : Colors.white70,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              bloqueado
                  ? 'Respostas insuficientes para apresentar este indicador.'
                  : 'Sem respostas.',
              style: TextStyle(
                color: bloqueado ? Colors.orangeAccent : Colors.white70,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                Text(
                  total == 1 ? '1 resposta' : '$total respostas',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  'Mínimo: $minimoRespostas respostas',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget construirMedia({
    required String chave,
    required String titulo,
    required IconData icone,
  }) {
    final indicador = obterIndicador(chave);

    final media = obterDecimal(indicador['media']);

    final minimo = obterDecimal(indicador['minimo']);

    final maximo = obterDecimal(indicador['maximo']);

    final total = obterInteiro(indicador['total_respostas']);

    final minimoRespostas = obterInteiro(indicador['minimo_respostas']);

    final limite = minimoRespostas > 0 ? minimoRespostas : 5;
    final bloqueado = indicador['bloqueado'] == true || total < limite;

    if (total == 0 || bloqueado) {
      return construirIndicadorProtegido(
        titulo: titulo,
        icone: icone,
        total: total,
        minimoRespostas: limite,
        bloqueado: total > 0 && bloqueado,
      );
    }

    final temDados = total > 0 && media != null && maximo != null && maximo > 0;

    final valorProgresso = temDados
        ? (media / maximo).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      child: construirCartao(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              children: [
                Icon(icone, color: Colors.white70, size: 24),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    titulo,

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Text(
                  temDados
                      ? '${formatarDecimal(media)}/'
                            '${maximo.toStringAsFixed(0)}'
                      : '—',

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            ClipRRect(
              borderRadius: BorderRadius.circular(10),

              child: LinearProgressIndicator(
                value: valorProgresso,
                minHeight: 8,
                backgroundColor: Colors.white24,

                valueColor: const AlwaysStoppedAnimation<Color>(vermelho),
              ),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Text(
                  total == 0
                      ? 'Sem respostas'
                      : total == 1
                      ? '1 resposta'
                      : '$total respostas',

                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),

                if (minimo != null && maximo != null)
                  Text(
                    'Escala: '
                    '${minimo.toStringAsFixed(0)}'
                    '–'
                    '${maximo.toStringAsFixed(0)}',

                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // INDICADORES DO FORMULÁRIO PRÉ
  // ==========================================

  List<Widget> construirIndicadoresPre() {
    return [
      construirParticipacao(),

      const SizedBox(height: 25),

      const Text(
        'Indicadores da equipa',

        style: TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),

      const SizedBox(height: 8),

      const Text(
        'Médias das respostas submetidas.',

        style: TextStyle(color: Colors.white70, fontSize: 13),
      ),

      const SizedBox(height: 15),

      construirMedia(
        chave: 'qualidadeSono',
        titulo: 'Qualidade do sono',
        icone: Icons.bedtime_outlined,
      ),

      construirMedia(
        chave: 'nivelStress',
        titulo: 'Nível de stress',
        icone: Icons.psychology_outlined,
      ),

      construirMedia(
        chave: 'cansaco',
        titulo: 'Cansaço',
        icone: Icons.battery_alert,
      ),

      construirMedia(
        chave: 'doresMusculares',
        titulo: 'Dores musculares',
        icone: Icons.accessibility_new,
      ),

      construirMedia(
        chave: 'nivelProntidao',
        titulo: 'Nível de prontidão',
        icone: Icons.bolt,
      ),
    ];
  }

  // ==========================================
  // LESÕES REPORTADAS
  // ==========================================

  Widget construirLesoes() {
    final lesoes = obterIndicador('contraiuLesao');

    final total = obterInteiro(lesoes['total_respostas']);

    final minimoRespostas = obterInteiro(lesoes['minimo_respostas']);
    final limite = minimoRespostas > 0 ? minimoRespostas : 5;
    final bloqueado = lesoes['bloqueado'] == true || total < limite;

    if (total == 0 || bloqueado) {
      return construirIndicadorProtegido(
        titulo: 'Lesões reportadas',
        icone: Icons.medical_services_outlined,
        total: total,
        minimoRespostas: limite,
        bloqueado: total > 0 && bloqueado,
      );
    }

    final sim = obterInteiro(lesoes['sim']);

    final nao = obterInteiro(lesoes['nao']);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const Text(
          'Lesões reportadas',

          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Expanded(
              child: construirValor(
                titulo: 'Reportaram lesão',
                valor: lesoes['sim'] == null ? '—' : '$sim',
                icone: Icons.medical_services_outlined,

                cor: sim > 0 ? Colors.orangeAccent : Colors.white,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: construirValor(
                titulo: 'Não reportaram lesão',
                valor: lesoes['nao'] == null ? '—' : '$nao',
                icone: Icons.check_circle_outline,
                cor: Colors.greenAccent,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Text(
          '$total respostas sobre lesões',

          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  // ==========================================
  // INDICADORES DO FORMULÁRIO PÓS
  // ==========================================

  List<Widget> construirIndicadoresPos() {
    return [
      const Text(
        'Avaliação da atividade',

        style: TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),

      const SizedBox(height: 8),

      const Text(
        'Médias das respostas submetidas.',

        style: TextStyle(color: Colors.white70, fontSize: 13),
      ),

      const SizedBox(height: 15),

      construirMedia(
        chave: 'gostouTreino',
        titulo: 'Satisfação média',
        icone: Icons.sentiment_satisfied_alt,
      ),

      construirMedia(
        chave: 'desempenho',
        titulo: 'Desempenho médio',
        icone: Icons.trending_up,
      ),

      construirMedia(
        chave: 'percecaoEsforco',
        titulo: 'Perceção de esforço',
        icone: Icons.fitness_center,
      ),

      const SizedBox(height: 15),

      construirLesoes(),
    ];
  }

  // ==========================================
  // AVISO SOBRE O NÚMERO DE RESPOSTAS
  // ==========================================

  Widget construirAviso() {
    return construirCartao(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.info_outline, color: Colors.orangeAccent),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              preenchidos == 0
                  ? 'Ainda não existem respostas '
                        'submetidas para este formulário.'
                  : 'Existem poucas respostas. '
                        'Os resultados ainda não são '
                        'representativos de toda a equipa.',

              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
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
              onPressed: carregarAnalise,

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
        title: const Text('Análise coletiva'),

        backgroundColor: fundoEscuro,
        foregroundColor: Colors.white,

        actions: [
          IconButton(
            onPressed: aCarregar ? null : carregarAnalise,

            tooltip: 'Atualizar análise',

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
          child: aCarregar
              ? const Center(child: CircularProgressIndicator(color: vermelho))
              : erro != null
              ? construirErro()
              : RefreshIndicator(
                  color: vermelho,

                  onRefresh: carregarAnalise,

                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),

                    padding: const EdgeInsets.all(20),

                    children: [
                      construirResumo(),

                      const SizedBox(height: 20),

                      if (preenchidos < 5) ...[
                        construirAviso(),

                        const SizedBox(height: 20),
                      ],

                      if (ePre)
                        ...construirIndicadoresPre()
                      else
                        ...construirIndicadoresPos(),

                      const SizedBox(height: 25),

                      const Text(
                        'As médias são calculadas '
                        'apenas sobre as respostas '
                        'efetivamente submetidas.',

                        textAlign: TextAlign.center,

                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),

                      const SizedBox(height: 15),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
