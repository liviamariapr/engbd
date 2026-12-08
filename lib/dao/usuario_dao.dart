import 'package:appbd/models/usuario.dart';

abstract class UsuarioDAO {
  Future<List<Usuario>> getTodosUsuarios();
  Future<void> adicionarUsuario(Usuario usuario);
  Future<void> deletarUsuario(Usuario usuario);
  Future<Usuario?> getUsuarioPorId(int id);
  Future<Usuario?> getUsuarioPorEmailESenha(String email, String senha);
  Future<void> atualizarUsuario(Usuario usuario);
}