// The store's data. Money = integer centavos, quantity = integer milli-units (1 un = 1000,
// 0,142 kg = 142). Never doubles for money or stock.
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'cash.dart';
import 'drain.dart';
import 'sync_triggers.dart';
import 'stablecoin.dart' show centsFor;

part 'db.g.dart';

class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text().unique()(); // EAN, internal code or scale PLU
  TextColumn get name => text()();
  IntColumn get priceCents => integer()(); // per un, or per kg
  TextColumn get unit => text().withDefault(const Constant('un'))(); // 'un' | 'kg'
  // v9. Written ONLY by AppDb.applyStock, which logs every change in stock_moves.
  IntColumn get stockMilli => integer().withDefault(const Constant(0))();
  IntColumn get minStockMilli => integer().nullable()(); // v9. at or below it the product is listed as running out
  BoolColumn get trackLots => boolean().withDefault(const Constant(false))(); // v12. lots + expiry, sold FEFO
  // v13. Variations (size/colour): a variant is a product of its own (code, price, stock, lots) pointing at a group row,
  // which only holds the name and is never sold or counted. Reports add the variants up under the group.
  IntColumn get parentId => integer().nullable().references(Products, #id)();
  TextColumn get variantLabel => text().nullable()();
  BoolColumn get isGroup => boolean().withDefault(const Constant(false))();
  IntColumn get costCents => integer().nullable()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get imagePath => text().nullable()(); // file NAME inside <documents>/product-images, never a full path
  // v15. Off = no stock ledger at all (a service, or the POS mode's hidden 'Venda avulsa'): AppDb.applyStock skips it.
  BoolColumn get tracksStock => boolean().withDefault(const Constant(true))();
  TextColumn get category => text().nullable()(); // v15. the catalogue chip ("Bebidas"); null = only under Todos
}

// Sale state machine (plan §6): open -> paid -> committed -> (canceled). Phase 2 rails sit in
// 'paid' until the rail confirms; cash goes straight through in one transaction.
class Sales extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get status => text()();
  // v7. The shift that FINISHED the sale (commit or cancel); NULL while open. A sale parked by one shift and finished by
  // the next counts in the next: every figure belongs to the shift in which it happened.
  IntColumn get sessionId => integer().nullable().references(CashSessions, #id)();
  IntColumn get totalCents => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get paidAt => dateTime().nullable()();
  DateTimeColumn get committedAt => dateTime().nullable()();
}

class SaleItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get saleId => integer().references(Sales, #id)();
  IntColumn get productId => integer().references(Products, #id)();
  TextColumn get name => text()(); // snapshot: renaming the product must not rewrite history
  IntColumn get qtyMilli => integer()();
  IntColumn get unitPriceCents => integer()();
  IntColumn get totalCents => integer()();
  // v8. The product's cost per unit (per kg) when it was sold, NULL if none was set: profit never follows later edits.
  IntColumn get unitCostCents => integer().nullable()();
}

@TableIndex(name: 'payments_ext_id_unique', columns: {#extId}, unique: true)
class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get saleId => integer().references(Sales, #id)();
  TextColumn get rail => text()(); // cash | card_debit | card_credit | pix | ln | stable
  IntColumn get amountCents => integer()();
  IntColumn get changeCents => integer().withDefault(const Constant(0))(); // applied = amount - change
  TextColumn get ref => text().nullable()(); // the rail's own reference: NSU, Pix E2E, LN payment hash
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  // v2. pending = waiting for the rail (Lightning invoice shown); only settled money counts.
  TextColumn get status => text().withDefault(const Constant('settled'))(); // pending | settled | expired | late
  IntColumn get sats => integer().nullable()();
  IntColumn get rateCents => integer().nullable()(); // BTC/BRL in centavos at invoice time
  DateTimeColumn get settledAt => dateTime().nullable()();
  TextColumn get extId => text().nullable()(); // provider payment/order id; claimed once across all sales
  // v7. The shift OPEN when the money arrived (settled or late), not the sale's: a Pix/Lightning/crypto payment
  // settles whenever the rail confirms, cash is in the drawer of the shift that took it. NULL = no shift was open.
  IntColumn get sessionId => integer().nullable().references(CashSessions, #id)();
}

/// v4. One relay forwarder charge per `stable` payment, as the till checked it (amounts in token base units).
class StableCharges extends Table {
  IntColumn get paymentId => integer().references(Payments, #id)();
  TextColumn get chargeId => text().unique()();
  TextColumn get token => text()(); // relay symbol: USDT0 | USDC
  TextColumn get tokenContract => text()();
  TextColumn get payAddress => text()(); // recomputed by the till, never taken from the relay
  TextColumn get units => text()(); // BigInt as decimal text
  TextColumn get feeUnits => text()();
  TextColumn get totalUnits => text()();
  TextColumn get creditedUnits => text().withDefault(const Constant('0'))(); // gross already reflected in payments
  IntColumn get rateE6 => integer()(); // token/BRL x 1e6 at charge time
  DateTimeColumn get expiresAt => dateTime()();
  // lowest latest block of the till's own nodes BEFORE CreateCharge: no real payment can be older, so an older
  // transfer (a relay reusing a paid charge id, another till) never counts
  IntColumn get startBlock => integer()();
  TextColumn get note => text().nullable()(); // operator-facing: wrong token, below the fee
  // v5. Solana Pay charges: token = coin (USDC | USDT), tokenContract = mint, payAddress = the Solana Pay
  // reference, startBlock = start slot, fee/total = the SHOP's side only (the IBIRAPAY fee is a separate transfer
  // of the customer's transaction, never in this ledger).
  TextColumn get network => text().withDefault(const Constant('polygon'))(); // polygon | solana
  TextColumn get shop => text().nullable()(); // solana: the shop wallet paid by this charge
  // solana, "Pagando de uma corretora?": the agreed start slot at the switch; from then an unreferenced transfer
  // to the shop counts for this charge (one open per coin, see solBelongs)
  IntColumn get exchangeSlot => integer().nullable()();
  @override
  Set<Column> get primaryKey => {paymentId};
}

/// v4. The till's own ledger: transfers it verified on chain itself, once each.
class StableTransfers extends Table {
  TextColumn get txLog => text()(); // txhash:logIndex
  TextColumn get chargeId => text().references(StableCharges, #chargeId)();
  TextColumn get units => text()();
  IntColumn get blockNumber => integer()();
  // mined after the charge expired (on-chain time): recorded once, outside the charge's gross, never settles it
  BoolColumn get late => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {txLog};
}

/// v5. Solana exchange mode: a deposit with no reference proves nothing about who sent it, so it is only OFFERED to
/// the operator, who confirms it after seeing the customer's withdrawal; it is claimed and credited only then.
class SolOffers extends Table {
  TextColumn get signature => text()();
  TextColumn get chargeId => text().references(StableCharges, #chargeId)();
  TextColumn get units => text()(); // what reached the shop
  DateTimeColumn get minedAt => dateTime()();
  TextColumn get state => text().withDefault(const Constant('offered'))(); // offered | confirmed | rejected
  @override
  Set<Column> get primaryKey => {signature, chargeId};
}

/// v7. The team that rotates on the till: a name to tap, not a login (attribution, not security).
/// A person who left is removed (see [CashLedger.deleteAttendant]); closed shifts keep their id as
/// history and resolve the name from the frozen snapshot.
class Attendants extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// v7. One SHIFT of one attendant: required to sell. At most one is open (partial unique index, see [AppDb]).
class CashSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  // no FK: an attendant who left is removed, and the shift keeps the id as history (the name resolves through the
  // frozen snapshot); the v17 migration rebuilds the table without the reference for databases that still have it
  IntColumn get attendantId => integer()();
  DateTimeColumn get openedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get closedAt => dateTime().nullable()();
  IntColumn get floatCents => integer()(); // cash in the drawer when the shift opened
  // frozen at closing so the printed report never changes afterwards
  IntColumn get expectedCashCents => integer().nullable()();
  IntColumn get countedCashCents => integer().nullable()();
  TextColumn get diffReason => text().nullable()();
  TextColumn get snapshot => text().nullable()(); // v7. JSON of the closing report (cash.dart), never recomputed
}

/// v7. Cash that enters (suprimento) or leaves (sangria, later refund) the drawer outside a sale.
class CashMoves extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().references(CashSessions, #id)();
  // a new kind is a new migration (the CHECK is rebuilt)
  TextColumn get kind => text().check(kind.isIn(['suprimento', 'sangria', 'refund']))(); // ignore: recursive_getters
  // ignore: recursive_getters
  IntColumn get amountCents => integer().check(amountCents.isBiggerThanValue(0))();
  TextColumn get reason => text().check(reason.length.isBiggerThanValue(0))();
  DateTimeColumn get at => dateTime().withDefault(currentDateAndTime)();
}

/// v10. A committed sale taken back, whole (plan section 15 D). The sale's own rows are never edited: its status becomes
/// 'refunded' and this row says who/when/why.
class Refunds extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get saleId => integer().unique().references(Sales, #id)(); // one refund per sale
  IntColumn get sessionId => integer().nullable().references(CashSessions, #id)(); // the shift open when it happened
  DateTimeColumn get at => dateTime().withDefault(currentDateAndTime)();
  TextColumn get reason => text()();
  IntColumn get totalCents => integer()();
}

/// v10. How each settled payment of a refunded sale goes back: cash leaves the drawer at once (a `refund` cash move of
/// the open shift); every other rail is sent by hand and the reference of that return is recorded afterwards.
class RefundLines extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get refundId => integer().references(Refunds, #id)();
  IntColumn get paymentId => integer().references(Payments, #id)();
  TextColumn get rail => text()();
  // ignore: recursive_getters
  IntColumn get amountCents => integer().check(amountCents.isBiggerThanValue(0))(); // applied: amount - change
  // ignore: recursive_getters
  TextColumn get method => text().check(method.isIn(['drawer', 'manual']))();
  // ignore: recursive_getters
  TextColumn get status => text().check(status.isIn(['owed', 'done']))(); // owed = still to send
  TextColumn get ref => text().nullable()(); // Pix E2E, tx hash, ...: how the manual return can be traced
  DateTimeColumn get doneAt => dateTime().nullable()();
}

/// v12. A lot of a product that tracks expiry: what came in under one code, and until when it is good. Its balance is the
/// sum of the stock moves that carry its id; stock not in any lot (older stock, counts) stays outside.
class StockLots extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  TextColumn get lotCode => text()();
  DateTimeColumn get expiresOn => dateTime().nullable()(); // a local date; NULL = no expiry
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  @override
  List<Set<Column>> get uniqueKeys => [
    {productId, lotCode},
  ];
}

/// v14. Reports waiting to be e-mailed (plan section 15, B2). The till writes the row first and sends later: closing a shift
/// never waits for the network, a failed send stays here and is retried, and `outboxId` is the idempotency key the
/// relay uses so a retry after a lost reply is never mailed twice.
class MailOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get outboxId => text().unique()();
  TextColumn get kind => text()(); // shift | extrato
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get csvName => text().nullable()();
  BlobColumn get csv => blob().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get sentAt => dateTime().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  TextColumn get sentTo => text().nullable()(); // the relay's masked recipients, e.g. "d***@loja.example"
  // fingerprint of the relay key the report was queued under: it is only ever sent with that same key (NULL = queued
  // before the relay was configured, adopted by the first key that sends it)
  TextColumn get relayId => text().nullable()();
  TextColumn get state => text()
      .withDefault(const Constant('pending'))
      .check(state.isIn(['pending', 'sent', 'dead']))(); // ignore: recursive_getters
}

/// v11. A box (caixa) of a unit product: its own barcode and [factorMilli] units inside (12 units = 12000).
/// Bought by the box, sold by the unit; scanning the box at the till sells the whole box.
/// v16. The dashboard's change feed: one row per inserted or updated row of the tables in sync_triggers.dart, written by
/// SQLite triggers while `sync.on` is set, and deleted once the relay acknowledged it. Its id is the event's identity.
class EventOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()(); // the table the row belongs to
  TextColumn get payload => text()(); // JSON object of the row (timestamps = unix seconds)
  DateTimeColumn get occurredAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  // dead = the relay refused this one event for good: kept so it can be looked at, never retried
  TextColumn get state => text()
      .withDefault(const Constant('pending'))
      .check(state.isIn(['pending', 'dead']))(); // ignore: recursive_getters
}

/// A DePix that came back (MED): the relay saw a PAID deposit turn refunded/canceled, and this is what the
/// till keeps showing, per collection. NOT a refund: the goods left and the drawer never held this money —
/// the fact lives here, never in the payment status, because a day the operator closed is not rewritten.
/// Keyed by Eulen's qr id: it is what the payment ref carries and what the relay answers about. Each till
/// derives the same markers from the same GetDepixPaidStates answer, so the table never needs syncing.
class DepixReversals extends Table {
  TextColumn get qrId => text()();
  IntColumn get paymentId => integer()();
  IntColumn get saleId => integer()();
  DateTimeColumn get detectedAt => dateTime().withDefault(currentDateAndTime)();
  // the relay's word that raised the marker (refunded | canceled): the tag can say what happened
  TextColumn get word => text()();
  // the relay endpoint and the shop id that relay reported (relay.url + '\n' + identity.shop) whose ledger
  // raised the marker (review HIGH 11-17): markers belong to one shop's ledger at one endpoint, and only that
  // ledger may ever undo one. A key rotation keeps both parts, so rotation is still safe. A till that changes
  // relays keeps the history of the one it leaves — the new relay has nothing to say about that money.
  TextColumn get identity => text()();
  @override
  Set<Column> get primaryKey => {qrId};
}

class ProductPacks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  TextColumn get code => text().unique()(); // never a product code: AppDb.saveProduct and addPack keep the two apart
  // ignore: recursive_getters
  IntColumn get factorMilli => integer().check(factorMilli.isBiggerOrEqualValue(2000))(); // units per box x 1000
  TextColumn get label => text().nullable()();
  IntColumn get costCents =>
      integer().nullable()(); // what a box cost on the last purchase: the unit cost derives from it
}

/// v9. The stock ledger: the ONLY way products.stock_milli changes. Negative stock is allowed (a missed entry) and
/// flagged on screen, never refused at the till.
class StockMoves extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  // ignore: recursive_getters
  IntColumn get qtyMilli => integer().check(qtyMilli.equals(0).not())(); // signed
  // ignore: recursive_getters
  TextColumn get kind => text().check(kind.isIn(['sale', 'purchase', 'adjust', 'loss', 'return', 'count']))();
  TextColumn get ref => text().nullable()(); // sale:<id> for a sale
  DateTimeColumn get at => dateTime().withDefault(currentDateAndTime)();
  TextColumn get note => text().nullable()();
  IntColumn get sessionId => integer().nullable().references(CashSessions, #id)(); // the shift open when it happened
  IntColumn get lotId => integer().nullable().references(StockLots, #id)(); // v12
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

/// One cart line, before it becomes a sale_items row.
/// Code of [AppDb.posProduct]; ':' keeps it out of any barcode or PLU.
const posCode = 'pos:avulsa';

class CartLine {
  CartLine({required this.product, required this.qtyMilli, required this.totalCents, this.fromScale = false});
  final Product product;
  int qtyMilli;
  int totalCents;
  final bool fromScale; // scale lines are never merged: each label is its own weighing
}

enum SettleResult { settled, late, alreadySettled, duplicate }

/// Selling needs an open shift (owner 10-27).
class NoShift implements Exception {
  const NoShift();
  @override
  String toString() => 'caixa fechado: abra o caixa para vender';
}

/// The panel is retiring this till: nothing new starts (see lib/drain.dart).
class Draining implements Exception {
  const Draining();
  @override
  String toString() => 'aparelho em desativação: nenhuma venda nova começa aqui';
}

@DriftDatabase(
  tables: [
    Products,
    Sales,
    SaleItems,
    Payments,
    Settings,
    StableCharges,
    StableTransfers,
    SolOffers,
    Attendants,
    CashSessions,
    CashMoves,
    StockMoves,
    Refunds,
    RefundLines,
    ProductPacks,
    StockLots,
    MailOutbox,
    EventOutbox,
    DepixReversals,
  ],
)
class AppDb extends _$AppDb {
  AppDb([QueryExecutor? e])
    : super(
        e ??
            driftDatabase(
              name: 'pdv',
              native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
            ),
      );

  @override
  int get schemaVersion => 18;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _oneOpenShift();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        for (final c in [payments.status, payments.sats, payments.rateCents, payments.settledAt]) {
          await m.addColumn(payments, c);
        }
      }
      if (from < 3) {
        await m.addColumn(payments, payments.extId);
        final linked = <String>{};
        final legacy =
            await (select(payments)
                  ..where((p) => p.status.equals('settled'))
                  ..orderBy([(p) => OrderingTerm.asc(p.createdAt), (p) => OrderingTerm.asc(p.id)]))
                .get();
        for (final p in legacy) {
          final extId = _legacyExtId(p);
          if (extId == null) continue;
          if (linked.add(extId)) {
            await (update(payments)..where((x) => x.id.equals(p.id))).write(PaymentsCompanion(extId: Value(extId)));
          } else {
            await (update(
              payments,
            )..where((x) => x.id.equals(p.id))).write(const PaymentsCompanion(status: Value('late')));
          }
        }
        await customStatement('CREATE UNIQUE INDEX payments_ext_id_unique ON payments (ext_id)');
      }
      if (from < 4) {
        // created with today's columns (v5 included): the v5 step below is only for a table that already existed
        await m.createTable(stableCharges);
        await m.createTable(stableTransfers);
      } else if (from < 5) {
        for (final c in [stableCharges.network, stableCharges.shop, stableCharges.exchangeSlot]) {
          await m.addColumn(stableCharges, c);
        }
      }
      if (from < 5) await m.createTable(solOffers);
      if (from < 6) {
        // idempotent: a build that already carries the column (another branch's v6) must not fail here
        final cols = await customSelect('PRAGMA table_info(products)').get();
        if (!cols.any((r) => r.read<String>('name') == 'image_path')) await m.addColumn(products, products.imagePath);
      }
      if (from < 7) {
        await m.createTable(attendants);
        await m.createTable(cashSessions);
        await m.createTable(cashMoves);
        await m.addColumn(sales, sales.sessionId);
        await m.addColumn(payments, payments.sessionId);
        await _oneOpenShift();
      }
      if (from < 8) await m.addColumn(saleItems, saleItems.unitCostCents);
      if (from < 9) {
        await m.addColumn(products, products.minStockMilli);
        await m.createTable(stockMoves);
        // the ledger starts from what is on the shelf: one opening move per product that has stock
        await customStatement(
          "INSERT INTO stock_moves (product_id, qty_milli, kind, note, at) SELECT id, stock_milli, 'adjust', "
          "'saldo inicial (migração)', CAST(strftime('%s', 'now') AS INTEGER) FROM products WHERE stock_milli != 0",
        );
      }
      if (from < 10) {
        await m.createTable(refunds);
        await m.createTable(refundLines);
        // SQLite cannot change a CHECK in place: rebuild cash_moves so `refund` is an allowed kind
        await m.alterTable(TableMigration(cashMoves));
      }
      if (from < 11) await m.createTable(productPacks);
      if (from < 12) {
        // idempotent: a table created by an earlier step of this same upgrade already has today's columns
        Future<bool> has(String table, String col) async =>
            (await customSelect('PRAGMA table_info($table)').get()).any((r) => r.read<String>('name') == col);
        if (!await has('products', 'track_lots')) await m.addColumn(products, products.trackLots);
        await m.createTable(stockLots);
        if (!await has('stock_moves', 'lot_id')) await m.addColumn(stockMoves, stockMoves.lotId);
      }
      if (from < 14) await m.createTable(mailOutbox);
      if (from < 13) {
        Future<bool> has(String col) async =>
            (await customSelect('PRAGMA table_info(products)').get()).any((r) => r.read<String>('name') == col);
        if (!await has('parent_id')) await m.addColumn(products, products.parentId);
        if (!await has('variant_label')) await m.addColumn(products, products.variantLabel);
        if (!await has('is_group')) await m.addColumn(products, products.isGroup);
      }
      if (from < 15) {
        Future<bool> has(String col) async =>
            (await customSelect('PRAGMA table_info(products)').get()).any((r) => r.read<String>('name') == col);
        if (!await has('tracks_stock')) await m.addColumn(products, products.tracksStock);
        if (!await has('category')) await m.addColumn(products, products.category);
      }
      if (from < 16) await m.createTable(eventOutbox);
      if (from < 17) {
        // The team is edited at the counter, so a removed attendant must not take their shifts' history with them:
        // rebuild cash_sessions without the FK to attendants (the same v10 already rebuilt cash_moves for a CHECK).
        // The name of a closed shift is the one frozen in its snapshot, so the ledger reads the same after a removal;
        // an old database that has no cash_sessions at all is simply left as it is.
        // A database without that column (a partial fixture, one caught mid-migration) has no FK to drop.
        final shape = await customSelect('PRAGMA table_info(cash_sessions)').get();
        if (shape.any((r) => r.read<String>('name') == 'attendant_id')) {
          await m.alterTable(TableMigration(cashSessions));
          await _oneOpenShift(); // the sync triggers of the rebuilt table are re-installed by beforeOpen
        }
      }
      if (from < 18) await m.createTable(depixReversals); // markers the next sync derives from the relay's answers
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await installSyncTriggers(this);
    },
  );

  /// The database itself refuses a second open shift, whatever code path tries it.
  Future<void> _oneOpenShift() => customStatement(
    'CREATE UNIQUE INDEX IF NOT EXISTS cash_one_open_shift ON cash_sessions ((1)) WHERE closed_at IS NULL',
  );

  /// The open shift (the unique index guarantees at most one), or null.
  Future<CashSession?> currentShift() => (select(cashSessions)..where((s) => s.closedAt.isNull())).getSingleOrNull();

  /// The hidden product every POS-mode sale line points at: no stock, its line carries the typed amount and description.
  Future<Product> posProduct() => transaction(() async {
    final p = await (select(products)..where((x) => x.code.equals(posCode))).getSingleOrNull();
    if (p != null) {
      if (p.tracksStock || p.isGroup) throw StateError('o código $posCode é reservado e está em outro produto');
      return p;
    }
    return into(products).insertReturning(
      ProductsCompanion.insert(code: posCode, name: 'Venda avulsa', priceCents: 0, tracksStock: const Value(false)),
    );
  });

  Future<Product?> productByCode(String code) =>
      (select(products)..where(
            (p) => p.code.equals(code) & p.code.equals(posCode).not() & p.active.equals(true) & p.isGroup.equals(false),
          ))
          .getSingleOrNull();

  Stream<List<Product>> watchProducts(String query) {
    final q = select(products)
      ..where((p) => p.code.equals(posCode).not()) // the POS mode's line, never a product to list or count
      ..orderBy([(p) => OrderingTerm.asc(p.name)]);
    if (query.isNotEmpty) q.where((p) => p.name.like('%$query%') | p.code.like('%$query%'));
    return q.watch();
  }

  /// Insert (id absent) or update. Throws on a duplicate code. A stock quantity in [p] is not written to the product:
  /// it becomes an `adjust` move for the difference (the opening stock on insert).
  Future<Product> saveProduct(ProductsCompanion p) => transaction(() async {
    final stock = p.stockMilli;
    final body = p.copyWith(stockMilli: const Value.absent());
    if (p.code.present && p.code.value == posCode) throw StateError('UNIQUE: o código $posCode é reservado');
    if (p.code.present &&
        (await customSelect(
          'SELECT 1 FROM product_packs WHERE code = ?',
          variables: [Variable(p.code.value)],
        ).get()).isNotEmpty) {
      throw StateError('UNIQUE: o código ${p.code.value} já é de uma caixa');
    }
    int id, before = 0;
    if (p.id.present) {
      id = p.id.value;
      before = (await (select(products)..where((x) => x.id.equals(id))).getSingle()).stockMilli;
      await (update(products)..where((x) => x.id.equals(id))).write(body);
    } else {
      id = (await into(products).insertReturning(body)).id;
    }
    if (stock.present && stock.value != before) {
      await applyStock(
        id,
        stock.value - before,
        'adjust',
        note: p.id.present ? 'ajuste no cadastro' : 'estoque inicial',
      );
    }
    return (select(products)..where((x) => x.id.equals(id))).getSingle();
  });

  /// The only writer of products.stock_milli: moves it by [qtyMilli] (signed) and logs why, atomically. A product that
  /// does not track stock has no ledger: its sales, counts and purchases move nothing. [reversing] is a refund undoing
  /// moves already in the ledger: it goes through whatever the flag says now, so the books always balance.
  Future<void> applyStock(
    int productId,
    int qtyMilli,
    String kind, {
    String? ref,
    String? note,
    int? lotId,
    bool reversing = false,
  }) => transaction(() async {
    if (qtyMilli == 0) return;
    final tracked =
        await (selectOnly(products)
              ..addColumns([products.tracksStock])
              ..where(products.id.equals(productId)))
            .map((r) => r.read(products.tracksStock))
            .getSingle();
    if (tracked == false && !reversing) return;
    await customUpdate(
      'UPDATE products SET stock_milli = stock_milli + ? WHERE id = ?',
      variables: [Variable(qtyMilli), Variable(productId)],
      updates: {products},
    );
    await into(stockMoves).insert(
      StockMovesCompanion.insert(
        productId: productId,
        qtyMilli: qtyMilli,
        kind: kind,
        ref: Value(ref),
        note: Value(note),
        sessionId: Value((await currentShift())?.id),
        lotId: Value(lotId),
      ),
    );
  });

  Future<String> setting(String key, String fallback) async =>
      (await (select(settings)..where((s) => s.key.equals(key))).getSingleOrNull())?.value ?? fallback;

  /// The settings screen and the first-run wizard write through here; secrets never go in (see secret_store.dart).
  Future<void> setSetting(String key, String value) =>
      into(settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  Future<void> deleteSetting(String key) => (delete(settings)..where((s) => s.key.equals(key))).go();

  /// A sale enters the DB at its first payment: status 'open' + items, nothing moved yet. It belongs to the open
  /// shift; without one nothing is sold ([NoShift]).
  Future<int> openSale(List<CartLine> lines) {
    if (lines.isEmpty) throw ArgumentError('venda vazia');
    return transaction(() async {
      await guardNotDraining();
      if (await currentShift() == null) throw const NoShift();
      final saleId = await into(sales)
          .insert(SalesCompanion.insert(status: 'open', totalCents: lines.fold(0, (s, l) => s + l.totalCents)));
      for (final l in lines) {
        await into(saleItems).insert(
          SaleItemsCompanion.insert(
            saleId: saleId,
            productId: l.product.id,
            name: l.product.name,
            qtyMilli: l.qtyMilli,
            unitPriceCents: l.product.priceCents,
            unitCostCents: Value(l.product.costCents),
            totalCents: l.totalCents,
          ),
        );
      }
      return saleId;
    });
  }

  Future<Sale> sale(int id) => (select(sales)..where((s) => s.id.equals(id))).getSingle();

  /// The last [n] closed sales with their settled rails in payment order: the desktop till's "Últimas vendas".
  Stream<List<(Sale, List<String>)>> watchRecentSales([int n = 5]) =>
      (select(sales)
            ..where((s) => s.status.isIn(['committed', 'refunded']))
            ..orderBy([(s) => OrderingTerm.desc(s.id)])
            ..limit(n))
          .watch()
          .asyncMap((list) async {
            final pays = list.isEmpty
                ? const <Payment>[]
                : await (select(payments)
                        ..where((p) => p.saleId.isIn([for (final s in list) s.id]) & p.status.equals('settled'))
                        ..orderBy([(p) => OrderingTerm.asc(p.id)]))
                      .get();
            return [
              for (final s in list)
                (
                  s,
                  [
                    for (final r in {
                      for (final p in pays)
                        if (p.saleId == s.id) p.rail,
                    })
                      r,
                  ],
                ),
            ];
          });

  /// Receipt lines with the product's unit (the item row keeps only qty).
  Future<List<(SaleItem, String)>> saleLines(int saleId) async => [
    for (final r in await (select(saleItems).join([
      innerJoin(products, products.id.equalsExp(saleItems.productId)),
    ])..where(saleItems.saleId.equals(saleId))).get())
      (r.readTable(saleItems), r.readTable(products).unit),
  ];

  Stream<List<Payment>> watchPayments(int saleId) =>
      (select(payments)
            ..where((p) => p.saleId.equals(saleId))
            ..orderBy([(p) => OrderingTerm.asc(p.id)]))
          .watch();

  /// Sum of applied amounts (amount - change) of the sale's payments in [statuses].
  Future<int> appliedCents(int saleId, List<String> statuses) async {
    final rows = await (select(payments)..where((p) => p.saleId.equals(saleId) & p.status.isIn(statuses))).get();
    return rows.where((p) => p.status != 'late').fold<int>(0, (s, p) => s + p.amountCents - p.changeCents);
  }

  /// Records a payment. Refuses to apply more than what is still open, counting pending
  /// payments too, so a Lightning invoice on screen cannot be paid twice over by another rail.
  Future<int> addPayment(PaymentsCompanion p) async {
    final applied = p.amountCents.value - (p.changeCents.present ? p.changeCents.value : 0);
    if (applied <= 0) throw ArgumentError('valor inválido');
    return transaction(() async {
      final s = await sale(p.saleId.value);
      if (s.status != 'open') throw StateError('venda ${s.id} não está aberta');
      final open = s.totalCents - await appliedCents(s.id, ['settled', 'pending']);
      if (applied > open) throw ArgumentError('valor maior que o restante (${open}c)');
      final settled = !p.status.present || p.status.value == 'settled';
      final shift = await currentShift();
      if (p.rail.value == 'cash' && shift == null) throw const NoShift(); // cash goes into a drawer: a shift owns it
      return into(payments).insert(
        p.copyWith(
          settledAt: settled ? Value(DateTime.now()) : const Value.absent(),
          sessionId: settled ? Value(shift?.id) : const Value.absent(),
        ),
      );
    });
  }

  /// Atomically claims the provider id and applies its confirmation. Provider money revives an expired
  /// payment only while it still fits in an open sale; otherwise it is recorded as late, outside the sale.
  /// [amountCents]/[changeCents] replace the row's amounts (a stablecoin charge paid short or over).
  Future<SettleResult> settlePayment(
    int id, {
    String? rail,
    String? ref,
    String? extId,
    int? amountCents,
    int? changeCents,
  }) => transaction(() async {
    var p = await (select(payments)..where((p) => p.id.equals(id))).getSingle();
    if (p.status == 'settled' || p.status == 'late') {
      return p.extId == extId ? SettleResult.alreadySettled : SettleResult.duplicate;
    }
    if (extId != null && p.extId != extId) {
      if (p.extId != null) return SettleResult.duplicate;
      await customUpdate(
        'UPDATE OR IGNORE payments SET ext_id = ? WHERE id = ? AND ext_id IS NULL',
        variables: [Variable(extId), Variable(id)],
        updates: {payments},
      );
      p = await (select(payments)..where((p) => p.id.equals(id))).getSingle();
      if (p.extId != extId) return SettleResult.duplicate;
    }
    if (p.status != 'pending' && p.status != 'expired') return SettleResult.duplicate;
    var result = SettleResult.settled;
    final amount = amountCents ?? p.amountCents, change = changeCents ?? p.changeCents;
    if (p.status == 'expired') {
      final s = await sale(p.saleId);
      final applied = amount - change;
      if (s.status != 'open' || await appliedCents(s.id, ['settled', 'pending']) + applied > s.totalCents) {
        result = SettleResult.late;
      }
    }
    await (update(payments)..where((x) => x.id.equals(id))).write(
      PaymentsCompanion(
        status: Value(result.name),
        settledAt: Value(DateTime.now()),
        sessionId: Value((await currentShift())?.id),
        amountCents: Value(amount),
        changeCents: Value(change),
        rail: rail == null ? const Value.absent() : Value(rail),
        ref: ref == null ? const Value.absent() : Value(ref),
      ),
    );
    return result;
  });

  Future<void> expirePayment(int id) => (update(payments)..where((p) => p.id.equals(id) & p.status.equals('pending')))
      .write(const PaymentsCompanion(status: Value('expired')));

  /// Payments waiting for a remote rail to confirm (Lightning invoice, provider Pix charge).
  Future<List<Payment>> pending(String rail) =>
      (select(payments)..where((p) => p.rail.equals(rail) & p.status.equals('pending'))).get();

  Future<List<Payment>> recentlyExpired(String rail, {required Duration since}) =>
      (select(payments)..where(
            (p) =>
                p.rail.equals(rail) &
                p.status.equals('expired') &
                p.createdAt.isBiggerOrEqualValue(DateTime.now().subtract(since)),
          ))
          .get();

  Future<List<Payment>> latePayments() =>
      (select(payments)
            ..where((p) => p.status.equals('late'))
            ..orderBy([(p) => OrderingTerm.asc(p.id)]))
          .get();

  /// Provider ids already claimed on a row, used to skip Mercado Pago matches already accounted for.
  Future<Set<String>> mpLinkedIds() async => {
    for (final p in await (select(payments)..where((p) => p.extId.isNotNull())).get()) p.extId!,
  };

  /// Open sales that already hold settled money: must be finished, never forgotten.
  Future<List<Sale>> openSalesWithMoney() async {
    final open = await (select(sales)..where((s) => s.status.equals('open'))).get();
    return [
      for (final s in open)
        if (await appliedCents(s.id, ['settled']) > 0) s,
    ];
  }

  /// Abandon an open sale that holds no money (e.g. its only Lightning invoice expired).
  Future<void> cancelOpenSale(int saleId) => transaction(() async {
    if (await appliedCents(saleId, ['settled', 'pending']) > 0) throw StateError('venda $saleId tem pagamento');
    await (update(sales)..where((x) => x.id.equals(saleId) & x.status.equals('open'))).write(
      SalesCompanion(status: const Value('canceled'), sessionId: Value((await currentShift())?.id)),
    );
  });

  /// Settled payments cover the total exactly -> committed, stock moved, in ONE transaction.
  Future<void> commitSale(int saleId) => transaction(() async {
    final s = await sale(saleId);
    if (s.status != 'open') throw StateError('venda $saleId não está aberta');
    final paid = await appliedCents(saleId, ['settled']);
    if (paid != s.totalCents) throw StateError('pago ${paid}c de ${s.totalCents}c');
    for (final i in await (select(saleItems)..where((i) => i.saleId.equals(saleId))).get()) {
      await sellStock(i.productId, i.qtyMilli, 'sale:$saleId', now: DateTime.now());
    }
    final now = DateTime.now();
    await (update(sales)..where((x) => x.id.equals(saleId))).write(
      SalesCompanion(
        status: const Value('committed'),
        paidAt: Value(now),
        committedAt: Value(now),
        sessionId: Value((await currentShift())?.id),
      ),
    );
  });
}

extension StableLedger on AppDb {
  /// The `stable` payment and its checked charge in ONE transaction, before any QR exists.
  Future<int> addStablePayment(PaymentsCompanion p, StableChargesCompanion c) => transaction(() async {
    final id = await addPayment(p);
    await into(stableCharges).insert(c.copyWith(paymentId: Value(id)));
    return id;
  });

  Future<StableCharge?> stableCharge(String chargeId) =>
      (select(stableCharges)..where((c) => c.chargeId.equals(chargeId.toLowerCase()))).getSingleOrNull();

  Future<StableCharge?> stableChargeOf(int paymentId) =>
      (select(stableCharges)..where((c) => c.paymentId.equals(paymentId))).getSingleOrNull();

  Stream<StableCharge?> watchStableCharge(int paymentId) =>
      (select(stableCharges)..where((c) => c.paymentId.equals(paymentId))).watchSingleOrNull();

  Future<bool> hasStableTransfer(String txLog) async =>
      await (select(stableTransfers)..where((t) => t.txLog.equals(txLog))).getSingleOrNull() != null;

  /// Whether [chargeId] already holds the credit of transfer [instruction] of Solana transaction [sig]: keyed `sol:<sig>:<instruction>`
  /// (so a transaction paying two charges of this till, or one charge twice, credits each transfer), while the older per-signature
  /// `sol:<sig>` counts for the whole transaction and any charge, as it always did.
  Future<bool> solanaSettled(String chargeId, String sig, String instruction) async {
    if (await hasStableTransfer('sol:$sig')) return true;
    return hasStableTransfer('sol:$sig:$instruction');
  }

  /// Whether any transfer of Solana transaction [sig] was credited (an offer the operator confirmed is settled for good then).
  Future<bool> solanaSignatureCredited(String sig) async =>
      await hasStableTransfer('sol:$sig') ||
      (await (select(stableTransfers)..where((t) => t.txLog.like('sol:$sig:%'))).get()).isNotEmpty;

  Stream<BigInt> watchStableGross(String chargeId) =>
      (select(stableTransfers)..where((t) => t.chargeId.equals(chargeId) & t.late.equals(false))).watch().map(
        (ts) => ts.fold(BigInt.zero, (s, t) => s + BigInt.parse(t.units)),
      );

  Future<BigInt> _stableGross(String chargeId) async => [
    for (final t in await (select(
      stableTransfers,
    )..where((t) => t.chargeId.equals(chargeId) & t.late.equals(false))).get())
      BigInt.parse(t.units),
  ].fold<BigInt>(BigInt.zero, (s, u) => s + u);

  /// Charges the relay may still report a transfer for: every pending one, whatever its age (a payment made
  /// while the till was off is replayed by the relay), and every other one until 24 h after its expiry (the
  /// relay's late window). No cap: the feed opens one Watch stream per 50.
  /// Polygon only: Solana charges are never on the relay's Watch ([openSolanaCharges]).
  Stream<List<String>> watchStableIds() =>
      (select(stableCharges).join([innerJoin(payments, payments.id.equalsExp(stableCharges.paymentId))])
            ..where(stableCharges.network.equals('polygon'))
            ..orderBy([OrderingTerm.asc(stableCharges.chargeId)]))
          .watch()
          .map((rows) {
            final late = DateTime.now().subtract(const Duration(hours: 24));
            return [
              for (final r in rows)
                if (r.readTable(payments).status == 'pending' || r.readTable(stableCharges).expiresAt.isAfter(late))
                  r.readTable(stableCharges).chargeId,
            ];
          });

  /// Charges settled before [cutoff] and still inside the relay's late window (to check that they were flushed).
  Future<List<StableCharge>> settledStableSince(DateTime cutoff) async => [
    for (final r
        in await (select(stableCharges).join([innerJoin(payments, payments.id.equalsExp(stableCharges.paymentId))])
              ..where(
                stableCharges.network.equals('polygon') &
                    payments.status.equals('settled') &
                    payments.settledAt.isSmallerThanValue(cutoff) &
                    stableCharges.expiresAt.isBiggerThanValue(DateTime.now().subtract(const Duration(hours: 24))),
              ))
            .get())
      r.readTable(stableCharges),
  ];

  /// Solana charges the till may still be paid on: every pending one and every other one until 24 h after its
  /// expiry (a late payment becomes a late notice), as for Polygon.
  /// ... and every charge with an exchange deposit still waiting for the operator or for its claim, whatever its age.
  Future<List<StableCharge>> openSolanaCharges() async {
    final late = DateTime.now().subtract(const Duration(hours: 24));
    final withOffers = {
      for (final o in await (select(solOffers)..where((o) => o.state.isIn(['offered', 'confirmed']))).get()) o.chargeId,
    };
    return [
      for (final r in await (select(stableCharges).join([
        innerJoin(payments, payments.id.equalsExp(stableCharges.paymentId)),
      ])..where(stableCharges.network.equals('solana'))).get())
        if (r.readTable(payments).status == 'pending' ||
            r.readTable(stableCharges).expiresAt.isAfter(late) ||
            withOffers.contains(r.readTable(stableCharges).chargeId))
          r.readTable(stableCharges),
    ];
  }

  /// Signatures of [chargeId]'s exchange deposits still undecided or confirmed but not credited yet.
  /// ponytail: a deposit stops being rescanned once ANY of its transfers is credited. A later transfer of the same transaction whose
  /// claim failed transiently is found again through the shop's token account while the charge is pending, and the relay refuses an
  /// exchange transfer once the charge is paid in full; per-instruction terminal states if a real case ever shows up.
  Future<List<String>> openOfferSignatures(String chargeId) async => [
    for (final o in await (select(
      solOffers,
    )..where((o) => o.chargeId.equals(chargeId) & o.state.isIn(['offered', 'confirmed']))).get())
      if (!await solanaSignatureCredited(o.signature)) o.signature,
  ];

  /// Every undecided exchange deposit of the till (the home screen shows them until answered).
  Stream<List<SolOffer>> watchOpenOffers() => (select(solOffers)..where((o) => o.state.equals('offered'))).watch();

  Future<String?> paymentStatus(int paymentId) async =>
      (await (select(payments)..where((x) => x.id.equals(paymentId))).getSingleOrNull())?.status;

  Future<String?> solOfferState(String signature, String chargeId) async => (await (select(
    solOffers,
  )..where((o) => o.signature.equals(signature) & o.chargeId.equals(chargeId))).getSingleOrNull())?.state;

  Future<void> offerSolana(String signature, String chargeId, BigInt units, DateTime minedAt) => into(solOffers).insert(
    SolOffersCompanion.insert(signature: signature, chargeId: chargeId, units: units.toString(), minedAt: minedAt),
    mode: InsertMode.insertOrIgnore,
  );

  /// The operator's answer to an exchange deposit: only an `offered` one changes (a decision is final).
  Future<void> decideSolOffer(String signature, String chargeId, {required bool confirmed}) =>
      (update(solOffers)
            ..where((o) => o.signature.equals(signature) & o.chargeId.equals(chargeId) & o.state.equals('offered')))
          .write(SolOffersCompanion(state: Value(confirmed ? 'confirmed' : 'rejected')));

  /// Exchange deposits of a payment waiting for the operator.
  Stream<List<SolOffer>> watchSolOffers(int paymentId) =>
      (select(solOffers).join([innerJoin(stableCharges, stableCharges.chargeId.equalsExp(solOffers.chargeId))])
            ..where(stableCharges.paymentId.equals(paymentId) & solOffers.state.equals('offered')))
          .watch()
          .map((rows) => [for (final r in rows) r.readTable(solOffers)]);

  /// Every Solana Pay reference this till ever issued: a transfer naming one belongs to that charge only.
  Future<Set<String>> solanaReferences() async => {
    for (final c in await (select(stableCharges)..where((c) => c.network.equals('solana'))).get()) c.payAddress,
  };

  /// "Pagando de uma corretora?" on a pending Solana charge: from [slot] (the agreed finalized slot + 1, read
  /// now) an unreferenced transfer of its coin to the shop counts for it. Refused (returns false) while another
  /// pending charge of the same coin is in exchange mode: the open one has to be paid or closed first.
  Future<bool> setSolanaExchange(int paymentId, int slot) => transaction(() async {
    final c = await stableChargeOf(paymentId);
    final p = await (select(payments)..where((x) => x.id.equals(paymentId))).getSingleOrNull();
    if (c == null || p == null || c.network != 'solana' || p.status != 'pending') return false;
    if (c.exchangeSlot != null) return true;
    final open =
        await (select(stableCharges).join([innerJoin(payments, payments.id.equalsExp(stableCharges.paymentId))])..where(
              stableCharges.network.equals('solana') &
                  stableCharges.tokenContract.equals(c.tokenContract) &
                  stableCharges.exchangeSlot.isNotNull() &
                  payments.status.equals('pending'),
            ))
            .get();
    if (open.isNotEmpty) return false;
    await (update(
      stableCharges,
    )..where((x) => x.paymentId.equals(paymentId))).write(StableChargesCompanion(exchangeSlot: Value(slot)));
    return true;
  });

  /// USDT/USDC payments that reached the till's own ledger (settled or late), to surface their sale at once.
  Stream<List<Payment>> watchStableOutcomes() =>
      (select(payments)..where((p) => p.rail.equals('stable') & p.status.isIn(['settled', 'late']))).watch();

  Future<void> noteStable(String chargeId, String? note) => (update(
    stableCharges,
  )..where((c) => c.chargeId.equals(chargeId))).write(StableChargesCompanion(note: Value(note)));

  /// Credits a transfer the till verified on chain ITSELF (verifyEventOnAll), once per tx:log, then applies the
  /// charge's gross: pending + gross >= total settles; money after the charge closed becomes a late notice.
  /// A transfer mined before the charge's start block is refused (false) and noted, never credited.
  /// [minedAt] = the block's time as every node sees it: a transfer mined after the charge expired never settles or
  /// revives it at the old quote; it is recorded once and shown as a late notice for the operator to handle.
  Future<bool> creditStable(String chargeId, String txLog, BigInt units, int block, DateTime minedAt) =>
      transaction(() async {
        if (units <= BigInt.zero || await hasStableTransfer(txLog)) return false;
        final c = await stableCharge(chargeId);
        if (c == null) throw StateError('cobrança $chargeId desconhecida');
        if (block < c.startBlock) {
          await noteStable(
            c.chargeId,
            'transferência anterior à cobrança recusada (bloco $block): não conta para a venda',
          );
          return false;
        }
        final late = minedAt.isAfter(c.expiresAt);
        await into(stableTransfers).insert(
          StableTransfersCompanion.insert(
            txLog: txLog,
            chargeId: c.chargeId,
            units: units.toString(),
            blockNumber: block,
            late: Value(late),
          ),
        );
        if (late) {
          final p = await (select(payments)..where((x) => x.id.equals(c.paymentId))).getSingle();
          await _lateNotice(p.saleId, c, units);
          return true;
        }
        await _applyStable(c, closing: false);
        return true;
      });

  /// Money for [c] outside the sale (after it closed, or after it expired): a `late` row the operator sees.
  Future<void> _lateNotice(int saleId, StableCharge c, BigInt units) async {
    final cents = centsFor(units, c.rateE6);
    if (cents <= 0) return;
    await into(payments).insert(
      PaymentsCompanion.insert(
        saleId: saleId,
        rail: 'stable',
        amountCents: cents,
        status: const Value('late'),
        ref: Value('fwd:${c.chargeId}:late'),
        settledAt: Value(DateTime.now()),
        sessionId: Value((await currentShift())?.id),
      ),
    );
  }

  /// The operator's "Encerrar cobrança": the charge expires at [now] and the sale is released at once. What the till
  /// already credited settles its net now (or the payment expires if nothing counts), so only the genuinely unpaid
  /// rest is free for another method; an `expired` payment still settles on a transfer mined before [now] that is
  /// verified later, or turns it into a late notice if the sale was covered meanwhile. The till's own scan of the
  /// finalized chain stays owed ([closingKey], run by [closeExpiredStable]) whatever the payment's status becomes.
  /// Anything mined after [now] is a late notice. Never moves an expiry later. A Solana exchange charge (its deposits
  /// are found only while pending) is not released: it only expires now and the gated close does the rest.
  Future<void> requestCloseStable(int paymentId, DateTime now) => transaction(() async {
    final c = await stableChargeOf(paymentId);
    final p = await (select(payments)..where((x) => x.id.equals(paymentId))).getSingleOrNull();
    if (c == null || p == null || p.status != 'pending' || !now.isBefore(c.expiresAt)) return;
    await (update(
      stableCharges,
    )..where((x) => x.paymentId.equals(paymentId))).write(StableChargesCompanion(expiresAt: Value(now)));
    // a Solana exchange charge is scanned on the shop's token account only while pending: it keeps the gated close
    if (c.exchangeSlot != null) return;
    await setSetting('$closingKey${c.chargeId}', '1');
    await _applyStable(c, closing: true);
  });

  /// Ends a pending charge now ([closeExpiredStable] after its gate): a partial payment settles its net.
  Future<void> closeStable(int paymentId) => transaction(() async {
    final c = await stableChargeOf(paymentId);
    if (c != null) await _applyStable(c, closing: true);
  });

  /// Pending charges past their expiry plus [grace] (a transfer sent just before expiry finalizes after it),
  /// only once [ready] says the till itself found and handled every transfer to the charge up to a finalized block
  /// past its expiry (StableFeed.scanBeforeClose): never closed as unpaid on the relay's word or silence.
  Future<void> closeExpiredStable(
    DateTime now, {
    required Future<bool> Function(StableCharge charge) ready,
    Duration grace = const Duration(minutes: 3),
  }) async {
    final due =
        await (select(stableCharges).join([innerJoin(payments, payments.id.equalsExp(stableCharges.paymentId))])..where(
              payments.status.equals('pending') & stableCharges.expiresAt.isSmallerThanValue(now.subtract(grace)),
            ))
            .get();
    for (final r in due) {
      final c = r.readTable(stableCharges);
      if (await ready(c)) await closeStable(c.paymentId);
    }
    // charges the operator ended: the payment is already released, the scan is still owed (kept until it completes)
    for (final m in await (select(settings)..where((x) => x.key.like('$closingKey%'))).get()) {
      final c = await stableCharge(m.key.substring(closingKey.length));
      if (c == null) {
        await deleteSetting(m.key);
      } else if (c.expiresAt.isBefore(now.subtract(grace)) && await ready(c)) {
        await closeStable(c.paymentId);
        await deleteSetting(m.key);
      }
    }
  }

  /// Owner rules (slice 5): gross >= total -> settled, the excess as BRL change; closing with fee <= gross < total
  /// -> settled PARTIAL at the shop's net (gross - fee), the rest goes to another rail; below the fee -> expired,
  /// nothing is flushed. Money after a final state -> a `late` notice row, outside the sale's total.
  Future<void> _applyStable(StableCharge c, {required bool closing}) async {
    final p = await (select(payments)..where((x) => x.id.equals(c.paymentId))).getSingle();
    final gross = await _stableGross(c.chargeId);
    final total = BigInt.parse(c.totalUnits), fee = BigInt.parse(c.feeUnits);
    Future<void> credited() => (update(stableCharges)..where((x) => x.chargeId.equals(c.chargeId))).write(
      StableChargesCompanion(creditedUnits: Value(gross.toString())),
    );
    if (p.status == 'settled' || p.status == 'late') {
      final extra = gross - BigInt.parse(c.creditedUnits);
      if (extra <= BigInt.zero) return;
      await credited();
      await _lateNotice(p.saleId, c, extra);
      return;
    }
    int amount, change = 0;
    if (gross >= total) {
      change = centsFor(gross - total, c.rateE6);
      amount = p.amountCents + change;
    } else if ((closing || p.status == 'expired') && gross >= fee && centsFor(gross - fee, c.rateE6) > 0) {
      final net = centsFor(gross - fee, c.rateE6);
      amount = net < p.amountCents ? net : p.amountCents;
    } else {
      if (closing && p.status == 'pending') {
        await expirePayment(p.id);
        if (gross > BigInt.zero) {
          await noteStable(c.chargeId, 'recebido abaixo da taxa de rede: não repassado à loja até completar a taxa');
        }
      }
      return;
    }
    final r = await settlePayment(p.id, extId: 'fwd:${c.chargeId}', amountCents: amount, changeCents: change);
    if (r == SettleResult.settled || r == SettleResult.late) await credited();
  }
}

/// Settings key prefix (+ charge id) of a charge the operator ended whose closing scan is still owed.
const closingKey = 'stable.closing:';

String? _legacyExtId(Payment p) {
  final ref = p.ref;
  if (ref == null) return null;
  if (p.rail == 'ln') return ref;
  if (ref.startsWith('mp:')) return ref.substring(3);
  if (ref.startsWith('mpcard:') || ref.startsWith('mptap:')) {
    final id = ref.split(':').last;
    return id.isEmpty ? null : id;
  }
  return null;
}

/// Caixa por turno (plan section 15, slice A). A shift is required to sell; money is attributed to the shift OPEN when
/// it arrived (payments.session_id); closing never waits for a rail, it parks what is still unresolved.
extension CashLedger on AppDb {
  Stream<CashSession?> watchShift() => (select(cashSessions)..where((s) => s.closedAt.isNull())).watchSingleOrNull();

  Stream<List<Attendant>> watchAttendants() => (select(attendants)..orderBy([(a) => OrderingTerm.asc(a.name)])).watch();

  Future<List<Attendant>> activeAttendants() =>
      (select(attendants)
            ..where((a) => a.active.equals(true))
            ..orderBy([(a) => OrderingTerm.asc(a.name)]))
          .get();

  Future<int> addAttendant(String name) async {
    final n = name.trim();
    if (n.isEmpty) throw ArgumentError('informe o nome');
    final clash = await customSelect(
      'SELECT 1 FROM attendants WHERE lower(name) = lower(?)',
      variables: [Variable(n)],
    ).get();
    if (clash.isNotEmpty) throw ArgumentError('já existe "$n"');
    return into(attendants).insert(AttendantsCompanion.insert(name: n));
  }

  Future<void> setAttendantActive(int id, bool active) =>
      (update(attendants)..where((a) => a.id.equals(id))).write(AttendantsCompanion(active: Value(active)));

  /// Takes a person out of the team (owner 11-13: someone who left must be removable). Who worked here stays in the
  /// ledger: closed shifts keep the id and the frozen snapshot carries the name. An attendant whose shift is OPEN is
  /// not removed - their money is in the drawer right now; close the shift first.
  Future<void> deleteAttendant(int id) => transaction(() async {
    final working = await (select(cashSessions)..where((s) => s.attendantId.equals(id) & s.closedAt.isNull())).get();
    if (working.isNotEmpty) throw StateError('este atendente está em turno: feche o caixa antes de remover');
    await (delete(attendants)..where((a) => a.id.equals(id))).go();
  });

  /// Who a shift belongs to. After a removal the name comes from the report frozen at closing, so history and printed
  /// reports read exactly as before; only a shift that never closed and lost its attendant (not reachable through the
  /// UI) would show the placeholder.
  Future<String> attendantName(CashSession s) async {
    final a = await (select(attendants)..where((x) => x.id.equals(s.attendantId))).getSingleOrNull();
    if (a != null) return a.name;
    final snap = s.snapshot;
    if (snap != null) return ShiftSummary.fromJson(snap).attendant;
    return '(removido)';
  }

  /// Cash counted when the last shift closed: the suggested float of the next one.
  Future<int> lastCountedCash() async {
    final r =
        await (select(cashSessions)
              ..where((s) => s.closedAt.isNotNull())
              ..orderBy([(s) => OrderingTerm.desc(s.id)])
              ..limit(1))
            .getSingleOrNull();
    return r?.countedCashCents ?? 0;
  }

  Future<List<CashSession>> recentShifts([int n = 30]) =>
      (select(cashSessions)
            ..orderBy([(s) => OrderingTerm.desc(s.id)])
            ..limit(n))
          .get();

  /// A POS-only till has no caixa UI (owner 11-13): the day belongs to a system shift, opened by the first sale and
  /// never closed at the counter. The owner controls the money from outside, by date, in the statement - which never
  /// depends on a shift. If the operator removed the system attendant from the team, the next sale brings it back.
  Future<void> ensurePosShift() async {
    if (await currentShift() != null) return;
    const name = 'PDV';
    final rows = await customSelect(
      'SELECT id, active FROM attendants WHERE lower(name) = lower(?)',
      variables: [const Variable(name)],
    ).get();
    final id = rows.isEmpty ? await addAttendant(name) : rows.single.read<int>('id');
    if (rows.isNotEmpty && !rows.single.read<bool>('active')) await setAttendantActive(id, true);
    await openShift(id, 0);
  }

  /// Opens a shift for [attendantId] with [floatCents] in the drawer. Money that arrived while no shift was open (a
  /// Pix confirming overnight) since the last one closed is credited to this shift, so nothing goes unreported.
  /// Payments of a sale left open by a pre-shift version stay outside: the drawer was counted when this shift opened.
  Future<int> openShift(int attendantId, int floatCents) => transaction(() async {
    if (floatCents < 0) throw ArgumentError('fundo de caixa inválido');
    await guardNotDraining();
    if (await currentShift() != null) throw StateError('já existe um caixa aberto');
    final a = await (select(attendants)..where((x) => x.id.equals(attendantId))).getSingleOrNull();
    if (a == null || !a.active) throw StateError('atendente inválido');
    final id = await into(cashSessions)
        .insert(CashSessionsCompanion.insert(attendantId: attendantId, floatCents: floatCents));
    await customUpdate(
      "UPDATE payments SET session_id = ? WHERE session_id IS NULL AND status IN ('settled', 'late') "
      'AND settled_at >= (SELECT MAX(closed_at) FROM cash_sessions)',
      variables: [Variable(id)],
      updates: {payments},
    );
    return id;
  });

  /// A suprimento (cash in) or sangria (cash out) of the open shift; the reason is mandatory.
  Future<CashMove> addCashMove(String kind, int cents, String reason) => transaction(() async {
    final shift = await currentShift();
    if (shift == null) throw const NoShift();
    final why = reason.trim();
    if (kind != 'suprimento' && kind != 'sangria') throw ArgumentError('tipo inválido: $kind');
    if (cents <= 0) throw ArgumentError('valor inválido');
    if (why.isEmpty) throw ArgumentError('informe o motivo');
    return into(cashMoves)
        .insertReturning(CashMovesCompanion.insert(sessionId: shift.id, kind: kind, amountCents: cents, reason: why));
  });

  Future<ShiftSummary> shiftSummary(int sessionId) async {
    final s = await (select(cashSessions)..where((x) => x.id.equals(sessionId))).getSingle();
    final rails = <String, int>{};
    var late = 0;
    for (final p in await (select(payments)..where((p) => p.sessionId.equals(sessionId))).get()) {
      if (p.status == 'late') late++;
      if (p.status == 'settled') rails[p.rail] = (rails[p.rail] ?? 0) + p.amountCents - p.changeCents;
    }
    Future<int> count(String status) async =>
        (await (select(sales)..where((x) => x.sessionId.equals(sessionId) & x.status.equals(status))).get()).length;
    final parked = <ParkedSale>[];
    for (final o in await (select(sales)..where((x) => x.status.equals('open'))).get()) {
      final settled = await appliedCents(o.id, ['settled']);
      final pending = await appliedCents(o.id, ['pending']);
      if (settled + pending > 0) parked.add((saleId: o.id, settledCents: settled, pendingCents: pending));
    }
    return ShiftSummary(
      attendant: await attendantName(s),
      openedAt: _minute(s.openedAt),
      closedAt: s.closedAt == null ? null : _minute(s.closedAt!),
      floatCents: s.floatCents,
      rails: rails,
      moves: [
        for (final m
            in await (select(cashMoves)
                  ..where((m) => m.sessionId.equals(sessionId))
                  ..orderBy([(m) => OrderingTerm.asc(m.id)]))
                .get())
          (kind: m.kind, cents: m.amountCents, reason: m.reason, at: _minute(m.at, seconds: true)),
      ],
      sales: await count('committed'),
      canceled: await count('canceled'),
      late: late,
      parked: parked,
      countedCents: s.countedCashCents,
      diffReason: s.diffReason,
    );
  }

  /// Closes the open shift [sessionId]. Never blocked by a rail that has not answered: open sales without money are
  /// abandoned, open sales holding settled or pending money stay open ("parked", listed in the report) and are
  /// finished in a later shift. The expected cash is frozen with the report; a difference needs a reason.
  Future<ShiftSummary> closeShift(int sessionId, {required int countedCents, String? diffReason}) =>
      transaction(() async {
        final shift = await currentShift();
        if (shift == null || shift.id != sessionId) throw StateError('o caixa $sessionId não está aberto');
        if (countedCents < 0) throw ArgumentError('valor contado inválido');
        for (final o in await (select(sales)..where((x) => x.status.equals('open'))).get()) {
          if (await appliedCents(o.id, ['settled', 'pending']) == 0) await cancelOpenSale(o.id);
        }
        final live = await shiftSummary(sessionId);
        final why = diffReason?.trim();
        if (countedCents != live.expectedCents && (why == null || why.isEmpty)) {
          throw ArgumentError('informe o motivo da diferença');
        }
        final now = DateTime.now();
        final closed = live.closed(
          at: _minute(now),
          counted: countedCents,
          reason: countedCents == live.expectedCents ? null : why,
        );
        await (update(cashSessions)..where((x) => x.id.equals(sessionId))).write(
          CashSessionsCompanion(
            closedAt: Value(now),
            expectedCashCents: Value(closed.expectedCents),
            countedCashCents: Value(countedCents),
            diffReason: Value(closed.diffReason),
            snapshot: Value(closed.toJson()),
          ),
        );
        return closed;
      });

  /// "Trocar turno": closes [sessionId] and opens the next attendant's shift with the counted cash as its float.
  Future<({ShiftSummary closed, int newShiftId})> changeShift(
    int sessionId, {
    required int countedCents,
    String? diffReason,
    required int newAttendantId,
  }) => transaction(() async {
    final closed = await closeShift(sessionId, countedCents: countedCents, diffReason: diffReason);
    return (closed: closed, newShiftId: await openShift(newAttendantId, countedCents));
  });
}

String _minute(DateTime t, {bool seconds = false}) => '$t'.substring(0, seconds ? 19 : 16);

/// Stock operations of the shop (plan section 15, slice C1).
extension StockLedger on AppDb {
  /// A purchase, loss, return or free adjustment; [qtyMilli] is the signed change (a loss is negative).
  Future<void> moveStock(int productId, int qtyMilli, String kind, {String? note}) async {
    if (kind == 'purchase' && (await (select(products)..where((p) => p.id.equals(productId))).getSingle()).trackLots) {
      throw ArgumentError('produto com lote: a entrada precisa do lote (receiveLot)');
    }
    final ok = switch (kind) {
      'purchase' || 'return' => qtyMilli > 0,
      'loss' => qtyMilli < 0,
      'adjust' => qtyMilli != 0,
      _ => false,
    };
    if (!ok) throw ArgumentError('quantidade $qtyMilli não confere com "$kind"');
    return applyStock(productId, qtyMilli, kind, note: note);
  }

  /// A physical count: sets the stock to [countedMilli], logging the difference. Returns the difference.
  Future<int> countStock(int productId, int countedMilli, {String? note}) => transaction(() async {
    if (countedMilli < 0) throw ArgumentError('contagem negativa');
    final p = await (select(products)..where((x) => x.id.equals(productId))).getSingle();
    final delta = countedMilli - p.stockMilli;
    await applyStock(productId, delta, 'count', note: note);
    return delta;
  });

  Future<List<StockMove>> stockHistory(int productId, {int limit = 20}) =>
      (select(stockMoves)
            ..where((m) => m.productId.equals(productId))
            ..orderBy([(m) => OrderingTerm.desc(m.id)])
            ..limit(limit))
          .get();
}

/// Boxes (plan section 15, slice C2): bought by the box, sold by the unit.
extension PackLedger on AppDb {
  Future<List<ProductPack>> packsOf(int productId) =>
      (select(productPacks)
            ..where((p) => p.productId.equals(productId))
            ..orderBy([(p) => OrderingTerm.asc(p.id)]))
          .get();

  /// The box with this barcode and its (active) product, or null.
  Future<(ProductPack, Product)?> packByCode(String code) async {
    final r = await (select(productPacks).join([
      innerJoin(products, products.id.equalsExp(productPacks.productId)),
    ])..where(productPacks.code.equals(code) & products.active.equals(true))).getSingleOrNull();
    return r == null ? null : (r.readTable(productPacks), r.readTable(products));
  }

  Future<ProductPack> addPack(int productId, String code, int units, {String? label, int? costCents}) =>
      transaction(() async {
        final c = code.trim();
        final p = await (select(products)..where((x) => x.id.equals(productId))).getSingle();
        if (p.unit != 'un') throw ArgumentError('caixa só para produto vendido por unidade');
        if (c.isEmpty) throw ArgumentError('informe o código da caixa');
        if (c == posCode) throw ArgumentError('o código $posCode é reservado');
        if (units < 2) throw ArgumentError('a caixa precisa ter 2 unidades ou mais');
        if (costCents != null && costCents < 0) throw ArgumentError('custo inválido');
        if ((await (select(products)..where((x) => x.code.equals(c))).get()).isNotEmpty) {
          throw StateError('UNIQUE: o código $c já é de um produto');
        }
        return into(productPacks).insertReturning(
          ProductPacksCompanion.insert(
            productId: productId,
            code: c,
            factorMilli: units * 1000,
            label: Value(label?.trim().isEmpty ?? true ? null : label!.trim()),
            costCents: Value(costCents),
          ),
        );
      });

  Future<void> removePack(int packId) => (delete(productPacks)..where((p) => p.id.equals(packId))).go();

  /// Cost of one unit given the cost of a whole box.
  int unitCostOfPack(ProductPack p, int boxCostCents) => (boxCostCents * 1000 / p.factorMilli).round();

  /// [boxes] boxes came in: stock grows by boxes x units. With [boxCostCents] the box's cost is remembered and the
  /// product's unit cost follows it (a price/cost change: the screen asks the owner first).
  Future<void> buyPacks(int packId, int boxes, {int? boxCostCents, String? lotCode, DateTime? expiresOn}) =>
      transaction(() async {
        if (boxes < 1) throw ArgumentError('quantidade de caixas inválida');
        final pack = await (select(productPacks)..where((p) => p.id.equals(packId))).getSingle();
        final product = await (select(products)..where((p) => p.id.equals(pack.productId))).getSingle();
        final note = '$boxes caixa(s) de ${pack.factorMilli ~/ 1000}';
        if (product.trackLots) {
          await receiveLot(pack.productId, boxes * pack.factorMilli, lotCode ?? '', expiresOn: expiresOn, note: note);
        } else {
          await applyStock(pack.productId, boxes * pack.factorMilli, 'purchase', note: note);
        }
        if (boxCostCents != null) {
          if (boxCostCents < 0) throw ArgumentError('custo inválido');
          await (update(
            productPacks,
          )..where((p) => p.id.equals(packId))).write(ProductPacksCompanion(costCents: Value(boxCostCents)));
          await (update(products)..where((p) => p.id.equals(pack.productId))).write(
            ProductsCompanion(costCents: Value(unitCostOfPack(pack, boxCostCents))),
          );
        }
      });
}

/// Lots and expiry (plan section 15, slice C3). A product that tracks lots is sold first-expired-first-out.
extension LotLedger on AppDb {
  /// A local calendar date as a DateTime at midnight (an expiry is a day, not an instant).
  DateTime lotDay(DateTime t) => DateTime(t.year, t.month, t.day);

  /// Open balance of every lot of [productId] (sum of the moves that carry the lot), oldest expiry first, no expiry last.
  Future<List<({StockLot lot, int balanceMilli})>> lotBalances(int productId, {bool onlyOpen = true}) async {
    final lots = await (select(stockLots)..where((l) => l.productId.equals(productId))).get();
    final out = <({StockLot lot, int balanceMilli})>[];
    for (final l in lots) {
      final moves = await (select(stockMoves)..where((m) => m.lotId.equals(l.id))).get();
      final bal = moves.fold(0, (a, m) => a + m.qtyMilli);
      if (!onlyOpen || bal > 0) out.add((lot: l, balanceMilli: bal));
    }
    out.sort((a, b) {
      final x = a.lot.expiresOn, y = b.lot.expiresOn;
      if (x == null && y == null) return a.lot.id.compareTo(b.lot.id);
      if (x == null) return 1;
      if (y == null) return -1;
      final c = x.compareTo(y);
      return c != 0 ? c : a.lot.id.compareTo(b.lot.id);
    });
    return out;
  }

  /// Stock entering under a lot code ([expiresOn] is a date). The same code again adds to the same lot; a different
  /// expiry for an existing code is refused (it would be another lot).
  Future<StockLot> receiveLot(int productId, int qtyMilli, String lotCode, {DateTime? expiresOn, String? note}) =>
      transaction(() async {
        final code = lotCode.trim();
        if (code.isEmpty) throw ArgumentError('informe o lote');
        if (qtyMilli <= 0) throw ArgumentError('quantidade inválida');
        final p = await (select(products)..where((x) => x.id.equals(productId))).getSingle();
        if (!p.trackLots) throw StateError('${p.name} não controla lote');
        final day = expiresOn == null ? null : lotDay(expiresOn);
        var lot = await (select(
          stockLots,
        )..where((l) => l.productId.equals(productId) & l.lotCode.equals(code))).getSingleOrNull();
        if (lot == null) {
          lot = await into(stockLots)
              .insertReturning(StockLotsCompanion.insert(productId: productId, lotCode: code, expiresOn: Value(day)));
        } else if (lot.expiresOn != day) {
          throw StateError('o lote $code já existe com outra validade');
        }
        await applyStock(productId, qtyMilli, 'purchase', note: note ?? 'lote $code', lotId: lot.id);
        return lot;
      });

  /// Takes [qtyMilli] of [productId] out for a sale: a product without lots in one move; a product with lots from the
  /// lots that are still good first (earliest expiry first, no-expiry lots after them), then expired ones, and what no
  /// lot covers as a lot-less move. The sale is never refused here: the money is already taken.
  Future<void> sellStock(int productId, int qtyMilli, String ref, {required DateTime now}) async {
    final p = await (select(products)..where((x) => x.id.equals(productId))).getSingle();
    var left = qtyMilli;
    if (p.trackLots) {
      final today = lotDay(now);
      final lots = await lotBalances(productId);
      bool expired(StockLot l) => l.expiresOn != null && l.expiresOn!.isBefore(today);
      final order = [...lots.where((b) => !expired(b.lot)), ...lots.where((b) => expired(b.lot))];
      for (final b in order) {
        if (left <= 0) break;
        final take = b.balanceMilli < left ? b.balanceMilli : left;
        await applyStock(productId, -take, 'sale', ref: ref, lotId: b.lot.id);
        left -= take;
      }
    }
    if (left > 0) await applyStock(productId, -left, 'sale', ref: ref);
  }

  /// How much of [productId] is out of date today ([DateTime] day compare), so what can be sold fresh is stock minus this.
  Future<int> expiredMilli(int productId, DateTime now) async {
    final today = lotDay(now);
    var sum = 0;
    for (final b in await lotBalances(productId)) {
      if (b.lot.expiresOn != null && b.lot.expiresOn!.isBefore(today)) sum += b.balanceMilli;
    }
    return sum;
  }

  /// Lots with balance that are expired or expire within [days] days, soonest first.
  Future<List<({Product product, StockLot lot, int balanceMilli})>> expiringLots(DateTime now, {int days = 7}) async {
    final limit = lotDay(now).add(Duration(days: days));
    final out = <({Product product, StockLot lot, int balanceMilli})>[];
    for (final p in await (select(products)..where((x) => x.trackLots.equals(true) & x.active.equals(true))).get()) {
      for (final b in await lotBalances(p.id)) {
        final e = b.lot.expiresOn;
        if (e != null && !e.isAfter(limit)) out.add((product: p, lot: b.lot, balanceMilli: b.balanceMilli));
      }
    }
    out.sort((a, b) => a.lot.expiresOn!.compareTo(b.lot.expiresOn!));
    return out;
  }
}

/// The shop's product categories: the names added with "+ Categoria" (setting catalog.categories, one per line) plus
/// every category a product already has. Null on a product = it shows only under "Todos".
extension CatalogCategories on AppDb {
  Future<List<String>> shopCategories() async {
    final added = (await setting('catalog.categories', '')).split('\n').map((c) => c.trim()).where((c) => c.isNotEmpty);
    final used = await customSelect(
      "SELECT DISTINCT category FROM products WHERE category IS NOT NULL AND category != ''",
    ).map((r) => r.read<String>('category')).get();
    return {...added, ...used}.toList()..sort();
  }

  /// Adds [name] to the list (no-op when it is there already). Returns the name as stored: every run of whitespace
  /// (a pasted line break included) collapsed to one space, so one name is always one line of the setting. Null when it
  /// is empty or is the "all" chip's own label in any language (it would show as two indistinguishable chips).
  Future<String?> addShopCategory(String name) async {
    final n = name.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (n.isEmpty || const {'todos', 'all'}.contains(n.toLowerCase())) return null;
    final added = (await setting('catalog.categories', '')).split('\n').map((c) => c.trim()).where((c) => c.isNotEmpty);
    if (!added.contains(n)) await setSetting('catalog.categories', [...added, n].join('\n'));
    return n;
  }
}

/// Variations (plan section 15, slice C4): "Camiseta" is a group row; "Camiseta · M" and "Camiseta · G" are products.
extension VariantLedger on AppDb {
  /// A group row for [name]: it only names its variants (no price, no stock, never sold, never scanned).
  Future<Product> createGroup(String name) => transaction(() async {
    final n = name.trim();
    if (n.isEmpty) throw ArgumentError('informe o nome');
    final tmp = 'tmp${DateTime.now().microsecondsSinceEpoch}';
    final g = await into(products)
        .insertReturning(ProductsCompanion.insert(code: tmp, name: n, priceCents: 0, isGroup: const Value(true)));
    return (update(products)..where((p) => p.id.equals(g.id)))
        .writeReturning(ProductsCompanion(code: Value('GRP${g.id}')))
        .then((r) => r.single);
  });

  /// A variant of [groupId]: a product named "group · label" with its own code, price and opening stock.
  Future<Product> addVariant(
    int groupId,
    String label,
    String code,
    int priceCents, {
    int stockMilli = 0,
    int? costCents,
    String unit = 'un',
  }) => transaction(() async {
    final g = await (select(products)..where((p) => p.id.equals(groupId))).getSingle();
    if (!g.isGroup) throw ArgumentError('${g.name} não é um produto com variações');
    final l = label.trim();
    if (l.isEmpty) throw ArgumentError('informe a variação (tamanho, cor...)');
    if (priceCents <= 0) throw ArgumentError('informe o preço');
    if (costCents != null && costCents < 0) throw ArgumentError('custo inválido');
    final taken = await (select(products)..where((p) => p.parentId.equals(groupId) & p.variantLabel.equals(l))).get();
    if (taken.isNotEmpty) throw ArgumentError('já existe a variação $l');
    final v = await saveProduct(
      ProductsCompanion.insert(
        code: code.trim(),
        name: '${g.name} · $l',
        priceCents: priceCents,
        unit: Value(unit),
        stockMilli: Value(stockMilli),
        costCents: Value(costCents),
      ),
    );
    return (update(products)..where((p) => p.id.equals(v.id)))
        .writeReturning(ProductsCompanion(parentId: Value(groupId), variantLabel: Value(l)))
        .then((r) => r.single);
  });

  Future<List<Product>> variantsOf(int groupId) =>
      (select(products)
            ..where((p) => p.parentId.equals(groupId) & p.active.equals(true))
            ..orderBy([(p) => OrderingTerm.asc(p.variantLabel)]))
          .get();
}
