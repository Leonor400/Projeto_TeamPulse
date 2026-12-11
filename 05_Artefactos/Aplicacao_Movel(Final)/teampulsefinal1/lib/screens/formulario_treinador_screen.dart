import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

import '../services/sessao_service.dart';
import 'respostas_atleta_screen.dart';
import '../services/formularios_service.dart';

class FormulariosTreinadorScreen extends StatefulWidget {
  final int treinadorId;
  final int? idAtividadeInicial;
  final String tipoFormularioInicial;

  const FormulariosTreinadorScreen({
    super.key,
    required this.treinadorId,
    this.idAtividadeInicial,
    this.tipoFormularioInicial = 'Pre',
  });

  @override
  State<FormulariosTreinadorScreen> createState() =>
      _FormulariosTreinadorScreenState();
}

class _FormulariosTreinadorScreenState
    extends State<FormulariosTreinadorScreen> {
  final String api = ApiConfig.baseUrl;

  final Color corCartao = const Color(0xFF702126);
  final Color corSelecionado = const Color(0xFFD71932);

  List<Map<String, dynamic>> treinos = [];
  List<Map<String, dynamic>> atletas = [];

  String? treinoSelecionado;
  String? erro;

  // Formulário selecionado por defeito
  String tipoSelecionado = 'Pre';

  bool aCarregar = true;
  bool aCarregarAtletas = false;
  bool temPre = false;
  bool temPos = false;

  int pedidoAtual = 0;

  @override
  void initState() {
    super.initState();
    treinoSelecionado = widget.idAtividadeInicial?.toString();
    tipoSelecionado = widget.tipoFormularioInicial == 'Pos' ? 'Pos' : 'Pre';
    carregarTreinos();
  }

  // Consultar a API
  Future<List<Map<String, dynamic>>> consultarLista(String caminho) async {
    final resposta = await http
        .get(Uri.parse('$api/$caminho'), headers: SessaoService.headers)
        .timeout(const Duration(seconds: 15));

    if (resposta.statusCode != 200) {
      throw Exception('Erro HTTP ${resposta.statusCode}');
    }

    final dados = jsonDecode(utf8.decode(resposta.bodyBytes)) as List;

    return dados.map((item) => Map<String, dynamic>.from(item)).toList();
  }

  // Carregar os treinos dos Sub-19
  Future<void> carregarTreinos() async {
    if (!mounted) return;

    pedidoAtual++;

    setState(() {
      aCarregar = true;
      erro = null;
    });

    try {
      final dados = await consultarLista('atividades/equipa/2');

      final lista = dados.where((atividade) {
        final tipo = atividade['tipo'].toString().toLowerCase();
        return (tipo == 'treino' || tipo == 'jogo') &&
            atividade['id_estado_atividade'].toString() != '3';
      }).toList();

      lista.sort(
        (a, b) =>
            b['data_inicio'].toString().compareTo(a['data_inicio'].toString()),
      );

      if (!mounted) return;

      setState(() {
        treinos = lista;

        if (widget.idAtividadeInicial != null &&
            !lista.any(
              (t) => t['id'].toString() == widget.idAtividadeInicial.toString(),
            )) {
          treinoSelecionado = null;
          atletas = [];
          temPre = false;
          temPos = false;
          erro = 'A atividade selecionada não está disponível.';
          aCarregar = false;
          aCarregarAtletas = false;
          return;
        }

        // Manter o treino selecionado ao atualizar
        if (!lista.any((t) => t['id'].toString() == treinoSelecionado)) {
          treinoSelecionado = lista.isNotEmpty
              ? lista.first['id'].toString()
              : null;
        }

        atletas = [];
        temPre = false;
        temPos = false;
        aCarregar = false;
        aCarregarAtletas = false;
      });

      if (treinoSelecionado != null) {
        await carregarAtletas();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erro = 'Não foi possível carregar as atividades.';
        aCarregar = false;
        aCarregarAtletas = false;
      });
    }
  }

  // Consultar o estado dos formulários
  Future<void> carregarAtletas() async {
    final idAtividade = int.tryParse(treinoSelecionado ?? '');
    if (idAtividade == null || !mounted) return;

    final pedido = ++pedidoAtual;

    setState(() {
      aCarregarAtletas = true;
      erro = null;
      atletas = [];
      temPre = false;
      temPos = false;
    });

    try {
      final formularios = await FormulariosService.obterFormulariosAtividade(
        idAtividade,
      );

      final dados = await FormulariosService.obterEstadoFormulariosTreinador(
        idTreinador: widget.treinadorId,
        idAtividade: idAtividade,
      );

      if (!mounted || pedido != pedidoAtual) return;

      setState(() {
        atletas = dados;
        temPre = formularios.any((f) => f['tipo_formulario'] == 'Pre');
        temPos = formularios.any((f) => f['tipo_formulario'] == 'Pos');
        aCarregarAtletas = false;
      });
    } catch (e) {
      if (!mounted || pedido != pedidoAtual) return;

      setState(() {
        erro = e.toString().replaceFirst('Exception: ', '');
        aCarregarAtletas = false;
      });
    }
  }

  // Interpretar o estado recebido da API
  bool preenchido(dynamic valor) {
    return valor == true ||
        valor == 1 ||
        valor.toString() == '1' ||
        valor.toString().toLowerCase() == 'true';
  }

  // Verificar qual o formulário selecionado
  bool get formularioDisponivel => tipoSelecionado == 'Pre' ? temPre : temPos;

  String get tipoAtividadeSelecionada {
    for (final atividade in treinos) {
      if (atividade['id'].toString() == treinoSelecionado) {
        return atividade['tipo'].toString().toLowerCase() == 'jogo'
            ? 'Jogo'
            : 'Treino';
      }
    }
    return 'Treino';
  }

  String get tituloFormulario => tipoSelecionado == 'Pre'
      ? 'Formulário Pré-$tipoAtividadeSelecionada'
      : 'Formulário Pós-$tipoAtividadeSelecionada';

  String get chaveEstado =>
      tipoSelecionado == 'Pre' ? 'pre_preenchido' : 'pos_preenchido';

  // Contar formulários preenchidos
  int get totalPreenchidos =>
      atletas.where((a) => preenchido(a[chaveEstado])).length;

  // Contar formulários pendentes
  int get totalPendentes => atletas.length - totalPreenchidos;

  // Calcular a percentagem
  double get progresso =>
      atletas.isEmpty ? 0.0 : totalPreenchidos / atletas.length;

  // Formatar a data e o local do treino
  String nomeTreino(Map<String, dynamic> treino) {
    final data = DateTime.tryParse(treino['data_inicio'].toString());
    final local = treino['local'] ?? 'Local não definido';
    final eJogo = treino['tipo'].toString().toLowerCase() == 'jogo';
    final adversario = treino['adversario'] ?? 'Adversário';
    final titulo = eJogo ? 'Jogo — $adversario' : 'Treino';

    if (data == null) {
      return '$titulo — ${treino['data_inicio']} — $local';
    }

    String doisDigitos(int numero) => numero.toString().padLeft(2, '0');

    return '$titulo — ${doisDigitos(data.day)}/'
        '${doisDigitos(data.month)}/${data.year}'
        ' — ${doisDigitos(data.hour)}:'
        '${doisDigitos(data.minute)} — $local';
  }

  // Seletor de treino
  Widget seletorTreino() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: corCartao,
        borderRadius: BorderRadius.circular(15),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: treinoSelecionado,
          isExpanded: true,
          dropdownColor: corCartao,
          iconEnabledColor: Colors.white,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          items: treinos.map((treino) {
            return DropdownMenuItem<String>(
              value: treino['id'].toString(),
              child: Text(nomeTreino(treino), overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: (valor) {
            if (valor == null) return;

            setState(() {
              treinoSelecionado = valor;
            });

            carregarAtletas();
          },
        ),
      ),
    );
  }

  // Botão de seleção do tipo de formulário
  Widget botaoTipoFormulario(String titulo, String tipo) {
    final selecionado = tipoSelecionado == tipo;

    return Expanded(
      child: Material(
        color: selecionado ? corSelecionado : corCartao,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              tipoSelecionado = tipo;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            alignment: Alignment.center,
            child: Text(
              titulo,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: selecionado ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Seletor Pré-$tipoAtividadeSelecionada e Pós-$tipoAtividadeSelecionada
  Widget seletorFormulario() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF451417),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          botaoTipoFormulario('Pré-$tipoAtividadeSelecionada', 'Pre'),
          const SizedBox(width: 5),
          botaoTipoFormulario('Pós-$tipoAtividadeSelecionada', 'Pos'),
        ],
      ),
    );
  }

  // Informação sobre preenchidos e pendentes
  Widget indicador(IconData icone, Color cor, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, color: cor, size: 18),
        const SizedBox(width: 6),
        Text(texto, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }

  // Resumo do formulário selecionado
  Widget cartaoResumo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: corCartao,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tituloFormulario,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),

          const SizedBox(height: 12),

          if (!formularioDisponivel)
            const Text(
              'Formulário indisponível para esta atividade.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            )
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$totalPreenchidos/${atletas.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${(progresso * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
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
                minHeight: 7,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Colors.greenAccent,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 16,
              runSpacing: 8,
              children: [
                indicador(
                  Icons.check_circle,
                  Colors.greenAccent,
                  '$totalPreenchidos preenchidos',
                ),
                indicador(
                  Icons.access_time,
                  Colors.orangeAccent,
                  '$totalPendentes pendentes',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // Cartão individual de cada atleta
  Widget cartaoAtleta(Map<String, dynamic> atleta) {
    final concluido = preenchido(atleta[chaveEstado]);

    final int? idAtleta = int.tryParse(atleta['id_atleta'].toString());

    final int? idAtividade = int.tryParse(treinoSelecionado ?? '');

    final bool podeConsultar =
        formularioDisponivel &&
        concluido &&
        idAtleta != null &&
        idAtividade != null;

    final Color corEstado = !formularioDisponivel
        ? Colors.white38
        : concluido
        ? Colors.greenAccent
        : Colors.orangeAccent;

    final IconData iconeEstado = !formularioDisponivel
        ? Icons.remove_circle_outline
        : concluido
        ? Icons.check_circle
        : Icons.access_time;

    final String textoEstado = !formularioDisponivel
        ? 'Indisponível'
        : concluido
        ? 'Preenchido'
        : 'Por preencher';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: corCartao,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),

          // Abrir as respostas da atleta
          onTap: podeConsultar
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RespostasAtletaScreen(
                        atletaId: idAtleta!,
                        atividadeId: idAtividade!,
                        nomeAtleta: atleta['nome'].toString(),
                        tipoFormulario: tipoSelecionado,
                      ),
                    ),
                  );
                }
              : null,

          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white12,
                  child: Icon(Icons.person, color: Colors.white),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        atleta['nome'].toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Row(
                        children: [
                          Icon(iconeEstado, color: corEstado, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            textoEstado,
                            style: TextStyle(color: corEstado, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Seta apenas nos formulários preenchidos
                if (podeConsultar)
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.white,
                    size: 26,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Mensagem de erro
  Widget mensagemErro() {
    return Column(
      children: [
        const Icon(Icons.error_outline, color: Colors.white70, size: 40),

        const SizedBox(height: 12),

        Text(
          erro ?? '',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white),
        ),

        const SizedBox(height: 12),

        ElevatedButton(
          onPressed: carregarTreinos,
          style: ElevatedButton.styleFrom(
            backgroundColor: corSelecionado,
            foregroundColor: Colors.white,
          ),
          child: const Text('Tentar novamente'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF200607),

      appBar: AppBar(
        backgroundColor: corCartao,
        foregroundColor: Colors.white,
        title: const Text(
          'Formulários das atletas',
          style: TextStyle(fontSize: 19),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: aCarregar || aCarregarAtletas ? null : carregarTreinos,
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
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : RefreshIndicator(
                  onRefresh: carregarTreinos,

                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),

                    padding: const EdgeInsets.all(20),

                    children: [
                      const Text(
                        'Selecionar atividade',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      if (treinos.isNotEmpty) ...[
                        seletorTreino(),

                        const SizedBox(height: 16),

                        // Novo seletor de formulários
                        seletorFormulario(),

                        const SizedBox(height: 20),
                      ],

                      if (erro != null)
                        mensagemErro()
                      else if (treinos.isEmpty)
                        const Text(
                          'Não existem atividades disponíveis.',
                          style: TextStyle(color: Colors.white70),
                        )
                      else if (aCarregarAtletas)
                        const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      else if (atletas.isEmpty)
                        const Text(
                          'Não existem atletas disponíveis '
                          'ou não tens acesso a esta atividade.',
                          style: TextStyle(color: Colors.white70),
                        )
                      else ...[
                        // Resumo do formulário selecionado
                        cartaoResumo(),

                        const SizedBox(height: 25),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Atletas',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${atletas.length} atletas',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        ...atletas.map(cartaoAtleta),
                      ],
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
