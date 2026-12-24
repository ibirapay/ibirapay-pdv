import 'package:flutter/material.dart';

import 'theme.dart';

/// The official ibirapay mark (assets/logo.png: white "i" + teal leaf on the charcoal tile).
class LogoTile extends StatelessWidget {
  const LogoTile({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.27),
    child: Image.asset('assets/logo.png', width: size, height: size, semanticLabel: 'ibirapay'),
  );
}

/// "ibira" + teal "pay", as on ibirapay.com.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        const TextSpan(text: 'ibira'),
        TextSpan(
          text: 'pay',
          style: TextStyle(color: Palette.brand),
        ),
      ],
    ),
    style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, letterSpacing: .3, color: Palette.ink),
  );
}

/// Camera viewfinder of the scan and photo pages: the live [child] in a rounded window, corner marks and a hint.
class CameraFrame extends StatelessWidget {
  const CameraFrame({super.key, required this.child, required this.hint});
  final Widget child;
  final String hint;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: Stack(
      fit: StackFit.expand,
      children: [
        child,
        // overlays never take a tap away from the preview
        IgnorePointer(
          child: Center(
            child: FractionallySizedBox(
              widthFactor: .7,
              child: AspectRatio(aspectRatio: 1, child: CustomPaint(painter: _Corners())),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 20,
          child: IgnorePointer(
            child: Text(
              hint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                shadows: [Shadow(blurRadius: 6)],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Corners extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final a = size.shortestSide * .18, w = size.width, h = size.height;
    for (final (x, y, dx, dy) in [(0.0, 0.0, 1, 1), (w, 0.0, -1, 1), (0.0, h, 1, -1), (w, h, -1, -1)]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y + dy * a)
          ..lineTo(x, y)
          ..lineTo(x + dx * a, y),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_Corners old) => false;
}

/// A one-field dialog: pops the typed text, or null when cancelled. The controller lives in the dialog's own State, so
/// it is disposed only after the exit animation (disposing it right after `await showDialog` asserts in debug builds).
Future<String?> promptText(
  BuildContext context, {
  required String title,
  required String label,
  String? helper,
  required String cancel,
  required String ok,
}) => showDialog<String>(
  context: context,
  builder: (_) => _PromptDialog(title: title, label: label, helper: helper, cancel: cancel, ok: ok),
);

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({required this.title, required this.label, this.helper, required this.cancel, required this.ok});
  final String title, label, cancel, ok;
  final String? helper;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _c,
      autofocus: true,
      decoration: InputDecoration(labelText: widget.label, helperText: widget.helper, helperMaxLines: 2),
      onSubmitted: (v) => Navigator.pop(context, v),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(widget.cancel)),
      FilledButton(onPressed: () => Navigator.pop(context, _c.text), child: Text(widget.ok)),
    ],
  );
}

/// One destination of [PillNav] / the desktop rail.
typedef NavItem = ({IconData icon, String label});

/// The floating pill of the phone layout (dark, 5 destinations; the selected one shows its label).
class PillNav extends StatelessWidget {
  const PillNav({super.key, required this.items, required this.index, required this.onSelect});
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
    child: Material(
      color: Palette.tile,
      borderRadius: BorderRadius.circular(32),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (i, n) in items.indexed)
              Flexible(
                flex: i == index ? 1 : 0, // the selected one may shrink: five destinations must always fit 320 dp
                fit: FlexFit.loose,
                child: Tooltip(
                  message: n.label, // names the icon-only destinations
                  child: Semantics(
                    button: true,
                    selected: i == index,
                    label: n.label,
                    excludeSemantics: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(26),
                      onTap: () => onSelect(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        constraints: const BoxConstraints(minWidth: 44, minHeight: 48),
                        padding: EdgeInsets.symmetric(horizontal: i == index ? 12 : 10),
                        decoration: BoxDecoration(
                          color: i == index ? const Color(0xFF2B3B38) : Colors.transparent,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(n.icon, size: 22, color: i == index ? Colors.white : const Color(0xFFB7C4C2)),
                            if (i == index) ...[
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  n.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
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
      ),
    ),
  );
}

/// The desktop rail: logo tile on top, one pill per destination with its label under the icon (mockup #rail).
class DeskRail extends StatelessWidget {
  const DeskRail({super.key, required this.items, required this.index, required this.onSelect});
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Container(
    width: 104,
    decoration: const BoxDecoration(
      color: Palette.surface,
      border: Border(right: BorderSide(color: Palette.hairline)),
    ),
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8), // scrolls on a short landscape screen
      child: Column(
        children: [
          const LogoTile(size: 44),
          const SizedBox(height: 14),
          for (final (i, n) in items.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Semantics(
                button: true,
                selected: i == index,
                child: Material(
                  color: i == index ? Palette.tealTint : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onSelect(i),
                    child: SizedBox(
                      width: 84,
                      height: 68,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(n.icon, size: 24, color: i == index ? Palette.tealText : const Color(0xFF46605C)),
                          const SizedBox(height: 4),
                          Text(
                            n.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: i == index ? Palette.tealText : const Color(0xFF46605C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Keeps a screen's content readable on a wide window: centred, at most [max] dp wide.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.max = 960});
  final Widget child;
  final double max;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: max),
      child: child,
    ),
  );
}

/// Two cards side by side on a wide screen (equal heights, the second may be absent); [a] alone otherwise.
class PairRow extends StatelessWidget {
  const PairRow({super.key, required this.a, this.b, this.gap = 8});
  final Widget a;
  final Widget? b;
  final double gap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: gap),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          SizedBox(width: gap),
          Expanded(child: b ?? const SizedBox()),
        ],
      ),
    ),
  );
}

/// A coloured strip under the header: warn (battery), info (notices), danger.
class StatusBanner extends StatelessWidget {
  const StatusBanner(this.text, {super.key, this.kind = BannerKind.info, this.action, this.onAction, this.onClose});
  final String text;
  final BannerKind kind;
  final String? action;
  final VoidCallback? onAction, onClose;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (kind) {
      BannerKind.warn => (Palette.warnTint, Palette.warn),
      BannerKind.danger => (Palette.dangerTint, Palette.danger),
      BannerKind.info => (Palette.tealTint, Palette.tealText),
    };
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                text,
                style: TextStyle(color: fg, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
          if (onClose != null)
            IconButton(
              onPressed: onClose,
              icon: Icon(Icons.close, color: fg, size: 20),
            ),
        ],
      ),
    );
  }
}

enum BannerKind { info, warn, danger }

/// A small coloured label on a card: "Estoque acabando" (warn), "Lote vencido" (danger), "Paga" (ok).
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, bool danger = false})
    : fg = danger ? Palette.danger : Palette.warn,
      bg = danger ? Palette.dangerTint : Palette.warnTint;
  const Tag.ok(this.text, {super.key}) : fg = Palette.tealText, bg = Palette.tealTint;
  final String text;
  final Color fg, bg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
    child: Text(
      text,
      style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}

/// The icon tile of a payment rail, coin or network. Brand marks live only inside this tile (owner, 2026-10-28):
/// Pix teal mark, the orange Bitcoin logo, the USDT/USDC/Polygon/Solana images. State colours stay green/red.
class RailIcon extends StatelessWidget {
  const RailIcon(this.kind, {super.key, this.size = 48});

  /// A rail key (`cash`, `card_debit`, `card_credit`, `pix`, `ln`, `stable`) or a coin/network (`USDT`, `polygon`).
  final String kind;
  final double size;

  static const _assets = {'usdt', 'usdc', 'polygon', 'solana'};

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Palette.surface,
      borderRadius: BorderRadius.circular(size / 4),
      border: Border.all(color: Palette.hairline),
    ),
    alignment: Alignment.center,
    child: _mark(),
  );

  Widget _coin(String name, double s) => Image.asset('assets/icons/$name.png', width: s, height: s);

  Widget _mark() {
    final k = kind.toLowerCase();
    if (_assets.contains(k)) return _coin(k, size * .62);
    switch (k) {
      case 'pix':
        return Icon(Icons.pix, color: const Color(0xFF32BCAD), size: size * .58);
      case 'ln':
      case 'bitcoin':
        return Container(
          width: size * .6,
          height: size * .6,
          decoration: const BoxDecoration(color: Color(0xFFF7931A), shape: BoxShape.circle),
          child: Icon(Icons.currency_bitcoin, color: Colors.white, size: size * .44),
        );
      case 'stable':
        // two coins that scale with the tile, the front one ringed, so they never merge on the M3
        final s = size * .52;
        return Stack(
          children: [
            Positioned(left: size * .1, top: size * .1, child: _coin('usdt', s)),
            Positioned(
              right: size * .1,
              bottom: size * .1,
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.white, spreadRadius: 2)],
                ),
                child: _coin('usdc', s),
              ),
            ),
          ],
        );
      case 'card_debit':
      case 'card_credit':
      case 'card':
        return Icon(Icons.credit_card, color: Palette.ink, size: size * .55);
      default:
        return Icon(Icons.payments_outlined, color: Palette.ink, size: size * .55);
    }
  }
}
