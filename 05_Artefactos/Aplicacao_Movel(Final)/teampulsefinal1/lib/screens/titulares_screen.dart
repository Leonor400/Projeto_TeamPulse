import 'package:flutter/material.dart';

import '../models/jogo.dart';
import '../services/jogos_service.dart';

class AlinhamentoInicialScreen extends StatefulWidget {
  final Jogo jogo;

  const AlinhamentoInicialScreen({super.key, required this.jogo});

  @override
  State<AlinhamentoInicialScreen> createState() =>
      _AlinhamentoInicialScreenState();
}

class _AlinhamentoInicialScreenState extends State<AlinhamentoInicialScreen> {
  static const Color corCartao = Color(0xFF702126);
  static const Color corVermelha = Color(0xFFE50922);

  List<Map<String, dynamic>> atletas = [];

  Set<int> titulares = {};

  bool aCarregar = true;
  bool aGuardar = false;
  bool alinhamentoExistente = false;

  String? erro;

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  // Converter o identificador da atleta
  int? converterId(dynamic valor) {
    if (valor == null) return null;

    return int.tryParse(valor.toString());
  }

  // Consultar as atletas e o alinhamento guardado
  Future<void> carregarDados() async {
    if (!mounted || aGuardar) return;

    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final dadosAtletas = await JogosService.getAtletasDoJogo(widget.jogo.id);

      final dadosAlinhamento = await JogosService.getAlinhamento(
        widget.jogo.id,
      );

      // Impedir atletas duplicadas na lista
      final Map<int, Map<String, dynamic>> atletasPorId = {};

      for (final atleta in dadosAtletas) {
        final id = converterId(atleta['id_atleta']);

        if (id != null) {
          atletasPorId[id] = atleta;
        }
      }

      final listaAtletas = atletasPorId.values.toList();

      listaAtletas.sort(
        (a, b) => a['nome'].toString().compareTo(b['nome'].toString()),
      );

      // Recuperar as titulares anteriormente guardadas
      final Set<int> titularesGuardadas = {};

      for (final atleta in dadosAlinhamento) {
        final valor = atleta['titular'];

        final bool eTitular = valor == 1 || valor == true || valor == '1';

        final id = converterId(atleta['id_atleta']);

        if (eTitular && id != null && atletasPorId.containsKey(id)) {
          titularesGuardadas.add(id);
        }
      }

      if (!mounted) return;

      setState(() {
        atletas = listaAtletas;
        titulares = titularesGuardadas;

        alinhamentoExistente = dadosAlinhamento.isNotEmpty;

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

  // Selecionar ou retirar uma titular
  void selecionarAtleta(int idAtleta, bool selecionada) {
    if (aGuardar || aCarregar) return;

    if (selecionada &&
        !titulares.contains(idAtleta) &&
        titulares.length >= 11) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Só podes selecionar até 11 titulares.'),
          backgroundColor: corVermelha,
        ),
      );

      return;
    }

    setState(() {
      if (selecionada) {
        titulares.add(idAtleta);
      } else {
        titulares.remove(idAtleta);
      }
    });
  }

  // Guardar o alinhamento na base de dados
  Future<void> guardarAlinhamento() async {
    if (aGuardar || aCarregar || erro != null) {
      return;
    }

    if (titulares.isEmpty || titulares.length > 11) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleciona entre 1 e 11 titulares.'),
          backgroundColor: corVermelha,
        ),
      );

      return;
    }

    setState(() {
      aGuardar = true;
    });

    try {
      final listaTitulares = titulares.toList()..sort();

      await JogosService.guardarAlinhamento(
        idJogo: widget.jogo.id,
        titulares: listaTitulares,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            alinhamentoExistente
                ? 'Alinhamento atualizado com sucesso.'
                : 'Alinhamento guardado com sucesso.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: corVermelha,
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
        ],
      ),
    );
  }

  // Cartão individual de cada atleta
  Widget construirAtleta(Map<String, dynamic> atleta) {
    final idAtleta = converterId(atleta['id_atleta'])!;

    final nome = atleta['nome']?.toString() ?? '';

    final numero = atleta['numero_camisola']?.toString() ?? '—';

    final selecionada = titulares.contains(idAtleta);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),

      decoration: BoxDecoration(
        color: corCartao,
        borderRadius: BorderRadius.circular(12),

        border: Border.all(
          color: selecionada ? corVermelha : Colors.transparent,
          width: 2,
        ),
      ),

      child: CheckboxListTile(
        value: selecionada,

        activeColor: corVermelha,
        checkColor: Colors.white,

        side: const BorderSide(color: Colors.white70, width: 1.5),

        controlAffinity: ListTileControlAffinity.trailing,

        secondary: CircleAvatar(
          backgroundColor: const Color(0xFF300B0E),

          child: Text(
            numero,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        title: Text(
          nome,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          selecionada ? 'Titular' : 'Não titular',

          style: const TextStyle(color: Colors.white70),
        ),

        onChanged: aGuardar
            ? null
            : (valor) {
                selecionarAtleta(idAtleta, valor ?? false);
              },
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

    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        construirCartaoJogo(),

        const SizedBox(height: 25),

        Row(
          children: [
            const Expanded(
              child: Text(
                'Selecionar Titulares',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

              decoration: BoxDecoration(
                color: corCartao,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Text(
                '${titulares.length}/11',

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Text(
          alinhamentoExistente
              ? 'Podes corrigir o alinhamento anteriormente guardado.'
              : 'Seleciona as atletas que iniciam o jogo.',

          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),

        const SizedBox(height: 18),

        if (atletas.isEmpty)
          Container(
            padding: const EdgeInsets.all(25),

            decoration: BoxDecoration(
              color: corCartao,
              borderRadius: BorderRadius.circular(15),
            ),

            child: const Text(
              'Não existem atletas inscritas na data deste jogo.',

              textAlign: TextAlign.center,

              style: TextStyle(color: Colors.white70),
            ),
          ),

        ...atletas.map(construirAtleta),

        const SizedBox(height: 15),

        // Resumo do alinhamento
        Container(
          padding: const EdgeInsets.all(18),

          decoration: BoxDecoration(
            color: corCartao,
            borderRadius: BorderRadius.circular(15),
          ),

          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,

            children: [
              Column(
                children: [
                  Text(
                    '${titulares.length}',

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Text(
                    'Titulares',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),

              Container(width: 1, height: 40, color: Colors.white24),

              Column(
                children: [
                  Text(
                    '${atletas.length - titulares.length}',

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Text(
                    'Não titulares',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        // Botão para guardar o alinhamento
        SizedBox(
          width: double.infinity,
          height: 50,

          child: ElevatedButton(
            onPressed: aGuardar || atletas.isEmpty || titulares.isEmpty
                ? null
                : guardarAlinhamento,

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
                        alinhamentoExistente
                            ? 'Guardar Alterações'
                            : 'Guardar Alinhamento',

                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !aGuardar,

      child: Scaffold(
        backgroundColor: const Color(0xFF200607),

        appBar: AppBar(
          title: const Text('Alinhamento Inicial'),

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
