abstract class Usuario {
  final int? id;
  final String email;
  final String senha;
  final String endereco;

  Usuario({
    this.id,
    required this.email,
    required this.senha,
    required this.endereco,
  });

  String get tipo; // 'DOMICILIO' ou 'EMPRESA'
  String get nomeExibicao;

  // Fábrica central que monta Domicilio ou Empresa a partir do JOIN do Postgres
  factory Usuario.fromMap(Map<String, dynamic> map) {
    final tipo = map['tipo'] as String;
    if (tipo == 'DOMICILIO') {
      return Domicilio.fromMap(map);
    } else if (tipo == 'EMPRESA') {
      return Empresa.fromMap(map);
    }
    throw Exception('Tipo de usuário desconhecido: $tipo');
  }
}

class Domicilio extends Usuario {
  final String responsavel;

  Domicilio({
    super.id,
    required super.email,
    required super.senha,
    required super.endereco,
    required this.responsavel,
  });

  @override
  String get tipo => 'DOMICILIO';

  @override
  String get nomeExibicao => responsavel;

  factory Domicilio.fromMap(Map<String, dynamic> map) {
    return Domicilio(
      id: map['id'] as int?,
      email: map['email'] ?? '',
      senha: map['senha'] ?? '',
      endereco: map['endereco_domicilio'] ?? map['endereco'] ?? '',
      responsavel: map['responsavel'] ?? '',
    );
  }
}

class Empresa extends Usuario {
  final String cnpj;

  Empresa({
    super.id,
    required super.email,
    required super.senha,
    required super.endereco,
    required this.cnpj,
  });

  @override
  String get tipo => 'EMPRESA';

  @override
  String get nomeExibicao => 'Empresa ($cnpj)';

  factory Empresa.fromMap(Map<String, dynamic> map) {
    return Empresa(
      id: map['id'] as int?,
      email: map['email'] ?? '',
      senha: map['senha'] ?? '',
      endereco: map['endereco_empresa'] ?? map['endereco'] ?? '',
      cnpj: map['cnpj'] ?? '',
    );
  }
}