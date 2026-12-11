import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'sessao_service.dart';

class AvisosService {
  static String get baseUrl => '${ApiConfig.baseUrl}/avisos';

  // ==========================================
  // CONSULTAR AVISOS DA EQUIPA
  // ==========================================

  static Future<List<Map<String, dynamic>>> obterAvisosEquipa(
    int idEquipa,
  ) async {
    final resposta = await http
        .get(
          Uri.parse('$baseUrl/equipa/$idEquipa'),
          headers: SessaoService.headers,
        )
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes)) as List;

      return dados.map((aviso) => Map<String, dynamic>.from(aviso)).toList();
    }

    throw Exception(obterMensagemErro(resposta));
  }

  // ==========================================
  // PUBLICAR AVISO
  // ==========================================

  static Future<void> criarAviso({
    required int idEquipa,
    required String titulo,
    required String mensagem,
    bool fixado = false,
  }) async {
    final resposta = await http
        .post(
          Uri.parse('$baseUrl/equipa/$idEquipa'),
          headers: SessaoService.headers,
          body: jsonEncode({
            'titulo': titulo.trim(),
            'mensagem': mensagem.trim(),
            'fixado': fixado ? 'S' : 'N',
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode != 201) {
      throw Exception(obterMensagemErro(resposta));
    }
  }

  // ==========================================
  // EDITAR AVISO
  // ==========================================

  static Future<void> editarAviso({
    required int idAviso,
    required String titulo,
    required String mensagem,
    required bool fixado,
  }) async {
    final resposta = await http
        .put(
          Uri.parse('$baseUrl/$idAviso'),
          headers: SessaoService.headers,
          body: jsonEncode({
            'titulo': titulo.trim(),
            'mensagem': mensagem.trim(),
            'fixado': fixado ? 'S' : 'N',
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode != 200) {
      throw Exception(obterMensagemErro(resposta));
    }
  }

  // ==========================================
  // ELIMINAR AVISO
  // ==========================================

  static Future<void> eliminarAviso(int idAviso) async {
    final resposta = await http
        .delete(Uri.parse('$baseUrl/$idAviso'), headers: SessaoService.headers)
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode != 200) {
      throw Exception(obterMensagemErro(resposta));
    }
  }

  // ==========================================
  // TRATAMENTO DE ERROS
  // ==========================================

  static String obterMensagemErro(http.Response resposta) {
    if (resposta.statusCode == 401) {
      return 'Sessão expirada. Inicia sessão novamente.';
    }

    if (resposta.statusCode == 403) {
      return 'Não tens autorização para realizar esta operação.';
    }

    try {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is Map && dados['mensagem'] is String) {
        return dados['mensagem'] as String;
      }
    } catch (_) {
      // Utilizar mensagem genérica.
    }

    return 'Não foi possível realizar a operação.';
  }
}
