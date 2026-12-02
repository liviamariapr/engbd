import 'package:flutter/material.dart';

class FormularioEletronico extends StatefulWidget {
  const FormularioEletronico({super.key});

  @override
  State<FormularioEletronico> createState() => _FormularioEletronicoState();
}

class _FormularioEletronicoState extends State<FormularioEletronico> {
  final _nomeFocus=FocusNode();
  final _marcaFocus=FocusNode();
  final _consumoFocus=FocusNode();
  final _tempoUsoFocus=FocusNode();
  final _formKey=GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: const Text(
          'Formulário de Eletrônico',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color.fromARGB(255, 231, 240, 245),
          ),
        ),
        actions:[
          IconButton(
            onPressed: () {
              // Ação para salvar o eletrônico
            },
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
                focusNode: _nomeFocus,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira o nome do eletrônico';
                  }
                  return null;
                },
              ),
              TextFormField(
                focusNode: _marcaFocus,
                decoration: const InputDecoration(labelText: 'Marca'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira a marca do eletrônico';
                  }
                  return null;
                },
              ),
              TextFormField(
                focusNode: _consumoFocus,
                decoration: const InputDecoration(labelText: 'Consumo (kWh)'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira o consumo do eletrônico';
                  }
                  return null;
                },
              ),
              TextFormField(
                focusNode: _tempoUsoFocus,
                decoration:
                    const InputDecoration(labelText: 'Tempo de Uso (horas/dia)'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira o tempo de uso do eletrônico';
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