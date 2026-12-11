import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

import 'sessao_service.dart';

class NotificacoesService {
  static const String baseUrl = '${ApiConfig.baseUrl}/notificacoes';

  // Consultar as notificações de uma equipa
  static Future<List<Map<String, dynamic>>> obterNotificacoes(
    int idEquipa,
  ) async {
    if (idEquipa <= 0) {
      throw Exception('Identificador de equipa inválido.');
    }

    final resposta = await http
        .get(
          Uri.parse('$baseUrl/equipa/$idEquipa'),
          headers: SessaoService.headers,
        )
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is! List) {
        throw const FormatException('Formato das notificações inválido.');
      }

      return dados
          .map<Map<String, dynamic>>((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    if (resposta.statusCode == 401) {
      throw Exception('Sessão inválida ou expirada. Inicia sessão novamente.');
    }

    if (resposta.statusCode == 403) {
      throw Exception(
        'Não tens autorização para consultar estas notificações.',
      );
    }

    throw Exception('Erro ao carregar notificações: ${resposta.statusCode}');
  }
}
