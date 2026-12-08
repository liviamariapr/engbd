import 'package:appbd/components/menu.dart';
import 'package:appbd/controller/eletronico_controller.dart';
import 'package:appbd/controller/usuario_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MeusGastosPage extends StatefulWidget {
  const MeusGastosPage({super.key});

  @override
  State<MeusGastosPage> createState() => _MeusGastosPageState();
}

class _MeusGastosPageState extends State<MeusGastosPage> {
  final _tarifaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final controller = Provider.of<EletronicoController>(context, listen: false);
    _tarifaController.text = controller.tarifaKwh.toStringAsFixed(2);

    Future.microtask(() {
      if (mounted && controller.eletronicos.isEmpty) {
        final usuarioId = Provider.of<UsuarioController>(context, listen: false)
            .usuarioLogado
            ?.id;

        if (usuarioId != null) {
          controller.buscarEletronicos(usuarioId);
        }
      }
    });
  }

  @override
  void dispose() {
    _tarifaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<EletronicoController>(context);
    final totalKwhMes = controller.totalKwhMes;
    final totalReaisMes = controller.totalReaisMes;

    // Ordena do maior gasto para o menor para exibir o ranking
    final listaOrdenada = [...controller.eletronicos]
      ..sort((a, b) => controller
          .consumoMensalItem(b)
          .compareTo(controller.consumoMensalItem(a)));

    return Scaffold(
      appBar: AppBar(
        
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Meus Gastos de Energia',
          style: TextStyle(color: Color.fromARGB(255, 231, 240, 245)),
        ),
        backgroundColor: const Color.fromARGB(255, 5, 130, 192),
      ),
      backgroundColor: const Color.fromARGB(255, 240, 246, 250),
      body: 
      
      controller.carregando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Card de Resumo Mensal
                  Card(
                    color: const Color.fromARGB(255, 5, 130, 192),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const Text(
                            'Estimativa Mensal (30 dias)',
                            style: TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'R\$ ${totalReaisMes.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${totalKwhMes.toStringAsFixed(1)} kWh/mês  •  ${controller.totalKwhDia.toStringAsFixed(2)} kWh/dia',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Campo para ajustar a Tarifa (R$/kWh)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _tarifaController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Tarifa de Energia (R\$ / kWh)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {
                          final valor = double.tryParse(
                              _tarifaController.text.replaceAll(',', '.'));
                          if (valor != null && valor >= 0) {
                            controller.atualizarTarifa(valor);
                            FocusScope.of(context).unfocus();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 5, 130, 192),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                        ),
                        child: const Text('Aplicar'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  const Text(
                    'Consumo por Aparelho',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  // Lista detalhada por eletrônico com barra de percentual
                  Expanded(
                    child: listaOrdenada.isEmpty
                        ? const Center(
                            child: Text('Nenhum eletrônico cadastrado.'),
                          )
                        : ListView.builder(
                            itemCount: listaOrdenada.length,
                            itemBuilder: (context, index) {
                              final item = listaOrdenada[index];
                              final kwhMes = controller.consumoMensalItem(item);
                              final reaisMes = controller.custoMensalItem(item);
                              final percentual = totalKwhMes > 0
                                  ? (kwhMes / totalKwhMes)
                                  : 0.0;

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '${item.nome} (${item.marca})',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          Text(
                                            'R\$ ${reaisMes.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color.fromARGB(
                                                  255, 5, 130, 192),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${kwhMes.toStringAsFixed(1)} kWh/mês (${(percentual * 100).toStringAsFixed(0)}% do total) • ${item.tempoUso}h/dia',
                                        style: TextStyle(
                                          color: Colors.grey[700],
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      LinearProgressIndicator(
                                        value: percentual,
                                        backgroundColor: Colors.grey[200],
                                        color: const Color.fromARGB(
                                            255, 5, 130, 192),
                                        minHeight: 6,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    
    );
  }
}