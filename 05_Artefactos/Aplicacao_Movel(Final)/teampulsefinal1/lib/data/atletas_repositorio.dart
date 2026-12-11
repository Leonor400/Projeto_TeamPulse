import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

import '../models/atleta.dart';
import '../services/sessao_service.dart';

class AtletasRepositorio {
  // Endereço do servidor (emulador Android)
  String urlServidor = ApiConfig.baseUrl.replaceFirst(RegExp(r'/api$'), '');
  // Obter atletas da equipa Sub-19
  Future<List<Atleta>> listar() async {
    final resposta = await http
        .get(
          Uri.parse('$urlServidor/api/atletas/equipa/2'),
          headers: SessaoService.headers,
        )
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 401) {
      throw Exception('Sessão expirada. Inicia sessão novamente.');
    }

    if (resposta.statusCode == 403) {
      throw Exception('Não tens permissão para consultar esta equipa.');
    }

    if (resposta.statusCode != 200) {
      throw Exception('Erro do servidor: ${resposta.statusCode}');
    }

    final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

    if (dados is! List) {
      throw const FormatException('Formato de resposta inesperado.');
    }

    return dados.map<Atleta>((linha) {
      return Atleta.fromMap(linha);
    }).toList();
  }
}
