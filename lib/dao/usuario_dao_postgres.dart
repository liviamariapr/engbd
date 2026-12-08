import 'package:appbd/dao/usuario_dao.dart';
import 'package:appbd/database.dart';
import 'package:appbd/models/usuario.dart';
import 'package:postgres/postgres.dart';

class UsuarioDaoPostgres implements UsuarioDAO {
  @override
  Future<List<Usuario>> getTodosUsuarios() async {
    final conn = await Database.connection;
    final results = await conn.execute(
      Sql.named('''
        SELECT u.id, u.email, u.senha, u.tipo,
               d.responsavel, d.endereco AS endereco_domicilio,
               e.cnpj, e.endereco AS endereco_empresa
        FROM usuario u
        LEFT JOIN domicilio d ON d.usuario_id = u.id
        LEFT JOIN empresa e ON e.usuario_id = u.id
        ORDER BY u.id;
      '''),
    );

    return results.map((row) => Usuario.fromMap(row.toColumnMap())).toList();
  }

  @override
  Future<void> adicionarUsuario(Usuario usuario) async {
    final conn = await Database.connection;

    await conn.runTx((session) async {
      // 1. Insere na tabela base 'usuario' e pega o ID gerado
      final resUsuario = await session.execute(
        Sql.named(
          'INSERT INTO usuario (email, senha, tipo) '
          'VALUES (@email, @senha, @tipo) RETURNING id;',
        ),
        parameters: {
          'email': usuario.email,
          'senha': usuario.senha,
          'tipo': usuario.tipo,
        },
      );

      final novoId = resUsuario.first.toColumnMap()['id'] as int;

      // 2. Insere na tabela da especialização correspondente
      if (usuario is Domicilio) {
        await session.execute(
          Sql.named(
            'INSERT INTO domicilio (usuario_id, responsavel, endereco) '
            'VALUES (@id, @responsavel, @endereco);',
          ),
          parameters: {
            'id': novoId,
            'responsavel': usuario.responsavel,
            'endereco': usuario.endereco,
          },
        );
      } else if (usuario is Empresa) {
        await session.execute(
          Sql.named(
            'INSERT INTO empresa (usuario_id, cnpj, endereco) '
            'VALUES (@id, @cnpj, @endereco);',
          ),
          parameters: {
            'id': novoId,
            'cnpj': usuario.cnpj,
            'endereco': usuario.endereco,
          },
        );
      } else {
        throw Exception('Tipo de usuário inválido');
      }
    });
  }

  @override
  Future<Usuario?> getUsuarioPorEmailESenha(String email, String senha) async {
    final conn = await Database.connection;
    final results = await conn.execute(
      Sql.named('''
        SELECT u.id, u.email, u.senha, u.tipo,
               d.responsavel, d.endereco AS endereco_domicilio,
               e.cnpj, e.endereco AS endereco_empresa
        FROM usuario u
        LEFT JOIN domicilio d ON d.usuario_id = u.id
        LEFT JOIN empresa e ON e.usuario_id = u.id
        WHERE u.email = @email AND u.senha = @senha;
      '''),
      parameters: {
        'email': email,
        'senha': senha,
      },
    );

    if (results.isEmpty) {
      return null;
    }

    return Usuario.fromMap(results.first.toColumnMap());
  }

  @override
  Future<Usuario?> getUsuarioPorId(int id) async {
    final conn = await Database.connection;
    final results = await conn.execute(
      Sql.named('''
        SELECT u.id, u.email, u.senha, u.tipo,
               d.responsavel, d.endereco AS endereco_domicilio,
               e.cnpj, e.endereco AS endereco_empresa
        FROM usuario u
        LEFT JOIN domicilio d ON d.usuario_id = u.id
        LEFT JOIN empresa e ON e.usuario_id = u.id
        WHERE u.id = @id;
      '''),
      parameters: {'id': id},
    );

    if (results.isEmpty) {
      return null;
    }

    return Usuario.fromMap(results.first.toColumnMap());
  }

  @override
  Future<void> atualizarUsuario(Usuario usuario) async {
    final conn = await Database.connection;

    await conn.runTx((session) async {
      await session.execute(
        Sql.named(
          'UPDATE usuario SET email = @email, senha = @senha WHERE id = @id;',
        ),
        parameters: {
          'id': usuario.id,
          'email': usuario.email,
          'senha': usuario.senha,
        },
      );

      if (usuario is Domicilio) {
        await session.execute(
          Sql.named(
            'UPDATE domicilio SET responsavel = @responsavel, endereco = @endereco '
            'WHERE usuario_id = @id;',
          ),
          parameters: {
            'id': usuario.id,
            'responsavel': usuario.responsavel,
            'endereco': usuario.endereco,
          },
        );
      } else if (usuario is Empresa) {
        await session.execute(
          Sql.named(
            'UPDATE empresa SET cnpj = @cnpj, endereco = @endereco '
            'WHERE usuario_id = @id;',
          ),
          parameters: {
            'id': usuario.id,
            'cnpj': usuario.cnpj,
            'endereco': usuario.endereco,
          },
        );
      }
    });
  }

  @override
  Future<void> deletarUsuario(Usuario usuario) async {
    final conn = await Database.connection;
    // Como as tabelas filhas e 'eletronico' têm ON DELETE CASCADE,
    // apagar na tabela 'usuario' remove tudo automaticamente.
    await conn.execute(
      Sql.named('DELETE FROM usuario WHERE id = @id;'),
      parameters: {'id': usuario.id},
    );
  }
}