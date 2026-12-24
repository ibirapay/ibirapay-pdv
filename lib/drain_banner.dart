import 'package:flutter/material.dart';

import 'drain.dart';
import 'ui/l10n.dart';
import 'ui/theme.dart';

/// Above everything while this till is being retired: what is still open (nothing new starts here). Hidden otherwise.
class DrainBanner extends StatelessWidget {
  const DrainBanner({super.key});

  static String label(AppLocalizations l, String key) => switch (key) {
    'sales' => l.drainSales,
    'payments' => l.drainPayments,
    'expired' => l.drainExpired,
    'refunds' => l.drainRefunds,
    'offers' => l.drainOffers,
    'shift' => l.drainShift,
    'mail' => l.drainMail,
    _ => key,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return ValueListenableBuilder<Map<String, int>?>(
      valueListenable: drainView,
      builder: (context, open, _) {
        if (open == null) return const SizedBox.shrink();
        final what = open.entries.map((e) => '${e.value} ${label(l, e.key)}').join(', ');
        return Material(
          key: const Key('drain-banner'),
          color: Palette.warnTint,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.hourglass_top, color: Palette.warn),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.drainTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700, color: Palette.warn),
                      ),
                      Text(open.isEmpty ? l.drainReady : l.drainOpen(what)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
