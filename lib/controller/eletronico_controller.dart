import 'package:flutter/material.dart';
import 'package:appbd/dao/eletronico_dao.dart';
import 'package:appbd/models/eletronico.dart';

class EletronicoController extends ChangeNotifier {
  // 1. Recebe o contrato (onde você vai encaixar o EletronicoDAOPostgres)
  final EletronicoDAO _dao;

  EletronicoController(this._dao);

// Tarifa padrão em R$/kWh (pode ser alterada na tela Meus Gastos)
  double tarifaKwh = 0.85;

  void atualizarTarifa(double novaTarifa) {
    tarifaKwh = novaTarifa;
    notifyListeners();
  }

  // Cálculo individual por aparelho (mensal em kWh)
  double consumoMensalItem(Eletronico item) {
    return item.consumo * item.tempoUso * 30;
  }

  // Cálculo individual em Reais (R$/mês)
  double custoMensalItem(Eletronico item) {
    return consumoMensalItem(item) * tarifaKwh;
  }

  // Totais gerais de todos os eletrônicos cadastrados
  double get totalKwhDia => eletronicos.fold(
      0.0, (soma, item) => soma + (item.consumo * item.tempoUso));

  double get totalKwhMes => totalKwhDia * 30;

  double get totalReaisMes => totalKwhMes * tarifaKwh;
  // 2. Estado que a tela vai ler
  List<Eletronico> eletronicos = [];
  bool carregando = false;

  // 3. Métodos que a tela vai chamar
  Future<void> buscarEletronicos() async {
    carregando = true;
    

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

  Future<void> atualizar(Eletronico item) async {
  await _dao.atualizarEletronico(item); // Atualiza no Postgres
  await buscarEletronicos(); // Recarrega a lista na tela
}
}