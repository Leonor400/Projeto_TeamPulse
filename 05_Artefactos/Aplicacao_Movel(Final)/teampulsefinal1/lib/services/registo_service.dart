import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class RegistoService {
  static const String baseUrl =
      '${ApiConfig.baseUrl}/login';

  // Criar uma nova conta de treinador
  static Future<void> registarTreinador({
    required String nome,
    required String email,
    required String password,
    required String codigoConvite,
  }) async {
    final resposta = await http.post(
      Uri.parse('$baseUrl/registar'),

      headers: {
        'Content-Type': 'application/json',
      },

      body: jsonEncode({
        'nome': nome.trim(),
        'email': email.trim(),
        'password': password,
        'codigoConvite': codigoConvite.trim(),
        'tipo': 'treinador',
      }),
    ).timeout(const Duration(seconds: 15));

    // Verificar se a conta foi criada
    if (resposta.statusCode != 201) {
      final dados = jsonDecode(
        utf8.decode(resposta.bodyBytes),
      );

      throw Exception(
        dados['mensagem'] ?? 'Erro ao criar conta.',
      );
    }
  }
}