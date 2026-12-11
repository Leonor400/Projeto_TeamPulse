import 'package:flutter/foundation.dart';

class DadosFormularios {
  static final ValueNotifier<List<Map<String, dynamic>>> respostas =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  static void guardarResposta({
    required String atletaId,
    required String atividadeId,
    required String tipoFormulario,
    required Map<String, dynamic> respostasFormulario,
  }) {
    final novaResposta = <String, dynamic>{
      'atletaId': atletaId,
      'atividadeId': atividadeId,
      'tipoFormulario': tipoFormulario,
      'dataSubmissao': DateTime.now(),
      'respostas': Map<String, dynamic>.from(respostasFormulario),
    };

    final listaAtualizada = List<Map<String, dynamic>>.from(respostas.value);

    // Se a atleta já respondeu ao mesmo formulário
    // da mesma atividade, substituímos a resposta anterior.
    listaAtualizada.removeWhere(
      (resposta) =>
          resposta['atletaId'] == atletaId &&
          resposta['atividadeId'] == atividadeId &&
          resposta['tipoFormulario'] == tipoFormulario,
    );

    listaAtualizada.add(novaResposta);

    respostas.value = listaAtualizada;
  }

  static Map<String, dynamic>? obterResposta({
    required String atletaId,
    required String atividadeId,
    required String tipoFormulario,
  }) {
    for (final resposta in respostas.value) {
      if (resposta['atletaId'] == atletaId &&
          resposta['atividadeId'] == atividadeId &&
          resposta['tipoFormulario'] == tipoFormulario) {
        return resposta;
      }
    }

    return null;
  }
}
