import 'package:appbd/dao/eletronico_dao.dart';
import 'package:appbd/database.dart';
import 'package:appbd/models/eletronico.dart';
import 'package:postgres/postgres.dart';

class EletronicoDaoPostgres implements EletronicoDAO {
  Future<List<Eletronico>> getTodosEletronicios()async{
    final conn = await Database.connection;
    final results = await conn.execute(Sql.named('SELECT * FROM eletronico'),);
    print(results);
    return results.map((row) => Eletronico.fromMap(row.toColumnMap())).toList();
  }

Future<void> adicionarEletronico(Eletronico eletronico) async {
  final conn = await Database.connection;
  await conn.execute(
    Sql.named(
      'INSERT INTO Eletronico (nome, marca, consumo, tempo_uso) '
      'VALUES (@nome, @marca, @consumo, @tempoUso);',
    ),
    parameters: {
      'nome': eletronico.nome,
      'marca': eletronico.marca,
      'consumo': eletronico.consumo,
      'tempoUso': eletronico.tempoUso,
    },
  );
}

Future<void> deletarEletronico(Eletronico eletronico) async{
  final conn = await Database.connection;
  await conn.execute(Sql.named(
    'DELETE FROM Eletronico WHERE nome = @nome;'),
    parameters: {'nome': eletronico.nome}
  );


}

Future<Eletronico?> getEletronicoPorId(int id) async {
  final conn = await Database.connection;
  final results = await conn.execute(
    Sql.named('SELECT * FROM eletronico WHERE id = @id'),
    parameters: {'id': id},
  );
  if (results.isEmpty) {
    return null;
  }
  return Eletronico.fromMap(results.first.toColumnMap());
}

 Future<void> atualizarEletronico(Eletronico eletronico) async {
  final conn = await Database.connection;
  await conn.execute(
    Sql.named(
      'UPDATE Eletronico '
      'SET nome = @nome, marca = @marca, consumo = @consumo, tempo_uso = @tempoUso '
      'WHERE id = @id;',
    ),
    parameters: {
      'id': eletronico.id,
      'nome': eletronico.nome,
      'marca': eletronico.marca,
      'consumo': eletronico.consumo,
      'tempoUso': eletronico.tempoUso,
    },
  );
}
  }

