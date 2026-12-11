import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

import 'sessao_service.dart';

class PresencasService {
  static const String baseUrl = '${ApiConfig.baseUrl}/presencas';

  // ==========================================
  // CONSULTAR QR CODE DA ATIVIDADE
  // ==========================================

  static Future<Map<String, dynamic>> obterQRCode(int idAtividade) async {
    if (idAtividade <= 0) {
      throw Exception('ID da atividade inválido.');
    }

    final resposta = await http
        .get(
          Uri.parse('$baseUrl/qrcode/$idAtividade'),
          headers: SessaoService.headers,
        )
        .timeout(const Duration(seconds: 10));

    final dados = interpretarResposta(resposta);

    if (resposta.statusCode == 200) {
      return dados;
    }

    throw Exception(dados['mensagem'] ?? 'Erro ao consultar o QR Code.');
  }

  // ==========================================
  // REGISTAR PRESENÇA ATRAVÉS DO QR CODE
  // ==========================================

  static Future<Map<String, dynamic>> registarPresenca(String codigoQR) async {
    final codigo = codigoQR.trim();

    if (!RegExp(r'^[a-fA-F0-9]{12}$').hasMatch(codigo)) {
      throw Exception('Código QR inválido.');
    }

    final resposta = await http
        .post(
          Uri.parse('$baseUrl/registar'),
          headers: SessaoService.headers,
          body: jsonEncode({'codigoQR': codigo}),
        )
        .timeout(const Duration(seconds: 10));

    final dados = interpretarResposta(resposta);

    if (resposta.statusCode == 201) {
      return dados;
    }

    throw Exception(dados['mensagem'] ?? 'Erro ao registar presença.');
  }

  // ==========================================
  // CONSULTAR PRESENÇAS DE UMA ATIVIDADE
  // ==========================================

  static Future<Map<String, dynamic>> obterPresencasAtividade(
    int idAtividade,
  ) async {
    if (idAtividade <= 0) {
      throw Exception('ID da atividade inválido.');
    }

    final resposta = await http
        .get(
          Uri.parse('$baseUrl/atividade/$idAtividade'),
          headers: SessaoService.headers,
        )
        .timeout(const Duration(seconds: 10));

    final dados = interpretarResposta(resposta);

    if (resposta.statusCode == 200) {
      if (dados['atividade'] is! Map<String, dynamic> ||
          dados['resumo'] is! Map<String, dynamic> ||
          dados['atletas'] is! List) {
        throw Exception('Formato dos dados de presenças inválido.');
      }

      return dados;
    }

    throw Exception(dados['mensagem'] ?? 'Erro ao consultar as presenças.');
  }

  // ==========================================
  // REGISTAR OU CORRIGIR PRESENÇA MANUALMENTE
  // ==========================================

  static Future<Map<String, dynamic>> registarPresencaManual({
    required int idAtividade,
    required int idAtleta,
    required int idEstadoPresenca,
    String? justificacao,
  }) async {
    // Validar identificadores
    if (idAtividade <= 0 || idAtleta <= 0) {
      throw Exception('ID da atividade ou da atleta inválido.');
    }

    // Validar estado da presença
    if (![1, 2, 3].contains(idEstadoPresenca)) {
      throw Exception('Estado de presença inválido.');
    }

    // Preparar justificação
    String? textoJustificacao = justificacao?.trim();

    if (textoJustificacao?.isEmpty == true) {
      textoJustificacao = null;
    }

    // Uma presença não necessita de justificação
    if (idEstadoPresenca == 1) {
      textoJustificacao = null;
    }

    // Validar comprimento da justificação
    if (textoJustificacao != null && textoJustificacao.length > 255) {
      throw Exception(
        'A justificação não pode ultrapassar '
        '255 caracteres.',
      );
    }

    // Exigir justificação para faltas justificadas
    if (idEstadoPresenca == 3 && textoJustificacao == null) {
      throw Exception('É obrigatório indicar uma justificação.');
    }

    // Enviar pedido ao servidor
    final resposta = await http
        .put(
          Uri.parse(
            '$baseUrl/atividade/$idAtividade'
            '/atleta/$idAtleta',
          ),
          headers: SessaoService.headers,
          body: jsonEncode({
            'id_estado_presenca': idEstadoPresenca,
            'justificacao': textoJustificacao,
          }),
        )
        .timeout(const Duration(seconds: 10));

    final dados = interpretarResposta(resposta);

    if (resposta.statusCode == 200) {
      return dados;
    }

    throw Exception(dados['mensagem'] ?? 'Erro ao guardar a presença.');
  }

  // ==========================================
  // INTERPRETAR RESPOSTA DO SERVIDOR
  // ==========================================

  static Map<String, dynamic> interpretarResposta(http.Response resposta) {
    if (resposta.statusCode == 401) {
      throw Exception(
        'Sessão inválida ou expirada. '
        'Inicia sessão novamente.',
      );
    }

    final dynamic dados;

    try {
      dados = jsonDecode(utf8.decode(resposta.bodyBytes));
    } on FormatException {
      throw Exception('Resposta inválida do servidor.');
    }

    if (dados is! Map<String, dynamic>) {
      throw Exception('Formato da resposta inválido.');
    }

    return dados;
  }
}
