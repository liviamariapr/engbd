import 'package:appbd/controller/eletronico_controller.dart';
import 'package:appbd/utils/rotas.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EletronicosPagina extends StatefulWidget {
  const EletronicosPagina({super.key});

  @override
  State<EletronicosPagina> createState() => _EletronicosPaginaState();
}

class _EletronicosPaginaState extends State<EletronicosPagina> {
  @override
  void initState() {
    super.initState();
    // Busca os eletrônicos no PostgreSQL uma única vez ao abrir a tela
    Future.microtask(() {
      if (mounted) {
        Provider.of<EletronicoController>(context, listen: false).buscarEletronicos();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<EletronicoController>(context);
    final listaEletronicos = controller.eletronicos;

    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: const Text(
          'Meus Eletrônicos',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color.fromARGB(255, 231, 240, 245),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 5, 130, 192),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed(
                Rotas.FORMS_ELETRONICO,
              );
            },
            icon: const Icon(
              Icons.add,
              color: Color.fromARGB(255, 231, 240, 245),
            ),
          )
        ],
      ),
      body: controller.carregando
          ? const Center(child: CircularProgressIndicator())
          : listaEletronicos.isEmpty
              ? const Center(child: Text('Nenhum eletrônico cadastrado.'))
              : ListView.builder(
                  itemCount: listaEletronicos.length,
                  itemBuilder: (ctx, i) {
                    final eletronico = listaEletronicos[i];

                    return Column(
                      children: [
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color.fromARGB(255, 5, 130, 192),
                            child: Icon(Icons.electrical_services, color: Colors.white),
                          ),
                          title: Text(
                            eletronico.nome,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Marca: ${eletronico.marca} • Uso: ${eletronico.tempoUso}h/dia',
                          ),
                          trailing: Text(
                            '${eletronico.consumo} kWh',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 5, 130, 192),
                            ),
                          ),
                        ),
                        const Divider(),
                      ],
                    );
                  },
                ),
    );
  }
}