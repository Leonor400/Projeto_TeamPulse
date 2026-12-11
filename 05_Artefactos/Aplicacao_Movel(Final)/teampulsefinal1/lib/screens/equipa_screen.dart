import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

import '../models/atleta.dart';
import '../controllers/equipa_controller.dart';
import '../controllers/jogo_controller.dart';
import '../controllers/acontecimento_controller.dart';
import '../widgets/atleta_card.dart';
import '../services/sessao_service.dart';

import 'estatisticas_atleta_screen.dart';
import 'adicionar_atleta_screen.dart';

class EquipasScreen extends StatefulWidget {
  final Equipacontroller equipaController;
  final JogoController jogoController;
  final AcontecimentoController acontecimentoController;

  // Distinguir a sessão do treinador da sessão da atleta
  final bool modoAtleta;

  const EquipasScreen({
    super.key,
    required this.equipaController,
    required this.jogoController,
    required this.acontecimentoController,
    this.modoAtleta = false,
  });

  @override
  State<EquipasScreen> createState() => _EquipasScreenState();
}

class _EquipasScreenState extends State<EquipasScreen> {
  static const String urlAtletas = '${ApiConfig.baseUrl}/atletas/equipa/2';

  String filtroSelecionado = 'Todos';
  bool mostrarPesquisa = false;
  String textoPesquisa = '';
  bool aCarregar = true;
  String? erro;

  List<Atleta> atletasServidor = [];

  @override
  void initState() {
    super.initState();
    carregarAtletas();
  }

  // Consultar as atletas da equipa na base de dados
  Future<void> carregarAtletas() async {
    if (!mounted) return;

    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final resposta = await http
          .get(Uri.parse(urlAtletas), headers: SessaoService.headers)
          .timeout(const Duration(seconds: 10));

      if (resposta.statusCode == 401) {
        throw Exception('Sessão expirada. Inicia sessão novamente.');
      }

      if (resposta.statusCode == 403) {
        throw Exception('Não tens permissão para consultar esta equipa.');
      }

      if (resposta.statusCode != 200) {
        throw Exception('O servidor respondeu com ${resposta.statusCode}.');
      }

      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is! List) {
        throw const FormatException('Formato de resposta inesperado.');
      }

      final lista = dados.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Registo de atleta inválido.');
        }

        return Atleta.fromMap(item);
      }).toList();

      // Ordenar pelo número da camisola
      lista.sort((a, b) {
        final numeroA = int.tryParse(a.numero.toString()) ?? 999;

        final numeroB = int.tryParse(b.numero.toString()) ?? 999;

        return numeroA.compareTo(numeroB);
      });

      if (!mounted) return;

      setState(() {
        atletasServidor = lista;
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

  // Adicionar atletas: opção exclusiva do treinador
  Future<void> adicionarAtleta() async {
    if (widget.modoAtleta) return;

    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AdicionarAtletaScreen()),
    );

    if (!mounted) return;

    // Atualizar a lista após guardar uma nova atleta
    if (resultado == true) {
      await carregarAtletas();
    }
  }

  // Consultar os dados individuais de uma atleta
  void abrirAtleta(Atleta atleta) {
    if (widget.modoAtleta) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EstatisticasAtletaScreen(
          atleta: atleta,
          jogoController: widget.jogoController,
          acontecimentoController: widget.acontecimentoController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final atletasFiltradas = atletasServidor.where((atleta) {
      final correspondePesquisa = atleta.nome.toLowerCase().contains(
        textoPesquisa.trim().toLowerCase(),
      );

      return correspondePesquisa;
    }).toList();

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
                // Logótipo e botões
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    Image.asset(
                      'assets/imagens/logoBranco.png',
                      width: 200,
                      height: 70,
                    ),

                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            setState(() {
                              mostrarPesquisa = !mostrarPesquisa;

                              textoPesquisa = '';
                            });
                          },

                          icon: Icon(
                            mostrarPesquisa ? Icons.close : Icons.search,

                            color: Colors.white,
                          ),
                        ),

                        // Apenas o treinador pode adicionar
                        if (!widget.modoAtleta)
                          IconButton(
                            onPressed: adicionarAtleta,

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

                // Pesquisa
                if (mostrarPesquisa)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 15),

                    child: TextField(
                      style: const TextStyle(color: Colors.white),

                      onChanged: (valor) {
                        setState(() {
                          textoPesquisa = valor;
                        });
                      },

                      decoration: InputDecoration(
                        hintText: widget.modoAtleta
                            ? 'Pesquisar colega...'
                            : 'Pesquisar atleta...',

                        hintStyle: const TextStyle(color: Colors.white70),

                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.white70,
                        ),

                        filled: true,

                        fillColor: const Color(0xFF702126),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),

                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 10),

                const Text(
                  'Equipa',

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  aCarregar
                      ? 'A carregar atletas...'
                      : '${atletasServidor.length} '
                            'Atletas Registadas',

                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),

                const SizedBox(height: 20),

                // Filtros
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,

                  child: Row(
                    children: [
                      _botaoFiltro(
                        'Todos',
                        atletasServidor.length,
                        ativo: true,
                      ),

                      _botaoFiltro('Disponíveis', null, ativo: false),

                      _botaoFiltro('Lesionadas', null, ativo: false),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Lista das atletas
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

                                style: const TextStyle(color: Colors.white70),
                              ),

                              const SizedBox(height: 12),

                              ElevatedButton(
                                onPressed: carregarAtletas,

                                child: const Text('Tentar novamente'),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: carregarAtletas,

                          child: atletasFiltradas.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),

                                  children: const [
                                    SizedBox(height: 120),

                                    Center(
                                      child: Text(
                                        'Nenhuma atleta encontrada.',

                                        style: TextStyle(color: Colors.white70),
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),

                                  itemCount: atletasFiltradas.length,

                                  itemBuilder: (context, index) {
                                    final atleta = atletasFiltradas[index];

                                    return AtletaCard(
                                      atleta: atleta,

                                      // A atleta não pode
                                      // abrir os dados das colegas
                                      onTap: widget.modoAtleta
                                          ? null
                                          : () => abrirAtleta(atleta),
                                    );
                                  },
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

  // Construir os botões dos filtros
  Widget _botaoFiltro(String titulo, int? quantidade, {required bool ativo}) {
    final selecionado = filtroSelecionado == titulo;

    return Padding(
      padding: const EdgeInsets.only(right: 10),

      child: ChoiceChip(
        label: Text(quantidade == null ? titulo : '$titulo ($quantidade)'),

        selected: selecionado,

        onSelected: ativo
            ? (_) {
                setState(() {
                  filtroSelecionado = titulo;
                });
              }
            : null,

        selectedColor: const Color(0xFFE50922),

        backgroundColor: const Color(0xFF30090D),

        disabledColor: const Color(0xFF30090D),

        labelStyle: TextStyle(
          color: ativo ? Colors.white : Colors.white54,

          fontSize: 14,

          fontWeight: selecionado ? FontWeight.bold : FontWeight.normal,
        ),

        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

        side: BorderSide.none,

        showCheckmark: false,
      ),
    );
  }
}
