import 'dart:convert';

import 'package:http/http.dart' as http;

import 'sessao_service.dart';
import '../config/api_config.dart';

class JogosService {
  static const String baseUrl = '${ApiConfig.baseUrl}/jogos';

  // Consultar dados da API
  static Future<List<Map<String, dynamic>>> consultarLista(String url) async {
    final resposta = await http.get(
      Uri.parse(url),
      headers: SessaoService.headers,
    );

    if (resposta.statusCode == 200) {
      final List<dynamic> dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      return dados.map((item) => Map<String, dynamic>.from(item)).toList();
    }

    if (resposta.statusCode == 401) {
      throw Exception('Sessão expirada. Inicia sessão novamente.');
    }

    if (resposta.statusCode == 403) {
      throw Exception('Não tens permissão para consultar estes dados.');
    }

    throw Exception('Erro ao consultar os dados.');
  }

  // Consultar os jogos
  static Future<List<Map<String, dynamic>>> getJogos() async {
    return consultarLista(baseUrl);
  }

  // Consultar os locais
  static Future<List<Map<String, dynamic>>> getLocais() async {
    return consultarLista('$baseUrl/locais');
  }

  // Consultar as atletas
  static Future<List<Map<String, dynamic>>> getAtletas() async {
    return consultarLista('$baseUrl/atletas');
  }

  // Adicionar um novo jogo
  static Future<int> adicionarJogo({
    required String adversario,
    required String dataHoraInicio,
    required int idLocal,
    required bool emCasa,
  }) async {
    final resposta = await http.post(
      Uri.parse(baseUrl),
      headers: SessaoService.headers,
      body: jsonEncode({
        'adversario': adversario,
        'dataHoraInicio': dataHoraInicio,
        'idLocal': idLocal,
        'emCasa': emCasa,
      }),
    );

    if (resposta.statusCode == 201) {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      return int.parse(dados['id'].toString());
    }

    if (resposta.statusCode == 401) {
      throw Exception('Sessão expirada. Inicia sessão novamente.');
    }

    if (resposta.statusCode == 403) {
      throw Exception('Não tens permissão para adicionar jogos.');
    }

    String mensagem = 'Erro ao adicionar o jogo.';

    try {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is Map && dados['mensagem'] != null) {
        mensagem = dados['mensagem'].toString();
      }
    } catch (_) {
      // Manter a mensagem de erro padrão.
    }

    throw Exception(mensagem);
  }

  // ==========================================
  // ALINHAMENTO INICIAL
  // ==========================================

  // Consultar as atletas inscritas na data do jogo
  static Future<List<Map<String, dynamic>>> getAtletasDoJogo(
    String idJogo,
  ) async {
    return consultarLista('$baseUrl/$idJogo/atletas');
  }

  // Consultar o alinhamento inicial guardado
  static Future<List<Map<String, dynamic>>> getAlinhamento(
    String idJogo,
  ) async {
    return consultarLista('$baseUrl/$idJogo/alinhamento');
  }

  // Guardar ou corrigir o alinhamento inicial
  static Future<void> guardarAlinhamento({
    required String idJogo,
    required List<int> titulares,
  }) async {
    // Validar o número de titulares
    if (titulares.isEmpty || titulares.length > 11) {
      throw Exception('Seleciona entre 1 e 11 titulares.');
    }

    // Validar os identificadores
    if (titulares.any((id) => id <= 0)) {
      throw Exception('Existem identificadores de atletas inválidos.');
    }

    // Impedir atletas duplicadas
    if (titulares.toSet().length != titulares.length) {
      throw Exception('O alinhamento contém atletas duplicadas.');
    }

    final resposta = await http.put(
      Uri.parse('$baseUrl/$idJogo/alinhamento'),
      headers: SessaoService.headers,
      body: jsonEncode({'titulares': titulares}),
    );

    if (resposta.statusCode == 200) {
      return;
    }

    if (resposta.statusCode == 401) {
      throw Exception('Sessão expirada. Inicia sessão novamente.');
    }

    if (resposta.statusCode == 403) {
      throw Exception('Não tens permissão para guardar o alinhamento.');
    }

    String mensagem = 'Erro ao guardar o alinhamento.';

    try {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is Map && dados['mensagem'] != null) {
        mensagem = dados['mensagem'].toString();
      }
    } catch (_) {
      // Manter a mensagem de erro padrão.
    }

    throw Exception(mensagem);
  }

  // ==========================================
  // ACONTECIMENTOS DO JOGO
  // ==========================================

  // Consultar os acontecimentos de um jogo
  static Future<List<Map<String, dynamic>>> getAcontecimentos(
    String idJogo,
  ) async {
    return consultarLista('$baseUrl/$idJogo/acontecimentos');
  }

  // Adicionar um acontecimento
  static Future<int> adicionarAcontecimento({
    required String idJogo,
    required int idAtleta,
    required String tipo,
    required int minuto,
    String? descricao,
    int? idAtletaEntra,
  }) async {
    final resposta = await http.post(
      Uri.parse('$baseUrl/$idJogo/acontecimentos'),
      headers: SessaoService.headers,
      body: jsonEncode({
        'idAtleta': idAtleta,
        'tipo': tipo,
        'minuto': minuto,
        'descricao': descricao,
        'idAtletaEntra': idAtletaEntra,
      }),
    );

    if (resposta.statusCode == 201) {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      return int.parse(dados['id'].toString());
    }

    if (resposta.statusCode == 401) {
      throw Exception('Sessão expirada. Inicia sessão novamente.');
    }

    if (resposta.statusCode == 403) {
      throw Exception('Não tens permissão para adicionar acontecimentos.');
    }

    String mensagem = 'Erro ao adicionar o acontecimento.';

    try {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is Map && dados['mensagem'] != null) {
        mensagem = dados['mensagem'].toString();
      }
    } catch (_) {
      // Manter a mensagem de erro padrão.
    }

    throw Exception(mensagem);
  }

  // Editar um acontecimento existente
  static Future<void> editarAcontecimento({
    required String idJogo,
    required int idAcontecimento,
    required int idAtleta,
    required String tipo,
    required int minuto,
    String? descricao,
    int? idAtletaEntra,
  }) async {
    final resposta = await http.put(
      Uri.parse('$baseUrl/$idJogo/acontecimentos/$idAcontecimento'),
      headers: SessaoService.headers,
      body: jsonEncode({
        'idAtleta': idAtleta,
        'tipo': tipo,
        'minuto': minuto,
        'descricao': descricao,
        'idAtletaEntra': idAtletaEntra,
      }),
    );

    if (resposta.statusCode == 200) {
      return;
    }

    if (resposta.statusCode == 401) {
      throw Exception('Sessão expirada. Inicia sessão novamente.');
    }

    if (resposta.statusCode == 403) {
      throw Exception('Não tens permissão para editar acontecimentos.');
    }

    String mensagem = 'Erro ao editar o acontecimento.';

    try {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is Map && dados['mensagem'] != null) {
        mensagem = dados['mensagem'].toString();
      }
    } catch (_) {
      // Manter a mensagem de erro padrão.
    }

    throw Exception(mensagem);
  }

  // Eliminar um acontecimento existente
  static Future<void> eliminarAcontecimento({
    required String idJogo,
    required int idAcontecimento,
  }) async {
    final resposta = await http.delete(
      Uri.parse('$baseUrl/$idJogo/acontecimentos/$idAcontecimento'),
      headers: SessaoService.headers,
    );

    if (resposta.statusCode == 200) {
      return;
    }

    if (resposta.statusCode == 401) {
      throw Exception('Sessão expirada. Inicia sessão novamente.');
    }

    if (resposta.statusCode == 403) {
      throw Exception('Não tens permissão para eliminar acontecimentos.');
    }

    String mensagem = 'Erro ao eliminar o acontecimento.';

    try {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is Map && dados['mensagem'] != null) {
        mensagem = dados['mensagem'].toString();
      }
    } catch (_) {
      // Manter a mensagem de erro padrão.
    }

    throw Exception(mensagem);
  }

  // ==========================================
  // RESULTADO E DURAÇÃO DO JOGO
  // ==========================================

  // Consultar o resultado e a duração de um jogo
  static Future<Map<String, dynamic>> getResultadoJogo(String idJogo) async {
    final resposta = await http.get(
      Uri.parse('$baseUrl/$idJogo/resultado'),
      headers: SessaoService.headers,
    );

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      return Map<String, dynamic>.from(dados);
    }

    if (resposta.statusCode == 401) {
      throw Exception('Sessão expirada. Inicia sessão novamente.');
    }

    if (resposta.statusCode == 403) {
      throw Exception('Não tens permissão para consultar o resultado.');
    }

    if (resposta.statusCode == 404) {
      throw Exception('Jogo não encontrado.');
    }

    String mensagem = 'Erro ao consultar o resultado do jogo.';

    try {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is Map && dados['mensagem'] != null) {
        mensagem = dados['mensagem'].toString();
      }
    } catch (_) {
      // Manter a mensagem de erro padrão.
    }

    throw Exception(mensagem);
  }

  // Guardar ou corrigir o resultado e a duração
  static Future<Map<String, dynamic>> guardarResultadoJogo({
    required String idJogo,
    required int golosMarcados,
    required int golosSofridos,
    required int minutoFim,
  }) async {
    // Validar os golos marcados
    if (golosMarcados < 0 || golosMarcados > 2147483647) {
      throw Exception('Indica um número válido de golos marcados.');
    }

    // Validar os golos sofridos
    if (golosSofridos < 0 || golosSofridos > 2147483647) {
      throw Exception('Indica um número válido de golos sofridos.');
    }

    // Validar a duração do jogo
    if (minutoFim < 1 || minutoFim > 130) {
      throw Exception('A duração do jogo deve estar entre 1 e 130 minutos.');
    }

    // Enviar os dados para a API
    final resposta = await http.put(
      Uri.parse('$baseUrl/$idJogo/resultado'),
      headers: SessaoService.headers,
      body: jsonEncode({
        'golosMarcados': golosMarcados,
        'golosSofridos': golosSofridos,
        'minutoFim': minutoFim,
      }),
    );

    // Devolver os dados atualizados
    if (resposta.statusCode == 200) {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      return Map<String, dynamic>.from(dados);
    }

    if (resposta.statusCode == 401) {
      throw Exception('Sessão expirada. Inicia sessão novamente.');
    }

    if (resposta.statusCode == 403) {
      throw Exception('Não tens permissão para guardar o resultado.');
    }

    if (resposta.statusCode == 404) {
      throw Exception('Jogo não encontrado.');
    }

    String mensagem = 'Erro ao guardar o resultado do jogo.';

    // Obter a mensagem de erro devolvida pelo backend
    try {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));

      if (dados is Map && dados['mensagem'] != null) {
        mensagem = dados['mensagem'].toString();
      }
    } catch (_) {
      // Manter a mensagem de erro padrão.
    }

    throw Exception(mensagem);
  }
}
