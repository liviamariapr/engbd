import 'package:appbd/controller/eletronico_controller.dart';
import 'package:appbd/controller/usuario_controller.dart';
import 'package:appbd/models/usuario.dart';
import 'package:appbd/utils/rotas.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CadastroUsuarioPage extends StatefulWidget {
  const CadastroUsuarioPage({super.key});

  @override
  State<CadastroUsuarioPage> createState() => _CadastroUsuarioPageState();
}

class _CadastroUsuarioPageState extends State<CadastroUsuarioPage> {
  final _formKey = GlobalKey<FormState>();

  // Controla a especialização disjunta: 'DOMICILIO' ou 'EMPRESA'
  String _tipoSelecionado = 'DOMICILIO';
  bool _ocultarSenha = true;

  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _responsavelController = TextEditingController();
  final _cnpjController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    _enderecoController.dispose();
    _responsavelController.dispose();
    _cnpjController.dispose();
    super.dispose();
  }

  Future<void> _salvarCadastro() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // Instancia a subclasse correspondente à escolha do usuário
    final Usuario novoUsuario = _tipoSelecionado == 'DOMICILIO'
        ? Domicilio(
            email: _emailController.text.trim(),
            senha: _senhaController.text,
            endereco: _enderecoController.text.trim(),
            responsavel: _responsavelController.text.trim(),
          )
        : Empresa(
            email: _emailController.text.trim(),
            senha: _senhaController.text,
            endereco: _enderecoController.text.trim(),
            cnpj: _cnpjController.text.trim(),
          );

    final usuarioController =
        Provider.of<UsuarioController>(context, listen: false);
    final eletronicoController =
        Provider.of<EletronicoController>(context, listen: false);

    try {
      // 1. Grava nas tabelas 'usuario' e ('domicilio' ou 'empresa') no PostgreSQL
      await usuarioController.salvarNovo(novoUsuario);

      // 2. Autentica o usuário recém-criado para obter o ID gerado no banco
      final logado = await usuarioController.login(
        novoUsuario.email,
        novoUsuario.senha,
      );

      if (!mounted) return;

      if (logado && usuarioController.usuarioLogado?.id != null) {
        // Garante que a lista de eletrônicos comece vazia para o novo usuário
        eletronicoController.limparDados();

        Navigator.of(context).pushNamedAndRemoveUntil(
          Rotas.MEUS_ELETRONICOS,
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao criar conta: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final carregando = Provider.of<UsuarioController>(context).carregando;
    const corPrincipal = Color.fromARGB(255, 5, 130, 192);
    final isDomicilio = _tipoSelecionado == 'DOMICILIO';

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Criar Conta',
          style: TextStyle(color: Color.fromARGB(255, 231, 240, 245)),
        ),
        backgroundColor: corPrincipal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Selecione o tipo de perfil:',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Seletor da especialização (Domicílio vs Empresa)
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: 'DOMICILIO',
                    label: Text('Domicílio'),
                    icon: Icon(Icons.home),
                  ),
                  ButtonSegment<String>(
                    value: 'EMPRESA',
                    label: Text('Empresa'),
                    icon: Icon(Icons.business),
                  ),
                ],
                selected: {_tipoSelecionado},
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                    (states) => states.contains(WidgetState.selected)
                        ? const Color.fromARGB(40, 5, 130, 192)
                        : null,
                  ),
                ),
                onSelectionChanged: (novaSelecao) {
                  setState(() {
                    _tipoSelecionado = novaSelecao.first;
                  });
                },
              ),
              const SizedBox(height: 20),

              // Campo condicional conforme a especialização escolhida
              if (isDomicilio)
                TextFormField(
                  controller: _responsavelController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do Responsável',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (isDomicilio &&
                        (value == null || value.trim().isEmpty)) {
                      return 'Informe o nome do responsável';
                    }
                    return null;
                  },
                )
              else
                TextFormField(
                  controller: _cnpjController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'CNPJ',
                    hintText: '00.000.000/0001-00',
                    prefixIcon: Icon(Icons.badge_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (!isDomicilio &&
                        (value == null || value.trim().isEmpty)) {
                      return 'Informe o CNPJ da empresa';
                    }
                    return null;
                  },
                ),

              const SizedBox(height: 14),

              // Endereço (presente em ambas as especializações)
              TextFormField(
                controller: _enderecoController,
                decoration: InputDecoration(
                  labelText: isDomicilio
                      ? 'Endereço Residencial'
                      : 'Endereço Comercial',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe o endereço';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // E-mail (atributo da superclasse Usuario)
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe o e-mail';
                  }
                  if (!value.contains('@')) {
                    return 'E-mail inválido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Senha (atributo da superclasse Usuario)
              TextFormField(
                controller: _senhaController,
                obscureText: _ocultarSenha,
                decoration: InputDecoration(
                  labelText: 'Senha',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _ocultarSenha ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() => _ocultarSenha = !_ocultarSenha);
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.length < 4) {
                    return 'A senha deve ter pelo menos 4 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: carregando ? null : _salvarCadastro,
                style: ElevatedButton.styleFrom(
                  backgroundColor: corPrincipal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: carregando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        isDomicilio
                            ? 'Cadastrar Domicílio'
                            : 'Cadastrar Empresa',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}