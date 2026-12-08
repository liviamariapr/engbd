import 'package:appbd/components/menu.dart';
import 'package:appbd/controller/eletronico_controller.dart';
import 'package:appbd/controller/usuario_controller.dart';
import 'package:appbd/models/usuario.dart';
import 'package:appbd/pages/configuracoes_usuario_page.dart';
import 'package:appbd/pages/meus_gastos_page.dart';
import 'package:appbd/utils/rotas.dart';
import 'package:appbd/utils/routes_images.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TelaInicial extends StatefulWidget {
  const TelaInicial({super.key});

  @override
  State<TelaInicial> createState() => _TelaInicialState();
}

class _TelaInicialState extends State<TelaInicial> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final usuarioId = Provider.of<UsuarioController>(context, listen: false)
          .usuarioLogado
          ?.id;
      final eletronicoCtrl =
          Provider.of<EletronicoController>(context, listen: false);

      if (usuarioId != null && eletronicoCtrl.eletronicos.isEmpty) {
        eletronicoCtrl.buscarEletronicos(usuarioId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final usuario = Provider.of<UsuarioController>(context).usuarioLogado;
    final eletronicoCtrl = Provider.of<EletronicoController>(context);
    const corPrincipal = Color.fromARGB(255, 5, 130, 192);
    final isDomicilio = usuario is Domicilio;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 240, 246, 250),
      appBar: AppBar(
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Tela Inicial',
          style: TextStyle(color: Color.fromARGB(255, 231, 240, 245)),
        ),
        backgroundColor: corPrincipal,
        actions: [
          IconButton(
            tooltip: 'Configurações do Perfil',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EditarUsuarioPage()),
              );
            },
            icon: const Icon(
              Icons.settings,
              color: Color.fromARGB(255, 231, 240, 245),
            ),
          ),
        ],
      ),
      drawer: const MenuComponente(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cabeçalho curvo com boas-vindas e badge do tipo de conta
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              decoration: const BoxDecoration(
                color: corPrincipal,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    child: Icon(
                      isDomicilio ? Icons.home_rounded : Icons.business_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Olá, ${usuario?.nomeExibicao ?? 'Usuário'}!',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isDomicilio ? 'Perfil Domicílio' : 'Perfil Empresa',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo em tamanho equilibrado
                  Center(
                    child: Image.asset(
                      RotasImagens.logo,
                      height: 150,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Card de Resumo Rápido de Consumo
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _IndicadorResumo(
                            icone: Icons.electrical_services,
                            titulo: 'Aparelhos',
                            valor: '${eletronicoCtrl.eletronicos.length}',
                            cor: corPrincipal,
                          ),
                          Container(
                              height: 40, width: 1, color: Colors.grey[300]),
                          _IndicadorResumo(
                            icone: Icons.bolt,
                            titulo: 'Consumo/Mês',
                            valor:
                                '${eletronicoCtrl.totalKwhMes.toStringAsFixed(0)} kWh',
                            cor: Colors.orange[700]!,
                          ),
                          Container(
                              height: 40, width: 1, color: Colors.grey[300]),
                          _IndicadorResumo(
                            icone: Icons.attach_money,
                            titulo: 'Estimativa',
                            valor:
                                'R\$ ${eletronicoCtrl.totalReaisMes.toStringAsFixed(2)}',
                            cor: Colors.green[700]!,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'Acesso Rápido',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Botões transformados em Cards interativos
                  Row(
                    children: [
                      Expanded(
                        child: _CardAcao(
                          titulo: 'Meus\nEletrônicos',
                          subtitulo: 'Gerenciar aparelhos',
                          icone: Icons.devices_other_rounded,
                          cor: corPrincipal,
                          onTap: () {
                            Navigator.of(context)
                                .pushNamed(Rotas.MEUS_ELETRONICOS);
                          },
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _CardAcao(
                          titulo: 'Meus\nGastos',
                          subtitulo: 'Ver fatura estimada',
                          icone: Icons.bar_chart_rounded,
                          cor: const Color.fromARGB(255, 16, 150, 120),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const MeusGastosPage(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IndicadorResumo extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String valor;
  final Color cor;

  const _IndicadorResumo({
    required this.icone,
    required this.titulo,
    required this.valor,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icone, color: cor, size: 22),
        const SizedBox(height: 4),
        Text(
          valor,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        Text(
          titulo,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
      ],
    );
  }
}

class _CardAcao extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icone;
  final Color cor;
  final VoidCallback onTap;

  const _CardAcao({
    required this.titulo,
    required this.subtitulo,
    required this.icone,
    required this.cor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icone, color: cor, size: 28),
            ),
            const SizedBox(height: 14),
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitulo,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}