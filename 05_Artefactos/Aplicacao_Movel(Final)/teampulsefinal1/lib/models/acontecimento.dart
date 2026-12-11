class Acontecimento {
  final String tipo;
  final int minuto;
  final String atleta;
  final String descricao;
  final String? atletaEntra;
  final String? jogoId;

  // Identificadores da base de dados
  final int? idAcontecimento;
  final int? idAtleta;
  final int? idAtletaEntra;

  Acontecimento({
    required this.tipo,
    required this.minuto,
    required this.atleta,
    required this.descricao,
    this.atletaEntra,
    this.jogoId,
    this.idAcontecimento,
    this.idAtleta,
    this.idAtletaEntra,
  });

  // Converter valores numéricos recebidos da API
  static int? converterInt(dynamic valor) {
    if (valor == null) return null;

    return int.tryParse(valor.toString());
  }

  // Converter os dados da API num objeto Acontecimento
  factory Acontecimento.fromJson(Map<String, dynamic> json) {
    return Acontecimento(
      idAcontecimento: converterInt(json['id_acontecimento']),

      jogoId: json['id_atividade']?.toString(),

      idAtleta: converterInt(json['id_atleta']),

      tipo: json['tipo']?.toString() ?? '',

      minuto: converterInt(json['minuto']) ?? 0,

      atleta: json['atleta']?.toString() ?? '',

      descricao: json['descricao']?.toString() ?? '',

      idAtletaEntra: converterInt(json['id_atleta_entra']),

      atletaEntra: json['atleta_entra']?.toString(),
    );
  }
}
