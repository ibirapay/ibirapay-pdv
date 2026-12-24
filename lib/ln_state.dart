// What the till's Lightning configuration needs to change safely: one lock around issuing an invoice, a generation counter that tells an
// open payment page its backend was replaced, the guard that says when the backend may be switched, and the secret slots the panel's
// credentials live in.
import 'dart:async';

import 'db.dart';
import 'lightning.dart' show lnLateWindow;
import 'secret_store.dart';

/// Runs one job at a time, in order. Issuing a Lightning invoice and confirming a Lightning change both run under [lnIssueLock], so a
/// confirmation never lands between "the backend was chosen" and "the invoice was saved".
class AsyncLock {
  Future<void> _tail = Future.value();

  Future<T> run<T>(Future<T> Function() job) {
    final done = Completer<T>();
    final before = _tail;
    _tail = done.future.then<void>((_) {}, onError: (_) {});
    before.then((_) async {
      try {
        done.complete(await job());
      } catch (e, st) {
        done.completeError(e, st);
      }
    });
    return done.future;
  }
}

final lnIssueLock = AsyncLock();

/// Drops the wait chain. Test isolation ONLY: a Future runs its listeners in the Zone that CREATED the chain,
/// and a widget test's zone stops being pumped once the test ends — a chain left by one test's app would strand
/// the next test's first job forever. Production has one zone and must never call this.
void resetLnIssueLockForTest() => lnIssueLock._tail = Future.value();

const _generationKey = 'ln.generation';

/// Changes whenever the Lightning backend or its credentials do (a local save, a store commit). A payment page keeps its open backend
/// only while this is the number it opened it under.
Future<int> lnGeneration(AppDb db) async => int.tryParse(await db.setting(_generationKey, '0')) ?? 0;

Future<void> bumpLnGeneration(AppDb db) async => db.setSetting(_generationKey, '${await lnGeneration(db) + 1}');

/// Why the backend cannot be switched now, in words, or null. Invoices are reconciled against whatever backend is configured: on a new
/// one a paid invoice of the old reads "not found" and the sale is expired although the money arrived. Reconciliation follows pending
/// invoices and those expired in the last 24 h (an LndHub invoice stays payable for hours), so neither may exist when it changes.
Future<String?> lnSwitchProblem(AppDb db) async {
  final pending = await db.pending('ln');
  if (pending.isNotEmpty) {
    final sales = pending.map((p) => '#${p.saleId}').toSet().join(', ');
    return 'Lightning: ${pending.length} cobrança(s) pendente(s) (venda $sales) dependem do backend atual: '
        'conclua ou cancele essas vendas antes de trocar';
  }
  final expired = await db.recentlyExpired('ln', since: lnLateWindow);
  if (expired.isNotEmpty) {
    final last = expired.map((p) => p.createdAt).reduce((a, b) => a.isAfter(b) ? a : b);
    final free = last.add(lnLateWindow);
    String two(int n) => n.toString().padLeft(2, '0');
    return 'Lightning: ${expired.length} cobrança(s) expirada(s) nas últimas 24 h ainda podem ser pagas no backend atual: '
        'a troca libera em ${two(free.day)}/${two(free.month)} às ${two(free.hour)}:${two(free.minute)}';
  }
  return null;
}

/// Secrets the panel sent live in slots of their own, named for the change: `ln.slot.<change>.<part>`. A commit points the settings at
/// them; nothing is ever overwritten in place, so a crash leaves either the old pointers or the new ones, both with their secrets.
const lnSlotPrefix = 'ln.slot.';

String lnSlotName(String change, String part) => '$lnSlotPrefix$change.$part';

/// Deletes the slot behind each setting value that is a pointer to one (`secret:ln.slot.…`); other values are left alone.
Future<void> dropLnSlots(SecretStore store, Iterable<String> pointers) async {
  for (final p in pointers) {
    if (p.startsWith('$secretPrefix$lnSlotPrefix')) await store.delete(p.substring(secretPrefix.length));
  }
}
