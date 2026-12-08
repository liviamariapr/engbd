import 'package:appbd/components/menu.dart';
import 'package:appbd/pages/meus_gastos_page.dart';
import 'package:appbd/utils/rotas.dart';
import 'package:appbd/utils/routes_images.dart';
import 'package:flutter/material.dart';

class TelaInicial extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: const Text(
          'Tela Inicial',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color.fromARGB(255, 231, 240, 245),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 5, 130, 192),
    actions: [
          IconButton(
            onPressed: () {
              // Ir para edicao de conta
            },
            icon: const Icon(
              Icons.settings,
              color: Color.fromARGB(255, 231, 240, 245),
            ),
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              RotasImagens.logo,
              width: 400,
              height: 400),
            SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed(Rotas.MEUS_ELETRONICOS);
                  },
                  child: const Text('Meus Eletrônicos'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () {
                   Navigator.of(context).push(
  MaterialPageRoute(builder: (context) => const MeusGastosPage()),
);
                  },
                  child: const Text('Meus Gastos'),
                ),
              ],
            ),
             
          ],
        ),
      ),
      drawer:  MenuComponente(),
    );

  }
}