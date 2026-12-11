import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'sessao_service.dart';

class AtividadesService {
  static const String baseUrl = '${ApiConfig.baseUrl}/atividades';

  // Adicionar um novo treino
  static Future<void> adicionarTreino({
    required String dataHoraInicio,
    required int idLocal,
    String? observacoes,
  }) async {
    final resposta = await http
        .post(
          Uri.parse('$baseUrl/treinos'),
          headers: {
            ...SessaoService.headers,
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'dataHoraInicio': dataHoraInicio,
            'idLocal': idLocal,
            'observacoes': observacoes,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (resposta.statusCode != 201) {
      final erro = jsonDecode(utf8.decode(resposta.bodyBytes));

      throw Exception(erro['mensagem'] ?? 'Erro ao adicionar treino.');
    }
  }
}
