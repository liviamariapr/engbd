import 'package:appbd/controller/eletronico_controller.dart';
import 'package:appbd/controller/usuario_controller.dart';
import 'package:appbd/pages/forms_eletronico.dart';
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
    Future.microtask(() {
      if (mounted) {
        final usuarioId = Provider.of<UsuarioController>(context, listen: false)
            .usuarioLogado
            ?.id;

        if (usuarioId != null) {
          Provider.of<EletronicoController>(context, listen: false)
              .buscarEletronicos(usuarioId);
        }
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
                          trailing: Row(
  mainAxisSize: MainAxisSize.min, // <-- Essencial para não estourar a largura (ex: no trailing do ListTile)
  children: [
    IconButton(
      icon: const Icon(Icons.edit, color: Colors.blue),
      onPressed: () {
        Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FormularioEletronico(eletronico: eletronico),
      ),
    );
      },
    ),
    IconButton(
      icon: const Icon(Icons.delete, color: Colors.red),
      onPressed: () {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Confirmar exclusão'),
            content: Text('Tem certeza que deseja excluir ${eletronico.nome}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(ctx).pop(); // Fecha o dialog
                  await controller.excluir(eletronico); // Exclui no banco
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Excluir'),
              ),
            ],
          ),
        );
      },
    ),
  ],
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