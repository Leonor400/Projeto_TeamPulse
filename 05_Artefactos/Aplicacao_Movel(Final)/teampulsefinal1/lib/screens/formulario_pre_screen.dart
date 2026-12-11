import 'package:flutter/material.dart';

import '../services/formularios_service.dart';
import 'dados_formulario_screen.dart';

class FormularioPreScreen extends StatefulWidget {
  final String tipoAtividade;
  final String atletaId;
  final String atividadeId;

  const FormularioPreScreen({
    super.key,
    required this.tipoAtividade,
    required this.atletaId,
    required this.atividadeId,
  });

  @override
  State<FormularioPreScreen> createState() => _FormularioPreScreenState();
}

class _FormularioPreScreenState extends State<FormularioPreScreen> {
  final formKey = GlobalKey<FormState>();

  bool aGuardar = false;
  bool? vaiParticipar;
  String? motivoAusencia;
  int? qualidadeSono;
  int? nivelStress;
  int? cansaco;
  int? doresMusculares;
  int? corUrina;
  int? faseCiclo;
  int? perdaSangue;

  final Set<String> sintomasSelecionados = {};

  int? nivelProntidao;

  final comentariosController = TextEditingController();

  final List<String> sintomas = [
    'Sem sintomas',
    'Lesionada',
    'Doente',
    'Febre',
    'Dificuldades respiratórias',
    'Fraqueza',
    'Formigueiro',
    'Dor de cabeça',
    'Diarreia',
    'Prisão de ventre',
    'Pernas pesadas',
    'Dificuldade de concentração',
    'Náusea',
    'Desejo de doces',
  ];

  final motivos = [
    'Seniores',
    'Seleção',
    'Doença',
    'Lesão (Tratamento no Clube)',
    'Lesão (Não Vou)',
    'Não Convocada',
    'Outra',
  ];

  Widget cartao({required String titulo, required Widget conteudo}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF702126).withValues(alpha: 0.95),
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
          const SizedBox(height: 16),
          conteudo,
        ],
      ),
    );
  }

  Widget escala({
    required int? valor,
    required ValueChanged<int> onChanged,
    required String esquerda,
    required String direita,
  }) {
    return Column(
      children: [
        Row(
          children: List.generate(5, (index) {
            final numero = index + 1;

            return Expanded(
              child: InkWell(
                onTap: () => onChanged(numero),
                child: Column(
                  children: [
                    Text(
                      '$numero',
                      style: const TextStyle(color: Colors.white),
                    ),
                    Radio<int>(
                      value: numero,
                      groupValue: valor,
                      onChanged: (novoValor) {
                        if (novoValor != null) {
                          onChanged(novoValor);
                        }
                      },
                      activeColor: const Color(0xFFE50922),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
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

  Widget escalaUrina() {
    final cores = [
      const Color(0xFFFFFFE8),
      const Color(0xFFFFF5B0),
      const Color(0xFFFFE96B),
      const Color(0xFFFFD600),
      const Color(0xFFF5A400),
      const Color(0xFFE87500),
      const Color(0xFFD93600),
    ];

    return Row(
      children: List.generate(7, (index) {
        final selecionado = corUrina == index;

        return Expanded(
          child: InkWell(
            onTap: () {
              setState(() {
                corUrina = index;
              });
            },
            child: Column(
              children: [
                Text('$index', style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 8),
                Container(
                  height: 75,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: cores[index],
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: selecionado ? Colors.white : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
                Radio<int>(
                  value: index,
                  groupValue: corUrina,
                  activeColor: const Color(0xFFE50922),
                  onChanged: (valor) {
                    setState(() {
                      corUrina = valor;
                    });
                  },
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget escalaPerdaSangue() {
    final simbolos = [
      Icons.close,
      Icons.more_horiz,
      Icons.water_drop_outlined,
      Icons.water_drop,
      Icons.water_drop,
    ];

    return Column(
      children: [
        Row(
          children: List.generate(5, (index) {
            final selecionado = perdaSangue == index;

            return Expanded(
              child: InkWell(
                onTap: () {
                  setState(() {
                    perdaSangue = index;
                  });
                },
                child: Column(
                  children: [
                    Icon(
                      simbolos[index],
                      color: selecionado
                          ? Colors.white
                          : const Color(0xFFE50922),
                      size: index == 4 ? 38 : 30,
                    ),
                    const SizedBox(height: 10),
                    Text('$index', style: const TextStyle(color: Colors.white)),
                    Radio<int>(
                      value: index,
                      groupValue: perdaSangue,
                      activeColor: const Color(0xFFE50922),
                      onChanged: (valor) {
                        setState(() {
                          perdaSangue = valor;
                        });
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Sem Perda', style: TextStyle(color: Colors.white70)),
            Text('Abundante', style: TextStyle(color: Colors.white70)),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    comentariosController.dispose();
    super.dispose();
  }

  // ==========================================
  // GUARDAR FORMULÁRIO NA BASE DE DADOS
  // ==========================================

  Future<void> guardarFormulario() async {
    if (aGuardar) return;

    if (vaiParticipar == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Indica se vais participar.'),
          backgroundColor: Color(0xFFE50922),
        ),
      );
      return;
    }

    if (vaiParticipar == false && motivoAusencia == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleciona o motivo da ausência.'),
          backgroundColor: Color(0xFFE50922),
        ),
      );
      return;
    }

    if (vaiParticipar == true &&
        (qualidadeSono == null ||
            nivelStress == null ||
            cansaco == null ||
            doresMusculares == null ||
            corUrina == null ||
            faseCiclo == null ||
            perdaSangue == null ||
            nivelProntidao == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preenche todos os campos obrigatórios.'),
          backgroundColor: Color(0xFFE50922),
        ),
      );
      return;
    }

    final idAtleta = int.tryParse(widget.atletaId);
    final idAtividade = int.tryParse(widget.atividadeId);

    if (idAtleta == null ||
        idAtleta <= 0 ||
        idAtividade == null ||
        idAtividade <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Atleta ou atividade sem ID válido.'),
          backgroundColor: Color(0xFFE50922),
        ),
      );
      return;
    }

    // Respostas enviadas para a API.

    final respostas = <String, dynamic>{
      'vaiParticipar': vaiParticipar,

      if (vaiParticipar == false) 'motivoAusencia': motivoAusencia,

      if (vaiParticipar == true) ...{
        'qualidadeSono': qualidadeSono,
        'nivelStress': nivelStress,
        'cansaco': cansaco,
        'doresMusculares': doresMusculares,
        'corUrina': corUrina,
        'faseCiclo': faseCiclo,
        'perdaSangue': perdaSangue,
        'nivelProntidao': nivelProntidao,

        if (sintomasSelecionados.isNotEmpty)
          'sintomas': sintomasSelecionados.toList(),

        if (comentariosController.text.trim().isNotEmpty)
          'comentarios': comentariosController.text.trim(),
      },
    };

    // Cópia das respostas para manter a compatibilidade
    // temporária com os ecrãs que consultam dados locais.

    final respostasLocais = <String, dynamic>{
      'tipoAtividade': widget.tipoAtividade,
      'vaiParticipar': vaiParticipar,
      'motivoAusencia': vaiParticipar == false ? motivoAusencia : null,
      'qualidadeSono': vaiParticipar == true ? qualidadeSono : null,
      'nivelStress': vaiParticipar == true ? nivelStress : null,
      'cansaco': vaiParticipar == true ? cansaco : null,
      'doresMusculares': vaiParticipar == true ? doresMusculares : null,
      'corUrina': vaiParticipar == true ? corUrina : null,
      'faseCiclo': vaiParticipar == true ? faseCiclo : null,
      'perdaSangue': vaiParticipar == true ? perdaSangue : null,
      'sintomas': vaiParticipar == true
          ? sintomasSelecionados.toList()
          : <String>[],
      'nivelProntidao': vaiParticipar == true ? nivelProntidao : null,
      'comentarios': vaiParticipar == true
          ? comentariosController.text.trim()
          : '',
    };

    setState(() => aGuardar = true);

    try {
      // Consultar os formulários associados à atividade.

      final formularios = await FormulariosService.obterFormulariosAtividade(
        idAtividade,
      );

      final formulariosPre = formularios
          .where((formulario) => formulario['tipo_formulario'] == 'Pre')
          .toList();

      if (formulariosPre.isEmpty) {
        throw Exception(
          'O treinador ainda não disponibilizou '
          'o formulário Pré para esta atividade.',
        );
      }

      if (formulariosPre.length > 1) {
        throw Exception(
          'Existe mais do que um formulário Pré '
          'associado a esta atividade.',
        );
      }

      final idFormulario = int.tryParse(
        formulariosPre.single['id_formulario'].toString(),
      );

      if (idFormulario == null || idFormulario <= 0) {
        throw Exception('Identificador do formulário inválido.');
      }

      // Submeter as respostas através do serviço.
      // O backend identifica a atleta pelo token JWT.

      await FormulariosService.submeterRespostas(
        idFormulario: idFormulario,
        respostas: respostas,
      );
    } catch (erro) {
      if (!mounted) return;

      final mensagem = erro.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensagem),
          backgroundColor: const Color(0xFFE50922),
        ),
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
        tipoFormulario: 'Pre',
        respostasFormulario: respostasLocais,
      );
    } catch (_) {
      // Uma falha no registo local não invalida
      // a submissão já confirmada pelo servidor.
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
    final titulo = widget.tipoAtividade == 'Jogo'
        ? 'Formulário Pré-Jogo'
        : 'Formulário Pré-Treino';

    return Scaffold(
      backgroundColor: const Color(0xFF200607),
      appBar: AppBar(
        title: Text(titulo),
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
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Como te sentes hoje?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                cartao(
                  titulo: widget.tipoAtividade == 'Jogo'
                      ? 'Vens Jogar? *'
                      : 'Vens Treinar? *',
                  conteudo: Column(
                    children: [
                      RadioListTile<bool>(
                        title: const Text(
                          'Sim',
                          style: TextStyle(color: Colors.white),
                        ),
                        value: true,
                        groupValue: vaiParticipar,
                        activeColor: const Color(0xFFE50922),
                        onChanged: (valor) {
                          setState(() {
                            vaiParticipar = valor;
                            motivoAusencia = null;
                          });
                        },
                      ),

                      RadioListTile<bool>(
                        title: const Text(
                          'Não',
                          style: TextStyle(color: Colors.white),
                        ),
                        value: false,
                        groupValue: vaiParticipar,
                        activeColor: const Color(0xFFE50922),
                        onChanged: (valor) {
                          setState(() {
                            vaiParticipar = valor;
                          });
                        },
                      ),
                    ],
                  ),
                ),

                if (vaiParticipar == false)
                  cartao(
                    titulo: 'Motivo para não participar',
                    conteudo: Column(
                      children: motivos.map((motivo) {
                        return RadioListTile<String>(
                          title: Text(
                            motivo,
                            style: const TextStyle(color: Colors.white),
                          ),
                          value: motivo,
                          groupValue: motivoAusencia,
                          activeColor: const Color(0xFFE50922),
                          onChanged: (valor) {
                            setState(() {
                              motivoAusencia = valor;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),

                if (vaiParticipar == true) ...[
                  cartao(
                    titulo: 'Qualidade do Sono *',
                    conteudo: escala(
                      valor: qualidadeSono,
                      esquerda: 'Dificuldade em Dormir',
                      direita: 'Excelente',
                      onChanged: (valor) {
                        setState(() => qualidadeSono = valor);
                      },
                    ),
                  ),

                  cartao(
                    titulo: 'Nível de Stress *',
                    conteudo: escala(
                      valor: nivelStress,
                      esquerda: 'Tranquila',
                      direita: 'Muito Stressada',
                      onChanged: (valor) {
                        setState(() => nivelStress = valor);
                      },
                    ),
                  ),

                  cartao(
                    titulo: 'Cansaço *',
                    conteudo: escala(
                      valor: cansaco,
                      esquerda: 'Cheia de Energia',
                      direita: 'Muito Cansada',
                      onChanged: (valor) {
                        setState(() => cansaco = valor);
                      },
                    ),
                  ),

                  cartao(
                    titulo: 'Dores Musculares *',
                    conteudo: escala(
                      valor: doresMusculares,
                      esquerda: 'Sem Dores',
                      direita: 'Muitas Dores',
                      onChanged: (valor) {
                        setState(() => doresMusculares = valor);
                      },
                    ),
                  ),

                  cartao(
                    titulo: 'Urina *',
                    conteudo: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Seleciona a cor que mais se aproxima '
                          'da tua urina.',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 16),
                        escalaUrina(),
                      ],
                    ),
                  ),

                  cartao(
                    titulo: 'Fase do Ciclo Menstrual *',
                    conteudo: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Consulta a app FitrWoman para identificar '
                          'a fase do teu ciclo menstrual.',
                          style: TextStyle(color: Colors.white70),
                        ),

                        const SizedBox(height: 12),

                        DropdownButtonFormField<int>(
                          initialValue: faseCiclo,
                          dropdownColor: const Color(0xFF702126),
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'Selecionar fase',
                            labelStyle: TextStyle(color: Colors.white70),
                          ),
                          items: List.generate(4, (index) {
                            final fase = index + 1;

                            return DropdownMenuItem(
                              value: fase,
                              child: Text('Fase $fase'),
                            );
                          }),
                          onChanged: (valor) {
                            setState(() {
                              faseCiclo = valor;
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  cartao(
                    titulo: 'Indica se tens alguma perda de sangue *',
                    conteudo: escalaPerdaSangue(),
                  ),

                  cartao(
                    titulo: 'Sintomas',
                    conteudo: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Seleciona todos os sintomas que sentes.',
                          style: TextStyle(color: Colors.white70),
                        ),

                        const SizedBox(height: 12),

                        ...sintomas.map((sintoma) {
                          return CheckboxListTile(
                            title: Text(
                              sintoma,
                              style: const TextStyle(color: Colors.white),
                            ),
                            value: sintomasSelecionados.contains(sintoma),
                            activeColor: const Color(0xFFE50922),
                            checkColor: Colors.white,
                            controlAffinity: ListTileControlAffinity.leading,
                            onChanged: (selecionado) {
                              setState(() {
                                if (selecionado == true) {
                                  if (sintoma == 'Sem sintomas') {
                                    sintomasSelecionados.clear();
                                  } else {
                                    sintomasSelecionados.remove('Sem sintomas');
                                  }

                                  sintomasSelecionados.add(sintoma);
                                } else {
                                  sintomasSelecionados.remove(sintoma);
                                }
                              });
                            },
                          );
                        }),
                      ],
                    ),
                  ),

                  cartao(
                    titulo: 'Nível de Prontidão para o Treino/Jogo *',
                    conteudo: escala(
                      valor: nivelProntidao,
                      esquerda: 'Nada Preparada',
                      direita: 'Totalmente Preparada',
                      onChanged: (valor) {
                        setState(() => nivelProntidao = valor);
                      },
                    ),
                  ),

                  cartao(
                    titulo: 'Outros Comentários',
                    conteudo: TextFormField(
                      controller: comentariosController,
                      maxLines: 4,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Escreve aqui os teus comentários...',
                        hintStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: const Color(0xFF300B0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: aGuardar ? null : guardarFormulario,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE50922),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(aGuardar ? 'A guardar...' : 'Continuar'),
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
