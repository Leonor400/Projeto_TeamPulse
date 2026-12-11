import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/jogo.dart';
import '../services/jogos_service.dart';

class ResultadoJogoScreen extends StatefulWidget {
  final Jogo jogo;

  const ResultadoJogoScreen({super.key, required this.jogo});

  @override
  State<ResultadoJogoScreen> createState() => _ResultadoJogoScreenState();
}

class _ResultadoJogoScreenState extends State<ResultadoJogoScreen> {
  static const Color corCartao = Color(0xFF702126);
  static const Color corVermelha = Color(0xFFE50922);

  final GlobalKey<FormState> chaveFormulario = GlobalKey<FormState>();

  final TextEditingController golosMarcadosController = TextEditingController();

  final TextEditingController golosSofridosController = TextEditingController();

  final TextEditingController minutoFimController = TextEditingController();

  bool aCarregar = true;
  bool aGuardar = false;
  bool resultadoExistente = false;

  int? idEstadoAtividade;

  String? erro;

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  @override
  void dispose() {
    golosMarcadosController.dispose();
    golosSofridosController.dispose();
    minutoFimController.dispose();

    super.dispose();
  }

  // Converter valores recebidos da API
  int? converterInt(dynamic valor) {
    if (valor == null) return null;

    return int.tryParse(valor.toString());
  }

  // Consultar o resultado anteriormente guardado
  Future<void> carregarDados() async {
    if (!mounted || aGuardar) return;

    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final dados = await JogosService.getResultadoJogo(widget.jogo.id);

      if (!mounted) return;

      final golosMarcados = converterInt(dados['golos_marcados']);

      final golosSofridos = converterInt(dados['golos_sofridos']);

      final minutoFim = converterInt(dados['minuto_fim']);

      setState(() {
        golosMarcadosController.text = golosMarcados?.toString() ?? '';

        golosSofridosController.text = golosSofridos?.toString() ?? '';

        minutoFimController.text = minutoFim?.toString() ?? '90';

        idEstadoAtividade = converterInt(dados['id_estado_atividade']);

        resultadoExistente =
            golosMarcados != null && golosSofridos != null && minutoFim != null;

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

  // Apresentar o título do jogo
  String tituloJogo() {
    if (widget.jogo.emCasa == true) {
      return 'CFB vs ${widget.jogo.adversario}';
    }

    if (widget.jogo.emCasa == false) {
      return '${widget.jogo.adversario} vs CFB';
    }

    return 'CFB — ${widget.jogo.adversario}';
  }

  // Validar os golos
  String? validarGolos(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Indica os golos.';
    }

    final numero = int.tryParse(valor.trim());

    if (numero == null || numero < 0 || numero > 2147483647) {
      return 'Valor inválido.';
    }

    return null;
  }

  // Validar a duração
  String? validarDuracao(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Indica a duração do jogo.';
    }

    final numero = int.tryParse(valor.trim());

    if (numero == null || numero < 1 || numero > 130) {
      return 'A duração deve estar entre 1 e 130 minutos.';
    }

    return null;
  }

  // Guardar ou corrigir o resultado
  Future<void> guardarResultado() async {
    if (aGuardar || aCarregar || erro != null || idEstadoAtividade == 3) {
      return;
    }

    if (!(chaveFormulario.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    final golosMarcados = int.parse(golosMarcadosController.text.trim());

    final golosSofridos = int.parse(golosSofridosController.text.trim());

    final minutoFim = int.parse(minutoFimController.text.trim());

    // Confirmar o registo do resultado
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: corCartao,

          title: Text(
            resultadoExistente ? 'Confirmar alterações' : 'Confirmar resultado',

            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          content: Text(
            'CFB $golosMarcados - $golosSofridos '
            '${widget.jogo.adversario}\n\n'
            'Duração: $minutoFim minutos.\n\n'
            'O jogo ficará no estado Realizada.',

            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),

              child: const Text(
                'Cancelar',

                style: TextStyle(color: Colors.white70),
              ),
            ),

            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),

              style: ElevatedButton.styleFrom(
                backgroundColor: corVermelha,
                foregroundColor: Colors.white,
              ),

              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmar != true || aGuardar) {
      return;
    }

    setState(() {
      aGuardar = true;
    });

    try {
      await JogosService.guardarResultadoJogo(
        idJogo: widget.jogo.id,
        golosMarcados: golosMarcados,
        golosSofridos: golosSofridos,
        minutoFim: minutoFim,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultadoExistente
                ? 'Resultado atualizado com sucesso.'
                : 'Resultado guardado com sucesso.',
          ),

          backgroundColor: Colors.green,
        ),
      );

      setState(() {
        aGuardar = false;
      });

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        aGuardar = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),

          backgroundColor: corVermelha,
        ),
      );
    }
  }

  // Título de cada secção
  Widget construirTitulo(String titulo) {
    return Text(
      titulo,

      style: const TextStyle(
        color: Colors.white,
        fontSize: 21,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // Cartão com os dados do jogo
  Widget construirCartaoJogo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: corCartao,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        children: [
          const Icon(Icons.sports_soccer, color: Colors.white, size: 38),

          const SizedBox(height: 12),

          Text(
            tituloJogo(),
            textAlign: TextAlign.center,

            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '${widget.jogo.data} | ${widget.jogo.hora}',

            style: const TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 5),

          Text(
            widget.jogo.local,
            textAlign: TextAlign.center,

            style: const TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 10),

          Text(
            widget.jogo.emCasa == true
                ? 'Jogo em casa'
                : widget.jogo.emCasa == false
                ? 'Jogo fora'
                : 'Localização não definida',

            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // Campo numérico para os golos
  Widget construirCampoGolos({
    required String equipa,
    required String descricao,
    required TextEditingController controller,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            equipa,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,

            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          TextFormField(
            controller: controller,

            enabled: !aGuardar && idEstadoAtividade != 3,

            keyboardType: TextInputType.number,

            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: Colors.white,
              fontSize: 35,
              fontWeight: FontWeight.bold,
            ),

            validator: validarGolos,

            decoration: InputDecoration(
              hintText: '0',

              hintStyle: const TextStyle(color: Colors.white38),

              filled: true,

              fillColor: const Color(0xFF300B0E),

              contentPadding: const EdgeInsets.symmetric(
                vertical: 18,
                horizontal: 8,
              ),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),

                borderSide: BorderSide.none,
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),

                borderSide: const BorderSide(color: corVermelha, width: 2),
              ),

              errorStyle: const TextStyle(color: Colors.white),

              errorMaxLines: 2,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            descricao,
            textAlign: TextAlign.center,

            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // Cartão para introduzir o resultado
  Widget construirCartaoResultado() {
    final campoCFB = construirCampoGolos(
      equipa: 'CFB',
      descricao: 'Golos marcados',
      controller: golosMarcadosController,
    );

    final campoAdversario = construirCampoGolos(
      equipa: widget.jogo.adversario,
      descricao: 'Golos sofridos',
      controller: golosSofridosController,
    );

    final bool jogoFora = widget.jogo.emCasa == false;

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: corCartao,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          jogoFora ? campoAdversario : campoCFB,

          const Padding(
            padding: EdgeInsets.only(top: 50, left: 12, right: 12),

            child: Text(
              '–',

              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          jogoFora ? campoCFB : campoAdversario,
        ],
      ),
    );
  }

  // Cartão para introduzir a duração
  Widget construirCartaoDuracao() {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: corCartao,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          TextFormField(
            controller: minutoFimController,

            enabled: !aGuardar && idEstadoAtividade != 3,

            keyboardType: TextInputType.number,

            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],

            validator: validarDuracao,

            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),

            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.timer_outlined, color: Colors.white),

              suffixText: 'minutos',

              suffixStyle: const TextStyle(color: Colors.white70, fontSize: 16),

              filled: true,

              fillColor: const Color(0xFF300B0E),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),

                borderSide: BorderSide.none,
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),

                borderSide: const BorderSide(color: corVermelha, width: 2),
              ),

              errorStyle: const TextStyle(color: Colors.white),

              errorMaxLines: 2,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Indica o minuto em que terminou o jogo, '
            'incluindo o tempo de compensação.',

            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // Cartão com o estado atual do jogo
  Widget construirCartaoEstado() {
    final bool realizado = idEstadoAtividade == 4;

    String estado;

    switch (idEstadoAtividade) {
      case 1:
        estado = 'Agendada';
        break;

      case 2:
        estado = 'Alterada';
        break;

      case 3:
        estado = 'Cancelada';
        break;

      case 4:
        estado = 'Realizada';
        break;

      default:
        estado = 'Estado desconhecido';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: corCartao,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        children: [
          Icon(
            realizado ? Icons.check_circle : Icons.info_outline,

            color: realizado ? Colors.greenAccent : Colors.white70,

            size: 32,
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  estado,

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  realizado
                      ? 'O jogo encontra-se realizado.'
                      : idEstadoAtividade == 3
                      ? 'Não é possível guardar '
                            'o resultado de um jogo cancelado.'
                      : 'Ao guardar o resultado, '
                            'o jogo ficará como realizado.',

                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Botão para guardar o resultado
  Widget construirBotaoGuardar() {
    return SizedBox(
      width: double.infinity,
      height: 50,

      child: ElevatedButton(
        onPressed: aGuardar || idEstadoAtividade == 3 ? null : guardarResultado,

        style: ElevatedButton.styleFrom(
          backgroundColor: corVermelha,
          foregroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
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
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  const Icon(Icons.save_outlined),

                  const SizedBox(width: 10),

                  Text(
                    resultadoExistente
                        ? 'Guardar Alterações'
                        : 'Guardar Resultado',

                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // Apresentar o conteúdo do ecrã
  Widget construirConteudo() {
    if (aCarregar) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              const Icon(Icons.error_outline, color: Colors.white70, size: 45),

              const SizedBox(height: 15),

              Text(
                erro!,
                textAlign: TextAlign.center,

                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: carregarDados,

                icon: const Icon(Icons.refresh),

                label: const Text('Tentar novamente'),

                style: ElevatedButton.styleFrom(
                  backgroundColor: corVermelha,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Form(
      key: chaveFormulario,

      child: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          construirCartaoJogo(),

          const SizedBox(height: 25),

          construirTitulo('Resultado do Jogo'),

          const SizedBox(height: 10),

          Text(
            resultadoExistente
                ? 'Podes corrigir o resultado '
                      'anteriormente guardado.'
                : 'Introduz o resultado final do jogo.',

            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),

          const SizedBox(height: 15),

          construirCartaoResultado(),

          const SizedBox(height: 25),

          construirTitulo('Duração do Jogo'),

          const SizedBox(height: 15),

          construirCartaoDuracao(),

          const SizedBox(height: 25),

          construirTitulo('Estado do Jogo'),

          const SizedBox(height: 15),

          construirCartaoEstado(),

          const SizedBox(height: 25),

          construirBotaoGuardar(),

          const SizedBox(height: 20),
        ],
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
          title: const Text('Resultado e Duração'),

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

          child: SafeArea(child: construirConteudo()),
        ),
      ),
    );
  }
}
