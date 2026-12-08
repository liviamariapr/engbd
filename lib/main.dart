import 'package:appbd/controller/eletronico_controller.dart';
import 'package:appbd/controller/usuario_controller.dart';
import 'package:appbd/dao/eletronico_dao_postgres.dart';
import 'package:appbd/dao/usuario_dao_postgres.dart';

import 'package:appbd/pages/eletronicos_page.dart';
import 'package:appbd/pages/forms_eletronico.dart';
import 'package:appbd/pages/inicio_page.dart';
import 'package:appbd/pages/login_page.dart';
import 'package:appbd/pages/meus_gastos_page.dart';
import 'package:appbd/utils/rotas.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
      create: (_) => UsuarioController(UsuarioDaoPostgres()),
    ),
        ChangeNotifierProvider(
          create: (_) => EletronicoController(EletronicoDaoPostgres()),
        ),
      ],
      child: MaterialApp(
        title: 'Ecotrack',
        theme: ThemeData(
         
          colorScheme: .fromSeed(seedColor: Colors.deepPurple),
        ),
        home: const LoginPage(),
        routes:{
          Rotas.MEUS_ELETRONICOS:(context)=>const EletronicosPagina(),
          Rotas.FORMS_ELETRONICO:(context)=>const FormularioEletronico(),
          Rotas.MEUS_GASTOS:(context)=>const MeusGastosPage(),
          Rotas.TELA_INICIAL:(context)=>const TelaInicial(),
        }
      ),
    );
  }
}

