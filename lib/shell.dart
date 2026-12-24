import 'package:flutter/material.dart';

import 'cash_page.dart';
import 'db.dart';
import 'products_page.dart';
import 'settings_page.dart';
import 'statement_page.dart';
import 'till_mode.dart';
import 'till_page.dart';
import 'ui/l10n.dart';
import 'ui/widgets.dart';

export 'till_mode.dart';

/// The till and its four other screens as tabs: Venda, Caixa, Extrato, Estoque, Ajustes. A phone gets the floating
/// pill, a wide screen a rail; in POS mode there is no navigation at all, the header icons open the screens on top.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.db});
  final AppDb db;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _till = GlobalKey<TillPageState>();
  int _tab = 0;
  int _fresh = 0; // a tab opens with current data: its page is rebuilt each time it is selected
  String _sub = 'catalogo'; // Ambos: which of the two is on screen

  static const _where = ['venda', 'caixa', 'extrato', 'estoque', 'ajustes'];

  List<NavItem> _items(AppLocalizations l) => [
    (icon: Icons.shopping_bag_outlined, label: l.tabSale),
    (icon: Icons.point_of_sale, label: l.tabCash),
    (icon: Icons.receipt_long_outlined, label: l.tabStatement),
    (icon: Icons.inventory_2_outlined, label: l.tabStock),
    (icon: Icons.settings_outlined, label: l.tabSettings),
  ];

  /// Every way into the settings goes through the PIN, each time.
  Future<bool> _pin() async => await requirePin(context, widget.db) && mounted;

  Future<void> _select(int i) async {
    if (i == _tab) return;
    if (i == 4 && !await _pin()) return;
    final left = _tab;
    setState(() {
      _tab = i;
      _fresh++;
    });
    if (left == 4) await _till.currentState?.restartStable(); // the USDT/USDC feed reads its settings once
  }

  Future<void> _push(Widget page) => Navigator.push<void>(context, MaterialPageRoute(builder: (_) => page));

  /// The header's links. POS mode has no tabs: the screen opens above the keypad and Back returns to it.
  Future<void> _open(String where) async {
    if (tillMode.value != 'pos') return _select(_where.indexOf(where));
    switch (where) {
      case 'extrato':
        await _push(StatementPage(db: widget.db));
      case 'ajustes':
        if (!await _pin()) return;
        await _push(SettingsPage(db: widget.db));
        await _till.currentState?.restartStable();
    }
  }

  Widget _page(int i) => switch (i) {
    1 => CashPage(db: widget.db),
    2 => StatementPage(db: widget.db),
    3 => ProductsPage(db: widget.db),
    _ => SettingsPage(db: widget.db),
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return ValueListenableBuilder<String>(
      valueListenable: tillMode,
      builder: (context, mode, _) {
        final view = switch (mode) {
          'pos' => 'pos',
          'ambos' => _sub,
          _ => 'catalogo',
        };
        final tabs = mode != 'pos';
        final tab = tabs ? _tab : 0;
        final body = IndexedStack(
          index: tab,
          children: [
            // the till keeps its cart and its scanner queue while another tab shows
            TillPage(
              key: _till,
              db: widget.db,
              view: view,
              mode: mode,
              active: tab == 0,
              onSub: (v) => setState(() => _sub = v),
              onOpen: _open,
            ),
            for (var i = 1; i < 5; i++)
              tab == i ? KeyedSubtree(key: ValueKey('$i-$_fresh'), child: _page(i)) : const SizedBox.shrink(),
          ],
        );
        return LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth >= 600;
            if (!tabs) return body;
            if (wide) {
              return Scaffold(
                body: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DeskRail(items: _items(l), index: tab, onSelect: _select),
                    Expanded(child: body),
                  ],
                ),
              );
            }
            // the pill gives way to the keyboard: on a 569 dp screen it would eat the form being typed in
            final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
            return Scaffold(
              body: body,
              bottomNavigationBar: typing ? null : PillNav(items: _items(l), index: tab, onSelect: _select),
            );
          },
        );
      },
    );
  }
}
