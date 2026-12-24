// The receipt (comprovante não fiscal) on the till's built-in thermal printer, through the Android side's
// IPosPrinterService channel (MainActivity.kt). The text is laid out here in fixed columns.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import 'codes.dart';

class PrintError implements Exception {
  PrintError(this.message);
  final String message;
  @override
  String toString() => message;
}

typedef ReceiptItem = ({String name, String qty, int cents});
typedef ReceiptPay = ({String label, int cents, String? note});

/// [l] left and [r] right-aligned in [cols]; a long [l] wraps and [r] goes on its last line, or below it.
List<String> receiptRow(String l, String r, int cols) {
  final out = <String>[];
  var rest = l;
  while (rest.length > cols) {
    out.add(rest.substring(0, cols));
    rest = rest.substring(cols).trimLeft();
  }
  if (r.isEmpty) return out..add(rest);
  if (rest.length + 1 + r.length <= cols) return out..add(rest + r.padLeft(cols - rest.length));
  return out
    ..add(rest)
    ..add(r.padLeft(cols));
}

String _center(String s, int cols) => s.length >= cols ? s : s.padLeft((cols + s.length) ~/ 2);

/// The receipt as plain text, [cols] characters wide (`print.cols`, 32 on 58 mm paper).
String receiptText({
  required int saleId,
  required String when,
  required List<ReceiptItem> items,
  required int totalCents,
  required List<ReceiptPay> pays,
  int changeCents = 0,
  int cols = 32,
}) {
  final rule = '-' * cols;
  return [
    _center('COMPROVANTE NÃO FISCAL', cols),
    ...receiptRow('Venda #$saleId', when, cols),
    rule,
    for (final i in items) ...receiptRow('${i.name}  ${i.qty}', brl(i.cents), cols),
    rule,
    ...receiptRow('TOTAL', brl(totalCents), cols),
    for (final p in pays) ...[
      ...receiptRow(p.label, brl(p.cents), cols),
      if (p.note != null) ...receiptRow('  ${p.note}', '', cols),
    ],
    if (changeCents > 0) ...receiptRow('Troco', brl(changeCents), cols),
    '',
    _center('IBIRAPAY', cols),
  ].join('\n');
}

const _channel = MethodChannel('ibirapay/printer');

/// Prints [text]; throws [PrintError] with what the printer said (no paper, overheated, not found...).
Future<void> printReceipt(String text) async {
  if (!Platform.isAndroid) throw PrintError('Impressão só no aparelho Android');
  try {
    await _channel.invokeMethod<void>('print', {'text': text}).timeout(const Duration(seconds: 20));
  } on PlatformException catch (e) {
    throw PrintError(e.message ?? 'falha na impressora');
  } on TimeoutException {
    throw PrintError('a impressora não respondeu');
  }
}
