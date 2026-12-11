import 'package:flutter/material.dart';

import '../models/jogo.dart';
import '../controllers/jogo_controller.dart';
import '../controllers/acontecimento_controller.dart';
import '../services/jogos_service.dart';

import 'adicionar_jogo_screen.dart';
import 'acontecimentos_jogo_screen.dart';
import 'titulares_screen.dart';

class SelecionarJogoScreen extends StatefulWidget {
  final JogoController jogoController;
  final AcontecimentoController acontecimentoController;

  const SelecionarJogoScreen({
    super.key,
    required this.jogoController,
    required this.acontecimentoController,
  });

  @override
  State<SelecionarJogoScreen> createState() => _SelecionarJogoScreenState();
}

class _SelecionarJogoScreenState extends State<SelecionarJogoScreen> {
  static const Color corCartao = Color(0xFF702126);
  static const Color corVermelha = Color(0xFFE50922);

  List<Jogo> jogos = [];
  bool aCarregar = true;
  String? erro;

  @override
  void initState() {
    super.initState();
    carregarJogos();
  }

  // Consultar os jogos da base de dados
  Future<void> carregarJogos() async {
    if (!mounted) return;

    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final dados = await JogosService.getJogos();

      if (!mounted) return;

      setState(() {
        jogos = dados.map((item) => Jogo.fromJson(item)).toList();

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

  // Abrir o formulário para adicionar um jogo
  Future<void> adicionarJogo() async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AdicionarJogoScreen(jogoController: widget.jogoController),
      ),
    );

    if (!mounted) return;

    if (guardado == true) {
      await carregarJogos();
    }
  }

  // Abrir o ecrã de alinhamento inicial
  Future<void> abrirAlinhamento(Jogo jogo) async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AlinhamentoInicialScreen(jogo: jogo),
      ),
    );

    if (!mounted) return;

    if (guardado == true) {
      await carregarJogos();
    }
  }

  // Abrir o ecrã de acontecimentos do jogo
  Future<void> abrirAcontecimentos(Jogo jogo) async {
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

    if (!mounted) return;

    await carregarJogos();
  }

  // Apresentar o nome do jogo
  String tituloJogo(Jogo jogo) {
    if (jogo.emCasa == true) {
      return 'CFB vs ${jogo.adversario}';
    }

    if (jogo.emCasa == false) {
      return '${jogo.adversario} vs CFB';
    }

    return 'CFB — ${jogo.adversario}';
  }

  // Construir uma opção do menu de gestão
  Widget construirOpcao({
    required IconData icone,
    required String titulo,
    required String descricao,
    VoidCallback? aoCarregar,
  }) {
    final disponivel = aoCarregar != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      decoration: BoxDecoration(
        color: corCartao,
        borderRadius: BorderRadius.circular(15),
      ),

      child: ListTile(
        enabled: disponivel,

        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),

        leading: Icon(
          icone,
          color: disponivel ? Colors.white : Colors.white38,
          size: 30,
        ),

        title: Text(
          titulo,
          style: TextStyle(
            color: disponivel ? Colors.white : Colors.white38,
            fontSize: 16,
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

        onTap: aoCarregar,
      ),
    );
  }

  // Abrir o menu de gestão do jogo
  Future<void> abrirMenuJogo(Jogo jogo) async {
    final opcao = await showDialog<String>(
      context: context,

      builder: (contextoDialogo) {
        return AlertDialog(
          backgroundColor: const Color(0xFF300B0E),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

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

              const SizedBox(height: 5),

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
                  // Alinhamento inicial
                  construirOpcao(
                    icone: Icons.groups_outlined,
                    titulo: 'Alinhamento Inicial',
                    descricao: 'Selecionar ou corrigir titulares',

                    aoCarregar: () {
                      Navigator.pop(contextoDialogo, 'alinhamento');
                    },
                  ),

                  // Acontecimentos do jogo
                  construirOpcao(
                    icone: Icons.event_note,
                    titulo: 'Acontecimentos do Jogo',
                    descricao: 'Adicionar, editar ou eliminar',

                    aoCarregar: () {
                      Navigator.pop(contextoDialogo, 'acontecimentos');
                    },
                  ),

                  // Resultado e duração
                  // Funcionalidade a implementar
                  construirOpcao(
                    icone: Icons.timer_outlined,
                    titulo: 'Resultado e Duração',
                    descricao: 'A implementar',
                  ),
                ],
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(contextoDialogo);
              },

              child: const Text(
                'Cancelar',

                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    // Abrir o ecrã correspondente à opção escolhida
    if (opcao == 'alinhamento') {
      await abrirAlinhamento(jogo);
    } else if (opcao == 'acontecimentos') {
      await abrirAcontecimentos(jogo);
    }
  }

  // Apresentar o conteúdo do ecrã
  Widget conteudo() {
    // Indicador de carregamento
    if (aCarregar) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    // Mensagem de erro
    if (erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Text(
                erro!,
                textAlign: TextAlign.center,

                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: carregarJogos,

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

    // Mensagem quando não existem jogos
    if (jogos.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),

          child: Text(
            'Ainda não existem jogos registados.\n'
            'É necessário adicionar um jogo antes de '
            'registar estatísticas.',

            textAlign: TextAlign.center,

            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      );
    }

    // Lista de jogos da base de dados
    return RefreshIndicator(
      onRefresh: carregarJogos,
      color: corVermelha,

      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),

        itemCount: jogos.length,

        itemBuilder: (context, index) {
          final jogo = jogos[index];

          return Card(
            color: corCartao,

            margin: const EdgeInsets.only(bottom: 12),

            child: ListTile(
              leading: const Icon(Icons.sports_soccer, color: Colors.white),

              title: Text(
                tituloJogo(jogo),

                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),

              subtitle: Text(
                '${jogo.data} | ${jogo.hora}\n'
                '${jogo.local}',

                style: const TextStyle(color: Colors.white70),
              ),

              trailing: const Icon(Icons.chevron_right, color: Colors.white),

              // Abrir o menu de gestão do jogo
              onTap: () {
                abrirMenuJogo(jogo);
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF200607),

      appBar: AppBar(
        title: const Text('Selecionar Jogo'),
        backgroundColor: const Color(0xFF800020),
        foregroundColor: Colors.white,
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: adicionarJogo,
        backgroundColor: corVermelha,
        foregroundColor: Colors.white,

        icon: const Icon(Icons.add),

        label: const Text('Adicionar Jogo'),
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
    );
  }
}
