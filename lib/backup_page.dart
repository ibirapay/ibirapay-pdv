// Settings > Backup e planilhas: encrypted copy of the sales database, verification, staged restore, CSV export.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'backup_crypto.dart';
import 'backup_db.dart';
import 'db.dart';
import 'seed_backup.dart' show backupDir, pickBackupFile;

class BackupSection extends StatefulWidget {
  const BackupSection({super.key, required this.db});
  final AppDb db;

  @override
  State<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends State<BackupSection> {
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  bool _busy = false;
  String? _msg;
  bool _bad = false;
  int _csvDays = 0; // 0 = everything

  @override
  void dispose() {
    _pw.dispose();
    _pw2.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String> Function() job) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _msg = null;
    });
    try {
      final m = await job();
      if (mounted) {
        setState(() {
          _msg = m;
          _bad = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _msg = '$e';
          _bad = true;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String> _backup() async {
    if (_pw.text != _pw2.text) throw BackupError('a confirmação da senha não bate');
    final path = await writeDbBackup(widget.db, _pw.text, dir: await backupDir());
    return 'Backup gravado e conferido:\n$path\nGuarde uma cópia fora do aparelho (pendrive) e a senha em lugar seguro.';
  }

  /// The newest backup in the shop folder, or the one the operator picks from the device (Android hides files an
  /// earlier install created).
  Future<File?> _choose() async {
    final listed = await listDbBackups(await backupDir());
    if (!mounted) return null;
    final picked = await showDialog<Object>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Qual backup?'),
        children: [
          for (final f in listed.take(8))
            SimpleDialogOption(onPressed: () => Navigator.pop(ctx, f), child: Text(f.uri.pathSegments.last)),
          if (Platform.isAndroid)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, 'pick'),
              child: const Text('Procurar no aparelho...'),
            ),
          if (listed.isEmpty && !Platform.isAndroid)
            const Padding(padding: EdgeInsets.all(16), child: Text('Nenhum backup na pasta')),
        ],
      ),
    );
    if (picked is File) return picked;
    if (picked == 'pick') {
      final bytes = await pickBackupFile();
      if (bytes == null) return null;
      final tmp = await getTemporaryDirectory();
      return File('${tmp.path}/escolhido.ibirapaydb').writeAsBytes(bytes, flush: true);
    }
    return null;
  }

  Future<String> _verify() async {
    final f = await _choose();
    if (f == null) return 'Nenhum backup escolhido';
    final i = await verifyDbBackup(f, _pw.text);
    return 'Backup íntegro: ${describeBackup(i)}.';
  }

  Future<String> _restore() async {
    final f = await _choose();
    if (f == null) return 'Nenhum backup escolhido';
    final info = await verifyDbBackup(f, _pw.text);
    if (!mounted) return '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restaurar este backup?'),
        content: Text(
          '${describeBackup(info)}.\n\n'
          'Tudo o que está neste aparelho agora será trocado por isso quando o aplicativo for reaberto. '
          'Os dados atuais ficam guardados ao lado, como cópia de segurança.\n\n'
          'ATENÇÃO: vendas, Pix e cripto recebidos e devoluções enviadas DEPOIS dessa data não estarão no banco restaurado. '
          'Restaurar serve para um aparelho perdido ou estragado; depois, confira o que entrou e o que foi devolvido desde então.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Voltar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Restaurar')),
        ],
      ),
    );
    if (ok != true) return 'Nada foi alterado';
    final support = await getApplicationSupportDirectory();
    await stageRestore(f, _pw.text, File('${support.path}/pdv.sqlite'));
    return 'Restauração agendada. Feche e abra o aplicativo (ou reinicie o aparelho) para concluir.';
  }

  Future<String> _csv() async {
    final since = _csvDays == 0 ? null : DateTime.now().subtract(Duration(days: _csvDays));
    final dir = await writeCsv(widget.db, await backupDir(), since: since);
    return 'Planilhas gravadas em:\n${dir.path}\n(abrem no Excel/LibreOffice; separador ponto e vírgula)';
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Backup cifrado do banco de vendas', style: t.titleMedium),
        const SizedBox(height: 4),
        const Text(
          'Uma cópia de tudo (vendas, caixas, estoque), protegida por uma senha de 12 caracteres ou mais. Sem a senha ninguém abre o arquivo, nem nós.',
        ),
        TextField(
          controller: _pw,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Senha do backup'),
        ),
        TextField(
          controller: _pw2,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Repita a senha (só para criar)'),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: _busy ? null : () => _run(_backup),
              icon: const Icon(Icons.save_alt),
              label: const Text('Fazer backup agora'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _run(_verify),
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('Conferir um backup'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _run(_restore),
              icon: const Icon(Icons.restore),
              label: const Text('Restaurar'),
            ),
          ],
        ),
        if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
        if (_msg != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_msg!, style: TextStyle(color: _bad ? Theme.of(context).colorScheme.error : null)),
          ),
        const Divider(height: 40),
        Text('Planilhas (CSV)', style: t.titleMedium),
        const SizedBox(height: 4),
        const Text('Vendas, itens, pagamentos, caixas, movimentos, estoque e estornos, para o contador ou para você.'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final (days, label) in [(0, 'Tudo'), (30, 'Últimos 30 dias'), (7, 'Últimos 7 dias')])
              ChoiceChip(
                label: Text(label),
                selected: _csvDays == days,
                onSelected: (_) => setState(() => _csvDays = days),
              ),
          ],
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _busy ? null : () => _run(_csv),
          icon: const Icon(Icons.table_chart_outlined),
          label: const Text('Exportar planilhas'),
        ),
      ],
    );
  }
}
