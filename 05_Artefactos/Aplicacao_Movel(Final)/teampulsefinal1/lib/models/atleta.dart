class Atleta {
  final int? id;
  final String nome;
  final int numero;
  final String posicao;
  final bool disponivel;
  final int idade;
  final String peDominante;

  // Dados adicionais da base de dados
  final String? dataNascimento;
  final String? genero;
  final double? alturaCm;
  final double? pesoKg;
  final int? idEquipa;
  final String? equipa;
  final String? escalao;

  Atleta({
    this.id,
    required this.nome,
    required this.numero,
    required this.posicao,
    required this.idade,
    required this.disponivel,
    required this.peDominante,
    this.dataNascimento,
    this.genero,
    this.alturaCm,
    this.pesoKg,
    this.idEquipa,
    this.equipa,
    this.escalao,
  });

  factory Atleta.fromMap(Map<String, dynamic> mapa) {
    return Atleta(
      id: int.tryParse(mapa['id'].toString()),

      nome: mapa['nome']?.toString() ?? '',

      numero: int.tryParse(mapa['numero_camisola'].toString()) ?? 0,

      posicao: mapa['posicao']?.toString() ?? '-',

      idade: int.tryParse(mapa['idade'].toString()) ?? 0,

      // Manter o comportamento anterior até
      // ligarmos a disponibilidade à base de dados
      disponivel: true,

      peDominante: mapa['pe_dominante']?.toString() ?? '-',

      dataNascimento: mapa['data_nascimento']?.toString(),

      genero: mapa['genero']?.toString(),

      alturaCm: double.tryParse(mapa['altura_cm'].toString()),

      pesoKg: double.tryParse(mapa['peso_kg'].toString()),

      idEquipa: int.tryParse(mapa['id_equipa'].toString()),

      equipa: mapa['equipa']?.toString(),

      escalao: mapa['escalao']?.toString(),
    );
  }
}