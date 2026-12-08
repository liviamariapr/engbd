import 'package:flutter/material.dart';
import 'package:appbd/dao/usuario_dao.dart';
import 'package:appbd/models/usuario.dart';

class UsuarioController extends ChangeNotifier {
  final UsuarioDAO _dao;

  UsuarioController(this._dao);

  List<Usuario> usuarios = [];
  Usuario? usuarioLogado;
  bool carregando = false;

  Future<void> buscarUsuarios() async {
    carregando = true;
    notifyListeners();

    usuarios = await _dao.getTodosUsuarios();

    carregando = false;
    notifyListeners();
  }

  Future<void> salvarNovo(Usuario novo) async {
    await _dao.adicionarUsuario(novo);
    await buscarUsuarios();
  }

  Future<void> atualizar(Usuario item) async {
    await _dao.atualizarUsuario(item);
    if (usuarioLogado?.id == item.id) {
      usuarioLogado = item;
    }
    await buscarUsuarios();
  }

  Future<void> excluir(Usuario item) async {
    await _dao.deletarUsuario(item);
    await buscarUsuarios();
  }

  Future<bool> login(String email, String senha) async {
    carregando = true;
    notifyListeners();

    try {
      usuarioLogado = await _dao.getUsuarioPorEmailESenha(email, senha);
      return usuarioLogado != null;
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  void logout() {
    usuarioLogado = null;
    notifyListeners();
  }
}