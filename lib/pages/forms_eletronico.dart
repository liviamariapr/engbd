import 'package:appbd/controller/eletronico_controller.dart';
import 'package:appbd/controller/usuario_controller.dart';
import 'package:appbd/models/eletronico.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FormularioEletronico extends StatefulWidget {
  final Eletronico? eletronico; // Opcional: null = novo, preenchido = edição

  const FormularioEletronico({super.key, this.eletronico});

  @override
  State<FormularioEletronico> createState() => _FormularioEletronicoState();
}

class _FormularioEletronicoState extends State<FormularioEletronico> {
  final _nomeFocus = FocusNode();
  final _marcaFocus = FocusNode();
  final _consumoFocus = FocusNode();
  final _tempoUsoFocus = FocusNode();
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};

  bool get _isEditando => widget.eletronico != null;

  @override
  void dispose() {
    _nomeFocus.dispose();
    _marcaFocus.dispose();
    _consumoFocus.dispose();
    _tempoUsoFocus.dispose();
    super.dispose();
  }

  Future<void> submeterFormulario() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }
    _formKey.currentState?.save();

    final usuarioLogado =
        Provider.of<UsuarioController>(context, listen: false).usuarioLogado;
    final usuarioId = widget.eletronico?.usuarioId ?? usuarioLogado?.id;

    if (usuarioId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro: Nenhum usuário autenticado.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final eletronicoSalvo = Eletronico(
      id: widget.eletronico?.id, // Mantém o ID se for edição, ou null se for novo
      nome: _formData['nome'],
      marca: _formData['marca'],
      consumo: _formData['consumo'],
      tempoUso: _formData['tempoUso'],
      usuarioId: usuarioId,
    );

    final controller =
        Provider.of<EletronicoController>(context, listen: false);

    if (_isEditando) {
      await controller.atualizar(eletronicoSalvo);
    } else {
      await controller.salvarNovo(eletronicoSalvo);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          _isEditando ? 'Editar Eletrônico' : 'Novo Eletrônico',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color.fromARGB(255, 231, 240, 245),
          ),
        ),
        actions: [
          IconButton(
            onPressed: submeterFormulario,
            icon: const Icon(
              Icons.save,
              color: Color.fromARGB(255, 231, 240, 245),
            ),
          )
        ],
        backgroundColor: const Color.fromARGB(255, 5, 130, 192),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextFormField(
                initialValue: widget.eletronico?.nome,
                focusNode: _nomeFocus,
                decoration: const InputDecoration(labelText: 'Nome'),
                onSaved: (nome) => _formData['nome'] = nome ?? '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira o nome do eletrônico';
                  }
                  return null;
                },
              ),
              TextFormField(
                initialValue: widget.eletronico?.marca,
                focusNode: _marcaFocus,
                decoration: const InputDecoration(labelText: 'Marca'),
                onSaved: (marca) => _formData['marca'] = marca ?? '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira a marca do eletrônico';
                  }
                  return null;
                },
              ),
              TextFormField(
                initialValue: widget.eletronico?.consumo.toString(),
                focusNode: _consumoFocus,
                decoration: const InputDecoration(labelText: 'Consumo (kWh)'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onSaved: (consumo) => _formData['consumo'] =
                    double.parse((consumo ?? '0').replaceAll(',', '.')),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira o consumo do eletrônico';
                  }
                  if (double.tryParse(value.replaceAll(',', '.')) == null) {
                    return 'Insira um número válido';
                  }
                  return null;
                },
              ),
              TextFormField(
                initialValue: widget.eletronico?.tempoUso.toString(),
                focusNode: _tempoUsoFocus,
                decoration: const InputDecoration(
                    labelText: 'Tempo de Uso (horas/dia)'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onSaved: (tempoUso) => _formData['tempoUso'] =
                    double.parse((tempoUso ?? '0').replaceAll(',', '.')),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira o tempo de uso do eletrônico';
                  }
                  if (double.tryParse(value.replaceAll(',', '.')) == null) {
                    return 'Insira um número válido';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}