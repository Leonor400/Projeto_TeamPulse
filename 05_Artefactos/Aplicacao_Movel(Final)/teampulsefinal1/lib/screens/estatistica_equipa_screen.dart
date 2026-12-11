import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

import '../controllers/jogo_controller.dart';
import '../controllers/acontecimento_controller.dart';
import '../controllers/equipa_controller.dart';
import '../services/sessao_service.dart';

class EstatisticasEquipaScreen extends StatefulWidget {
  final JogoController jogoController;
  final AcontecimentoController? acontecimentoController;
  final Equipacontroller equipacontroller;

  const EstatisticasEquipaScreen({
    super.key,
    required this.jogoController,
    this.acontecimentoController,
    required this.equipacontroller,
  });

  @override
  State<EstatisticasEquipaScreen> createState() =>
      _EstatisticasEquipaScreenState();
}

class _EstatisticasEquipaScreenState extends State<EstatisticasEquipaScreen> {
  static const Color fundo = Color(0xFF200607);
  static const Color cartao = Color(0xFF752329);
  static const Color vermelho = Color(0xFFFF0033);

  static const int _idEquipa = 2;

  bool _aCarregar = false;
  String? _erro;
  Map<String, dynamic>? _dados;

  @override
  void initState() {
    super.initState();
    _atualizar();
  }

  Future<void> _atualizar() async {
    if (_aCarregar) return;

    setState(() {
      _aCarregar = true;
      _erro = null;
    });

    try {
      final resposta = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/estatisticas/equipa/$_idEquipa'),
            headers: SessaoService.headers,
          )
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;

      if (resposta.statusCode != 200) {
        _erro = switch (resposta.statusCode) {
          401 => 'A tua sessão expirou. Inicia sessão novamente.',
          403 => 'Não tens autorização para consultar esta equipa.',
          _ => 'Não foi possível carregar as estatísticas da equipa.',
        };
        return;
      }

      final dados =
          jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
      final classificacao = dados['classificacao'] as Map<String, dynamic>;
      for (final chave in ['jogos', 'vitorias', 'empates', 'derrotas']) {
        _numero(classificacao[chave]);
      }

      final marcadoras = List<Map<String, dynamic>>.from(
        dados['marcadoras'] as List,
      );
      for (final atleta in marcadoras) {
        _numero(atleta['golos']);
        _numero(atleta['assistencias']);
      }

      final resultados = List<Map<String, dynamic>>.from(
        dados['resultados'] as List,
      );
      for (final jogo in resultados) {
        _numero(jogo['golos_marcados']);
        _numero(jogo['golos_sofridos']);
      }

      _dados = {
        'classificacao': classificacao,
        'marcadoras': marcadoras,
        'resultados': resultados,
      };
    } on TimeoutException {
      _erro = 'O servidor demorou demasiado a responder.';
    } catch (_) {
      _erro = 'Não foi possível carregar as estatísticas da equipa.';
    } finally {
      if (mounted) {
        setState(() => _aCarregar = false);
      }
    }
  }

  int _numero(dynamic valor) => int.parse(valor.toString());

  String _formatarData(dynamic valor) {
    final data = DateTime.tryParse(valor?.toString() ?? '')?.toLocal();
    if (data == null) return 'Data indisponível';

    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year}';
  }

  Widget tituloSecao(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        titulo,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget numeroClassificacao(String numero, String legenda, Color cor) {
    return Expanded(
      child: Column(
        children: [
          Text(
            numero,
            style: TextStyle(
              color: cor,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            legenda,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget construirClassificacao(
    int total,
    int vitorias,
    int empates,
    int derrotas,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cartao,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CLASSIFICAÇÃO',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              numeroClassificacao('$total', 'J', Colors.white),
              numeroClassificacao('$vitorias', 'V', const Color(0xFF24D45A)),
              numeroClassificacao('$empates', 'E', const Color(0xFFFFA500)),
              numeroClassificacao('$derrotas', 'D', const Color(0xFFFF444F)),
            ],
          ),
          const SizedBox(height: 17),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 7,
              child: total == 0
                  ? Container(color: Colors.white24)
                  : Row(
                      children: [
                        if (vitorias > 0)
                          Expanded(
                            flex: vitorias,
                            child: Container(color: const Color(0xFF24D45A)),
                          ),
                        if (empates > 0)
                          Expanded(
                            flex: empates,
                            child: Container(color: const Color(0xFFFFA500)),
                          ),
                        if (derrotas > 0)
                          Expanded(
                            flex: derrotas,
                            child: Container(color: const Color(0xFFFF444F)),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget construirMarcadoras(List<Map<String, dynamic>> melhores) {
    if (melhores.isEmpty) {
      return mensagemVazia(
        'Ainda não existem golos ou assistências registados.',
      );
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cartao,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: List.generate(melhores.length, (index) {
          final atleta = melhores[index];

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: index.isEven ? cartao : const Color(0xFF682027),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: index == 0 ? vermelho : Colors.white54,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    atleta['nome']?.toString() ?? 'Atleta',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                colunaNumero('${atleta['golos']}', 'Golos'),
                const SizedBox(width: 18),
                colunaNumero('${atleta['assistencias']}', 'Ass.'),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget colunaNumero(String numero, String legenda) {
    return Column(
      children: [
        Text(
          numero,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          legenda,
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
      ],
    );
  }

  Widget mensagemVazia(String mensagem) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cartao,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Text(
        mensagem,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white70, fontSize: 13),
      ),
    );
  }

  Widget construirResultados(List<Map<String, dynamic>> recentes) {
    if (recentes.isEmpty) {
      return mensagemVazia('Ainda não existem resultados registados.');
    }

    return Column(
      children: recentes.map((jogo) {
        final marcados = _numero(jogo['golos_marcados']);
        final sofridos = _numero(jogo['golos_sofridos']);

        final vitoria = marcados > sofridos;
        final empate = marcados == sofridos;

        final letra = vitoria
            ? 'V'
            : empate
            ? 'E'
            : 'D';

        final cor = vitoria
            ? const Color(0xFF24D45A)
            : empate
            ? const Color(0xFFFFA500)
            : const Color(0xFFFF444F);

        return Container(
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: cartao,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  letra,
                  style: TextStyle(
                    color: cor,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'vs ${jogo['adversario'] ?? 'Adversário por definir'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _formatarData(jogo['data']),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$marcados-$sofridos',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dados = _dados;
    final erro = _erro;

    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        backgroundColor: fundo,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Atualizar estatísticas',
            onPressed: _aCarregar ? null : _atualizar,
            icon: const Icon(Icons.refresh),
          ),
        ],
        title: const Text(
          'Estatísticas',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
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
            onRefresh: _atualizar,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
              children: [
                const Text(
                  'Estatísticas',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Desempenho da equipa',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 22),

                if (_aCarregar)
                  const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                if (erro != null) ...[
                  mensagemVazia(erro),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: _atualizar,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Tentar novamente'),
                    ),
                  ),
                ],
                if (dados != null) ...[
                  construirClassificacao(
                    _numero(dados['classificacao']['jogos']),
                    _numero(dados['classificacao']['vitorias']),
                    _numero(dados['classificacao']['empates']),
                    _numero(dados['classificacao']['derrotas']),
                  ),
                  const SizedBox(height: 26),
                  tituloSecao('MELHORES MARCADORAS'),
                  construirMarcadoras(dados['marcadoras']),
                  const SizedBox(height: 26),
                  tituloSecao('RESULTADOS RECENTES'),
                  construirResultados(dados['resultados']),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
