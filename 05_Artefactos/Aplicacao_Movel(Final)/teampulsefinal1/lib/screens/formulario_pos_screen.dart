import 'package:flutter/material.dart';

import '../services/formularios_service.dart';
import 'dados_formulario_screen.dart';

class FormularioPosScreen extends StatefulWidget {
  final String tipoAtividade;
  final String atletaId;
  final String atividadeId;

  const FormularioPosScreen({
    super.key,
    required this.tipoAtividade,
    required this.atletaId,
    required this.atividadeId,
  });

  @override
  State<FormularioPosScreen> createState() => _FormularioPosScreenState();
}

class _FormularioPosScreenState extends State<FormularioPosScreen> {
  bool aGuardar = false;

  int? gostou;
  int? desempenho;
  int? esforco;
  bool? lesao;

  final justificacaoController = TextEditingController();
  final lesaoController = TextEditingController();

  static const Color vermelho = Color(0xFFE50922);
  static const Color cartaoCor = Color(0xFF702126);

  @override
  void dispose() {
    justificacaoController.dispose();
    lesaoController.dispose();
    super.dispose();
  }

  // ==========================================
  // CARTÃO DAS PERGUNTAS
  // ==========================================

  Widget cartao(String titulo, Widget conteudo) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cartaoCor.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          conteudo,
        ],
      ),
    );
  }

  // ==========================================
  // ESCALA DE AVALIAÇÃO
  // ==========================================

  Widget escala({
    required int quantidade,
    required int? valor,
    required ValueChanged<int> aoSelecionar,
    required String esquerda,
    required String direita,
  }) {
    return Column(
      children: [
        Row(
          children: List.generate(quantidade, (index) {
            final numero = index + 1;
            final selecionado = valor == numero;

            return Expanded(
              child: InkWell(
                onTap: () => setState(() => aoSelecionar(numero)),
                child: Column(
                  children: [
                    Text(
                      '$numero',
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Icon(
                      selecionado
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: selecionado ? vermelho : Colors.white70,
                      size: quantidade == 10 ? 21 : 27,
                    ),
                  ],
                ),
              ),
            );
          }),
        ),

        const SizedBox(height: 12),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                esquerda,
                style: const TextStyle(color: Colors.white70),
              ),
            ),

            const SizedBox(width: 12),

            Flexible(
              child: Text(
                direita,
                textAlign: TextAlign.end,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // CAMPO DE TEXTO
  // ==========================================

  Widget campoTexto(TextEditingController controller, String sugestao) {
    return TextField(
      controller: controller,
      maxLines: 4,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: sugestao,
        hintStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF300B0E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ==========================================
  // LEGENDA DA PERCEÇÃO DE ESFORÇO
  // ==========================================

  Widget legendaEsforco() {
    const niveis = [
      (
        cor: Color(0xFFF05252),
        faixa: '10',
        titulo: 'ATIVIDADE DE ESFORÇO MÁXIMO',
        descricao:
            'É quase impossível continuar. '
            'Completamente sem fôlego, incapaz de falar.',
      ),
      (
        cor: Color(0xFFFFB74D),
        faixa: '9',
        titulo: 'ATIVIDADE MUITO DIFÍCIL',
        descricao:
            'Muito difícil manter a intensidade. '
            'Mal consigo respirar e dizer algumas palavras.',
      ),
      (
        cor: Color(0xFFFFE15A),
        faixa: '7–8',
        titulo: 'ATIVIDADE VIGOROSA',
        descricao: 'Preciso de respirar, mas consigo construir frases.',
      ),
      (
        cor: Color(0xFF7CD04F),
        faixa: '4–6',
        titulo: 'ATIVIDADE MODERADA',
        descricao:
            'Consigo ter uma conversa curta, '
            'mas começo a sentir dificuldades.',
      ),
      (
        cor: Color(0xFF54D8DC),
        faixa: '2–3',
        titulo: 'ATIVIDADE LEVE',
        descricao:
            'Consigo respirar e manter uma conversa '
            'prolongada sem dificuldade.',
      ),
      (
        cor: Color(0xFF38B5F5),
        faixa: '1',
        titulo: 'ATIVIDADE MUITO LEVE',
        descricao: 'Quase não custou nada.',
      ),
    ];

    return Column(
      children: [
        const Text(
          '⚠️ Avalia a sensação de cansaço provocada '
          'pelo treino, não o teu empenho.',
          style: TextStyle(color: Colors.white),
        ),

        const SizedBox(height: 14),

        ...niveis.map(
          (nivel) => Container(
            width: double.infinity,
            padding: const EdgeInsets.all(9),
            color: nivel.cor,
            child: Row(
              children: [
                SizedBox(
                  width: 53,
                  child: Text(
                    nivel.faixa,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nivel.titulo,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 12,
                        ),
                      ),

                      Text(
                        nivel.descricao,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // GUARDAR FORMULÁRIO NA BASE DE DADOS
  // ==========================================

  Future<void> guardarFormulario() async {
    if (aGuardar) return;

    // Validar os campos obrigatórios.

    if (gostou == null ||
        desempenho == null ||
        justificacaoController.text.trim().isEmpty ||
        esforco == null ||
        lesao == null ||
        (lesao == true && lesaoController.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preenche todos os campos obrigatórios.'),
          backgroundColor: vermelho,
        ),
      );

      return;
    }

    // Validar os identificadores.

    final idAtleta = int.tryParse(widget.atletaId);
    final idAtividade = int.tryParse(widget.atividadeId);

    if (idAtleta == null ||
        idAtleta <= 0 ||
        idAtividade == null ||
        idAtividade <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Atleta ou atividade sem ID válido.'),
          backgroundColor: vermelho,
        ),
      );

      return;
    }

    // Preparar as respostas para a API.

    final respostas = <String, dynamic>{
      'gostouTreino': gostou,
      'desempenho': desempenho,
      'justificacaoDesempenho': justificacaoController.text.trim(),
      'percecaoEsforco': esforco,
      'contraiuLesao': lesao,

      if (lesao == true) 'descricaoLesao': lesaoController.text.trim(),
    };

    // Preparar a cópia local para manter a
    // compatibilidade com os ecrãs existentes.

    final respostasLocais = <String, dynamic>{
      'tipoAtividade': widget.tipoAtividade,
      ...respostas,
      'descricaoLesao': respostas['descricaoLesao'],
    };

    setState(() => aGuardar = true);

    try {
      // Consultar os formulários associados
      // à atividade através do serviço.

      final formularios = await FormulariosService.obterFormulariosAtividade(
        idAtividade,
      );

      // Procurar o formulário Pós.

      final formulariosPos = formularios
          .where((formulario) => formulario['tipo_formulario'] == 'Pos')
          .toList();

      if (formulariosPos.isEmpty) {
        throw Exception(
          'O treinador ainda não disponibilizou '
          'o formulário Pós para esta atividade.',
        );
      }

      if (formulariosPos.length > 1) {
        throw Exception(
          'Existe mais do que um formulário Pós '
          'associado a esta atividade.',
        );
      }

      final idFormulario = int.tryParse(
        formulariosPos.single['id_formulario'].toString(),
      );

      if (idFormulario == null || idFormulario <= 0) {
        throw Exception('Identificador do formulário inválido.');
      }

      // Submeter as respostas.
      // O backend identifica a atleta através
      // do token JWT.

      await FormulariosService.submeterRespostas(
        idFormulario: idFormulario,
        respostas: respostas,
      );
    } catch (erro) {
      if (!mounted) return;

      final mensagem = erro.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagem), backgroundColor: vermelho),
      );

      return;
    } finally {
      if (mounted) {
        setState(() => aGuardar = false);
      }
    }

    if (!mounted) return;

    // Atualizar o registo local apenas depois
    // de o servidor confirmar a submissão.

    try {
      DadosFormularios.guardarResposta(
        atletaId: widget.atletaId,
        atividadeId: widget.atividadeId,
        tipoFormulario: 'Pos',
        respostasFormulario: respostasLocais,
      );
    } catch (_) {
      // Uma falha no registo local não invalida
      // a submissão confirmada pelo servidor.
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Formulário guardado com sucesso!'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  // ==========================================
  // INTERFACE DO FORMULÁRIO
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final jogo = widget.tipoAtividade == 'Jogo';

    return Scaffold(
      backgroundColor: const Color(0xFF200607),

      appBar: AppBar(
        title: Text(jogo ? 'Formulário Pós-Jogo' : 'Formulário Pós-Treino'),
        backgroundColor: const Color(0xFF300B0E),
        foregroundColor: Colors.white,
      ),

      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/imagens/FundoApp.png'),
            fit: BoxFit.cover,
          ),
        ),

        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),

            children: [
              Text(
                jogo ? 'Como correu o jogo?' : 'Como correu o treino?',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // ================================
              // GOSTASTE DO TREINO/JOGO?
              // ================================
              cartao(
                jogo ? 'Gostaste do Jogo? *' : 'Gostaste do Treino? *',
                escala(
                  quantidade: 5,
                  valor: gostou,
                  aoSelecionar: (v) => gostou = v,
                  esquerda: 'Não Gostei',
                  direita: 'Adorei',
                ),
              ),

              // ================================
              // DESEMPENHO
              // ================================
              cartao(
                'Como foi o teu Desempenho? *',
                escala(
                  quantidade: 5,
                  valor: desempenho,
                  aoSelecionar: (v) => desempenho = v,
                  esquerda: 'Muito Mau',
                  direita: 'Excelente',
                ),
              ),

              // ================================
              // JUSTIFICAÇÃO DO DESEMPENHO
              // ================================
              cartao(
                'Justifica a nota do teu Desempenho *',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Não são aceites respostas do tipo: '
                      'correu bem, correu mal, '
                      'correu mais ou menos, etc. '
                      'É para desenvolver a resposta.',
                      style: TextStyle(color: Colors.white70),
                    ),

                    const SizedBox(height: 12),

                    campoTexto(
                      justificacaoController,
                      'Explica o que fizeste bem '
                      'e o que podes melhorar...',
                    ),
                  ],
                ),
              ),

              // ================================
              // PERCEÇÃO DE ESFORÇO
              // ================================
              cartao(
                'Perceção de Esforço *',
                Column(
                  children: [
                    legendaEsforco(),

                    const SizedBox(height: 20),

                    escala(
                      quantidade: 10,
                      valor: esforco,
                      aoSelecionar: (v) => esforco = v,
                      esquerda: 'Muito Leve',
                      direita: 'Esforço Máximo',
                    ),
                  ],
                ),
              ),

              // ================================
              // LESÃO
              // ================================
              cartao(
                'Contraíste alguma lesão? *',
                Column(
                  children: [
                    RadioListTile<bool>(
                      title: const Text(
                        'Sim',
                        style: TextStyle(color: Colors.white),
                      ),
                      value: true,
                      groupValue: lesao,
                      activeColor: vermelho,
                      onChanged: (v) {
                        setState(() => lesao = v);
                      },
                    ),

                    RadioListTile<bool>(
                      title: const Text(
                        'Não',
                        style: TextStyle(color: Colors.white),
                      ),
                      value: false,
                      groupValue: lesao,
                      activeColor: vermelho,
                      onChanged: (v) {
                        setState(() => lesao = v);
                      },
                    ),
                  ],
                ),
              ),

              // ================================
              // DESCRIÇÃO CONDICIONAL DA LESÃO
              // ================================
              if (lesao == true)
                cartao(
                  'Descreve a lesão *',
                  campoTexto(
                    lesaoController,
                    'Indica onde sentiste a lesão '
                    'e o que aconteceu...',
                  ),
                ),

              // ================================
              // BOTÃO DE SUBMISSÃO
              // ================================
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: aGuardar ? null : guardarFormulario,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: vermelho,
                    foregroundColor: Colors.white,
                  ),

                  child: Text(
                    aGuardar ? 'A guardar...' : 'Submeter formulário',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
