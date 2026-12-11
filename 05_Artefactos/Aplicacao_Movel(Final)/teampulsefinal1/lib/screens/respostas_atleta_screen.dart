import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/formularios_service.dart';

class RespostasAtletaScreen extends StatefulWidget {
  final int atletaId;
  final int atividadeId;
  final String nomeAtleta;
  final String tipoFormulario;

  const RespostasAtletaScreen({
    super.key,
    required this.atletaId,
    required this.atividadeId,
    required this.nomeAtleta,
    required this.tipoFormulario,
  });

  @override
  State<RespostasAtletaScreen> createState() => _RespostasAtletaScreenState();
}

class _RespostasAtletaScreenState extends State<RespostasAtletaScreen> {
  static const Color vermelho = Color(0xFFD71932);
  static const Color fundo = Color(0xFF200607);
  static const Color cartao = Color(0xFF702126);

  List<dynamic> respostas = [];
  bool aCarregar = true;
  String? erro;
  String? tituloFormulario;

  @override
  void initState() {
    super.initState();
    carregarRespostas();
  }

  // Consultar as respostas através da API
  Future<void> carregarRespostas() async {
    if (!mounted) return;
    setState(() {
      aCarregar = true;
      erro = null;
      respostas = [];
    });

    try {
      final dados = await FormulariosService.obterRespostasAtleta(
        idAtividade: widget.atividadeId,
        idAtleta: widget.atletaId,
        tipoFormulario: widget.tipoFormulario,
      );

      final formularios = await FormulariosService.obterFormulariosAtividade(
        widget.atividadeId,
      );

      String? titulo;
      for (final f in formularios) {
        if (f['tipo_formulario'] == widget.tipoFormulario) {
          titulo = f['titulo']?.toString();
          break;
        }
      }

      if (!mounted) return;
      setState(() {
        respostas = dados;
        tituloFormulario = titulo;
        erro = dados.isEmpty ? 'Não existem respostas disponíveis.' : null;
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

  // Formatar as respostas recebidas
  String formatarResposta(Map<String, dynamic> resposta) {
    final tipo = resposta['tipo_resposta'];
    final chave = resposta['chave'];
    final numero = resposta['valor_numero'];
    final texto = resposta['valor_texto'] ?? resposta['texto'];
    final maximo = resposta['valor_maximo'];

    // Perguntas de Sim ou Não
    if (chave == 'vaiParticipar' ||
        chave == 'contraiuLesao' ||
        tipo == 'sim_nao' ||
        tipo == 'booleano' ||
        tipo == 'bool') {
      if (numero == null) return 'Sem resposta';

      return numero.toString() == '1' || numero.toString() == '1.0'
          ? 'Sim'
          : 'Não';
    }

    if (chave == 'faseCiclo') {
      final fase = numero ?? texto;
      if (fase != null) return 'Fase ${formatarNumero(fase)}';
    }

    // Respostas textuais e escolhas múltiplas
    if (texto != null && texto.toString().isNotEmpty) {
      try {
        final dados = jsonDecode(texto.toString());

        if (dados is List) {
          return dados.join(', ');
        }
      } catch (_) {
        // O texto não está em formato JSON.
      }

      return texto.toString();
    }

    // Respostas numéricas
    if (numero != null) {
      if (tipo == 'escala' && maximo != null) {
        return '${formatarNumero(numero)} / '
            '${formatarNumero(maximo)}';
      }

      return formatarNumero(numero);
    }

    return 'Sem resposta';
  }

  // Formatar os valores numéricos
  String formatarNumero(dynamic valor) {
    final numero = num.tryParse(valor.toString());

    if (numero == null) {
      return valor.toString();
    }

    if (numero == numero.roundToDouble()) {
      return numero.toInt().toString();
    }

    return numero.toString();
  }

  // Cartão individual de cada pergunta e resposta
  Widget construirResposta(Map<String, dynamic> resposta) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cartao,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            resposta['pergunta']?.toString() ?? '',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),

          const SizedBox(height: 10),

          Text(
            formatarResposta(resposta),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titulo =
        tituloFormulario ??
        (widget.tipoFormulario == 'Pre' ? 'Formulário Pré' : 'Formulário Pós');

    return Scaffold(
      backgroundColor: fundo,

      appBar: AppBar(
        backgroundColor: cartao,
        foregroundColor: Colors.white,
        title: const Text(
          'Respostas da atleta',
          style: TextStyle(fontSize: 19),
        ),
        centerTitle: true,
      ),

      // Imagem de fundo da aplicação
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
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : erro != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Colors.white70,
                          size: 42,
                        ),

                        const SizedBox(height: 16),

                        Text(
                          erro!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),

                        const SizedBox(height: 16),

                        ElevatedButton(
                          onPressed: carregarRespostas,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: vermelho,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: carregarRespostas,
                  color: vermelho,

                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),

                    padding: const EdgeInsets.all(16),

                    children: [
                      // Identificação da atleta
                      Container(
                        padding: const EdgeInsets.all(20),

                        decoration: BoxDecoration(
                          color: cartao,
                          borderRadius: BorderRadius.circular(16),
                        ),

                        child: Column(
                          children: [
                            const CircleAvatar(
                              radius: 32,
                              backgroundColor: vermelho,
                              child: Icon(
                                Icons.person,
                                size: 36,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(height: 12),

                            Text(
                              widget.nomeAtleta,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              titulo,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),

                            const SizedBox(height: 12),

                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.greenAccent,
                                  size: 20,
                                ),

                                SizedBox(width: 6),

                                Text(
                                  'Formulário preenchido',
                                  style: TextStyle(color: Colors.greenAccent),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Perguntas e respostas',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Apresentar todas as respostas
                      ...respostas.map(
                        (resposta) => construirResposta(
                          Map<String, dynamic>.from(resposta),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
