import 'package:postgres/postgres.dart';

class Database {
  static Connection? _connection;
   
  
  static Future<Connection> get connection async {
    if (_connection != null && _connection!.isOpen) {
      return _connection!;
    }

    _connection = await Connection.open(
      Endpoint(
        host: '10.38.141.51',
        port: 5433,
        database: 'postgres',
        username: 'postgres',
        password: 'dell123',
      ),
      // Desativa SSL para conexões locais (evita erro comum no Postgres local)
      settings: const ConnectionSettings(sslMode: SslMode.disable),
    );
    print('Conexão com o banco de dados estabelecida com sucesso!');
    return _connection!;
  }
}