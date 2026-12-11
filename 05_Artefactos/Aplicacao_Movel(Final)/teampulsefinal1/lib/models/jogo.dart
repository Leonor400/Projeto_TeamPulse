class Jogo {
  final String adversario;
  final String data;
  final String hora;
  final String local;
  final bool? emCasa;
  final int? golosMarcados;
  final int? golosSofridos;
  final int? minutoFim;
  final List<String> titulares;
  final String id;

  // Campos provenientes da base de dados
  final int? idLocal;
  final int? idEstadoAtividade;

  Jogo({
    required this.adversario,
    required this.data,
    required this.emCasa,
    required this.golosMarcados,
    required this.golosSofridos,
    required this.hora,
    required this.local,
    this.minutoFim,
    this.titulares = const [],
    required this.id,
    this.idLocal,
    this.idEstadoAtividade,
  });

  // Converter valores numéricos recebidos da API
  static int? converterInt(dynamic valor) {
    if (valor == null) return null;

    return int.tryParse(valor.toString());
  }

  // Converter os dados da API num objeto Jogo
  factory Jogo.fromJson(Map<String, dynamic> json) {
    return Jogo(
      id: json['id'].toString(),

      adversario: json['adversario']?.toString() ?? '',

      data: json['data']?.toString() ?? '',

      hora: json['hora']?.toString() ?? '',

      local: json['local']?.toString() ?? '',

      emCasa: json['em_casa'] == null
          ? null
          : json['em_casa'] == 1 ||
                json['em_casa'] == true ||
                json['em_casa'] == '1',

      golosMarcados: converterInt(json['golos_marcados']),

      golosSofridos: converterInt(json['golos_sofridos']),

      minutoFim: converterInt(json['minuto_fim']),

      idLocal: converterInt(json['id_local']),

      idEstadoAtividade: converterInt(json['id_estado_atividade']),

      titulares: json['titulares'] is List
          ? (json['titulares'] as List).map((item) => item.toString()).toList()
          : [],
    );
  }
}
