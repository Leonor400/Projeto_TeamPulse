import 'package:flutter/material.dart';

import '../models/jogo.dart';
import '../models/acontecimento.dart';
import '../controllers/acontecimento_controller.dart';
import '../services/jogos_service.dart';
import 'adicionar_acontecimentos_screen.dart';

class AcontecimentosJogoScreen extends StatefulWidget {
  final Jogo jogo;
  final AcontecimentoController acontecimentoController;
  final bool modoAtleta;

  const AcontecimentosJogoScreen({
    super.key,
    required this.jogo,
    required this.acontecimentoController,
    this.modoAtleta = false,
  });

  @override
  State<AcontecimentosJogoScreen> createState() =>
      _AcontecimentosJogoScreenState();
}

class _AcontecimentosJogoScreenState extends State<AcontecimentosJogoScreen> {
  static const Color corCartao = Color(0xFF702126);
  static const Color corVermelha = Color(0xFFE50922);

  List<Acontecimento> acontecimentos = [];

  bool aCarregar = true;
  bool aEliminar = false;
  String? erro;

  @override
  void initState() {
    super.initState();
    carregarAcontecimentos();
  }

  // Consultar os acontecimentos da base de dados
  Future<void> carregarAcontecimentos() async {
    if (!mounted) return;

    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final dados = await JogosService.getAcontecimentos(widget.jogo.id);

      final lista = dados.map((item) => Acontecimento.fromJson(item)).toList();

      if (!mounted) return;

      setState(() {
        acontecimentos = lista;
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

  // Adicionar um acontecimento
  Future<void> adicionarAcontecimento() async {
    if (widget.modoAtleta || aEliminar || aCarregar) {
      return;
    }

    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AdicionarAcontecimentoScreen(
          jogo: widget.jogo,
          acontecimentoController: widget.acontecimentoController,
        ),
      ),
    );

    if (!mounted) return;

    if (resultado == true) {
      await carregarAcontecimentos();
    }
  }

  // Editar um acontecimento
  Future<void> editarAcontecimento(Acontecimento acontecimento) async {
    if (widget.modoAtleta || aEliminar || aCarregar) {
      return;
    }

    if (acontecimento.idAcontecimento == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível identificar o acontecimento.'),
        ),
      );

      return;
    }

    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AdicionarAcontecimentoScreen(
          jogo: widget.jogo,

          acontecimentoController: widget.acontecimentoController,

          acontecimentoEditar: acontecimento,
        ),
      ),
    );

    if (!mounted) return;

    // Atualizar a lista depois de guardar as alterações
    if (resultado == true) {
      await carregarAcontecimentos();
    }
  }

  // Eliminar um acontecimento
  Future<void> eliminarAcontecimento(Acontecimento acontecimento) async {
    if (widget.modoAtleta || aEliminar || aCarregar) {
      return;
    }

    final id = acontecimento.idAcontecimento;

    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível identificar o acontecimento.'),
        ),
      );

      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF300B0E),

          title: const Text(
            'Eliminar acontecimento',

            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),

          content: Text(
            'Tens a certeza de que pretendes eliminar '
            'este acontecimento?\n\n'
            '${acontecimento.tipo} — '
            "${acontecimento.minuto}'\n"
            '${acontecimento.atleta}',

            style: const TextStyle(color: Colors.white70),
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

              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmar != true || aEliminar || aCarregar) {
      return;
    }

    setState(() {
      aEliminar = true;
    });

    try {
      await JogosService.eliminarAcontecimento(
        idJogo: widget.jogo.id,
        idAcontecimento: id,
      );

      if (!mounted) return;

      setState(() {
        acontecimentos.removeWhere((item) => item.idAcontecimento == id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Acontecimento eliminado com sucesso.'),

          backgroundColor: Colors.green,
        ),
      );

      await carregarAcontecimentos();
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
          aEliminar = false;
        });
      }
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

  // Ícones dos acontecimentos
  IconData iconeAcontecimento(String tipo) {
    switch (tipo) {
      case 'Golo':
        return Icons.sports_soccer;

      case 'Assistência':
        return Icons.handshake_outlined;

      case 'Cartão amarelo':
        return Icons.style_outlined;

      case 'Cartão vermelho':
        return Icons.style;

      case 'Substituição':
        return Icons.swap_horiz;

      default:
        return Icons.event_note;
    }
  }

  // Cartão de cada acontecimento
  Widget construirAcontecimento(Acontecimento acontecimento) {
    final botoesDesativados =
        aEliminar || aCarregar || acontecimento.idAcontecimento == null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: corCartao,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            iconeAcontecimento(acontecimento.tipo),
            color: Colors.white,
            size: 27,
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  acontecimento.tipo,

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  acontecimento.tipo == 'Substituição'
                      ? '${acontecimento.atleta} sai\n'
                            '${acontecimento.atletaEntra ?? ""} entra'
                      : acontecimento.atleta,

                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),

                if (acontecimento.descricao.isNotEmpty) ...[
                  const SizedBox(height: 6),

                  Text(
                    acontecimento.descricao,

                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,

            children: [
              Text(
                "${acontecimento.minuto}'",

                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),

              // Botões disponíveis apenas para o treinador
              if (!widget.modoAtleta)
                Row(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    // Botão Editar
                    IconButton(
                      onPressed: botoesDesativados
                          ? null
                          : () => editarAcontecimento(acontecimento),

                      icon: const Icon(Icons.edit_outlined, size: 22),

                      color: Colors.white70,

                      tooltip: 'Editar acontecimento',
                    ),

                    // Botão Eliminar
                    IconButton(
                      onPressed: botoesDesativados
                          ? null
                          : () => eliminarAcontecimento(acontecimento),

                      icon: const Icon(Icons.delete_outline, size: 23),

                      color: Colors.white70,

                      tooltip: 'Eliminar acontecimento',
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Apresentar o estado da consulta
  Widget construirLista() {
    if (aCarregar) {
      return const Padding(
        padding: EdgeInsets.all(35),

        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (erro != null) {
      return Container(
        padding: const EdgeInsets.all(25),

        decoration: BoxDecoration(
          color: corCartao,
          borderRadius: BorderRadius.circular(15),
        ),

        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.white70, size: 40),

            const SizedBox(height: 15),

            Text(
              erro!,
              textAlign: TextAlign.center,

              style: const TextStyle(color: Colors.white70),
            ),

            const SizedBox(height: 15),

            ElevatedButton.icon(
              onPressed: aEliminar ? null : carregarAcontecimentos,

              icon: const Icon(Icons.refresh),

              label: const Text('Tentar novamente'),

              style: ElevatedButton.styleFrom(
                backgroundColor: corVermelha,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    if (acontecimentos.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(35),

        decoration: BoxDecoration(
          color: corCartao,
          borderRadius: BorderRadius.circular(15),
        ),

        child: const Column(
          children: [
            Icon(Icons.event_note, color: Colors.white70, size: 45),

            SizedBox(height: 15),

            Text(
              'Ainda não existem acontecimentos registados.',

              textAlign: TextAlign.center,

              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      );
    }

    return Column(
      children: acontecimentos.map(construirAcontecimento).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF200607),

      appBar: AppBar(
        title: const Text('Acontecimentos do Jogo'),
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

        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              if (!aEliminar) {
                await carregarAcontecimentos();
              }
            },

            color: corVermelha,

            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),

              padding: const EdgeInsets.all(20),

              children: [
                Container(
                  padding: const EdgeInsets.all(24),

                  decoration: BoxDecoration(
                    color: corCartao,
                    borderRadius: BorderRadius.circular(18),
                  ),

                  child: Column(
                    children: [
                      const Icon(
                        Icons.sports_soccer,
                        color: Colors.white,
                        size: 38,
                      ),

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
                        widget.jogo.data,

                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Acontecimentos',

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                if (aEliminar)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 15),

                    child: LinearProgressIndicator(color: corVermelha),
                  ),

                construirLista(),

                if (!widget.modoAtleta) ...[
                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 50,

                    child: ElevatedButton.icon(
                      onPressed: aCarregar || aEliminar || erro != null
                          ? null
                          : adicionarAcontecimento,

                      icon: const Icon(Icons.add),

                      label: const Text('Adicionar Acontecimento'),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: corVermelha,
                        foregroundColor: Colors.white,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
