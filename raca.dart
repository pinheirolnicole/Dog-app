import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show WebHtmlElementStrategy;

// Grupos em que uma raça pode ser salva
const List<String> listaGrupos = ['Quero ter', 'Já tenho', 'Conheci'];

class Raca {
  int? id; // quem cria o id é o Supabase
  String nome;
  String pais;
  String vida;
  String peso;
  String imagem; // foto da raça, que vem da API
  String credito; // autor da foto, a API pede para mostrar
  String grupo;
  String? foto; // foto enviada pelo usuário, fica no Storage

  Raca({
    this.id,
    required this.nome,
    required this.pais,
    required this.vida,
    required this.peso,
    required this.imagem,
    required this.credito,
    this.grupo = 'Quero ter',
    this.foto,
  });
}

// Mostra a foto da raça. É usado em todas as telas.
Widget imagemRaca(String link, double tamanho) {
  return Image.network(
    link,
    width: tamanho,
    height: tamanho,
    fit: BoxFit.cover,
    // No navegador, o site da API não deixa baixar a imagem pelo código.
    // Com "prefer", o Flutter usa uma tag <img>, que é permitida.
    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
    // Se a imagem não abrir, mostra um ícone no lugar
    errorBuilder: (context, erro, pilha) => Icon(Icons.pets, size: tamanho),
  );
}
