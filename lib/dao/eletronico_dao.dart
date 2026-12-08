import 'package:appbd/models/eletronico.dart';

abstract interface class EletronicoDAO {
  Future<List<Eletronico>> getTodosEletronicios(int usuarioId);
  Future<Eletronico?> getEletronicoPorId(int id);
  Future<void> adicionarEletronico(Eletronico eletronico);
  Future<void> atualizarEletronico(Eletronico eletronico);
  Future<void> deletarEletronico(Eletronico eletronico);
}