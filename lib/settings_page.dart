// The first-run wizard and the settings screen: the same four sections, the wizard in order and mandatory,
// the settings opened from the till behind the PIN. Each section saves through settings_logic.dart.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'activate_page.dart';
import 'backup_crypto.dart';
import 'build_info.dart';
import 'backup_page.dart';
import 'cash_page.dart';
import 'db.dart';
import 'device_section.dart';
import 'error_log.dart';
import 'infinitetap.dart';
import 'mail_outbox.dart';
import 'lightning.dart';
import 'lndhub.dart';
import 'mercadopago.dart';
import 'printer.dart';
import 'qr_scan_page.dart';
import 'qr_values.dart';
import 'screen_sleep.dart';
import 'secret_store.dart';
import 'seed_backup.dart';
import 'signup.dart';
import 'settings_logic.dart';
import 'spark.dart';
import 'till_mode.dart';
import 'wifi.dart';
import 'ui/l10n.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart';
import 'wallet.dart';
import 'wallet_seed.dart';

/// Opens the camera for one kind of QR (see qr_values.dart); null when the owner backs out. A scan only fills a field.
Future<T?> _scanQr<T>(BuildContext context, String title, T? Function(String raw) accept) => Navigator.push<T>(
  context,
  MaterialPageRoute(
    builder: (_) => QrScanPage<T>(title: title, accept: accept),
  ),
);

/// Shared by every section: runs one save, shows its error in words, and keeps the button busy meanwhile.
mixin _Saving<T extends StatefulWidget> on State<T> {
  String? error;
  bool busy = false;

  Future<void> run(Future<void> Function() action) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
    } on SettingsError catch (e, st) {
      logError('${widget.runtimeType}', e.message, st);
      if (mounted) setState(() => error = e.message);
    } catch (e, st) {
      logError('${widget.runtimeType}', e, st);
      if (mounted) setState(() => error = 'Não consegui: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget saveButton(String label, VoidCallback onPressed) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
      FilledButton(onPressed: busy ? null : onPressed, child: Text(label)),
    ],
  );
}

const _soon = 'em breve';

/// An option the shop can pick now. Its RadioGroup holds the selection.
Widget _choice(String label, String value) => RadioListTile<String>(dense: true, title: Text(label), value: value);

/// An option with no code behind it yet.
Widget _soonChoice(String label) => ListTile(
  dense: true,
  enabled: false,
  leading: const Icon(Icons.radio_button_off),
  title: Text(label),
  subtitle: const Text(_soon),
);

/// Bank: Pix and card each choose a provider. Mercado Pago needs its token (tested first) and the payer e-mail.
class BankSection extends StatefulWidget {
  const BankSection({super.key, required this.db, required this.store, required this.action, required this.onSaved});
  final AppDb db;
  final SecretStore store;
  final String action;
  final VoidCallback onSaved;

  @override
  State<BankSection> createState() => _BankSectionState();
}

class _BankSectionState extends State<BankSection> with _Saving {
  String _pix = providerManual, _card = providerManual;
  final _token = TextEditingController();
  final _address = TextEditingController();
  bool _testMode = false;
  String? _testedToken, _testResult;
  bool _tokenIsTest = false;
  final _ipHandle = TextEditingController();
  final _tapLog = <String>[]; // InfiniteTap test: what was sent and every raw result that came back
  StreamSubscription<void>? _tapSub;
  bool _hasInfinitePay = false; // the InfiniteTap test only shows where the InfinitePay app is installed

  @override
  void initState() {
    super.initState();
    _load();
    if (Platform.isAndroid) {
      _tapSub = tapResultsChanged.listen((_) => _readTapResults());
      _readTapResults();
      infinitePayInstalled().then((v) {
        if (mounted) setState(() => _hasInfinitePay = v);
      });
    }
  }

  Future<void> _load() async {
    _pix = await widget.db.setting('pix.provider', providerManual);
    _card = await widget.db.setting('card.provider', providerManual);
    _testMode = await widget.db.setting('mp.test_mode', '') == 'true';
    _address.text = await shopDepixAddress(widget.db, widget.store);
    _ipHandle.text = await widget.db.setting('ip.handle', '');
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tapSub?.cancel();
    _token.dispose();
    _address.dispose();
    _ipHandle.dispose();
    super.dispose();
  }

  /// InfiniteTap test results (order id `teste-...`): shown raw, then removed from the queue. A sale's results are
  /// left alone.
  Future<void> _readTapResults() async {
    try {
      final mine = (await peekTapResults()).where((u) => (tapResultParams(u)['order_id'] ?? '').startsWith('teste-'));
      if (mine.isEmpty) return;
      final got = mine.toList();
      if (mounted) setState(() => _tapLog.addAll(got.map((u) => 'retorno ${DateTime.now().toIso8601String()}\n$u')));
      await ackTapResults(got);
    } catch (e, st) {
      logError('InfiniteTap', e, st);
    }
  }

  /// Charges R$ 1,00 for real through the InfinitePay app, to see the whole round trip. Nothing goes into a sale.
  Future<void> _testTap(String method) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Testar InfiniteTap'),
        content: Text(
          'Isso cobra R\$ 1,00 de verdade no ${method == 'credit' ? 'crédito' : 'débito'}. '
          'Estorne depois no app InfinitePay. Nada entra em venda.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Voltar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Cobrar R\$ 1,00')),
        ],
      ),
    );
    if (ok != true) return;
    await run(() async {
      final handle = tapHandle(_ipHandle.text);
      final order = newTapOrderId('teste');
      final url = tapUrl(cents: 100, method: method, orderId: order, handle: handle);
      await widget.db.setSetting('ip.handle', handle);
      await launchTap(url);
      if (mounted) setState(() => _tapLog.add('enviado ${DateTime.now().toIso8601String()}\n$url'));
    });
  }

  bool get _usesMp => _pix == providerMp || _card == providerMp;

  Future<void> _scanToken() async {
    final token = await _scanQr<String>(context, 'Ler QR do token', mpTokenFromQr);
    if (token == null || !mounted) return;
    setState(() {
      _token.text = token;
      _testedToken = null; // programmatic text does not fire onChanged: the new token must be tested again
      _testResult = null;
    });
  }

  Future<void> _test() => run(() async {
    final token = _token.text.trim();
    if (token.isEmpty) throw SettingsError('Mercado Pago: informe o token antes de testar');
    final mp = MercadoPagoPix.fromToken(token);
    try {
      _tokenIsTest = await mp.isTestSeller();
    } finally {
      mp.close();
    }
    _testedToken = token;
    _testResult = _tokenIsTest
        ? 'Token de TESTE: nenhuma cobrança real. Marque o modo teste para usar.'
        : 'Token de produção: ok.';
  });

  Future<void> _save() => run(() async {
    if (_usesMp && _testedToken != _token.text.trim()) {
      throw SettingsError('Mercado Pago: teste o token antes de salvar');
    }
    await saveBank(
      widget.db,
      widget.store,
      pix: _pix,
      card: _card,
      mpToken: _token.text,
      mpTokenIsTest: _tokenIsTest,
      mpTestMode: _testMode,
      ipHandle: _ipHandle.text,
    );
    widget.onSaved();
  });

  // InfiniteTap needs the InfinitePay app on this phone; a till already set to it keeps showing it even if the app is gone
  bool get _offersInfinitePay => Platform.isAndroid && (_hasInfinitePay || _card == providerInfinitePay);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Pix', style: t.titleMedium),
        RadioGroup<String>(
          groupValue: _pix,
          onChanged: (v) => setState(() => _pix = v!),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _choice('Mercado Pago', providerMp),
              _choice('Manual (o operador confirma)', providerManual),
              _choice('DePix (Pix → Liquid)', providerDepix),
              _soonChoice('InfinitePay'),
            ],
          ),
        ),
        if (_pix == providerDepix) ...[
          const SizedBox(height: 8),
          TextField(
            controller: _address,
            readOnly: true,
            enableInteractiveSelection: true,
            decoration: const InputDecoration(
              labelText: 'Endereço Liquid da loja (lq1...)',
              helperText:
                  'Vem da carteira que esta caixa já tem (as 12 palavras da loja): o mesmo endereço para todos os caixas, '
                  'sem nada para digitar. Combine este endereço com o suporte antes da primeira venda: é ele que o relay ativa para o DePix.',
              border: OutlineInputBorder(),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text('Cartão', style: t.titleMedium),
        RadioGroup<String>(
          groupValue: _card,
          onChanged: (v) => setState(() => _card = v!),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _choice('Mercado Pago', providerMp),
              _choice('Manual (o operador registra)', providerManual),
              if (_offersInfinitePay)
                _choice('InfinitePay (aproximação neste celular)', providerInfinitePay)
              else
                _soonChoice('InfinitePay'),
            ],
          ),
        ),
        if (_offersInfinitePay) ...[
          const Divider(height: 24),
          Text('InfinitePay: aproximação neste celular', style: t.titleSmall),
          const SizedBox(height: 8),
          TextField(
            controller: _ipHandle,
            decoration: const InputDecoration(
              labelText: 'InfiniteTag da loja',
              helperText: 'Sem o \$. O app InfinitePay recusa se estiver logado em outra conta.',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: busy ? null : () => _testTap('debit'),
                child: const Text('Testar débito R\$ 1,00'),
              ),
              OutlinedButton(
                onPressed: busy ? null : () => _testTap('credit'),
                child: const Text('Testar crédito R\$ 1,00'),
              ),
            ],
          ),
          if (_tapLog.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 8), child: SelectableText(_tapLog.join('\n\n'))),
        ],
        if (_usesMp) ...[
          const Divider(height: 24),
          TextField(
            controller: _token,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Token de acesso do Mercado Pago',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {
              _testedToken = null;
              _testResult = null;
            }),
          ),
          if (Platform.isAndroid) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: busy ? null : _scanToken,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Ler QR do token'),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text('Gere o QR do token em um app offline: não cole o token em sites que geram QR.'),
            ),
          ],
          const SizedBox(height: 8),
          OutlinedButton(onPressed: busy ? null : _test, child: const Text('Testar token')),
          if (_testResult != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_testResult!)),
          const SizedBox(height: 12),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Modo teste (só para testar)'),
            value: _testMode,
            onChanged: (v) => setState(() => _testMode = v ?? false),
          ),
        ],
        const SizedBox(height: 12),
        saveButton(widget.action, _save),
      ],
    );
  }
}

/// Lightning: the shop's own LND over REST, or its LndHub wallet. Neutrino and Spark show here as "em breve" until their PRs.
class LightningSection extends StatefulWidget {
  const LightningSection({
    super.key,
    required this.db,
    required this.store,
    required this.action,
    required this.onSaved,
    this.wallet,
  });
  final AppDb db;
  final SecretStore store;
  final String action;
  final VoidCallback onSaved;

  /// The wizard's one 12-word wallet: Spark then uses its key instead of asking for a seed.
  final DerivedWallet? wallet;

  @override
  State<LightningSection> createState() => _LightningSectionState();
}

String _screenLabel(AppLocalizations l, int seconds) => switch (seconds) {
  30 => l.screen30,
  60 => l.screen60,
  300 => l.screen300,
  _ => l.screenNever,
};

String _label(String backend) => switch (backend) {
  'lnd' => 'LND',
  'lndhub' => 'LndHub',
  _ => 'Spark',
};

class _LightningSectionState extends State<LightningSection> with _Saving {
  String _backend = '';
  final _rest = TextEditingController(), _cert = TextEditingController(), _mac = TextEditingController();
  final _lndhub = TextEditingController(), _spark = TextEditingController();
  String? _testedFor, _testResult;
  var _sparkFromDialog = false;

  @override
  void initState() {
    super.initState();
    retainSecure();
    _load();
  }

  Future<void> _load() async {
    _backend = await widget.db.setting('ln.backend', '');
    _rest.text = await widget.db.setting('ln.rest', '');
    final wallet = widget.wallet;
    if (wallet != null) {
      _spark.text = wallet.sparkCredential;
      if (_backend.isEmpty) _backend = 'spark';
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    releaseSecure();
    for (final c in [_rest, _cert, _mac, _lndhub, _spark]) {
      c.dispose();
    }
    super.dispose();
  }

  /// What the test covered: a change to any of the fields of the chosen backend needs a new test before saving.
  String get _signature => switch (_backend) {
    'lndhub' => _lndhub.text,
    'spark' => _spark.text,
    _ => '${_rest.text}\n${_cert.text}\n${_mac.text}',
  };

  void _changed() => setState(() {
    _testedFor = null;
    _testResult = null;
  });

  Future<void> _test() => run(() async {
    if (_backend == 'spark') {
      final credential = sparkCredential(_spark.text);
      // 300 s = the QR window; no invoice is created here, the cap only has to exist for the SDK wrapper
      final sdk = await SparkBackend.open(credential: credential, windowSec: 300, maxSats: sparkMaxSaleSatsDefault);
      try {
        final sats = await sdk.balanceSats();
        _testedFor = _signature;
        _testResult = 'Conectado à Spark. Saldo: $sats sats.';
      } catch (e) {
        throw SettingsError('Spark não respondeu: $e');
      } finally {
        sdk.close();
      }
      return;
    }
    if (_backend == 'lndhub') {
      final problem = LndHubClient.uriProblem(_lndhub.text);
      if (problem != null) throw SettingsError(problem);
      final hub = LndHubClient.fromUri(_lndhub.text, windowSec: 300);
      try {
        final alias = await hub.alias();
        _testedFor = _signature;
        _testResult = 'Conectado à carteira "${alias.isEmpty ? '(sem nome)' : alias}".';
      } on LnError catch (e) {
        throw SettingsError('LndHub não respondeu: $e');
      } finally {
        hub.close();
      }
      return;
    }
    final ln = LndRest.fromParts(
      rest: _rest.text.trim(),
      certPem: Uint8List.fromList(utf8.encode(_cert.text.trim())),
      macaroonHex: _mac.text.trim(),
    );
    try {
      final alias = await ln.alias();
      _testedFor = _signature;
      _testResult = 'Conectado ao nó "${alias.isEmpty ? '(sem alias)' : alias}".';
    } catch (e) {
      throw SettingsError('LND não respondeu: $e');
    } finally {
      ln.close();
    }
  });

  Future<void> _scan() async {
    final code = await _scanQr<String>(context, 'Ler QR do LndHub', (raw) {
      final s = raw.trim();
      if (!s.toLowerCase().startsWith('lndhub://')) return null;
      final problem = LndHubClient.uriProblem(s); // the admin QR is refused here, with its reason
      if (problem != null) throw QrRefused(problem);
      return s;
    });
    if (code == null || !mounted) return;
    _lndhub.text = code;
    _changed();
  }

  Future<void> _scanLnd() async {
    final c = await _scanQr<LndConnect>(context, 'Ler QR lndconnect', lndConnectFromQr);
    if (c == null || !mounted) return;
    _rest.text = c.rest;
    _cert.text = c.certPem;
    _mac.text = c.macaroonHex;
    _changed();
  }

  /// What the stored wallet holds, freshly synced: saveLightning refuses to drop a seed that holds anything.
  static Future<int> _sparkSats(String words) async =>
      (await SparkBackend.open(credential: words, windowSec: 300, maxSats: sparkMaxSaleSatsDefault)).heldSats();

  /// A new seed (on paper + encrypted file) or one restored from its file goes into the field: then test and save.
  Future<void> _seedFrom(Widget dialog) async {
    final words = await showDialog<List<String>>(context: context, barrierDismissible: false, builder: (_) => dialog);
    if (words == null || !mounted) return;
    _spark.text = words.join(' ');
    _sparkFromDialog = true;
    _changed();
  }

  Future<void> _save({bool confirmMigrate = false}) => run(() async {
    if (['lnd', 'lndhub', 'spark'].contains(_backend) && _testedFor != _signature) {
      throw SettingsError('${_label(_backend)}: teste a conexão antes de salvar');
    }
    // the wizard hands the shop's words to the Carteira step, not to this one; when it has a shop wallet, its
    // derived address travels into saveLightning with the credential, whatever Lightning backend the shop picks.
    // A settings panel has no shop wallet (widget.wallet == null) and sends nothing: a save here never claims a new
    // address for the shop, it only stores the seed. What the till itself holds is answered by shopDepixAddress.
    Future<void> save(bool migrateConfirmed) => saveLightning(
      widget.db,
      widget.store,
      backend: _backend,
      rest: _rest.text,
      certPem: _cert.text,
      macaroonHex: _mac.text,
      lndhubUri: _lndhub.text,
      sparkSeed: _spark.text,
      shopLiquid: widget.wallet?.liquid ?? '',
      sparkBalance: _sparkSats,
      migrateConfirmed: migrateConfirmed,
    );
    try {
      await save(confirmMigrate);
    } on SparkMigrationNeedsConfirm catch (e) {
      // a legacy wallet with sats: the migration is the owner's choice, asked with the number in front of him
      if (!mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Migrar para a carteira das palavras?'),
          content: Text(
            'A carteira atual deste caixa tem ${e.sats} sats. As palavras que você digitou formam outra carteira no '
            'Spark, a da loja: o caixa passaria a usar essa, e os sats ficariam na carteira atual, recuperáveis para '
            'sempre com estas mesmas palavras com o suporte, mas fora deste caixa. O endereço do DePix e as outras '
            'redes passam a ser os das palavras.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Migrar')),
          ],
        ),
      );
      if (ok != true) return;
      await save(true);
    }
    widget.onSaved();
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RadioGroup<String>(
          groupValue: _backend,
          onChanged: (v) => setState(() {
            _backend = v!;
            _testedFor = null;
            _testResult = null;
          }),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _soonChoice('LND do aparelho (Neutrino)'),
              _choice('Spark', 'spark'),
              _choice('LND remoto (REST)', 'lnd'),
              _choice('LndHub (carteira LNbits, QR)', 'lndhub'),
              _choice('Nenhum (só os outros trilhos)', 'none'),
            ],
          ),
        ),
        if (_backend == 'lnd') ...[
          const Divider(height: 24),
          TextField(
            controller: _rest,
            decoration: const InputDecoration(labelText: 'URL REST (https://host:8080)', border: OutlineInputBorder()),
            onChanged: (_) => _changed(),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _cert,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'tls.cert (PEM)', border: OutlineInputBorder()),
            onChanged: (_) => _changed(),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _mac,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'admin.macaroon (hex)', border: OutlineInputBorder()),
            onChanged: (_) => _changed(),
          ),
          if (Platform.isAndroid) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: busy ? null : _scanLnd,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Ler QR lndconnect (URL, tls.cert e macaroon)'),
            ),
          ],
        ],
        if (_backend == 'lndhub') ...[
          const Divider(height: 24),
          TextField(
            controller: _lndhub,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'lndhub://login:senha@https://…',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => _changed(),
          ),
          if (Platform.isAndroid) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: busy ? null : _scan,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Ler QR do LndHub'),
            ),
          ],
        ],
        if (_backend == 'spark') ...[
          const Divider(height: 24),
          if (widget.wallet != null)
            Text(context.l.sparkUsesWallet)
          else ...[
            FilledButton.tonalIcon(
              onPressed: busy ? null : () => _seedFrom(const _NewSeedDialog()),
              icon: const Icon(Icons.key),
              label: const Text('Gerar seed nova'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: busy ? null : () => _seedFrom(const _RestoreSeedDialog()),
              icon: const Icon(Icons.restore),
              label: const Text('Restaurar de arquivo'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _spark,
              obscureText: _sparkFromDialog,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(
                labelText: 'ou digite a seed (12 ou 24 palavras)',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) {
                if (_sparkFromDialog) setState(() => _sparkFromDialog = false);
                _changed();
              },
            ),
            if (!_sparkFromDialog && _spark.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(_spark.text, style: Theme.of(context).textTheme.bodySmall),
              ),
          ],
        ],
        if (['lnd', 'lndhub', 'spark'].contains(_backend)) ...[
          const SizedBox(height: 8),
          OutlinedButton(onPressed: busy ? null : _test, child: const Text('Testar conexão')),
          if (_testResult != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_testResult!)),
        ],
        const SizedBox(height: 12),
        saveButton(widget.action, _save),
      ],
    );
  }
}

// Argon2id (64 MiB) runs off the UI thread: on the M3 it takes seconds
Future<String> _writeBackup((List<String>, String, String, String) a) =>
    writeSparkBackup(a.$1, a.$2, dir: Directory(a.$3), id: a.$4);
Future<List<String>> _readBackup((String, String, String) a) => openBackupAs(a.$1, a.$2, expected: a.$3);

/// A new Spark seed: the 12 words to write on paper, 3 of them retyped from the paper, then the passphrase-encrypted
/// file in Documents/IBIRAPAY (written and read back). Pops the words only once that file restores them.
class _NewSeedDialog extends StatefulWidget {
  const _NewSeedDialog({this.forWallet = false});

  /// The words are the one wallet (Spark + USDT/USDC), not a Spark-only seed.
  final bool forWallet;

  @override
  State<_NewSeedDialog> createState() => _NewSeedDialogState();
}

class _NewSeedDialogState extends State<_NewSeedDialog> {
  final _words = newMnemonic();
  late final _check = checkPositions(_words.length);
  final _typed = [for (var i = 0; i < 3; i++) TextEditingController()];
  final _pass = TextEditingController(), _pass2 = TextEditingController();
  var _step = 0; // 0 words, 1 retype, 2 passphrase
  var _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    retainSecure();
  }

  @override
  void dispose() {
    releaseSecure();
    for (final c in [..._typed, _pass, _pass2]) {
      c.dispose();
    }
    super.dispose();
  }

  void _go(int step) => setState(() {
    _step = step;
    _error = null;
  });

  void _retyped() {
    if (checkWords(_words, _check, [for (final c in _typed) c.text])) return _go(2);
    setState(() => _error = 'As palavras não conferem com a seed: confira o papel.');
  }

  Future<void> _write() async {
    final problem =
        passwordProblem(_pass.text) ?? (_pass.text != _pass2.text ? 'a confirmação da senha não bate' : null);
    if (problem != null) return setState(() => _error = problem);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final dir = await backupDir();
      await compute(_writeBackup, (_words, _pass.text, dir.path, widget.forWallet ? walletBackupId : sparkBackupId));
      if (mounted) Navigator.pop(context, _words);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'Backup não gravado, a seed não foi usada: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final (title, body, actions) = switch (_step) {
      0 => (
        widget.forWallet ? 'Carteira nova: anote no papel' : 'Seed nova: anote no papel',
        <Widget>[
          Text(
            'Escreva as 12 palavras, na ordem, e guarde o papel longe do caixa. '
            '${widget.forWallet ? 'Elas guardam o Bitcoin (Spark) e os USDT e USDC. As palavras são sempre em inglês (padrão BIP39): assim qualquer carteira consegue restaurar. ' : ''}'
            'Quem tem estas palavras tem o dinheiro; sem elas e sem o arquivo de backup, o dinheiro se perde.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (var i = 0; i < _words.length; i++)
                SizedBox(width: 120, child: Text('${i + 1}. ${_words[i]}', style: const TextStyle(fontSize: 16))),
            ],
          ),
        ],
        <Widget>[
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(onPressed: () => _go(1), child: const Text('Já anotei')),
        ],
      ),
      1 => (
        'Confira o papel',
        <Widget>[
          for (var i = 0; i < _check.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _typed[i],
                    autocorrect: false,
                    enableSuggestions: false,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Palavra ${_check[i] + 1}',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (_typed[i].text.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('Digitado: ${_typed[i].text}', style: Theme.of(context).textTheme.bodySmall),
                    ),
                ],
              ),
            ),
        ],
        <Widget>[
          TextButton(onPressed: () => _go(0), child: const Text('Ver as palavras')),
          FilledButton(onPressed: _retyped, child: const Text('Conferir')),
        ],
      ),
      _ => (
        'Senha do arquivo de backup',
        <Widget>[
          const Text(
            'O backup vai cifrado para Documentos/IBIRAPAY neste aparelho. Sem esta senha (12 caracteres ou mais) o '
            'arquivo não abre: guarde-a junto do papel.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pass,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Senha', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _pass2,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Repita a senha', border: OutlineInputBorder()),
          ),
          if (_busy) ...[
            const SizedBox(height: 12),
            const Row(
              children: [
                SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                SizedBox(width: 12),
                Expanded(child: Text('Cifrando e conferindo o arquivo…')),
              ],
            ),
          ],
        ],
        <Widget>[
          TextButton(onPressed: _busy ? null : () => _go(1), child: const Text('Voltar')),
          FilledButton(onPressed: _busy ? null : _write, child: const Text('Gravar backup')),
        ],
      ),
    };
    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...body,
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
      actions: actions,
    );
  }
}

/// A Spark seed from its backup file: one in Documents/IBIRAPAY, or (Android) any file through the system picker,
/// opened with its passphrase. Pops the words.
class _RestoreSeedDialog extends StatefulWidget {
  const _RestoreSeedDialog({this.forWallet = false});

  /// Opens the one wallet's backup (Carteira). Otherwise the Spark-only one of a till set up before.
  final bool forWallet;

  @override
  State<_RestoreSeedDialog> createState() => _RestoreSeedDialogState();
}

class _RestoreSeedDialogState extends State<_RestoreSeedDialog> {
  List<File>? _files;
  String? _json, _name, _error;
  final _pass = TextEditingController();
  var _busy = false;

  @override
  void initState() {
    super.initState();
    () async {
      final files = await listSparkBackups(await backupDir());
      if (mounted) setState(() => _files = files);
    }();
  }

  @override
  void dispose() {
    _pass.dispose();
    super.dispose();
  }

  Future<void> _choose(Future<(String, String)?> Function() read) async {
    try {
      final got = await read();
      if (got == null || !mounted) return;
      setState(() {
        _json = got.$1;
        _name = got.$2;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Não consegui ler o arquivo: $e');
    }
  }

  Future<void> _open() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final got = await compute(_readBackup, (_json!, _pass.text, widget.forWallet ? walletBackupId : sparkBackupId));
      final words = widget.forWallet ? walletWords(got.join(' ')) : sparkWords(got.join(' '));
      if (mounted) Navigator.pop(context, words);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e is BackupError || e is SettingsError ? '$e' : 'Não consegui abrir: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final files = _files;
    return AlertDialog(
      title: const Text('Restaurar a seed'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (files == null) const LinearProgressIndicator(),
            if (files != null && files.isEmpty) const Text('Nenhum backup em Documentos/IBIRAPAY.'),
            for (final f in files ?? const <File>[])
              ListTile(
                dense: true,
                selected: _name == f.uri.pathSegments.last,
                leading: const Icon(Icons.description),
                title: Text(f.uri.pathSegments.last),
                onTap: () => _choose(() async => (await f.readAsString(), f.uri.pathSegments.last)),
              ),
            if (Platform.isAndroid)
              TextButton.icon(
                onPressed: () => _choose(() async {
                  final bytes = await pickBackupFile();
                  return bytes == null ? null : (utf8.decode(bytes), 'arquivo escolhido');
                }),
                icon: const Icon(Icons.folder_open),
                label: const Text('Outro arquivo…'),
              ),
            if (_json != null) ...[
              const SizedBox(height: 8),
              Text('Arquivo: $_name'),
              const SizedBox(height: 8),
              TextField(
                controller: _pass,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Senha do arquivo', border: OutlineInputBorder()),
              ),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _busy || _json == null ? null : _open, child: Text(_busy ? 'Abrindo…' : 'Abrir')),
      ],
    );
  }
}

/// Networks: a receiving address per network (the shop's own, pasted from its wallet) plus the relay that serves them.
/// One derived address of the wizard's wallet: the name, the address shortened, and where it comes from.
Widget _walletAddress(BuildContext context, String network, String address) => Card(
  child: ListTile(
    leading: const RailIcon('stable', size: 44),
    title: Text(network, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(
      address.length > 12 ? '${address.substring(0, 6)}…${address.substring(address.length - 4)}' : address,
    ),
    trailing: Tag.ok(context.l.fromWalletTag),
  ),
);

class NetworksSection extends StatefulWidget {
  const NetworksSection({
    super.key,
    required this.db,
    required this.store,
    required this.action,
    required this.onSaved,
    this.wallet,
  });
  final AppDb db;
  final SecretStore store;
  final String action;
  final VoidCallback onSaved;

  /// The wizard's one 12-word wallet: its Polygon and Solana addresses are shown (not typed) and saved.
  final DerivedWallet? wallet;

  @override
  State<NetworksSection> createState() => _NetworksSectionState();
}

class _NetworksSectionState extends State<NetworksSection> with _Saving {
  final _polygon = TextEditingController(), _solana = TextEditingController();
  final _relayUrl = TextEditingController();
  var _hasKey = false; // the till already holds a relay key (typed, provisioned or activated with a panel code)

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// The panel's activation code (typed or scanned) gives this till its relay key; the screen comes back with it stored.
  Future<void> _activate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(context.l.rowActivate)),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ActivatePage(db: widget.db, store: widget.store),
            ),
          ),
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _load() async {
    final wallet = widget.wallet;
    _polygon.text = wallet?.polygon ?? await widget.db.setting('stable.shop_address', '');
    _solana.text = wallet?.solana ?? await widget.db.setting('stable.sol_shop_address', '');
    final relay = await widget.db.setting('relay.url', '');
    _relayUrl.text = relay.isEmpty ? defaultRelayUrl : relay; // the activation code brings the key, not the address
    _hasKey = (await widget.db.setting('relay.key_file', '')).isNotEmpty;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final c in [_polygon, _solana, _relayUrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() => run(() async {
    await saveNetworks(widget.db, widget.store, polygon: _polygon.text, solana: _solana.text, relayUrl: _relayUrl.text);
    widget.onSaved();
  });

  @override
  Widget build(BuildContext context) {
    Widget field(TextEditingController c, String label, {String? Function(String raw)? scan}) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: scan == null || !Platform.isAndroid
              ? null
              : IconButton(
                  tooltip: 'Ler QR',
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: busy
                      ? null
                      : () async {
                          final v = await _scanQr<String>(context, 'Ler QR: $label', scan);
                          if (v != null && mounted) setState(() => c.text = v);
                        },
                ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.wallet != null) ...[
          Text(context.l.networksFromWallet),
          const SizedBox(height: 12),
          _walletAddress(context, 'Polygon', _polygon.text),
          _walletAddress(context, 'Solana', _solana.text),
        ] else ...[
          const Text('Endereços públicos da sua carteira. Nunca cole seed ou chave privada aqui.'),
          const SizedBox(height: 12),
          field(_polygon, 'Polygon: endereço 0x (USDT/USDC)', scan: evmAddressFromQr),
          field(_solana, 'Solana: endereço (USDT/USDC)', scan: solAddressFromQr),
        ],
        const Divider(height: 24),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            _hasKey
                ? 'Este aparelho já tem a chave do relay. Para os pagamentos USDT/USDC, o dono os libera em Ajustes > Painel da loja > Liberar pagamentos.'
                : 'Ative este aparelho com o código do painel da loja (Aparelhos > Adicionar aparelho).',
          ),
        ),
        if (!_hasKey)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OutlinedButton.icon(
              onPressed: busy ? null : _activate,
              icon: const Icon(Icons.vpn_key_outlined),
              label: Text(context.l.rowActivate),
            ),
          ),
        if (!_hasKey) const SignupLine(),
        field(_relayUrl, 'Relay: URL https://host:porta'),
        saveButton(widget.action, _save),
      ],
    );
  }
}

/// What the wizard's Carteira step hands to the next ones. Nothing is saved there: Lightning and Redes save what they need
/// from it, and the words are gone once the Spark key and the two addresses are derived.
class WalletDraft {
  DerivedWallet? wallet;
  bool own = false; // the shop brings its own Spark seed (or other Lightning) and its own USDT/USDC addresses
}

/// First-run step: ONE 12-word wallet for Lightning (Spark) and USDT/USDC (Polygon, Solana). The till keeps only the Spark
/// key; the USDT/USDC keys are derived to read the addresses and dropped.
class WalletSection extends StatefulWidget {
  const WalletSection({super.key, required this.draft, required this.action, required this.onSaved});
  final WalletDraft draft;
  final String action;
  final VoidCallback onSaved;

  @override
  State<WalletSection> createState() => _WalletSectionState();
}

class _WalletSectionState extends State<WalletSection> with _Saving {
  final _typed = TextEditingController();

  @override
  void initState() {
    super.initState();
    retainSecure();
  }

  @override
  void dispose() {
    releaseSecure();
    _typed.dispose();
    super.dispose();
  }

  Future<void> _derive(List<String> words) async {
    final w = await deriveWallet(words);
    if (!mounted) return;
    setState(() {
      widget.draft
        ..wallet = w
        ..own = false;
      _typed.clear();
    });
  }

  /// A new wallet (paper + encrypted file) or one restored from its file.
  Future<void> _from(Widget dialog) => run(() async {
    final words = await showDialog<List<String>>(context: context, barrierDismissible: false, builder: (_) => dialog);
    if (words != null) await _derive(words);
  });

  Future<void> _save() {
    final need = context.l.walletNeed;
    return run(() async {
      final d = widget.draft;
      if (d.wallet == null && !d.own) {
        if (_typed.text.trim().isEmpty) throw SettingsError(need);
        await _derive(walletWords(_typed.text));
      }
      widget.onSaved();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = widget.draft;
    final w = d.wallet;
    String short(String a) => a.length > 12 ? '${a.substring(0, 6)}…${a.substring(a.length - 4)}' : a;
    Widget row(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(k)),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (w != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.walletCreated, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
                  row(l.walletLightning, l.walletReady),
                  row(l.walletPolygon, short(w.polygon)),
                  row(l.walletSolana, short(w.solana)),
                  row(l.walletLiquid, short(w.liquid)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(l.walletKept),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: busy ? null : () => setState(() => d.wallet = null), child: Text(l.walletOther)),
        ] else if (d.own) ...[
          Text(l.walletOwnNote),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: busy ? null : () => setState(() => d.own = false),
            child: Text(l.walletBackToWords),
          ),
        ] else ...[
          Text(l.walletIntro),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: busy ? null : () => _from(const _NewSeedDialog(forWallet: true)),
            icon: const Icon(Icons.add),
            label: Text(l.walletNew),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: busy ? null : () => _from(const _RestoreSeedDialog(forWallet: true)),
            icon: const Icon(Icons.restore),
            label: Text(l.walletRestore),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _typed,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: l.walletTyped, border: const OutlineInputBorder()),
          ),
          if (_typed.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(_typed.text, style: Theme.of(context).textTheme.bodySmall),
            ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: busy ? null : () => setState(() => d.own = true), child: Text(l.walletOwn)),
        ],
        const SizedBox(height: 12),
        saveButton(widget.action, _save),
      ],
    );
  }
}

/// Payment methods this till shows at checkout. The switches save as they are flipped (no save
/// button): what disappears is only the tile on this machine (owner 11-14). The rail stays
/// configured here and on the other tills, QRs and links already issued keep paying, refunds of
/// old sales work, and the reports keep printing the rail.
class RailsSection extends StatefulWidget {
  const RailsSection({super.key, required this.db});
  final AppDb db;

  @override
  State<RailsSection> createState() => _RailsSectionState();
}

class _RailsSectionState extends State<RailsSection> with _Saving {
  Set<String> _hidden = {};

  @override
  void initState() {
    super.initState();
    widget.db.setting(railsHiddenKey, '').then((v) {
      if (mounted) setState(() => _hidden = parseRailsHidden(v));
    });
  }

  Future<void> _setVisible(String rail, bool visible) => run(() async {
    final next = {..._hidden};
    if (visible) {
      next.remove(rail);
    } else {
      next.add(rail);
    }
    await saveRailsHidden(widget.db, next); // refusing to hide the last one leaves the switch back where it was
    _hidden = next;
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Estes switches valem só para este caixa: a forma some da tela de pagamento daqui. O método '
          'continua configurado, recebe pagamentos de QRs e links já emitidos e vendas antigas continuam '
          'estornáveis. Nos outros caixas da loja nada muda.',
          style: t.bodySmall?.copyWith(color: Palette.muted),
        ),
        const SizedBox(height: 8),
        for (final r in allRails)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: RailIcon(r, size: 36),
            title: Text(railLabel(context.l, r)),
            value: !_hidden.contains(r),
            onChanged: busy ? null : (on) => _setVisible(r, on),
          ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
      ],
    );
  }
}

/// PIN: 4 to 8 digits, asked before the settings open.
class PinSection extends StatefulWidget {
  const PinSection({
    super.key,
    required this.db,
    required this.action,
    required this.onSaved,
    this.finishSetup = false,
  });
  final AppDb db;
  final String action;
  final VoidCallback onSaved;
  final bool finishSetup; // the wizard's last step: PIN and setup.done in one transaction

  @override
  State<PinSection> createState() => _PinSectionState();
}

class _PinSectionState extends State<PinSection> with _Saving {
  final _pin = TextEditingController(), _confirm = TextEditingController();

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() => run(() async {
    await savePin(widget.db, _pin.text, _confirm.text, finishSetup: widget.finishSetup);
    widget.onSaved();
  });

  @override
  Widget build(BuildContext context) {
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('O PIN abre as configurações depois do primeiro uso. O operador de caixa não deve saber.'),
        const SizedBox(height: 12),
        TextField(
          controller: _pin,
          obscureText: true,
          keyboardType: TextInputType.number,
          inputFormatters: digits,
          decoration: const InputDecoration(labelText: 'PIN (4 a 8 dígitos)', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _confirm,
          obscureText: true,
          keyboardType: TextInputType.number,
          inputFormatters: digits,
          decoration: const InputDecoration(labelText: 'Confirme o PIN', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        saveButton(widget.action, _save),
      ],
    );
  }
}

/// First run: four mandatory steps. Each step saves and moves on; [onDone] runs after the PIN step.
class SetupWizard extends StatefulWidget {
  const SetupWizard({super.key, required this.db, required this.onDone, this.showWelcome = true});
  final AppDb db;
  final VoidCallback onDone;

  /// The logo screen before step 1 (tests of the steps themselves skip it).
  final bool showWelcome;

  @override
  State<SetupWizard> createState() => _SetupWizardState();
}

class _SetupWizardState extends State<SetupWizard> {
  static const _titles = 6; // Wi-Fi, Banco, Carteira, Lightning, Redes, PIN
  final _store = SecretStore();
  final _draft = WalletDraft();
  int _step = 0;
  late var _welcome = widget.showWelcome;
  var _cameBack = false; // the Wi-Fi step passes by itself going forward, never when the owner came back to it
  // a till that already has a PIN never shows the wizard to whoever holds it: the PIN comes first; a till that never
  // picked a language asks for it (all three names render in their own language, so no translation is needed first)
  late final Future<(bool, bool)> _boot = Future.wait([
    widget.db.setting(pinKey, ''),
    widget.db.setting('app.locale', ''),
  ]).then((r) => (r[0].isNotEmpty, r[1].isEmpty));
  bool _unlocked = false;
  var _langChosen = false;

  void _back() => setState(() {
    _step--;
    _cameBack = true;
  });

  Future<void> _next() async {
    if (_step < _titles - 1) {
      setState(() {
        _step++;
        _cameBack = false;
      });
      return;
    }
    widget.onDone(); // setup.done was written with the PIN (PinSection.finishSetup)
  }

  Future<void> _setLang(String code) async {
    await saveLocale(widget.db, code);
    if (mounted) setState(() => _langChosen = true);
  }

  Widget _languageScreen() {
    final l = context.l;
    Widget lang(String key, String code, String label) => FilledButton(
      key: ValueKey(key),
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(88)),
      onPressed: () => _setLang(code),
      child: Text(label, style: const TextStyle(fontSize: 20)),
    );
    return Scaffold(
      key: const ValueKey('language'),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: const LogoTile(size: 80)),
                const SizedBox(height: 12),
                Center(child: const Wordmark(size: 32)),
                const SizedBox(height: 20),
                Text(
                  'Idioma · Language · Idioma',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Palette.muted, fontSize: 16),
                ),
                const SizedBox(height: 12),
                lang('lang-pt', 'pt', l.langPt),
                const SizedBox(height: 12),
                lang('lang-en', 'en', l.langEn),
                const SizedBox(height: 12),
                lang('lang-es', 'es', l.langEs),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(bool, bool)>(
      future: _boot,
      builder: (context, snap) {
        if (!snap.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final (hasPin, askLang) = snap.data!;
        if (hasPin && !_unlocked) {
          return Scaffold(
            appBar: AppBar(title: Text(context.l.wizardTitle)),
            body: Center(
              child: FilledButton.icon(
                icon: const Icon(Icons.lock_outline),
                label: Text(context.l.wizardPin),
                onPressed: () async {
                  if (await requirePin(context, widget.db)) setState(() => _unlocked = true);
                },
              ),
            ),
          );
        }
        if (askLang && !_langChosen) return _languageScreen();
        return _wizard();
      },
    );
  }

  Widget _welcomeScreen() {
    final l = context.l;
    return Scaffold(
      key: const ValueKey('welcome'),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LogoTile(size: 120),
                const SizedBox(height: 24),
                const Wordmark(size: 44),
                const SizedBox(height: 8),
                Text(
                  l.welcomeSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Palette.muted, fontSize: 16),
                ),
                const SizedBox(height: 40),
                FilledButton(onPressed: () => setState(() => _welcome = false), child: Text(l.welcomeStart)),
                const SizedBox(height: 8),
                TextButton(
                  key: const ValueKey('lang-back'),
                  onPressed: () => setState(() => _langChosen = false),
                  child: Text(l.rowLanguage),
                ),
                const SizedBox(height: 16),
                const SignupLine(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _wizard() {
    if (_welcome) return _welcomeScreen();
    final l = context.l;
    final label = l.wizardSaveContinue;
    final names = ['Wi-Fi', l.secWallet, 'Lightning', l.secBank, l.secNetworksShort, 'PIN'];
    final section = switch (_step) {
      // the first step passes by itself when the till is already online (or Wi-Fi cannot be managed here)
      0 => WifiSection(onOnline: _next, continueLabel: label, autoPass: !_cameBack),
      // the wallet comes before the bank rails on purpose: the 12 words ARE the shop, and the DePix address —
      // the only Liquid address the till accepts — is derived from them (docs/LIQUID-ADDRESS.md).
      1 => WalletSection(draft: _draft, action: label, onSaved: _next),
      2 => LightningSection(db: widget.db, store: _store, action: label, onSaved: _next, wallet: _draft.wallet),
      3 => BankSection(db: widget.db, store: _store, action: label, onSaved: _next),
      4 => NetworksSection(db: widget.db, store: _store, action: label, onSaved: _next, wallet: _draft.wallet),
      _ => PinSection(db: widget.db, action: l.wizardFinish, onSaved: _next, finishSetup: true),
    };
    final wide = isDesktopWide(context);
    // every step but the first goes back one step (the earlier sections reload what they saved)
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: wide
          ? Scaffold(
              body: Row(
                children: [
                  _stepList(l, names),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: SafeArea(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(48, 36, 48, 24),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(names[_step], style: Theme.of(context).textTheme.headlineSmall),
                                const SizedBox(height: 12),
                                section,
                                if (_step > 0) ...[
                                  const SizedBox(height: 8),
                                  TextButton.icon(
                                    onPressed: _back,
                                    icon: const Icon(Icons.arrow_back),
                                    label: Text(l.back),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                leading: _step == 0
                    ? null
                    : IconButton(icon: const Icon(Icons.arrow_back), tooltip: l.back, onPressed: _back),
                title: Text(l.wizardStep('${_step + 1}', '$_titles', names[_step])),
              ),
              body: SafeArea(
                child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: section),
              ),
            ),
    );
  }

  /// Desktop: the six steps down the left, the finished ones ticked.
  Widget _stepList(AppLocalizations l, List<String> names) => Container(
    width: 300,
    color: Palette.surface,
    padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LogoTile(size: 48),
        const SizedBox(height: 10),
        const Wordmark(size: 26),
        const SizedBox(height: 28),
        Text(
          l.wizardTitle.toUpperCase(),
          style: const TextStyle(color: Palette.muted, fontSize: 12, letterSpacing: .6, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < names.length; i++)
          Container(
            key: ValueKey('step-$i'),
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: i == _step ? Palette.tealTint : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: i <= _step ? Palette.teal : Palette.surface,
                  child: i < _step
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 13,
                            color: i == _step ? Colors.white : Palette.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Text(
                  names[i],
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: i == _step ? Palette.tealText : (i < _step ? Palette.ink : Palette.muted),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// The settings screen: rows in groups, each opened as its own page. The sections themselves are still Portuguese only.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.db});
  final AppDb db;

  void _open(BuildContext context, String title, Widget Function(VoidCallback saved, SecretStore store) build) {
    final store = SecretStore();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: build(() {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l.savedMsg)));
              }, store),
            ),
          ),
        ),
      ),
    );
  }

  /// A sample receipt (accents, a long name, kg) and a ruler: the paper shows whether `print.cols` fits.
  Future<void> _printTest(BuildContext context) async {
    final l = context.l;
    final cols = int.tryParse(await db.setting('print.cols', '32')) ?? 32;
    final text = receiptText(
      saleId: 0,
      when: '${DateTime.now()}'.substring(0, 16),
      items: [
        (name: 'Pão de queijo', qty: '3 un', cents: 1350),
        (name: 'Café coado com açúcar e canela extra grande', qty: '1 un', cents: 890),
        (name: 'Maçã', qty: '0,456 kg', cents: 456),
      ],
      totalCents: 2696,
      pays: [(label: 'Dinheiro', cents: 3000, note: null)],
      changeCents: 304,
      cols: cols,
    );
    var msg = l.printTestSent('$cols');
    try {
      await printReceipt('$text\n\n${List.generate(48, (i) => '${(i + 1) % 10}').join()}');
    } on PrintError catch (e) {
      msg = l.printFailed('$e');
    }
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /// A bottom sheet of radio rows: the choice is saved and the sheet closes.
  Future<void> _choose(
    BuildContext context, {
    required String title,
    required String current,
    required List<(String, String, String?)> options, // value, label, sub
    required Future<void> Function(String) save,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // the default sheet is capped at 9/16 of the screen: too short for three two-line rows
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(title, style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            ),
            for (final (v, label, sub) in options)
              ListTile(
                title: Text(label),
                subtitle: sub == null ? null : Text(sub),
                trailing: Icon(
                  v == current ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: v == current ? Palette.teal : Palette.outline,
                ),
                onTap: () async {
                  await save(v);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    ),
  );

  Widget _group(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
    child: Text(title.toUpperCase(), style: const TextStyle(color: Palette.muted, fontSize: 12, letterSpacing: .6)),
  );

  Widget _row(Widget lead, String title, {String? sub, VoidCallback? onTap, Widget? trailing}) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        leading: lead,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: sub == null ? null : Text(sub),
        trailing: trailing ?? (onTap == null ? null : const Icon(Icons.arrow_forward, size: 20)),
        onTap: onTap,
        enabled: onTap != null,
      ),
    ),
  );

  Widget _icon(IconData i) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: Palette.surface,
      borderRadius: BorderRadius.circular(11),
      border: Border.all(color: Palette.hairline),
    ),
    child: Icon(i, color: Palette.ink),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final save = l.save;
    return Scaffold(
      appBar: AppBar(title: Text(l.tabSettings)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _group(l.secReceiving),
          _row(
            const RailIcon('pix', size: 44),
            l.rowBank,
            onTap: () => _open(
              context,
              l.secBank,
              (saved, store) => BankSection(db: db, store: store, action: save, onSaved: saved),
            ),
          ),
          _row(
            const RailIcon('ln', size: 44),
            'Lightning',
            onTap: () => _open(
              context,
              'Lightning',
              (saved, store) => LightningSection(db: db, store: store, action: save, onSaved: saved),
            ),
          ),
          _row(
            const RailIcon('stable', size: 44),
            l.rowNetworks,
            onTap: () => _open(
              context,
              l.secNetworksShort,
              (saved, store) => NetworksSection(db: db, store: store, action: save, onSaved: saved),
            ),
          ),
          _group(l.secStore),
          ValueListenableBuilder<String>(
            valueListenable: tillMode,
            builder: (context, mode, _) => _row(
              _icon(Icons.dashboard_customize_outlined),
              l.rowTillMode,
              sub: switch (mode) {
                'pos' => l.modePos,
                'ambos' => l.modeBoth,
                _ => l.modeCatalog,
              },
              onTap: () => _choose(
                context,
                title: l.rowTillMode,
                current: mode,
                options: [
                  ('catalogo', l.modeCatalog, l.modeCatalogSub),
                  ('pos', l.modePos, l.modePosSub),
                  ('ambos', l.modeBoth, l.modeBothSub),
                ],
                save: (v) => saveTillMode(db, v),
              ),
            ),
          ),
          _row(_icon(Icons.wifi), 'Wi-Fi', onTap: () => _open(context, 'Wi-Fi', (saved, store) => const WifiSection())),
          ValueListenableBuilder<int>(
            valueListenable: screenTimeout,
            builder: (context, seconds, _) => _row(
              _icon(Icons.brightness_low_outlined),
              l.rowScreen,
              sub: _screenLabel(l, seconds),
              onTap: () => _choose(
                context,
                title: l.rowScreen,
                current: '$seconds',
                options: [for (final n in screenTimeouts) ('$n', _screenLabel(l, n), null)],
                save: (v) => saveScreenTimeout(db, int.parse(v)),
              ),
            ),
          ),
          _row(
            _icon(Icons.badge_outlined),
            l.rowAttendants,
            sub: l.rowAttendantsSub,
            onTap: () => _open(context, l.rowAttendants, (_, _) => AttendantsSection(db: db)),
          ),
          _row(
            _icon(Icons.tune),
            l.rowRails,
            sub: l.rowRailsSub,
            onTap: () => _open(context, l.rowRails, (_, _) => RailsSection(db: db)),
          ),
          _row(
            _icon(Icons.hub_outlined),
            l.rowPanel,
            sub: l.rowPanelSub,
            onTap: () => _open(context, l.rowPanel, (_, store) => DeviceSection(db: db, store: store)),
          ),
          _row(
            _icon(Icons.key_outlined),
            l.rowActivate,
            sub: l.rowActivateSub,
            onTap: () => _open(context, l.rowActivate, (_, store) => ActivatePage(db: db, store: store)),
          ),
          _row(_icon(Icons.print_outlined), l.rowPrintTest, sub: l.rowPrintTestSub, onTap: () => _printTest(context)),
          ValueListenableBuilder<Locale>(
            valueListenable: appLocale,
            builder: (context, locale, _) => _row(
              _icon(Icons.language),
              l.rowLanguage,
              sub: switch (locale.languageCode) {
                'en' => l.langEn,
                'es' => l.langEs,
                _ => l.langPt,
              },
              onTap: () => _choose(
                context,
                title: l.rowLanguage,
                current: locale.languageCode,
                options: [('pt', l.langPt, null), ('en', l.langEn, null), ('es', l.langEs, null)],
                save: (v) => saveLocale(db, v),
              ),
            ),
          ),
          _group(l.secData),
          _row(
            _icon(Icons.backup_outlined),
            l.rowBackup,
            sub: l.rowBackupSub,
            onTap: () => _open(context, l.rowBackup, (_, _) => BackupSection(db: db)),
          ),
          _row(
            _icon(Icons.mail_outline),
            l.rowMail,
            sub: l.rowMailSub,
            onTap: () => _open(context, l.rowMail, (_, _) => MailSection(db: db)),
          ),
          _group(l.secSecurity),
          _row(
            _icon(Icons.lock_outline),
            l.rowPin,
            onTap: () => _open(context, 'PIN', (saved, _) => PinSection(db: db, action: save, onSaved: saved)),
          ),
          _group(l.secFiscal),
          _row(
            _icon(Icons.receipt_long_outlined),
            l.rowFiscal,
            trailing: Tag.ok(l.soon), // future tax management: shown, not yet built
          ),
          const SizedBox(height: 24),
          Column(
            children: [
              const LogoTile(size: 40),
              const SizedBox(height: 8),
              const Wordmark(size: 20),
              const SizedBox(height: 4),
              Text(buildLabel(), style: const TextStyle(color: Palette.muted, fontSize: 12)),
              const PrivacyLink(),
              if (buildWarning() case final w?)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(w, style: const TextStyle(color: Palette.danger, fontSize: 12)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Asks for the PIN before the settings open. A till without a PIN (configured by hand before the wizard) never lets
/// the person at the gear create one: whoever did could change accounts and wallets. Its PIN comes from provisioning.
Future<bool> requirePin(BuildContext context, AppDb db, {String? title, bool forgotHint = true}) async {
  final l = context.l;
  final record = await db.setting(pinKey, '');
  if (!context.mounted) return false;
  if (record.isEmpty) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.noPinTitle),
        content: Text(l.noPinBody),
        actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(l.close))],
      ),
    );
    return false;
  }
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _PinDialog(db: db, title: title ?? l.settingsPin, forgotHint: forgotHint),
  );
  return ok ?? false;
}

/// The gate of the owner-only actions, which are the refund and marking a refund as sent (owner 10-27: the PIN is for
/// refunds, nothing else on the daily path). One function so a future NFC card changes it in one place. [action] says
/// what is being authorised.
Future<bool> requireOwner(BuildContext context, AppDb db, String action) =>
    // the cashier must not learn the PIN's only bypass while refunding
    requirePin(context, db, title: context.l.ownerPin(action), forgotHint: false);

class _PinDialog extends StatefulWidget {
  const _PinDialog({required this.db, required this.title, this.forgotHint = true});
  final AppDb db;
  final String title;
  final bool forgotHint;

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _pin = TextEditingController();
  String? _error;
  bool _checking = false; // Enter and the button must not check the same PIN twice (each miss counts to the lockout)

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_checking) return;
    setState(() => _checking = true);
    final error = await tryPin(widget.db, _pin.text, DateTime.now());
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _error = error;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return AlertDialog(
      title: Row(
        children: [
          const LogoTile(size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _pin,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, letterSpacing: 8),
            decoration: InputDecoration(labelText: l.pinLabel),
            onSubmitted: (_) => _submit(),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: const TextStyle(color: Palette.danger)),
            ),
          if (widget.forgotHint) ...[
            const SizedBox(height: 8),
            Text(
              l.pinForgotHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.muted),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(onPressed: _checking ? null : _submit, child: Text(l.pinEnter)),
      ],
    );
  }
}
