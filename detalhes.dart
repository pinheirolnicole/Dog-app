import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'database.dart';
import 'raca.dart';

class Detalhes extends StatefulWidget {
  const Detalhes({super.key, required this.raca});

  final Raca raca;

  @override
  State<Detalhes> createState() => _DetalhesState();
}

class _DetalhesState extends State<Detalhes> {
  final Database db = Database();
  bool enviando = false;

  void mostrarMensagem(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> mudarGrupo(String novoGrupo) async {
    try {
      await db.editarGrupo(widget.raca.id!, novoGrupo);
      if (!mounted) return;
      setState(() => widget.raca.grupo = novoGrupo);
    } catch (e) {
      mostrarMensagem('Erro ao mudar o grupo.');
    }
  }

  Future<void> escolherFoto() async {
    final arquivos = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );
    if (arquivos.isEmpty) return; // o usuário cancelou

    setState(() => enviando = true);
    try {
      final arquivo = arquivos.first;
      final bytes = await arquivo.readAsBytes();
      final extensao = arquivo.name.split('.').last.toLowerCase();

      final link = await db.enviarFoto(widget.raca, bytes, extensao);
      widget.raca.foto = link;
      mostrarMensagem('Foto enviada!');
    } catch (e) {
      mostrarMensagem('Erro ao enviar a foto (o limite é 5 MB).');
    }
    if (!mounted) return;
    setState(() => enviando = false);
  }

  Future<void> excluirRaca() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir raça'),
        content: const Text('A foto que você enviou também será apagada.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    try {
      await db.excluir(widget.raca);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      mostrarMensagem('Erro ao excluir a raça.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final raca = widget.raca;

    return Scaffold(
      appBar: AppBar(
        title: Text(raca.nome),
        actions: [
          IconButton(
            onPressed: excluirRaca,
            tooltip: 'Excluir',
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            children: [
              imagemRaca(raca.imagem, 200),
              Text(raca.credito, style: const TextStyle(fontSize: 11)),
              const SizedBox(height: 10),
              Text('País de origem: ${raca.pais}'),
              Text('Expectativa de vida: ${raca.vida}'),
              Text('Peso do macho: ${raca.peso}'),
              const SizedBox(height: 10),
              DropdownButton<String>(
                value: raca.grupo,
                items: [
                  for (var grupo in listaGrupos)
                    DropdownMenuItem(value: grupo, child: Text(grupo)),
                ],
                onChanged: (valor) => mudarGrupo(valor!),
              ),
              const SizedBox(height: 20),
              if (raca.foto != null)
                Image.network(raca.foto!, height: 400)
              else
                const Text('Você ainda não enviou uma foto.'),
              const SizedBox(height: 20),
              if (enviando)
                const CircularProgressIndicator()
              else
                ElevatedButton.icon(
                  onPressed: escolherFoto,
                  icon: const Icon(Icons.upload),
                  label: const Text('Enviar foto do cachorro'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
