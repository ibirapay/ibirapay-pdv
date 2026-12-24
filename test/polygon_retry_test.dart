import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/stablecoin.dart';

void main() {
  test('a rate-limited node is retried after 1 s, then 2 s, without a Retry-After', () {
    expect(rpcRetryDelay(1, null), const Duration(seconds: 1));
    expect(rpcRetryDelay(2, null), const Duration(seconds: 2));
  });

  test('Retry-After is honoured, but never longer than 5 s and never shorter than 1 s', () {
    expect(rpcRetryDelay(1, '3'), const Duration(seconds: 3));
    expect(rpcRetryDelay(1, '60'), const Duration(seconds: 5));
    expect(rpcRetryDelay(1, '0'), const Duration(seconds: 1));
    expect(rpcRetryDelay(2, 'soon'), const Duration(seconds: 2), reason: 'an unreadable header falls back to the schedule');
  });
}
