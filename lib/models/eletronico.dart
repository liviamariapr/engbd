import 'package:flutter/material.dart';

class Eletronico with ChangeNotifier {
  final int? id;
  final String nome;
  final String marca;
  final double consumo;
  final double tempoUso;
  

  Eletronico({ 
    this.id,
    required this.nome,
    required this.marca,
    required this.consumo,
    required this.tempoUso,
    
  });

  factory Eletronico.fromMap(Map<String,dynamic> map){
    return Eletronico(
      id: map['id'] as int?,
      nome: map['nome'] as String,
      marca: map['marca'] as String,
      consumo: double.parse(map['consumo'].toString()),
      tempoUso: double.parse(map['tempo_uso'].toString()),
    );
  }
  Map<String,dynamic> toMap(){
    return{
      if (id != null) 'id': id,
      'nome': nome,
      'marca':marca,
      'consumo':consumo,
      'tempo_uso':tempoUso
    };
  }
}