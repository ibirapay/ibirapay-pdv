// The desktop (Windows/Linux) half of self-update. Android is the FreeKiosk AutoUpdater + the lease in
// update_lease.dart; here the app itself asks ibirapay.com/dl/latest.json (the same files published for
// /baixar: version, URL, sha256 of every file), verifies the release key's signature over SHA256SUMS (the
// exact key tool/linux-release-signers pins), and installs the way its OS does it:
//   Windows  the Inno setup.exe with /SILENT /NORESTART /CLOSEAPPLICATIONS, relaunched afterwards
//   Linux    the tar.gz's own install.sh (the one inside the package), which is idempotent
//   .deb     never self-installed (needs root): the banner shows the apt command instead, and with the
//            apt repository `apt` itself announces/installs updates.
// No new dependencies: dart:io for HTTP, the already-present `cryptography` for SHA-256/512 and Ed25519.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/material.dart';

import 'build_info.dart';
import 'db.dart';
import 'ui/l10n.dart';
import 'ui/theme.dart';
import 'update_lease.dart' show RouteDepthObserver, pendingPaymentCount, updateSafe;

/// The download site and the trust anchor. The key is the owner's FIDO2 release key (the one that signs
/// every Linux/Windows release); embedding it here is the same trust model as FreeKiosk's -PupdatePubKeyHex.
/// ssh-ed25519-sk, fingerprint SHA256:JXVU0z6q+201/heBdGkxS1u2O3VIU216P5kpvlcII+I (principal
/// ibirapay-linux-release, namespace ibirapay-release). Changing this line = a new release key was born.
const dlBase = 'https://ibirapay.com';
const releaseNamespace = 'ibirapay-release';
const releaseKeyBlobBase64 =
    'AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIM6EEdSKpJY700sSFH7i9V4Hl+LnzgQpHxOctX1pV3neAAAAFHNzaDppYmlyYXBheS1yZWxlYXNl';

/// "0.2.9" is newer than "0.2.8"; anything that does not parse as numbers compares as 0.
bool versionNewer(String remote, String local) {
  final a = _segs(remote), b = _segs(local);
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return false;
}

List<int> _segs(String v) {
  final parts = v.split('.');
  return [0, 1, 2].map((i) => int.tryParse(i < parts.length ? parts[i] : '') ?? 0).toList();
}

class DesktopFile {
  const DesktopFile(this.name, this.url, this.sha256, this.size);
  final String name, url, sha256;
  final int size;
}

class DesktopRelease {
  const DesktopRelease(this.version, this.main, this.extras);
  final String version;
  final DesktopFile main; // setup.exe (windows) / .deb (linux)
  final Map<String, DesktopFile> extras; // SHA256SUMS, SHA256SUMS.sig, .tar.gz, .zip

  DesktopFile? named(String suffix) {
    for (final e in extras.values) {
      if (e.name == suffix || (suffix.startsWith('.') && e.name.endsWith(suffix))) return e;
    }
    return null;
  }
}

/// The live "latest" for one product, or null on any problem (offline, schema changed, not ours).
DesktopRelease? parseProduct(Object? product) {
  if (product is! Map) return null;
  final version = product['version'];
  final main = _file(product);
  // only a canonical X.Y.Z version is comparable at all; anything else is not our release channel
  if (version is! String || !RegExp(r'^\d+\.\d+\.\d+$').hasMatch(version) || main == null) return null;
  final extras = <String, DesktopFile>{};
  for (final e in (product['extras'] as List? ?? const [])) {
    final f = _file(e);
    if (f != null) extras[f.name] = f;
  }
  return DesktopRelease(version, main, extras);
}

DesktopFile? _file(Object? e) {
  if (e is! Map) return null;
  final url = e['url'], sha = e['sha256'];
  if (url is! String || sha is! String) return null;
  // the top-level entry has no name field: its URL names it
  final name = (e['name'] as String?) ?? url.split('/').last;
  return DesktopFile(name, url, sha, (e['size'] as num?)?.toInt() ?? 0);
}

Future<DesktopRelease?> fetchProduct(String product) async {
  final http = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final req = await http.getUrl(Uri.parse('$dlBase/dl/latest.json'));
    req.headers.set(HttpHeaders.userAgentHeader, 'ibirapay-pdv-auto-update');
    final resp = await req.close().timeout(const Duration(seconds: 20));
    if (resp.statusCode != 200) return null;
    final body = await resp.transform(utf8.decoder).join();
    final root = jsonDecode(body);
    return root is Map ? parseProduct(root[product]) : null;
  } catch (_) {
    return null;
  } finally {
    http.close(force: true);
  }
}

// ---- OpenSSH signatures (what `ssh-keygen -Y sign -n ibirapay-release` writes) ----
//
// File (PROTOCOL.sshsig + ssh-ed25519-sk.c, checked against our real 0.2.8 signature in test/):
//   raw "SSHSIG", u32 version, string(public key: cstr type + string pk + cstr application),
//   cstr namespace, string reserved, cstr hashalg("sha512"), string(signature blob:
//   cstr alg + string 64-byte raw sig + u8 flags + u32 counter).
// Signed data (toverify): raw "SSHSIG", cstr namespace, string reserved, cstr "sha512", string(SHA-512(data)).
// A security key does not sign that directly — it signs WebAuthn-style:
//   SHA256(application) || flags || counter(u32be) || SHA256(toverify)
// and the application of this key is scoped ("ssh:ibirapay-release"), which the embedded key carries.

class _Reader {
  _Reader(this.b);
  final Uint8List b;
  int i = 0;
  bool get done => i >= b.length;
  int _u32() => (b[i++] << 24 | b[i++] << 16 | b[i++] << 8 | b[i++]) & 0xffffffff;
  String cstr() => utf8.decode(_bytes());
  Uint8List raw(int n) {
    final v = Uint8List.sublistView(b, i, i + n);
    i += n;
    return v;
  }

  Uint8List _bytes() {
    if (done) throw const FormatException('ssh sig: truncated');
    final n = _u32();
    if (n > b.length - i) throw const FormatException('ssh sig: length runs past the end');
    final v = Uint8List.sublistView(b, i, i + n);
    i += n;
    return v;
  }
}

List<int> _sstr(List<int> b) => [b.length >> 24 & 0xff, b.length >> 16 & 0xff, b.length >> 8 & 0xff, b.length & 0xff, ...b];

Uint8List _unarmored(String armored) =>
    base64.decode(armored.split('\n').where((l) => !l.startsWith('-----') && l.trim().isNotEmpty).join());

/// True iff armoredSig is a valid release signature (namespace + key + application all as pinned) over data.
Future<bool> releaseSigOk({required List<int> data, required String armoredSig}) async {
  const skType = 'sk-ssh-ed25519@openssh.com';
  try {
    final r = _Reader(Uint8List.fromList(_unarmored(armoredSig)));
    if (utf8.decode(r.raw(6)) != 'SSHSIG' || r._u32() > 1) return false;
    final key = _Reader(r._bytes());
    if (key.cstr() != skType) return false;
    final sigPk = key._bytes();
    final application = key.cstr();
    if (r.cstr() != releaseNamespace) return false;
    final reserved = r._bytes();
    if (r.cstr() != 'sha512') return false; // our releases sign with sha512; anything else is not ours
    final s = _Reader(r._bytes());
    if (s.cstr() != skType) return false;
    final rawSig = s._bytes();
    final flags = s.b[s.i++];
    final counter = [for (var k = 0; k < 4; k++) s.b[s.i++]];

    // the trust anchor is the embedded key: same key bytes AND same scoped application
    final anchor = _Reader(Uint8List.fromList(base64.decode(releaseKeyBlobBase64)));
    if (anchor.cstr() != skType) return false;
    final anchorPk = anchor._bytes();
    if (anchor.cstr() != application) return false;

    final dataHash = (await Sha512().hash(data)).bytes;
    final toverify = [
      ...utf8.encode('SSHSIG'), ..._sstr(utf8.encode(releaseNamespace)), ..._sstr(reserved),
      ..._sstr(utf8.encode('sha512')), ..._sstr(dataHash),
    ];
    final appHash = (await Sha256().hash(utf8.encode(application))).bytes;
    final msg = [...appHash, flags, ...counter, ...(await Sha256().hash(toverify)).bytes];
    final ok = await Ed25519().verify(
      msg,
      signature: Signature(rawSig, publicKey: SimplePublicKey(sigPk, type: KeyPairType.ed25519)),
    );
    return ok && listEquals(sigPk, anchorPk);
  } catch (_) {
    return false;
  }
}

bool listEquals(List<int> a, List<int> b) => a.length == b.length && List.generate(a.length, (i) => a[i] ^ b[i]).every((x) => x == 0);

/// Reads+hashes a downloaded file and checks it against BOTH the (already checked) SHA256SUMS line and the
/// latest.json entry. Returns the bytes when they agree everywhere, null when they do not.
Future<Uint8List?> downloadVerified(DesktopFile f) async {
  try {
    final http = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final resp = await (await http.getUrl(Uri.parse('$dlBase${f.url}'))).close().timeout(const Duration(minutes: 5));
      if (resp.statusCode != 200) return null;
      final bytes = await resp.fold(BytesBuilder(), (b, c) => b..add(c)).then((b) => b.takeBytes());
      if (bytes.length != f.size) return null;
      if ((await Sha256().hash(bytes)).bytes.map((x) => x.toRadixString(16).padLeft(2, '0')).join() != f.sha256) {
        return null;
      }
      return bytes;
    } finally {
      http.close(force: true);
    }
  } catch (_) {
    return null;
  }
}

// ---- per-OS install ----

/// A `.deb` install (the package manager owns /opt and the binary path).
bool aptInstalled() => Platform.isLinux && File('/var/lib/dpkg/info/ibirapay-pdv.list').existsSync();

/// The --prefix of a tar.gz install: the running exe is `<prefix>/opt/ibirapay-pdv/ibirapay_pdv` and that
/// directory carries the install.sh the package installed. Anything else = nothing we may overwrite.
String? tarInstallPrefix() {
  if (!Platform.isLinux) return null;
  final app = File(Platform.resolvedExecutable).parent;
  if (!File('${app.path}/install.sh').existsSync()) return null;
  final prefix = app.parent.parent.path;
  return Link('$prefix/bin/ibirapay-pdv').existsSync() ? prefix : null;
}

/// Runs the new setup.exe detached (the ping gives this process time to die so Inno can replace the
/// running exe), then the installer's replacement is started by the same helper. The .iss deliberately
/// uses skipifsilent, so relaunching here is the app's job, not the installer's.
Future<void> installWindowsSetup(Uint8List setupBytes) async {
  final dir = await Directory.systemTemp.createTemp('pdv-update');
  final setup = File('${dir.path}\\ibirapay-pdv-setup.exe')..writeAsBytesSync(setupBytes, flush: true);
  final exe = Platform.resolvedExecutable;
  await Process.start(
    'cmd.exe',
    ['/c', 'ping -n 3 127.0.0.1 >nul & "${setup.path}" /SILENT /NORESTART /CLOSEAPPLICATIONS & start "" "$exe"'],
    mode: ProcessStartMode.detached,
  );
  exit(0);
}

/// Unpacks the tar.gz and lets the package's own install.sh replace the install (it swaps atomically
/// enough: builds a new tree, then renames), then starts the new binary and dies.
Future<void> installLinuxTar(Uint8List tarBytes) async {
  final prefix = tarInstallPrefix()!;
  final tmp = await Directory.systemTemp.createTemp('pdv-update');
  final tar = File('${tmp.path}/release.tar.gz')..writeAsBytesSync(tarBytes, flush: true);
  Process.runSync('tar', ['xzf', tar.path, '-C', tmp.path]);
  final bundle = tmp.listSync().whereType<Directory>().first;
  final r = Process.runSync('sh', ['${bundle.path}/install.sh', '--prefix', prefix]);
  if (r.exitCode != 0) throw StateError('install.sh: ${r.stderr.toString().trim()}');
  await Process.start('$prefix/bin/ibirapay-pdv', const [], mode: ProcessStartMode.detached);
  exit(0);
}

// ---- the banner ----

enum _Phase { none, offer, working, failed, aptOnly }

/// The offer bar on desktops, in the same place and style as the other banners. Hidden unless a release
/// build (APP_VERSION stamped by the build scripts) finds a newer version. Tapping [Atualizar] waits for a
/// payment-safe moment using the SAME rule the Android lease uses, then installs in place.
class DesktopUpdateBanner extends StatefulWidget {
  const DesktopUpdateBanner({
    super.key,
    required this.db,
    required this.routes,
    required this.lastInput,
    this.check = fetchProduct,
    this.onCheckEvery = const Duration(hours: 12),
  });

  final AppDb db;
  final RouteDepthObserver routes;
  final DateTime Function() lastInput;
  final Future<DesktopRelease?> Function(String product) check;
  final Duration onCheckEvery;

  static String get product => Platform.isWindows ? 'pdv-windows' : 'pdv-linux';

  @override
  State<DesktopUpdateBanner> createState() => _DesktopUpdateBannerState();
}

class _DesktopUpdateBannerState extends State<DesktopUpdateBanner> {
  _Phase _phase = _Phase.none;
  DesktopRelease? _offer;
  String _why = '';
  String _working = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (appVersion == '?') return; // a development run: nothing to update, nothing to say
    Timer(const Duration(seconds: 20), _look); // after the till is up, not during startup
    _timer = Timer.periodic(widget.onCheckEvery, (_) => _look());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _look() async {
    final rel = await widget.check(DesktopUpdateBanner.product);
    if (!mounted || rel == null) return;
    if (versionNewer(rel.version, appVersion) && _phase == _Phase.none) {
      setState(() {
        _phase = aptInstalled() ? _Phase.aptOnly : _Phase.offer;
        _offer = rel;
      });
    }
  }

  Future<void> _start() async {
    final rel = _offer!;
    final l = context.l; // captured: the awaits below end the context's async-safety
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.updateAvailable(rel.version)),
        content: Text(l.updateConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.updateAction)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // Wait out any payment: the same safety rule the Android lease enforces, as a loop instead of a lease.
    setState(() {
      _phase = _Phase.working;
      _working = l.updateWaiting;
    });
    while (!updateSafe(
      pendingPayments: await pendingPaymentCount(widget.db),
      routeDepth: widget.routes.depth,
      sinceInput: DateTime.now().difference(widget.lastInput()),
    )) {
      await Future<void>.delayed(const Duration(seconds: 30));
    }
    if (!mounted) return;

    // Close the race the loop cannot: from here nothing may start a sale while we install. The dialog route
    // covers the till (no tap reaches it) and we re-check safety one last time before the download+exit.
    // Accepted limit, same as UpdateGuard on Android: a barcode scanner types through the keyboard and a
    // scan during this window lands nowhere; no payment exists yet, nothing is lost but the scan.
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: Material(
          color: Colors.black87,
          child: Center(
            child: Text(
              l.updateInstalling,
              style: const TextStyle(color: Colors.white, fontSize: 20),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
    final nav = Navigator.of(context); // captured before the awaits below
    if (!updateSafe(
      pendingPayments: await pendingPaymentCount(widget.db),
      routeDepth: widget.routes.depth,
      sinceInput: DateTime.now().difference(widget.lastInput()),
    )) {
      nav.maybePop(); // let the dialog go, offer again on the next check
      setState(() => _phase = _Phase.offer);
      return;
    }
    setState(() => _working = l.updateDownloading);

    final sums = rel.named('SHA256SUMS'), sig = rel.named('SHA256SUMS.sig');
    final target = Platform.isWindows ? rel.main : rel.named('.tar.gz');
    final suffix = Platform.isWindows ? '.exe' : '.tar.gz';
    if (sums == null || sig == null || target == null) return _fail(l.updateMissingFiles);
    if (!target.name.endsWith(suffix)) return _fail(l.updateSignatureFailed); // wrong product for this OS
    final sumsBytes = await downloadVerified(sums), sigBytes = await downloadVerified(sig);
    if (sumsBytes == null || sigBytes == null) return _fail(l.updateDownloadFailed);
    if (!await releaseSigOk(data: sumsBytes, armoredSig: utf8.decode(sigBytes, allowMalformed: true))) {
      return _fail(l.updateSignatureFailed);
    }
    // the signed SHA256SUMS must vouch for the exact file being installed, at the exact hash, under a name
    // that carries the offered version: the bytes, the version and this OS are then one signed statement
    final listed = _parseSums(utf8.decode(sumsBytes))[target.name];
    if (listed == null || listed != target.sha256 || !nameCarriesVersion(target.name, rel.version)) {
      return _fail(l.updateSignatureFailed);
    }
    final bytes = await downloadVerified(target);
    if (bytes == null) return _fail(l.updateDownloadFailed);
    if (!mounted) return;
    try {
      if (Platform.isWindows) {
        await installWindowsSetup(bytes);
      } else {
        await installLinuxTar(bytes);
      }
    } catch (e) {
      _fail('$e');
    }
  }

  void _fail(String why) {
    if (!mounted) return;
    setState(() {
      _phase = _Phase.failed;
      _why = why;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_phase == _Phase.none) return const SizedBox.shrink();
    final l = context.l;
    final (color, icon, text, action) = switch (_phase) {
      _Phase.offer => (
        Palette.warnTint,
        const Icon(Icons.system_update, color: Palette.warn),
        Text(l.updateAvailable(_offer!.version), style: const TextStyle(fontWeight: FontWeight.w700)),
        TextButton(onPressed: _start, child: Text(l.updateAction)),
      ),
      _Phase.working => (
        Palette.warnTint,
        const Icon(Icons.downloading, color: Palette.warn),
        Text(_working),
        const SizedBox.shrink(),
      ),
      _Phase.failed => (
        Palette.dangerTint,
        const Icon(Icons.error_outline, color: Palette.danger),
        Text(l.updateFailed(_why)),
        TextButton(
          onPressed: () => setState(() {
            _phase = _Phase.offer;
            _why = '';
          }),
          child: Text(l.updateAction),
        ),
      ),
      _Phase.aptOnly => (
        Palette.warnTint,
        const Icon(Icons.settings_applications, color: Palette.warn),
        Text(l.updateAptHint(_offer?.version ?? '')),
        const SizedBox.shrink(),
      ),
      _ => (const Color(0x00000000), const SizedBox.shrink(), const SizedBox.shrink(), const SizedBox.shrink()),
    };
    return Material(
      key: const Key('desktop-update-banner'),
      color: color,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [icon, const SizedBox(width: 12), Expanded(child: text), action],
        ),
      ),
    );
  }
}

/// The offered version must appear in the SIGNED file name exactly as our release naming writes it
/// ("ibirapay-pdv-0.2.8-linux-x64.tar.gz", "ibirapay-pdv_0.2.8_amd64.deb", the windows setup): delimited
/// on both sides by the naming's own separators. Bytes, version and OS become one signed statement —
/// a server without our key cannot pair a version with other bytes.
bool nameCarriesVersion(String name, String version) =>
    RegExp('[-_]${RegExp.escape(version)}[-_.]').hasMatch(name);

Map<String, String> _parseSums(String sums) => {
  for (final line in const LineSplitter().convert(sums))
    if (RegExp(r'^[0-9a-f]{64} +\*?(\S+)$').hasMatch(line))
      RegExp(r'^([0-9a-f]{64}) +\*?(\S+)$').firstMatch(line)![2]!:
          RegExp(r'^([0-9a-f]{64}) +\*?(\S+)$').firstMatch(line)![1]!,
};
