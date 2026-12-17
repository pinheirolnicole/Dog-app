import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'raca.dart';

class Database {
  final supabase = Supabase.instance.client;

  // ---------- TABELA racas ----------

  Future<void> incluir(Raca r) async {
    await supabase.from('racas').insert({
      'nome': r.nome,
      'pais': r.pais,
      'vida': r.vida,
      'peso': r.peso,
      'imagem': r.imagem,
      'credito': r.credito,
      'grupo': r.grupo,
    });
  }

  Future<List<Raca>> listar() async {
    final dados = await supabase.from('racas').select().order('nome');

    List<Raca> racas = [];
    for (var item in dados) {
      racas.add(
        Raca(
          id: item['id'],
          nome: item['nome'],
          pais: item['pais'],
          vida: item['vida'],
          peso: item['peso'],
          imagem: item['imagem'],
          credito: item['credito'],
          grupo: item['grupo'],
          foto: item['foto'],
        ),
      );
    }
    return racas;
  }

  // Verifica se a raça já foi salva, para não repetir
  Future<bool> jaExiste(Raca r) async {
    final dados = await supabase.from('racas').select().eq('nome', r.nome);
    return dados.isNotEmpty;
  }

  Future<void> editarGrupo(int id, String grupo) async {
    await supabase.from('racas').update({'grupo': grupo}).eq('id', id);
  }

  Future<void> excluir(Raca r) async {
    await supabase.from('racas').delete().eq('id', r.id!);
    if (r.foto != null) {
      await excluirFoto(r.foto!);
    }
  }

  // ---------- STORAGE (bucket cachorros) ----------

  // Envia a foto, salva o link dela na tabela e devolve esse link
  Future<String> enviarFoto(Raca r, Uint8List bytes, String extensao) async {
    final bucket = supabase.storage.from('cachorros');
    final tipo = extensao == 'png' ? 'image/png' : 'image/jpeg';

    // O horário no nome evita dois arquivos com nomes iguais
    final horario = DateTime.now().millisecondsSinceEpoch;
    final nomeArquivo = 'cachorro_${r.id}_$horario.$extensao';

    await bucket.uploadBinary(
      nomeArquivo,
      bytes,
      fileOptions: FileOptions(contentType: tipo),
    );

    final link = bucket.getPublicUrl(nomeArquivo);
    await supabase.from('racas').update({'foto': link}).eq('id', r.id!);

    // Se já tinha uma foto antiga, apaga do bucket
    if (r.foto != null) {
      await excluirFoto(r.foto!);
    }
    return link;
  }

  Future<void> excluirFoto(String link) async {
    // O nome do arquivo é a última parte do link
    final nomeArquivo = link.split('/').last;
    await supabase.storage.from('cachorros').remove([nomeArquivo]);
  }
}
