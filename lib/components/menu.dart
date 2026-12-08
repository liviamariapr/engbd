import 'package:appbd/utils/rotas.dart';
import 'package:appbd/utils/routes_images.dart';
import 'package:flutter/material.dart';

class MenuComponente extends StatelessWidget {
  const MenuComponente({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child:  Column(
        children: [
          Container(
                height:200,
                width:200,
                child: Image.asset(RotasImagens.logo,
                fit: BoxFit.cover),
              ),
          AppBar(
            title: Text ('Bem-vindo, Usuário!',
            textAlign: TextAlign.center),
            automaticallyImplyLeading: false,
          ),
         
          ListTile(
            leading: Icon(Icons.devices),
            title: Text('Meus Eletrônicos'),
            onTap: ()
            {
              Navigator.of(context).pushReplacementNamed(
                Rotas.MEUS_ELETRONICOS,);
            }
                      ),
          
          Divider(),
          ListTile(
            leading: Icon(Icons.attach_money),
            title: Text('Meus Gastos'),
            onTap: ()
            {
              Navigator.of(context).pop(); // Fecha o Drawer primeiro
    Navigator.of(context).pushNamed(Rotas.MEUS_GASTOS); // Empilha a nova tela (gera botão voltar)
            }
                      )


        ],
      ),
    );
  }
}