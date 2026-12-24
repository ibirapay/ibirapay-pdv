import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'ui/l10n.dart';
import 'ui/theme.dart';

/// Where a shop without an ibirapay account signs up (and is billed). Placeholder until that page exists.
const signupUrl = 'https://ibirapay.com/cadastro';

/// The shop's panel, where "Aparelhos > Adicionar aparelho" gives the activation code.
const panelHost = 'painel.ibirapay.com';

/// The privacy policy: Google Play requires it to be reachable from inside the app.
const privacyUrl = 'https://ibirapay.com/pages/info/privacidade.html';

const _device = MethodChannel('ibirapay/device');

/// Opens the sign-up page in the system browser (desktop). A till without a browser (the kiosk) shows the address and a QR
/// instead, to open on a phone.
Future<void> openSignup(BuildContext context) => _openWeb(context, signupUrl);

/// A phone opens its browser; a till locked in kiosk mode (or without a browser) falls back to the address and QR.
Future<void> openPrivacy(BuildContext context) async {
  if (Platform.isAndroid) {
    try {
      if (await _device.invokeMethod<bool>('openUrl', privacyUrl) == true) return;
    } on PlatformException {
      // show the address
    } on MissingPluginException {
      // show the address
    }
  }
  if (context.mounted) await _openWeb(context, privacyUrl);
}

Future<void> _openWeb(BuildContext context, String url) async {
  final cmd = Platform.isLinux
      ? const ['xdg-open']
      : Platform.isMacOS
      ? const ['open']
      : Platform.isWindows
      ? const ['cmd', '/c', 'start', '']
      : null;
  if (cmd != null) {
    try {
      final r = await Process.run(cmd.first, [...cmd.skip(1), url]);
      if (r.exitCode == 0) return;
    } catch (_) {
      // no browser to hand it to: show the address
    }
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(data: url, size: 200, backgroundColor: Colors.white),
            const SizedBox(height: 12),
            SelectableText(url, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              ctx.l.signupDialogHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Palette.muted),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.l.close))],
    ),
  );
}

/// "Você ainda não tem cadastro na ibirapay? Acesse aqui e faça seu cadastro." with the address under it, for a till
/// that cannot open links.
class SignupLine extends StatelessWidget {
  const SignupLine({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l.signupAsk, style: const TextStyle(color: Palette.muted)),
            TextButton(
              onPressed: () => openSignup(context),
              child: Text(
                l.signupLink,
                style: const TextStyle(fontWeight: FontWeight.w700, color: Palette.tealText),
              ),
            ),
            Text(l.signupRest, style: const TextStyle(color: Palette.muted)),
          ],
        ),
        Text(signupUrl.replaceFirst('https://', ''), style: const TextStyle(color: Palette.muted, fontSize: 12)),
        const PrivacyLink(),
      ],
    );
  }
}

class PrivacyLink extends StatelessWidget {
  const PrivacyLink({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => openPrivacy(context),
    child: Text(context.l.privacyPolicy, style: const TextStyle(color: Palette.tealText, fontSize: 12)),
  );
}

/// The four steps that end with the code typed (or scanned) into the activation screen.
class ActivateHow extends StatelessWidget {
  const ActivateHow({super.key, required this.scan});

  /// The camera exists (Android): step 3 offers the QR.
  final bool scan;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final steps = [
      l.activateHow1(panelHost),
      l.activateHow2,
      scan ? l.activateHow3Phone : l.activateHow3Desktop,
      l.activateHow4,
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.activateHowTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 8),
            for (var i = 0; i < steps.length; i++)
              Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('${i + 1}. ${steps[i]}')),
          ],
        ),
      ),
    );
  }
}
