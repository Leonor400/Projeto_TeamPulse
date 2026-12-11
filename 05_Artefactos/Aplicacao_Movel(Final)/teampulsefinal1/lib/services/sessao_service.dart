class SessaoService {
  // Token de autenticação
  static String? _token;

  // Guardar o token após o login
  static void guardarToken(String token) {
    _token = token;
  }

  // Obter o token da sessão
  static String? get token => _token;

  // Verificar se existe um token
  static bool get temToken => _token != null && _token!.isNotEmpty;

  // Criar os cabeçalhos para os pedidos à API
  static Map<String, String> get headers {
    return {
      'Content-Type': 'application/json',
      if (temToken) 'Authorization': 'Bearer $_token',
    };
  }

  // Limpar a sessão ao terminar sessão
  static void terminarSessao() {
    _token = null;
  }
}
