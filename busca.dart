import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'database.dart';
import 'raca.dart';

class Busca extends StatefulWidget {
  const Busca({super.key});

  @override
  State<Busca> createState() => _BuscaState();
}

class _BuscaState extends State<Busca> {
  final Database db = Database();
  List<Raca> todas = []; // todas as raças que vieram da API
  List<Raca> resultados = []; // só as que aparecem na tela
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    carregarRacas();
  }

  void mostrarMensagem(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  // Consulta a API dogapi.dog
  Future<void> carregarRacas() async {
    try {
      // Sem o page[size], a API devolve só 30 raças
      final url = Uri.parse(
        'https://dogapi.dog/api/v2/breeds?page[size]=1000',
      );
      final response = await http.get(url);

      if (response.statusCode != 200) {
        mostrarMensagem('A API não respondeu. Tente de novo.');
      } else {
        final jsonData = json.decode(utf8.decode(response.bodyBytes));

        List<Raca> lista = [];
        for (var item in jsonData['data']) {
          final dados = item['attributes'];
          final vida = dados['life'];
          final peso = dados['male_weight'];
          final imagem = dados['images'][0]; // usa a primeira foto
          final autor = imagem['attribution']['author'] ?? 'autor desconhecido';
          final licenca = imagem['attribution']['license'];

          lista.add(
            Raca(
              nome: dados['name'],
              pais: dados['origin']['country'] ?? 'Não informado',
              vida: '${vida['min']} a ${vida['max']} anos',
              peso: '${peso['min']} a ${peso['max']} kg',
              imagem: imagem['medium'],
              credito: 'Foto: $autor ($licenca)',
            ),
          );
        }
        if (!mounted) return;
        setState(() {
          todas = lista;
          resultados = lista;
        });
      }
    } catch (e) {
      mostrarMensagem('Erro ao buscar. Verifique a internet.');
    }

    if (!mounted) return;
    setState(() => carregando = false);
  }

  // Mostra só as raças que têm o texto digitado no nome
  void filtrar(String texto) {
    final busca = texto.trim().toLowerCase();
    setState(() {
      resultados = todas
          .where((r) => r.nome.toLowerCase().contains(busca))
          .toList();
    });
  }

  Future<void> salvar(Raca raca) async {
    try {
      if (await db.jaExiste(raca)) {
        mostrarMensagem('Essa raça já está salva.');
        return;
      }
      await db.incluir(raca);
      mostrarMensagem('${raca.nome} foi salva em Quero ter!');
    } catch (e) {
      mostrarMensagem('Erro ao salvar a raça.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar raça')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: filtrar,
              decoration: const InputDecoration(
                labelText: 'Nome da raça (em inglês)',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.search),
              ),
            ),
          ),
          if (carregando) const CircularProgressIndicator(),
          if (!carregando && resultados.isEmpty)
            const Text('Nenhuma raça encontrada.'),
          Expanded(
            child: ListView.builder(
              itemCount: resultados.length,
              itemBuilder: (context, index) {
                final raca = resultados[index];
                return ListTile(
                  leading: imagemRaca(raca.imagem, 50),
                  title: Text(raca.nome),
                  subtitle: Text('${raca.pais}\n${raca.credito}'),
                  isThreeLine: true,
                  trailing: IconButton(
                    onPressed: () => salvar(raca),
                    tooltip: 'Salvar',
                    icon: const Icon(Icons.add_circle),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
