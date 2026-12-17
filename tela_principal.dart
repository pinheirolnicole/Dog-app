import 'package:flutter/material.dart';
import 'busca.dart';
import 'database.dart';
import 'detalhes.dart';
import 'raca.dart';

class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  final Database db = Database();
  List<Raca> racas = [];
  bool carregando = true;
  String erro = '';

  @override
  void initState() {
    super.initState();
    atualizarLista();
  }

  Future<void> atualizarLista() async {
    try {
      final lista = await db.listar();
      if (!mounted) return;
      setState(() {
        racas = lista;
        erro = '';
        carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        erro = 'Não foi possível carregar as raças.';
        carregando = false;
      });
    }
  }

  // Abre outra tela e, quando ela fecha, atualiza a lista
  Future<void> abrirTela(Widget tela) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => tela),
    );
    atualizarLista();
  }

  // Monta a lista só com as raças daquele grupo
  Widget listaPorGrupo(String grupo) {
    final filtradas = racas.where((r) => r.grupo == grupo).toList();

    if (filtradas.isEmpty) {
      return const Center(child: Text('Nenhuma raça aqui ainda.'));
    }

    return ListView.builder(
      itemCount: filtradas.length,
      itemBuilder: (context, index) {
        final raca = filtradas[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: ListTile(
            leading: imagemRaca(raca.imagem, 50),
            title: Text(raca.nome),
            subtitle: Text('${raca.pais}\n${raca.credito}'),
            isThreeLine: true,
            // Mostra o ícone se o usuário já enviou uma foto
            trailing: raca.foto != null ? const Icon(Icons.image) : null,
            onTap: () => abrirTela(Detalhes(raca: raca)),
          ),
        );
      },
    );
  }

  Widget corpo() {
    if (carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (erro != '') {
      return Center(child: Text(erro));
    }
    return TabBarView(
      children: [for (var grupo in listaGrupos) listaPorGrupo(grupo)],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: listaGrupos.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dog App'),
          bottom: TabBar(
            tabs: [for (var grupo in listaGrupos) Tab(text: grupo)],
          ),
        ),
        body: corpo(),
        floatingActionButton: FloatingActionButton(
          onPressed: () => abrirTela(const Busca()),
          tooltip: 'Buscar raça',
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
