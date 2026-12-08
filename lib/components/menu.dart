import 'package:appbd/controller/eletronico_controller.dart';
import 'package:appbd/controller/usuario_controller.dart';
import 'package:appbd/pages/configuracoes_usuario_page.dart';
import 'package:appbd/pages/login_page.dart';
import 'package:appbd/utils/rotas.dart';
import 'package:appbd/utils/routes_images.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MenuComponente extends StatelessWidget {
  const MenuComponente({super.key});
  

  @override
  Widget build(BuildContext context) {
    final usuario = Provider.of<UsuarioController>(context).usuarioLogado;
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
            title: Text ('Olá, ${usuario?.nomeExibicao ?? 'Usuário'}!',
            textAlign: TextAlign.center),
            automaticallyImplyLeading: false,
          ),
         
          ListTile(
            leading: Icon(Icons.devices),
            title: Text('Meus Eletrônicos'),
            onTap: ()
            {
              Navigator.of(context).pushNamed(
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
                      ),
                      const Divider(),
ListTile(
  leading: const Icon(Icons.person),
  title: const Text('Meu Perfil'),
  onTap: () {
    Navigator.of(context).pop(); // Fecha o Drawer
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const EditarUsuarioPage()),
    );
  },
),
          const Divider(),

      ListTile(
    leading: const Icon(Icons.logout, color: Colors.red),
    title: const Text('Sair', style: TextStyle(color: Colors.red)),
    onTap: () {
       Provider.of<EletronicoController>(context, listen: false).limparDados();
        Provider.of<UsuarioController>(context, listen: false).logout();
        Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  },
),




        ],
      ),
    );
  }
}