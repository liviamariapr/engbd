import 'package:appbd/controller/eletronico_controller.dart';
import 'package:appbd/controller/usuario_controller.dart';
import 'package:appbd/models/usuario.dart';
import 'package:appbd/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EditarUsuarioPage extends StatefulWidget {
  const EditarUsuarioPage({super.key});

  @override
  State<EditarUsuarioPage> createState() => _EditarUsuarioPageState();
}

class _EditarUsuarioPageState extends State<EditarUsuarioPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _emailController;
  late final TextEditingController _senhaController;
  late final TextEditingController _enderecoController;
  late final TextEditingController _responsavelController;
  late final TextEditingController _cnpjController;

  bool _ocultarSenha = true;

  @override
  void initState() {
    super.initState();
    final usuario =
        Provider.of<UsuarioController>(context, listen: false).usuarioLogado;

    _emailController = TextEditingController(text: usuario?.email ?? '');
    _senhaController = TextEditingController(text: usuario?.senha ?? '');
    _enderecoController = TextEditingController(text: usuario?.endereco ?? '');
    _responsavelController = TextEditingController(
      text: usuario is Domicilio ? usuario.responsavel : '',
    );
    _cnpjController = TextEditingController(
      text: usuario is Empresa ? usuario.cnpj : '',
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    _enderecoController.dispose();
    _responsavelController.dispose();
    _cnpjController.dispose();
    super.dispose();
  }

  Future<void> _salvarAlteracoes(Usuario usuarioAtual) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final Usuario usuarioAtualizado = usuarioAtual is Domicilio
        ? Domicilio(
            id: usuarioAtual.id,
            email: _emailController.text.trim(),
            senha: _senhaController.text,
            endereco: _enderecoController.text.trim(),
            responsavel: _responsavelController.text.trim(),
          )
        : Empresa(
            id: usuarioAtual.id,
            email: _emailController.text.trim(),
            senha: _senhaController.text,
            endereco: _enderecoController.text.trim(),
            cnpj: _cnpjController.text.trim(),
          );

    final usuarioController =
        Provider.of<UsuarioController>(context, listen: false);

    try {
      await usuarioController.atualizar(usuarioAtualizado);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dados atualizados com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao atualizar perfil: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _confirmarExclusao(Usuario usuarioAtual) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Conta'),
        content: const Text(
          'Tem certeza que deseja excluir sua conta? Todos os seus eletrônicos cadastrados também serão removidos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    final usuarioController =
        Provider.of<UsuarioController>(context, listen: false);
    final eletronicoController =
        Provider.of<EletronicoController>(context, listen: false);

    try {
      await usuarioController.excluir(usuarioAtual);
      eletronicoController.limparDados();
      usuarioController.logout();

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao excluir conta: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuarioController = Provider.of<UsuarioController>(context);
    final usuario = usuarioController.usuarioLogado;
    const corPrincipal = Color.fromARGB(255, 5, 130, 192);

    if (usuario == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Meu Perfil')),
        body: const Center(child: Text('Nenhum usuário autenticado.')),
      );
    }

    final isDomicilio = usuario is Domicilio;

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Editar Perfil',
          style: TextStyle(color: Color.fromARGB(255, 231, 240, 245)),
        ),
        backgroundColor: corPrincipal,
        actions: [
          IconButton(
            onPressed: usuarioController.carregando
                ? null
                : () => _salvarAlteracoes(usuario),
            icon: const Icon(Icons.save, color: Colors.white),
            tooltip: 'Salvar alterações',
          ),
        ],
      ),
      backgroundColor: const Color.fromARGB(255, 240, 246, 250),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Indicador do tipo de conta (somente leitura)
              Card(
                color: const Color.fromARGB(255, 171, 212, 240),
                child: ListTile(
                  leading: Icon(
                    isDomicilio ? Icons.home : Icons.business,
                    color: corPrincipal,
                  ),
                  title: Text(
                    isDomicilio ? 'Conta Domicílio' : 'Conta Empresa',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  
                ),
              ),
              const SizedBox(height: 16),

              // Campo específico da especialização
              if (isDomicilio)
                TextFormField(
                  controller: _responsavelController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do Responsável',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Informe o responsável' : null,
                )
              else
                TextFormField(
                  controller: _cnpjController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'CNPJ',
                    prefixIcon: Icon(Icons.badge_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Informe o CNPJ' : null,
                ),

              const SizedBox(height: 14),
              TextFormField(
                controller: _enderecoController,
                decoration: const InputDecoration(
                  labelText: 'Endereço',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Informe o endereço' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || !v.contains('@')) ? 'E-mail inválido' : null,
              ),
              const SizedBox(height: 14),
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
                validator: (v) =>
                    (v == null || v.length < 4) ? 'Mínimo 4 caracteres' : null,
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: usuarioController.carregando
                    ? null
                    : () => _salvarAlteracoes(usuario),
                style: ElevatedButton.styleFrom(
                  backgroundColor: corPrincipal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Salvar Alterações',
                  style: TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: usuarioController.carregando
                    ? null
                    : () => _confirmarExclusao(usuario),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Excluir Minha Conta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}