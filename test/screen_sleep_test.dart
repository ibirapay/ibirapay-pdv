import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/remote_config.dart';
import 'package:ibirapay_pdv/screen_sleep.dart';

class FakeScreen implements ScreenChannel {
  bool accepts = true; // FreeKiosk present and Device Owner
  final timeouts = <int>[];
  final keeps = <bool>[];

  @override
  Future<bool> setTimeout(int seconds) async {
    timeouts.add(seconds);
    return accepts;
  }

  @override
  Future<void> keepOn(bool on) async => keeps.add(on);
}

void main() {
  final screen = FakeScreen();
  var safe = true;

  Widget app() => MaterialApp(
    home: ScreenSleep(
      channel: screen,
      safeToSleep: () async => safe,
      child: const Scaffold(body: Text('vender')),
    ),
  );

  setUp(() {
    screen
      ..accepts = true
      ..timeouts.clear()
      ..keeps.clear();
    safe = true;
    screenTimeout.value = 30;
  });
  tearDown(() => screenTimeout.value = 0);

  Future<void> ticks(WidgetTester tester, int n) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(seconds: 5));
    }
  }

  testWidgets('the timeout is handed to FreeKiosk at start, once', (tester) async {
    await tester.pumpWidget(app());
    await ticks(tester, 4);
    expect(screen.timeouts, [30]);
  });

  testWidgets('a value changed while it runs is handed over at the next tick', (tester) async {
    await tester.pumpWidget(app());
    await ticks(tester, 1);
    screenTimeout.value = 300;
    await ticks(tester, 1);
    expect(screen.timeouts, [30, 300]);
    screenTimeout.value = 0;
    await ticks(tester, 1);
    expect(screen.timeouts, [30, 300, 0], reason: '0 = never is handed over too');
  });

  testWidgets('FreeKiosk not answering: asked again every tick until it does', (tester) async {
    screen.accepts = false;
    await tester.pumpWidget(app());
    await ticks(tester, 3);
    expect(screen.timeouts.length, greaterThanOrEqualTo(3));
    screen.accepts = true;
    await ticks(tester, 1);
    final n = screen.timeouts.length;
    await ticks(tester, 3);
    expect(screen.timeouts.length, n, reason: 'accepted once, not repeated');
  });

  testWidgets('screen is held on while money is pending or a page is open, released when safe', (tester) async {
    safe = false;
    await tester.pumpWidget(app());
    await ticks(tester, 1);
    expect(screen.keeps, [true]);
    await ticks(tester, 3);
    expect(screen.keeps, [true], reason: 'the flag is only toggled on change');
    safe = true;
    await ticks(tester, 1);
    expect(screen.keeps, [true, false]);
  });

  testWidgets('0 means never: nothing is held and the safety question is not needed', (tester) async {
    screenTimeout.value = 0;
    safe = false;
    await tester.pumpWidget(app());
    await ticks(tester, 3);
    expect(screen.keeps, isEmpty);
  });

  test('the panel writes it like the other remote settings and the notifier follows', () async {
    final db = AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    expect(await applyRemoteConfig(db, {'screen.timeout': '60'}), ['screen.timeout']);
    expect(screenTimeout.value, 60);
    expect(await db.setting('screen.timeout', ''), '60');
    expect(await applyRemoteConfig(db, {'screen.timeout': '45'}), isEmpty);
    expect(screenTimeout.value, 60, reason: 'an invalid value changes nothing');
    await loadScreenTimeout(db);
    expect(screenTimeout.value, 60);
    await db.setSetting('screen.timeout', '999');
    await loadScreenTimeout(db);
    expect(screenTimeout.value, 0, reason: 'a corrupt stored value means never');
  });
}
