import 'package:flutter/material.dart';
import 'package:appbd/dao/eletronico_dao.dart';
import 'package:appbd/models/eletronico.dart';

class EletronicoController extends ChangeNotifier {
  final EletronicoDAO _dao;
  int? _usuarioIdAtual;

  EletronicoController(this._dao);

  // Estado da tela
  List<Eletronico> eletronicos = [];
  bool carregando = false;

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

  // Métodos CRUD vinculados ao usuário logado
  Future<void> buscarEletronicos(int usuarioId) async {
    _usuarioIdAtual = usuarioId;
    carregando = true;
    notifyListeners();

    eletronicos = await _dao.getTodosEletronicios(usuarioId);

    carregando = false;
    notifyListeners();
  }

  Future<void> salvarNovo(Eletronico novo) async {
    await _dao.adicionarEletronico(novo);
    if (_usuarioIdAtual != null) {
      await buscarEletronicos(_usuarioIdAtual!);
    }
  }

  Future<void> atualizar(Eletronico item) async {
    await _dao.atualizarEletronico(item);
    if (_usuarioIdAtual != null) {
      await buscarEletronicos(_usuarioIdAtual!);
    }
  }

  Future<void> excluir(Eletronico item) async {
    await _dao.deletarEletronico(item);
    if (_usuarioIdAtual != null) {
      await buscarEletronicos(_usuarioIdAtual!);
    }
  }

  // Limpa a lista quando o usuário fizer logout
  void limparDados() {
    eletronicos = [];
    _usuarioIdAtual = null;
    notifyListeners();
  }
}