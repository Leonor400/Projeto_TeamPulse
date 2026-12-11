import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

import 'sessao_service.dart';

class AtletasService {
  static const String baseUrl = '${ApiConfig.baseUrl}/atletas';
  static Future<void> adicionarAtleta(Map<String, dynamic> dados) async {
    final resposta = await http
        .post(
          Uri.parse(baseUrl),
          headers: SessaoService.headers,
          body: jsonEncode(dados),
        )
        .timeout(const Duration(seconds: 15));

    if (resposta.statusCode != 201) {
      final erro = jsonDecode(utf8.decode(resposta.bodyBytes));

      throw Exception(erro['mensagem'] ?? 'Erro ao adicionar atleta.');
    }
  }

  // Consultar os dados individuais de uma atleta
  static Future<Map<String, dynamic>> obterDetalhesAtleta(int atletaId) async {
    if (atletaId <= 0) {
      throw Exception('Identificador de atleta inválido.');
    }

    final resposta = await http
        .get(
          Uri.parse('$baseUrl/$atletaId/detalhes'),
          headers: SessaoService.headers,
        )
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is! Map<String, dynamic>) {
        throw const FormatException('Formato dos dados da atleta inválido.');
      }

      return dados;
    }

    if (resposta.statusCode == 401) {
      throw Exception('Sessão inválida ou expirada. Inicia sessão novamente.');
    }

    if (resposta.statusCode == 403) {
      throw Exception('Não tens autorização para consultar esta atleta.');
    }

    if (resposta.statusCode == 404) {
      throw Exception('Atleta não encontrada.');
    }

    throw Exception('Erro ao carregar atleta: ${resposta.statusCode}');
  }
}
