import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

import 'sessao_service.dart';

class FormulariosService {
  static const String baseUrl = '${ApiConfig.baseUrl}/formularios';

  static const Duration tempoLimite = Duration(seconds: 10);

  // ==========================================
  // CONSULTAR FORMULÁRIOS DE UMA ATIVIDADE
  // ==========================================

  static Future<List<Map<String, dynamic>>> obterFormulariosAtividade(
    int idAtividade,
  ) async {
    validarId(idAtividade);

    final resposta = await http
        .get(
          Uri.parse('$baseUrl/atividade/$idAtividade'),
          headers: SessaoService.headers,
        )
        .timeout(tempoLimite);

    return interpretarLista(resposta);
  }

  // ==========================================
  // CONSULTAR FORMULÁRIO E PERGUNTAS
  // ==========================================

  static Future<Map<String, dynamic>> obterFormulario(int idFormulario) async {
    validarId(idFormulario);

    final resposta = await http
        .get(
          Uri.parse('$baseUrl/$idFormulario'),
          headers: SessaoService.headers,
        )
        .timeout(tempoLimite);

    return interpretarMapa(resposta);
  }

  // ==========================================
  // CRIAR FORMULÁRIO PREDEFINIDO
  // ==========================================

  static Future<Map<String, dynamic>> criarFormulario({
    required int idAtividade,
    required String tipoFormulario,
    DateTime? dataLimite,
  }) async {
    validarId(idAtividade);
    validarTipo(tipoFormulario);

    final Map<String, dynamic> dados = {'tipoFormulario': tipoFormulario};

    if (dataLimite != null) {
      dados['dataLimite'] = formatarData(dataLimite);
    }

    final resposta = await http
        .post(
          Uri.parse('$baseUrl/atividade/$idAtividade/criar'),
          headers: SessaoService.headers,
          body: jsonEncode(dados),
        )
        .timeout(tempoLimite);

    return interpretarMapa(resposta);
  }

  // ==========================================
  // SUBMETER RESPOSTAS DA ATLETA
  // ==========================================

  static Future<Map<String, dynamic>> submeterRespostas({
    required int idFormulario,
    required Map<String, dynamic> respostas,
  }) async {
    validarId(idFormulario);

    if (respostas.isEmpty) {
      throw Exception('O formulário não contém respostas.');
    }

    final resposta = await http
        .post(
          Uri.parse('$baseUrl/$idFormulario/respostas'),
          headers: SessaoService.headers,
          body: jsonEncode({'respostas': respostas}),
        )
        .timeout(tempoLimite);

    return interpretarMapa(resposta);
  }

  // ==========================================
  // CONSULTAR ESTADO DOS FORMULÁRIOS
  // DA ATLETA
  // ==========================================

  static Future<List<Map<String, dynamic>>> obterEstadoFormulariosAtleta(
    int idAtleta,
  ) async {
    validarId(idAtleta);

    final resposta = await http
        .get(
          Uri.parse('$baseUrl/atleta/$idAtleta/estado'),
          headers: SessaoService.headers,
        )
        .timeout(tempoLimite);

    return interpretarLista(resposta);
  }

  // ==========================================
  // CONSULTAR ESTADO DOS FORMULÁRIOS
  // DA EQUIPA
  // ==========================================

  static Future<List<Map<String, dynamic>>> obterEstadoFormulariosTreinador({
    required int idTreinador,
    required int idAtividade,
  }) async {
    validarId(idTreinador);
    validarId(idAtividade);

    final resposta = await http
        .get(
          Uri.parse(
            '$baseUrl/treinador/$idTreinador'
            '/atividade/$idAtividade',
          ),
          headers: SessaoService.headers,
        )
        .timeout(tempoLimite);

    return interpretarLista(resposta);
  }

  // ==========================================
  // CONSULTAR RESPOSTAS INDIVIDUAIS
  // ==========================================

  static Future<List<Map<String, dynamic>>> obterRespostasAtleta({
    required int idAtividade,
    required int idAtleta,
    required String tipoFormulario,
  }) async {
    validarId(idAtividade);
    validarId(idAtleta);
    validarTipo(tipoFormulario);

    final resposta = await http
        .get(
          Uri.parse(
            '$baseUrl/atividade/$idAtividade'
            '/atleta/$idAtleta/$tipoFormulario',
          ),
          headers: SessaoService.headers,
        )
        .timeout(tempoLimite);

    return interpretarLista(resposta);
  }

  // ==========================================
  // CONSULTAR ANÁLISE COLETIVA DOS FORMULÁRIOS
  // ==========================================

  static Future<Map<String, dynamic>> obterAnaliseColetiva({
    required int idAtividade,
    required String tipoFormulario,
  }) async {
    validarId(idAtividade);
    validarTipo(tipoFormulario);

    final resposta = await http
        .get(
          Uri.parse(
            '$baseUrl/atividade/$idAtividade'
            '/analise/$tipoFormulario',
          ),
          headers: SessaoService.headers,
        )
        .timeout(tempoLimite);

    return interpretarMapa(resposta);
  }

  // ==========================================
  // PROCURAR FORMULÁRIO PRÉ OU PÓS
  // DE UMA ATIVIDADE
  // ==========================================

  static Future<int?> obterIdFormulario({
    required int idAtividade,
    required String tipoFormulario,
  }) async {
    validarTipo(tipoFormulario);

    final formularios = await obterFormulariosAtividade(idAtividade);

    for (final formulario in formularios) {
      if (formulario['tipo_formulario'] == tipoFormulario) {
        final id = int.tryParse(formulario['id_formulario'].toString());

        if (id == null || id <= 0) {
          throw Exception('Identificador do formulário inválido.');
        }

        return id;
      }
    }

    return null;
  }

  // ==========================================
  // VALIDAR IDENTIFICADORES
  // ==========================================

  static void validarId(int id) {
    if (id <= 0) {
      throw Exception('Identificador inválido.');
    }
  }

  // ==========================================
  // VALIDAR TIPO DE FORMULÁRIO
  // ==========================================

  static void validarTipo(String tipo) {
    if (tipo != 'Pre' && tipo != 'Pos') {
      throw Exception('Tipo de formulário inválido.');
    }
  }

  // ==========================================
  // FORMATAR DATA PARA O MYSQL
  // ==========================================

  static String formatarData(DateTime data) {
    final dataLocal = data.toLocal();

    String doisDigitos(int valor) {
      return valor.toString().padLeft(2, '0');
    }

    return '${dataLocal.year}-'
        '${doisDigitos(dataLocal.month)}-'
        '${doisDigitos(dataLocal.day)} '
        '${doisDigitos(dataLocal.hour)}:'
        '${doisDigitos(dataLocal.minute)}:'
        '${doisDigitos(dataLocal.second)}';
  }

  // ==========================================
  // INTERPRETAR RESPOSTA DA API
  // ==========================================

  static dynamic interpretarResposta(http.Response resposta) {
    dynamic dados;

    try {
      dados = jsonDecode(utf8.decode(resposta.bodyBytes));
    } on FormatException {
      throw Exception('Resposta inválida do servidor.');
    }

    if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
      return dados;
    }

    if (resposta.statusCode == 401) {
      throw Exception(
        'Sessão inválida ou expirada. '
        'Inicia sessão novamente.',
      );
    }

    if (dados is Map<String, dynamic>) {
      final mensagem = dados['mensagem'];

      if (mensagem is String && mensagem.isNotEmpty) {
        throw Exception(mensagem);
      }
    }

    throw Exception(
      'Erro ao comunicar com o servidor '
      '(${resposta.statusCode}).',
    );
  }

  // ==========================================
  // INTERPRETAR OBJETO JSON
  // ==========================================

  static Map<String, dynamic> interpretarMapa(http.Response resposta) {
    final dados = interpretarResposta(resposta);

    if (dados is! Map<String, dynamic>) {
      throw Exception('Formato de resposta inesperado.');
    }

    return dados;
  }

  // ==========================================
  // INTERPRETAR LISTA JSON
  // ==========================================

  static List<Map<String, dynamic>> interpretarLista(http.Response resposta) {
    final dados = interpretarResposta(resposta);

    if (dados is! List) {
      throw Exception('Formato de lista inválido.');
    }

    return dados.map<Map<String, dynamic>>((elemento) {
      if (elemento is! Map<String, dynamic>) {
        throw Exception('Elemento da lista inválido.');
      }

      return elemento;
    }).toList();
  }
}
