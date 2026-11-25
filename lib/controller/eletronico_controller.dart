import 'package:flutter/material.dart';
import 'package:appbd/dao/eletronico_dao.dart';
import 'package:appbd/models/eletronico.dart';

class EletronicoController extends ChangeNotifier {
  // 1. Recebe o contrato (onde você vai encaixar o EletronicoDAOPostgres)
  final EletronicoDAO _dao;

  EletronicoController(this._dao);

  // 2. Estado que a tela vai ler
  List<Eletronico> eletronicos = [];
  bool carregando = false;

  // 3. Métodos que a tela vai chamar
  Future<void> buscarEletronicos() async {
    carregando = true;
    notifyListeners(); // Avisa a tela: "Comecei a carregar"

    // Entra em contato com o EletronicoDAOPostgres
    eletronicos = await _dao.getTodosEletronicios();

    carregando = false;
    notifyListeners(); // Avisa a tela: "Terminei, pode desenhar a lista"
  }

  Future<void> salvarNovo(Eletronico novo) async {
    await _dao.adicionarEletronico(novo); // Manda pro Postgres
    await buscarEletronicos(); // Atualiza a lista na tela automaticamente
  }

  Future<void> excluir(Eletronico item) async {
    await _dao.deletarEletronico(item); // Apaga no Postgres
    await buscarEletronicos(); // Atualiza a lista na tela automaticamente
  }
}