import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

import '../models/atleta.dart';
import '../controllers/jogo_controller.dart';
import '../controllers/acontecimento_controller.dart';
import '../services/atletas_service.dart';
import '../services/sessao_service.dart';

class EstatisticasAtletaScreen extends StatefulWidget {
  final Atleta atleta;
  final JogoController jogoController;
  final AcontecimentoController acontecimentoController;
  final bool modoAtleta;

  const EstatisticasAtletaScreen({
    super.key,
    required this.atleta,
    required this.jogoController,
    required this.acontecimentoController,
    this.modoAtleta = false,
  });

  @override
  State<EstatisticasAtletaScreen> createState() =>
      _EstatisticasAtletaScreenState();
}

class _EstatisticasAtletaScreenState extends State<EstatisticasAtletaScreen> {
  String baseUrl = ApiConfig.baseUrl.replaceFirst(RegExp(r'/api$'), '');

  Map<String, dynamic>? detalhes;
  Map<String, dynamic>? estatisticas;
  Map<String, dynamic>? assiduidade;

  List<dynamic> historico = [];

  bool aCarregar = false;
  bool aCarregarEstatisticas = false;

  String? erroDetalhes;
  String? erroEstatisticas;

  @override
  void initState() {
    super.initState();
    _carregarDetalhes();
    _carregarEstatisticas();
  }

  // Consultar os dados pessoais da atleta
  Future<void> _carregarDetalhes() async {
    final id = widget.atleta.id;

    if (id == null) {
      setState(() {
        erroDetalhes = 'Esta atleta ainda não tem ID na base de dados.';
      });
      return;
    }

    setState(() {
      aCarregar = true;
      erroDetalhes = null;
    });

    try {
      final resultado = await AtletasService.obterDetalhesAtleta(id);

      if (!mounted) return;

      setState(() {
        detalhes = resultado;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erroDetalhes = 'Não foi possível obter os dados da atleta.';
      });

      debugPrint('Erro ao consultar atleta: $e');
    } finally {
      if (mounted) {
        setState(() => aCarregar = false);
      }
    }
  }

  // Consultar estatísticas, histórico e assiduidade
  Future<void> _carregarEstatisticas() async {
    final id = widget.atleta.id;

    if (id == null) {
      setState(() {
        erroEstatisticas = 'Esta atleta ainda não tem ID na base de dados.';
      });
      return;
    }

    setState(() {
      aCarregarEstatisticas = true;
      erroEstatisticas = null;
      estatisticas = null;
      assiduidade = null;
      historico = [];
    });

    try {
      final url = Uri.parse('$baseUrl/api/estatisticas/atleta/$id');

      final resposta = await http
          .get(url, headers: SessaoService.headers)
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;

      if (resposta.statusCode == 200) {
        final dados =
            jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;

        setState(() {
          estatisticas = Map<String, dynamic>.from(
            dados['estatisticas'] as Map,
          );

          assiduidade = Map<String, dynamic>.from(dados['assiduidade'] as Map);

          historico = List<dynamic>.from(dados['historico'] as List);
        });
      } else if (resposta.statusCode == 401) {
        setState(() {
          erroEstatisticas = 'Sessão expirada. Inicia sessão novamente.';
        });
      } else if (resposta.statusCode == 403) {
        setState(() {
          erroEstatisticas =
              'Não tens autorização para consultar estas estatísticas.';
        });
      } else if (resposta.statusCode == 404) {
        setState(() {
          erroEstatisticas = 'Atleta não encontrada.';
        });
      } else {
        setState(() {
          erroEstatisticas = 'Não foi possível consultar as estatísticas.';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erroEstatisticas = 'Não foi possível carregar as estatísticas.';
      });

      debugPrint('Erro nas estatísticas: $e');
    } finally {
      if (mounted) {
        setState(() {
          aCarregarEstatisticas = false;
        });
      }
    }
  }

  // Consultar um campo dos dados pessoais
  String _campo(String chave, String alternativa) {
    final valor = detalhes?[chave];

    return valor == null ? alternativa : valor.toString();
  }

  // Consultar um valor das estatísticas
  String _estatistica(String chave) {
    final valor = estatisticas?[chave];

    if (valor == null) return '—';

    return valor.toString();
  }

  // Converter os valores recebidos em números inteiros
  int _numero(dynamic valor) {
    return int.tryParse(valor.toString()) ?? 0;
  }

  // Formatar a data recebida da base de dados
  String _formatarData(dynamic valor) {
    if (valor == null) return 'Data indisponível';

    final data = DateTime.tryParse(valor.toString());

    if (data == null) return valor.toString();

    final dataLocal = data.toLocal();

    final dia = dataLocal.day.toString().padLeft(2, '0');

    final mes = dataLocal.month.toString().padLeft(2, '0');

    return '$dia/$mes/${dataLocal.year}';
  }

  // Decoração dos cartões
  BoxDecoration _decoracaoCartao() {
    return BoxDecoration(
      color: const Color(0xFF702126),
      borderRadius: BorderRadius.circular(15),
    );
  }

  // Cartão individual de estatística
  Widget _cartaoEstatistica(String titulo, String valor, IconData icone) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: _decoracaoCartao(),
        child: Column(
          children: [
            Icon(icone, color: Colors.white70, size: 26),

            const SizedBox(height: 10),

            Text(
              valor,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // Cartão de assiduidade aos treinos
  Widget _cartaoAssiduidade() {
    final percentagem = assiduidade?['percentagem'];

    final total = _numero(assiduidade?['total_registados']);

    final presencas = _numero(assiduidade?['presencas']);

    final ausencias = _numero(assiduidade?['ausencias']);

    final justificadas = _numero(assiduidade?['justificadas']);

    final progresso = percentagem == null
        ? 0.0
        : (_numero(percentagem) / 100).clamp(0.0, 1.0).toDouble();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _decoracaoCartao(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Presenças',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),

              Text(
                percentagem == null ? '—' : '$percentagem%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          LinearProgressIndicator(
            value: progresso,
            minHeight: 10,
            backgroundColor: const Color(0xFF40191C),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE50922)),
          ),

          const SizedBox(height: 10),

          if (assiduidade == null)
            const Text(
              'Dados de assiduidade indisponíveis.',
              style: TextStyle(color: Colors.white70),
            )
          else if (total == 0)
            const Text(
              'Ainda não existem presenças registadas.',
              style: TextStyle(color: Colors.white70),
            )
          else ...[
            Text(
              '$presencas de $total treinos com registo',
              style: const TextStyle(color: Colors.white70),
            ),

            const SizedBox(height: 15),

            Text(
              'Presenças: $presencas',
              style: const TextStyle(color: Colors.greenAccent),
            ),

            const SizedBox(height: 5),

            Text(
              'Ausências: $ausencias',
              style: const TextStyle(color: Colors.orangeAccent),
            ),

            const SizedBox(height: 5),

            Text(
              'Faltas justificadas: $justificadas',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ],
      ),
    );
  }

  // Cartão de cada jogo do histórico
  Widget _cartaoJogo(Map<String, dynamic> jogo) {
    final adversario = jogo['adversario'] ?? 'Adversário não indicado';

    final minutos = _numero(jogo['minutos_jogados']);
    final golos = _numero(jogo['golos']);
    final assistencias = _numero(jogo['assistencias']);

    return Card(
      color: const Color(0xFF702126),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.sports_soccer, color: Colors.white),

        title: Text(
          'CFB — $adversario',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatarData(jogo['data']),
                style: const TextStyle(color: Colors.white70),
              ),

              const SizedBox(height: 5),

              Text(
                'Golos: $golos | Assistências: $assistencias',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),

        trailing: Text(
          '$minutos min',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF200607),

      appBar: AppBar(
        backgroundColor: const Color(0xFF300B0E),
        foregroundColor: Colors.white,
        title: const Text('Estatísticas da Atleta'),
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
            color: const Color(0xFFE50922),

            onRefresh: () async {
              await Future.wait([_carregarDetalhes(), _carregarEstatisticas()]);
            },

            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),

              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (aCarregar || aCarregarEstatisticas)
                    const LinearProgressIndicator(color: Color(0xFFE50922)),

                  if (erroDetalhes != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              erroDetalhes!,
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ),

                          TextButton(
                            onPressed: _carregarDetalhes,
                            child: const Text('Tentar novamente'),
                          ),
                        ],
                      ),
                    ),

                  // Identificação da atleta
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: _decoracaoCartao(),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 35,
                          backgroundColor: Color(0xFF40191C),
                          child: Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _campo('nome', widget.atleta.nome),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                '#${_campo('numero_camisola', widget.atleta.numero.toString())} · ${_campo('posicao', widget.atleta.posicao)}',
                                style: const TextStyle(color: Colors.white70),
                              ),

                              const SizedBox(height: 8),

                              const Text(
                                'Disponibilidade não confirmada',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Dados pessoais
                  if (detalhes != null) ...[
                    // Título fora do cartão
                    const Text(
                      'Dados da Atleta',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: _decoracaoCartao(),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Idade: ${_campo('idade', '-')} anos',
                            style: const TextStyle(color: Colors.white70),
                          ),

                          Text(
                            'Altura: ${_campo('altura_cm', '-')} cm',
                            style: const TextStyle(color: Colors.white70),
                          ),

                          Text(
                            'Peso: ${_campo('peso_kg', '-')} kg',
                            style: const TextStyle(color: Colors.white70),
                          ),

                          Text(
                            'Equipa: ${_campo('equipa', '-')}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),
                  ],

                  // Estatísticas individuais
                  const Text(
                    'Estatísticas Individuais',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'Estatísticas dos jogos realizados dos Sub-19.',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),

                  const SizedBox(height: 12),

                  if (erroEstatisticas != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              erroEstatisticas!,
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ),

                          TextButton(
                            onPressed: _carregarEstatisticas,
                            child: const Text('Tentar novamente'),
                          ),
                        ],
                      ),
                    ),

                  // Jogos e minutos
                  Row(
                    children: [
                      _cartaoEstatistica(
                        'Jogos',
                        _estatistica('jogos'),
                        Icons.sports_soccer,
                      ),

                      const SizedBox(width: 12),

                      _cartaoEstatistica(
                        'Minutos',
                        _estatistica('minutos'),
                        Icons.timer_outlined,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Golos e assistências
                  Row(
                    children: [
                      _cartaoEstatistica(
                        'Golos',
                        _estatistica('golos'),
                        Icons.sports_score,
                      ),

                      const SizedBox(width: 12),

                      _cartaoEstatistica(
                        'Assistências',
                        _estatistica('assistencias'),
                        Icons.assistant_outlined,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Cartões amarelos e vermelhos
                  Row(
                    children: [
                      _cartaoEstatistica(
                        'Cartões amarelos',
                        _estatistica('cartoes_amarelos'),
                        Icons.square_rounded,
                      ),

                      const SizedBox(width: 12),

                      _cartaoEstatistica(
                        'Cartões vermelhos',
                        _estatistica('cartoes_vermelhos'),
                        Icons.square_rounded,
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // Assiduidade
                  const Text(
                    'Assiduidade aos Treinos',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  _cartaoAssiduidade(),

                  const SizedBox(height: 25),

                  // Histórico de jogos
                  const Text(
                    'Histórico de Jogos',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  if (historico.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: _decoracaoCartao(),

                      child: Column(
                        children: [
                          const Icon(
                            Icons.event_note_outlined,
                            color: Colors.white70,
                            size: 35,
                          ),

                          const SizedBox(height: 10),

                          Text(
                            aCarregarEstatisticas
                                ? 'A carregar jogos...'
                                : erroEstatisticas != null
                                ? 'Histórico indisponível.'
                                : 'Ainda não existem jogos registados.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    )
                  else
                    ...historico.map(
                      (jogo) => _cartaoJogo(Map<String, dynamic>.from(jogo)),
                    ),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
