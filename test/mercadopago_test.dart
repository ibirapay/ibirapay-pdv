import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/mercadopago.dart';

// Shape of a real test-seller response (probe 10-23); qr_code is the docs' sample Pix payload.
const _order = '''{"id": "ORDTST01M5K6090DJW4NVCNN77VAE1TM", "type": "online", "status": "action_required",
  "status_detail": "waiting_transfer", "transactions": {"payments": [{"id": "PAY01M5K6090V8C7XNY02FEXY6GD0",
  "status": "action_required", "amount": "1.00", "payment_method": {"id": "pix", "type": "bank_transfer",
  "qr_code": "00020126580014br.gov.bcb.pix0136b76aa9c2-2ec4-4110-954e-ebfe34f05b61520400005303986540510.005802BR5912TESTPVBWOSBE6009Sao Paulo62240520mpqrinter715936942186304C3C0"}}]}}''';

void main() {
  test('cents become the Orders API two-decimal string, no float', () {
    expect(mpAmount(1515), '15.15');
    expect(mpAmount(1500), '15.00');
    expect(mpAmount(1), '0.01');
    expect(mpAmount(100), '1.00');
    expect(mpAmount(999999), '9999.99');
  });

  test('order parse: id + Pix copia e cola; a non-Pix code is refused', () {
    final o = parseMpOrder(jsonDecode(_order) as Map<String, dynamic>);
    expect(o.id, 'ORDTST01M5K6090DJW4NVCNN77VAE1TM');
    expect(o.qr, startsWith('00020126580014br.gov.bcb.pix'));
    expect(() => parseMpOrder({'id': 'ORD1', 'status': 'created'}), throwsA(isA<PixError>()));
    // the in-person QR product's code (Mercado Pago app only) must never be shown as Pix
    final mpOnly = _order.replaceAll('0014br.gov.bcb.pix', '0016COM.MERCADOLIBRE');
    expect(() => parseMpOrder(jsonDecode(mpOnly) as Map<String, dynamic>), throwsA(isA<PixError>()));
  });

  test('order status maps to ours; refund/chargeback/unknown fail closed', () {
    expect(mpOrderState('processed'), 'settled');
    for (final s in ['created', 'processing', 'action_required']) {
      expect(mpOrderState(s), 'pending');
    }
    for (final s in ['canceled', 'failed']) {
      expect(mpOrderState(s), 'expired');
    }
    for (final s in ['refunded', 'charged_back', null]) {
      expect(() => mpOrderState(s), throwsA(isA<PixError>()));
    }
  });

  test('test-user token is recognised (users/me tags)', () {
    expect(
      isMpTestUser({
        'id': 3530416681,
        'tags': ['normal', 'test_user'],
      }),
      isTrue,
    );
    expect(
      isMpTestUser({
        'id': 1,
        'tags': ['normal'],
      }),
      isFalse,
    );
    expect(isMpTestUser({'id': 1}), isFalse);
  });

  Map<String, dynamic> pay(
    Object id,
    String status,
    num amount, {
    String type = 'credit_card',
    String? ext,
    String created = '2026-10-23T10:00:30.000-03:00',
  }) => {
    'id': id,
    'status': status,
    'transaction_amount': amount,
    'payment_type_id': type,
    'external_reference': ext,
    'date_created': created,
  };

  test('card link: approved exact amount settles with the real card type', () {
    final m = cardLinkState(
      [pay(1, 'rejected', 15.95), pay(2, 'approved', 15.95, type: 'debit_card')],
      1595,
      windowOver: false,
    );
    expect((m.state, m.rail, m.paymentId), ('settled', 'card_debit', '2'));
    expect(cardLinkState([pay(3, 'approved', 15.95)], 1595, windowOver: true).rail, 'card_credit');
  });

  test('card link: approved with another amount is never settled', () {
    expect(() => cardLinkState([pay(4, 'approved', 15.94)], 1595, windowOver: false), throwsA(isA<PixError>()));
  });

  test('card link: rejected only -> pending in window, expired after; in_process blocks expiry', () {
    expect(cardLinkState([pay(5, 'rejected', 15.95)], 1595, windowOver: false).state, 'pending');
    expect(cardLinkState([pay(5, 'rejected', 15.95)], 1595, windowOver: true).state, 'expired');
    expect(cardLinkState([], 1595, windowOver: true).state, 'expired');
    expect(cardLinkState([pay(6, 'in_process', 15.95)], 1595, windowOver: true).state, 'pending');
  });

  test('tap: newest approved card payment of the amount, after since, outside our links, not linked', () {
    final since = DateTime.parse('2026-10-23T10:00:00.000-03:00');
    final until = DateTime.parse('2026-10-23T10:02:00.000-03:00');
    final results = [
      pay(10, 'approved', 1.00, created: '2026-10-23T10:01:00.000-03:00'), // other amount
      pay(11, 'approved', 15.95, ext: 'pdvcard-9-1'), // our own link
      pay(12, 'approved', 15.95, type: 'account_money'), // not a card
      pay(13, 'approved', 15.95, created: '2026-10-23T09:59:00.000-03:00'), // before since
      pay(14, 'rejected', 15.95),
      pay(15, 'approved', 15.95), // already paid another row
      pay(16, 'approved', 15.95, type: 'debit_card'),
    ];
    final m = tapMatch(results, 1595, since, until, {'15'})!;
    expect((m.paymentId, m.rail), ('16', 'card_debit'));
    expect(tapMatch(results, 1595, since, until, {'15', '16'}), isNull);
  });

  test('tap: same-amount payment created after until does not match', () {
    final since = DateTime.parse('2026-10-23T10:00:00.000-03:00');
    final until = DateTime.parse('2026-10-23T10:02:00.000-03:00');
    final results = [pay(17, 'approved', 15.95, created: '2026-10-23T10:02:00.001-03:00')];

    expect(tapMatch(results, 1595, since, until, {}), isNull);
  });

  test('cents from MP decimals, never truncated', () {
    expect(mpCents(15.95), 1595);
    expect(mpCents(0.29), 29); // 0.29 * 100 = 28.999999999999996 in floating point
    expect(() => mpCents('15.95'), throwsA(isA<PixError>()));
  });

  test('card-link ref: new form carries the preference id, old form does not', () {
    final n = mpCardRefParts('mpcard:712960767-52ccdee4:pdvcard-10-179');
    expect((n.prefId, n.extRef), ('712960767-52ccdee4', 'pdvcard-10-179'));
    expect(mpCardRefParts('mpcard:712960767-52ccdee4:pdvcard-10-179:184605552757').extRef, 'pdvcard-10-179');
    final o = mpCardRefParts('mpcard:pdvcard-10-1792721280031895');
    expect((o.prefId, o.extRef), (null, 'pdvcard-10-1792721280031895'));
  });

  test('error message from Orders errors[] or legacy message, never the raw body', () {
    expect(
      mpErrorMessage('{"errors":[{"code":"invalid","message":"total_amount invalid"}]}'),
      ': total_amount invalid',
    );
    expect(mpErrorMessage('{"message":"invalid token"}'), ': invalid token');
    expect(mpErrorMessage('<html>bad gateway</html>'), '');
  });
}
