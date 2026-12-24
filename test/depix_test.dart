import 'dart:io';

import 'package:drift/native.dart';
import 'package:fixnum/fixnum.dart';
import 'package:grpc/grpc.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/depix.dart';
import 'package:ibirapay_pdv/gen/pdv.pb.dart';
import 'package:ibirapay_pdv/payment_provider.dart';
import 'package:ibirapay_pdv/secret_store.dart';
import 'package:ibirapay_pdv/settings_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a DePix row settles only on a final word AND the exact amount', () {
    // settled: Eulen's final word and the paid amount equals the sale
    expect(depixRowState('approved', 12345, 12345), 'settled');
    expect(depixRowState('depix_sent', 12345, 12345), 'settled');
    // a paid status for a DIFFERENT amount (partial or edited payment) never credits the whole sale:
    // it waits for the operator, and the money that landed is never silently re-collected
    expect(depixRowState('approved', 10000, 12345), 'pending');
    expect(depixRowState('depix_sent', 13000, 12345), 'pending');
    expect(depixRowState('approved', 0, 12345), 'pending');
    // expired: the window is over or the money went back
    for (final s in ['expired', 'canceled', 'refunded']) {
      expect(depixRowState(s, 12345, 12345), 'expired', reason: s);
    }
    // Eulen documents error as REVERSIBLE: a paid sale must never start a second collection
    for (final s in ['pending', 'under_review', 'delayed', 'error', 'anything_eulen_adds_later']) {
      expect(depixRowState(s, 12345, 12345), 'pending', reason: s);
    }
  });

  test('only a well-formed Liquid lq1 address is accepted at the settings door', () {
    expect(
      depixAddressValid(
        'lq1qqtkuz7nwp3cymteg0px5pcltrm26uvsak32t04fawfsacafutjg22fhvc8xhj0ue96cevuatnmt757rf4z2r5cwntsemgngcr',
      ),
      isTrue,
    );
    expect(
      depixAddressValid(
        'lq2qqtkuz7nwp3cymteg0px5pcltrm26uvsak32t04fawfsacafutjg22fhvc8xhj0ue96cevuatnmt757rf4z2r5cwntsemgngcr',
      ),
      isFalse,
    ); // wrong prefix
    expect(depixAddressValid(''), isFalse);
    expect(depixAddressValid('0x1234567890123456789012345678901234567890'), isFalse);
    expect(depixAddressValid('lq1qqtkuz'), isFalse); // too short
    expect(depixAddressValid('lq1qqbkio${'q' * 60}'), isFalse); // b, i, o are not bech32 characters
  });

  test('the ref prefix and setting value agree on the key dp', () {
    expect(providerKeyFor(providerDepix), 'dp');
    expect(refProviderKey('dp:019b76daa800'), 'dp');
    expect(refProviderKey('dpcard:x'), 'dp');
  });

  test('the sale path derives its own address: a till with the shop words needs no typing', () async {
    const twelve = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';
    const derived =
        'lq1qqvxk052kf3qtkxmrakx50a9gc3smqad2ync54hzntjt980kfej9kkfe0247rp5h4yzmdftsahhw64uy8pzfe7cpg4fgykm7cv';
    final tmp = Directory.systemTemp.createTempSync('pdv_depix_open');
    final db = AppDb(NativeDatabase.memory());
    try {
      final store = SecretStore.dir(tmp);
      await db.setSetting('relay.url', 'https://relay.example.com:7443');
      await db.setSetting('relay.key_file', '${secretPrefix}relay.key');
      await store.write('relay.key', 'pdvk_test_key_123');
      await db.setSetting('sync.install_id', '0123456789abcdef0123456789abcdef');
      // no wallet on this device: fail closed, and nothing is claimed
      await expectLater(DepixProvider.open(db, secrets: store), throwsA(isA<PixError>()));
      expect(await db.setting('depix.address', ''), isEmpty);
      // the words are here now (this is what provisioning or the wizard leaves behind): the address comes from them
      await store.write('spark.seed', twelve);
      await db.setSetting('ln.spark', '${secretPrefix}spark.seed');
      final provider = await DepixProvider.open(db, secrets: store);
      provider.close();
      expect(await db.setting('depix.address', ''), derived);
      // the derive the provider hands depixOrder, on the real store: index 7 is the gateway's own vector
      expect(
        await shopDepixAddressAt(db, store, 7),
        'lq1qq0lgx4slavy8rgml2zz8h4nxws7tr0zzc2l6ne76pjj26ehclt4kscruhhe3l5f2ypdf5hydt96e4d2dnmu855hyjr5pmyfm7',
      );
      await db.setSetting('ln.spark', '');
      expect(await shopDepixAddressAt(db, store, 7), isEmpty, reason: 'no words: nothing to check with');
    } finally {
      await db.close();
      tmp.deleteSync(recursive: true);
    }
  });

  test('a rotating shop: the till learns the shape from the relay and shows only an address its own words derive', () async {
    const twelve = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';
    // the gateway's own vectors (rust-elements, pagcoin-wallet liquid_chain.rs): an implementation that is not this one
    const a0 = 'lq1qqvxk052kf3qtkxmrakx50a9gc3smqad2ync54hzntjt980kfej9kkfe0247rp5h4yzmdftsahhw64uy8pzfe7cpg4fgykm7cv';
    const a1 = 'lq1qqfk0uw9vlmqlggzs7cxmw49x8ks37l87udspmpt3ssgxjrkqqlww63xvus3c5gaz89r2kd393c4fvurwxf06qj87y2kd3vsln';
    const a7 = 'lq1qq0lgx4slavy8rgml2zz8h4nxws7tr0zzc2l6ne76pjj26ehclt4kscruhhe3l5f2ypdf5hydt96e4d2dnmu855hyjr5pmyfm7';
    // the relay's two refusals, verbatim (pdv-relay depix.rs check_chain_request / check_request)
    final chainShape = GrpcError.invalidArgument(
      "this shop's DePix deposits follow a chain: the till names no address, the order's address is derived from the "
      'chain and arrives in the answer',
    );
    final pinnedShape = GrpcError.invalidArgument("depix_address must be a Liquid lq1... address (the shop's own)");
    Future<String> derive(int i) async => shopLiquidAddress(twelve, index: i);
    final sent = <String>[];
    var rotating = false;
    var answer = (0, a0);
    Future<CreateDepixDepositResponse> relay(CreateDepixDepositRequest q) async {
      sent.add('${q.idemKey}|${q.depixAddress}');
      if (rotating && q.depixAddress.isNotEmpty) throw chainShape;
      if (!rotating && q.depixAddress.isEmpty) throw pinnedShape;
      return CreateDepixDepositResponse()
        ..qrId = 'qr'
        ..chainIndex = Int64(answer.$1)
        ..depixAddress = answer.$2;
    }

    Future<CreateDepixDepositResponse> order(String id) =>
        depixOrder(CreateDepixDepositRequest()..idemKey = id, pinned: a0, send: relay, derive: derive);

    // a pinned shop: exactly as before, one call naming the pin
    await order('dp-1');
    expect(sent, ['dp-1|$a0']);
    // ops sets a chain: the relay refuses the pin BEFORE writing anything, so the SAME idem_key goes again, empty
    rotating = true;
    answer = (7, a7);
    sent.clear();
    expect((await order('dp-2')).depixAddress, a7);
    expect(sent, ['dp-2|$a0', 'dp-2|']);
    // remembered: the next order goes empty at once
    sent.clear();
    await order('dp-3');
    expect(sent, ['dp-3|']);
    // an answer whose address is not THIS wallet's at that index is never shown
    answer = (7, a1);
    await expectLater(order('dp-4'), throwsA(isA<PixError>()));
    answer = (0, a0); // a rotating answer with no index says nothing about where the money lands
    await expectLater(order('dp-5'), throwsA(isA<PixError>()));
    // no words on this till to check with: refused BEFORE anything is sent (no index burnt, no orphan deposit)
    sent.clear();
    await expectLater(
      depixOrder(CreateDepixDepositRequest()..idemKey = 'dp-6', pinned: a0, send: relay, derive: (_) async => ''),
      throwsA(isA<PixError>()),
    );
    expect(sent, isEmpty);
    // a refusal that is not about the shape is the sale's problem: no second call
    sent.clear();
    await expectLater(
      depixOrder(
        CreateDepixDepositRequest()..idemKey = 'dp-7',
        pinned: a0,
        send: (q) async {
          sent.add(q.idemKey);
          throw GrpcError.invalidArgument('payer_name must be 3 to 120 characters');
        },
        derive: derive,
      ),
      throwsA(isA<PixError>()),
    );
    expect(sent, ['dp-7']);
    // ops clears the chain: the empty shape is refused and the till goes back to the pin
    rotating = false;
    sent.clear();
    await order('dp-8');
    expect(sent, ['dp-8|', 'dp-8|$a0']);
    // two sales overlap right after ops sets a chain: both are refused in the pinned shape and both go again
    // empty; each decides by what IT sent, so neither re-sends the pin
    rotating = true;
    answer = (7, a7);
    await order('dp-x'); // learn the chain...
    rotating = false;
    answer = (0, a0);
    await order('dp-y'); // ...and back to pinned, so the next two both start from the pin
    rotating = true;
    answer = (7, a7);
    sent.clear();
    await Future.wait([order('dp-a'), order('dp-b')]);
    expect(sent..sort(), ['dp-a|', 'dp-a|$a0', 'dp-b|', 'dp-b|$a0']);
    sent.clear();
    await order('dp-c'); // and what they left behind is "rotating": the next sale goes empty at once
    expect(sent, ['dp-c|']);
    rotating = false;
    answer = (0, a0);
    await order('dp-z'); // back to pinned for the cases below
    // a pinned answer naming anything but the pin is not this sale
    answer = (0, a1);
    await expectLater(order('dp-9'), throwsA(isA<PixError>()));
    answer = (5, a0);
    await expectLater(order('dp-10'), throwsA(isA<PixError>()));
  });
}
