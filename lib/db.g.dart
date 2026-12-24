// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $ProductsTable extends Products with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceCentsMeta = const VerificationMeta(
    'priceCents',
  );
  @override
  late final GeneratedColumn<int> priceCents = GeneratedColumn<int>(
    'price_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('un'),
  );
  static const VerificationMeta _stockMilliMeta = const VerificationMeta(
    'stockMilli',
  );
  @override
  late final GeneratedColumn<int> stockMilli = GeneratedColumn<int>(
    'stock_milli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _minStockMilliMeta = const VerificationMeta(
    'minStockMilli',
  );
  @override
  late final GeneratedColumn<int> minStockMilli = GeneratedColumn<int>(
    'min_stock_milli',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trackLotsMeta = const VerificationMeta(
    'trackLots',
  );
  @override
  late final GeneratedColumn<bool> trackLots = GeneratedColumn<bool>(
    'track_lots',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("track_lots" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _variantLabelMeta = const VerificationMeta(
    'variantLabel',
  );
  @override
  late final GeneratedColumn<String> variantLabel = GeneratedColumn<String>(
    'variant_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isGroupMeta = const VerificationMeta(
    'isGroup',
  );
  @override
  late final GeneratedColumn<bool> isGroup = GeneratedColumn<bool>(
    'is_group',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_group" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _costCentsMeta = const VerificationMeta(
    'costCents',
  );
  @override
  late final GeneratedColumn<int> costCents = GeneratedColumn<int>(
    'cost_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tracksStockMeta = const VerificationMeta(
    'tracksStock',
  );
  @override
  late final GeneratedColumn<bool> tracksStock = GeneratedColumn<bool>(
    'tracks_stock',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tracks_stock" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    name,
    priceCents,
    unit,
    stockMilli,
    minStockMilli,
    trackLots,
    parentId,
    variantLabel,
    isGroup,
    costCents,
    active,
    createdAt,
    imagePath,
    tracksStock,
    category,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<Product> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('price_cents')) {
      context.handle(
        _priceCentsMeta,
        priceCents.isAcceptableOrUnknown(data['price_cents']!, _priceCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_priceCentsMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('stock_milli')) {
      context.handle(
        _stockMilliMeta,
        stockMilli.isAcceptableOrUnknown(data['stock_milli']!, _stockMilliMeta),
      );
    }
    if (data.containsKey('min_stock_milli')) {
      context.handle(
        _minStockMilliMeta,
        minStockMilli.isAcceptableOrUnknown(
          data['min_stock_milli']!,
          _minStockMilliMeta,
        ),
      );
    }
    if (data.containsKey('track_lots')) {
      context.handle(
        _trackLotsMeta,
        trackLots.isAcceptableOrUnknown(data['track_lots']!, _trackLotsMeta),
      );
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('variant_label')) {
      context.handle(
        _variantLabelMeta,
        variantLabel.isAcceptableOrUnknown(
          data['variant_label']!,
          _variantLabelMeta,
        ),
      );
    }
    if (data.containsKey('is_group')) {
      context.handle(
        _isGroupMeta,
        isGroup.isAcceptableOrUnknown(data['is_group']!, _isGroupMeta),
      );
    }
    if (data.containsKey('cost_cents')) {
      context.handle(
        _costCentsMeta,
        costCents.isAcceptableOrUnknown(data['cost_cents']!, _costCentsMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('tracks_stock')) {
      context.handle(
        _tracksStockMeta,
        tracksStock.isAcceptableOrUnknown(
          data['tracks_stock']!,
          _tracksStockMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      priceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_cents'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      stockMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock_milli'],
      )!,
      minStockMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_stock_milli'],
      ),
      trackLots: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}track_lots'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      ),
      variantLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_label'],
      ),
      isGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_group'],
      )!,
      costCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_cents'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      tracksStock: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tracks_stock'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class Product extends DataClass implements Insertable<Product> {
  final int id;
  final String code;
  final String name;
  final int priceCents;
  final String unit;
  final int stockMilli;
  final int? minStockMilli;
  final bool trackLots;
  final int? parentId;
  final String? variantLabel;
  final bool isGroup;
  final int? costCents;
  final bool active;
  final DateTime createdAt;
  final String? imagePath;
  final bool tracksStock;
  final String? category;
  const Product({
    required this.id,
    required this.code,
    required this.name,
    required this.priceCents,
    required this.unit,
    required this.stockMilli,
    this.minStockMilli,
    required this.trackLots,
    this.parentId,
    this.variantLabel,
    required this.isGroup,
    this.costCents,
    required this.active,
    required this.createdAt,
    this.imagePath,
    required this.tracksStock,
    this.category,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['price_cents'] = Variable<int>(priceCents);
    map['unit'] = Variable<String>(unit);
    map['stock_milli'] = Variable<int>(stockMilli);
    if (!nullToAbsent || minStockMilli != null) {
      map['min_stock_milli'] = Variable<int>(minStockMilli);
    }
    map['track_lots'] = Variable<bool>(trackLots);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    if (!nullToAbsent || variantLabel != null) {
      map['variant_label'] = Variable<String>(variantLabel);
    }
    map['is_group'] = Variable<bool>(isGroup);
    if (!nullToAbsent || costCents != null) {
      map['cost_cents'] = Variable<int>(costCents);
    }
    map['active'] = Variable<bool>(active);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['tracks_stock'] = Variable<bool>(tracksStock);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      priceCents: Value(priceCents),
      unit: Value(unit),
      stockMilli: Value(stockMilli),
      minStockMilli: minStockMilli == null && nullToAbsent
          ? const Value.absent()
          : Value(minStockMilli),
      trackLots: Value(trackLots),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      variantLabel: variantLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(variantLabel),
      isGroup: Value(isGroup),
      costCents: costCents == null && nullToAbsent
          ? const Value.absent()
          : Value(costCents),
      active: Value(active),
      createdAt: Value(createdAt),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      tracksStock: Value(tracksStock),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      priceCents: serializer.fromJson<int>(json['priceCents']),
      unit: serializer.fromJson<String>(json['unit']),
      stockMilli: serializer.fromJson<int>(json['stockMilli']),
      minStockMilli: serializer.fromJson<int?>(json['minStockMilli']),
      trackLots: serializer.fromJson<bool>(json['trackLots']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      variantLabel: serializer.fromJson<String?>(json['variantLabel']),
      isGroup: serializer.fromJson<bool>(json['isGroup']),
      costCents: serializer.fromJson<int?>(json['costCents']),
      active: serializer.fromJson<bool>(json['active']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      tracksStock: serializer.fromJson<bool>(json['tracksStock']),
      category: serializer.fromJson<String?>(json['category']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'priceCents': serializer.toJson<int>(priceCents),
      'unit': serializer.toJson<String>(unit),
      'stockMilli': serializer.toJson<int>(stockMilli),
      'minStockMilli': serializer.toJson<int?>(minStockMilli),
      'trackLots': serializer.toJson<bool>(trackLots),
      'parentId': serializer.toJson<int?>(parentId),
      'variantLabel': serializer.toJson<String?>(variantLabel),
      'isGroup': serializer.toJson<bool>(isGroup),
      'costCents': serializer.toJson<int?>(costCents),
      'active': serializer.toJson<bool>(active),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'imagePath': serializer.toJson<String?>(imagePath),
      'tracksStock': serializer.toJson<bool>(tracksStock),
      'category': serializer.toJson<String?>(category),
    };
  }

  Product copyWith({
    int? id,
    String? code,
    String? name,
    int? priceCents,
    String? unit,
    int? stockMilli,
    Value<int?> minStockMilli = const Value.absent(),
    bool? trackLots,
    Value<int?> parentId = const Value.absent(),
    Value<String?> variantLabel = const Value.absent(),
    bool? isGroup,
    Value<int?> costCents = const Value.absent(),
    bool? active,
    DateTime? createdAt,
    Value<String?> imagePath = const Value.absent(),
    bool? tracksStock,
    Value<String?> category = const Value.absent(),
  }) => Product(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    priceCents: priceCents ?? this.priceCents,
    unit: unit ?? this.unit,
    stockMilli: stockMilli ?? this.stockMilli,
    minStockMilli: minStockMilli.present
        ? minStockMilli.value
        : this.minStockMilli,
    trackLots: trackLots ?? this.trackLots,
    parentId: parentId.present ? parentId.value : this.parentId,
    variantLabel: variantLabel.present ? variantLabel.value : this.variantLabel,
    isGroup: isGroup ?? this.isGroup,
    costCents: costCents.present ? costCents.value : this.costCents,
    active: active ?? this.active,
    createdAt: createdAt ?? this.createdAt,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    tracksStock: tracksStock ?? this.tracksStock,
    category: category.present ? category.value : this.category,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      priceCents: data.priceCents.present
          ? data.priceCents.value
          : this.priceCents,
      unit: data.unit.present ? data.unit.value : this.unit,
      stockMilli: data.stockMilli.present
          ? data.stockMilli.value
          : this.stockMilli,
      minStockMilli: data.minStockMilli.present
          ? data.minStockMilli.value
          : this.minStockMilli,
      trackLots: data.trackLots.present ? data.trackLots.value : this.trackLots,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      variantLabel: data.variantLabel.present
          ? data.variantLabel.value
          : this.variantLabel,
      isGroup: data.isGroup.present ? data.isGroup.value : this.isGroup,
      costCents: data.costCents.present ? data.costCents.value : this.costCents,
      active: data.active.present ? data.active.value : this.active,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      tracksStock: data.tracksStock.present
          ? data.tracksStock.value
          : this.tracksStock,
      category: data.category.present ? data.category.value : this.category,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('priceCents: $priceCents, ')
          ..write('unit: $unit, ')
          ..write('stockMilli: $stockMilli, ')
          ..write('minStockMilli: $minStockMilli, ')
          ..write('trackLots: $trackLots, ')
          ..write('parentId: $parentId, ')
          ..write('variantLabel: $variantLabel, ')
          ..write('isGroup: $isGroup, ')
          ..write('costCents: $costCents, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt, ')
          ..write('imagePath: $imagePath, ')
          ..write('tracksStock: $tracksStock, ')
          ..write('category: $category')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    name,
    priceCents,
    unit,
    stockMilli,
    minStockMilli,
    trackLots,
    parentId,
    variantLabel,
    isGroup,
    costCents,
    active,
    createdAt,
    imagePath,
    tracksStock,
    category,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.priceCents == this.priceCents &&
          other.unit == this.unit &&
          other.stockMilli == this.stockMilli &&
          other.minStockMilli == this.minStockMilli &&
          other.trackLots == this.trackLots &&
          other.parentId == this.parentId &&
          other.variantLabel == this.variantLabel &&
          other.isGroup == this.isGroup &&
          other.costCents == this.costCents &&
          other.active == this.active &&
          other.createdAt == this.createdAt &&
          other.imagePath == this.imagePath &&
          other.tracksStock == this.tracksStock &&
          other.category == this.category);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<int> id;
  final Value<String> code;
  final Value<String> name;
  final Value<int> priceCents;
  final Value<String> unit;
  final Value<int> stockMilli;
  final Value<int?> minStockMilli;
  final Value<bool> trackLots;
  final Value<int?> parentId;
  final Value<String?> variantLabel;
  final Value<bool> isGroup;
  final Value<int?> costCents;
  final Value<bool> active;
  final Value<DateTime> createdAt;
  final Value<String?> imagePath;
  final Value<bool> tracksStock;
  final Value<String?> category;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.priceCents = const Value.absent(),
    this.unit = const Value.absent(),
    this.stockMilli = const Value.absent(),
    this.minStockMilli = const Value.absent(),
    this.trackLots = const Value.absent(),
    this.parentId = const Value.absent(),
    this.variantLabel = const Value.absent(),
    this.isGroup = const Value.absent(),
    this.costCents = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.tracksStock = const Value.absent(),
    this.category = const Value.absent(),
  });
  ProductsCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String name,
    required int priceCents,
    this.unit = const Value.absent(),
    this.stockMilli = const Value.absent(),
    this.minStockMilli = const Value.absent(),
    this.trackLots = const Value.absent(),
    this.parentId = const Value.absent(),
    this.variantLabel = const Value.absent(),
    this.isGroup = const Value.absent(),
    this.costCents = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.tracksStock = const Value.absent(),
    this.category = const Value.absent(),
  }) : code = Value(code),
       name = Value(name),
       priceCents = Value(priceCents);
  static Insertable<Product> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<int>? priceCents,
    Expression<String>? unit,
    Expression<int>? stockMilli,
    Expression<int>? minStockMilli,
    Expression<bool>? trackLots,
    Expression<int>? parentId,
    Expression<String>? variantLabel,
    Expression<bool>? isGroup,
    Expression<int>? costCents,
    Expression<bool>? active,
    Expression<DateTime>? createdAt,
    Expression<String>? imagePath,
    Expression<bool>? tracksStock,
    Expression<String>? category,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (priceCents != null) 'price_cents': priceCents,
      if (unit != null) 'unit': unit,
      if (stockMilli != null) 'stock_milli': stockMilli,
      if (minStockMilli != null) 'min_stock_milli': minStockMilli,
      if (trackLots != null) 'track_lots': trackLots,
      if (parentId != null) 'parent_id': parentId,
      if (variantLabel != null) 'variant_label': variantLabel,
      if (isGroup != null) 'is_group': isGroup,
      if (costCents != null) 'cost_cents': costCents,
      if (active != null) 'active': active,
      if (createdAt != null) 'created_at': createdAt,
      if (imagePath != null) 'image_path': imagePath,
      if (tracksStock != null) 'tracks_stock': tracksStock,
      if (category != null) 'category': category,
    });
  }

  ProductsCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<String>? name,
    Value<int>? priceCents,
    Value<String>? unit,
    Value<int>? stockMilli,
    Value<int?>? minStockMilli,
    Value<bool>? trackLots,
    Value<int?>? parentId,
    Value<String?>? variantLabel,
    Value<bool>? isGroup,
    Value<int?>? costCents,
    Value<bool>? active,
    Value<DateTime>? createdAt,
    Value<String?>? imagePath,
    Value<bool>? tracksStock,
    Value<String?>? category,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      priceCents: priceCents ?? this.priceCents,
      unit: unit ?? this.unit,
      stockMilli: stockMilli ?? this.stockMilli,
      minStockMilli: minStockMilli ?? this.minStockMilli,
      trackLots: trackLots ?? this.trackLots,
      parentId: parentId ?? this.parentId,
      variantLabel: variantLabel ?? this.variantLabel,
      isGroup: isGroup ?? this.isGroup,
      costCents: costCents ?? this.costCents,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      imagePath: imagePath ?? this.imagePath,
      tracksStock: tracksStock ?? this.tracksStock,
      category: category ?? this.category,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (priceCents.present) {
      map['price_cents'] = Variable<int>(priceCents.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (stockMilli.present) {
      map['stock_milli'] = Variable<int>(stockMilli.value);
    }
    if (minStockMilli.present) {
      map['min_stock_milli'] = Variable<int>(minStockMilli.value);
    }
    if (trackLots.present) {
      map['track_lots'] = Variable<bool>(trackLots.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (variantLabel.present) {
      map['variant_label'] = Variable<String>(variantLabel.value);
    }
    if (isGroup.present) {
      map['is_group'] = Variable<bool>(isGroup.value);
    }
    if (costCents.present) {
      map['cost_cents'] = Variable<int>(costCents.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (tracksStock.present) {
      map['tracks_stock'] = Variable<bool>(tracksStock.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('priceCents: $priceCents, ')
          ..write('unit: $unit, ')
          ..write('stockMilli: $stockMilli, ')
          ..write('minStockMilli: $minStockMilli, ')
          ..write('trackLots: $trackLots, ')
          ..write('parentId: $parentId, ')
          ..write('variantLabel: $variantLabel, ')
          ..write('isGroup: $isGroup, ')
          ..write('costCents: $costCents, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt, ')
          ..write('imagePath: $imagePath, ')
          ..write('tracksStock: $tracksStock, ')
          ..write('category: $category')
          ..write(')'))
        .toString();
  }
}

class $CashSessionsTable extends CashSessions
    with TableInfo<$CashSessionsTable, CashSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _attendantIdMeta = const VerificationMeta(
    'attendantId',
  );
  @override
  late final GeneratedColumn<int> attendantId = GeneratedColumn<int>(
    'attendant_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _floatCentsMeta = const VerificationMeta(
    'floatCents',
  );
  @override
  late final GeneratedColumn<int> floatCents = GeneratedColumn<int>(
    'float_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedCashCentsMeta = const VerificationMeta(
    'expectedCashCents',
  );
  @override
  late final GeneratedColumn<int> expectedCashCents = GeneratedColumn<int>(
    'expected_cash_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countedCashCentsMeta = const VerificationMeta(
    'countedCashCents',
  );
  @override
  late final GeneratedColumn<int> countedCashCents = GeneratedColumn<int>(
    'counted_cash_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diffReasonMeta = const VerificationMeta(
    'diffReason',
  );
  @override
  late final GeneratedColumn<String> diffReason = GeneratedColumn<String>(
    'diff_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snapshotMeta = const VerificationMeta(
    'snapshot',
  );
  @override
  late final GeneratedColumn<String> snapshot = GeneratedColumn<String>(
    'snapshot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    attendantId,
    openedAt,
    closedAt,
    floatCents,
    expectedCashCents,
    countedCashCents,
    diffReason,
    snapshot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('attendant_id')) {
      context.handle(
        _attendantIdMeta,
        attendantId.isAcceptableOrUnknown(
          data['attendant_id']!,
          _attendantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attendantIdMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('float_cents')) {
      context.handle(
        _floatCentsMeta,
        floatCents.isAcceptableOrUnknown(data['float_cents']!, _floatCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_floatCentsMeta);
    }
    if (data.containsKey('expected_cash_cents')) {
      context.handle(
        _expectedCashCentsMeta,
        expectedCashCents.isAcceptableOrUnknown(
          data['expected_cash_cents']!,
          _expectedCashCentsMeta,
        ),
      );
    }
    if (data.containsKey('counted_cash_cents')) {
      context.handle(
        _countedCashCentsMeta,
        countedCashCents.isAcceptableOrUnknown(
          data['counted_cash_cents']!,
          _countedCashCentsMeta,
        ),
      );
    }
    if (data.containsKey('diff_reason')) {
      context.handle(
        _diffReasonMeta,
        diffReason.isAcceptableOrUnknown(data['diff_reason']!, _diffReasonMeta),
      );
    }
    if (data.containsKey('snapshot')) {
      context.handle(
        _snapshotMeta,
        snapshot.isAcceptableOrUnknown(data['snapshot']!, _snapshotMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      attendantId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attendant_id'],
      )!,
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closed_at'],
      ),
      floatCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}float_cents'],
      )!,
      expectedCashCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_cash_cents'],
      ),
      countedCashCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}counted_cash_cents'],
      ),
      diffReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diff_reason'],
      ),
      snapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot'],
      ),
    );
  }

  @override
  $CashSessionsTable createAlias(String alias) {
    return $CashSessionsTable(attachedDatabase, alias);
  }
}

class CashSession extends DataClass implements Insertable<CashSession> {
  final int id;
  final int attendantId;
  final DateTime openedAt;
  final DateTime? closedAt;
  final int floatCents;
  final int? expectedCashCents;
  final int? countedCashCents;
  final String? diffReason;
  final String? snapshot;
  const CashSession({
    required this.id,
    required this.attendantId,
    required this.openedAt,
    this.closedAt,
    required this.floatCents,
    this.expectedCashCents,
    this.countedCashCents,
    this.diffReason,
    this.snapshot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['attendant_id'] = Variable<int>(attendantId);
    map['opened_at'] = Variable<DateTime>(openedAt);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    map['float_cents'] = Variable<int>(floatCents);
    if (!nullToAbsent || expectedCashCents != null) {
      map['expected_cash_cents'] = Variable<int>(expectedCashCents);
    }
    if (!nullToAbsent || countedCashCents != null) {
      map['counted_cash_cents'] = Variable<int>(countedCashCents);
    }
    if (!nullToAbsent || diffReason != null) {
      map['diff_reason'] = Variable<String>(diffReason);
    }
    if (!nullToAbsent || snapshot != null) {
      map['snapshot'] = Variable<String>(snapshot);
    }
    return map;
  }

  CashSessionsCompanion toCompanion(bool nullToAbsent) {
    return CashSessionsCompanion(
      id: Value(id),
      attendantId: Value(attendantId),
      openedAt: Value(openedAt),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      floatCents: Value(floatCents),
      expectedCashCents: expectedCashCents == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedCashCents),
      countedCashCents: countedCashCents == null && nullToAbsent
          ? const Value.absent()
          : Value(countedCashCents),
      diffReason: diffReason == null && nullToAbsent
          ? const Value.absent()
          : Value(diffReason),
      snapshot: snapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(snapshot),
    );
  }

  factory CashSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashSession(
      id: serializer.fromJson<int>(json['id']),
      attendantId: serializer.fromJson<int>(json['attendantId']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      floatCents: serializer.fromJson<int>(json['floatCents']),
      expectedCashCents: serializer.fromJson<int?>(json['expectedCashCents']),
      countedCashCents: serializer.fromJson<int?>(json['countedCashCents']),
      diffReason: serializer.fromJson<String?>(json['diffReason']),
      snapshot: serializer.fromJson<String?>(json['snapshot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'attendantId': serializer.toJson<int>(attendantId),
      'openedAt': serializer.toJson<DateTime>(openedAt),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'floatCents': serializer.toJson<int>(floatCents),
      'expectedCashCents': serializer.toJson<int?>(expectedCashCents),
      'countedCashCents': serializer.toJson<int?>(countedCashCents),
      'diffReason': serializer.toJson<String?>(diffReason),
      'snapshot': serializer.toJson<String?>(snapshot),
    };
  }

  CashSession copyWith({
    int? id,
    int? attendantId,
    DateTime? openedAt,
    Value<DateTime?> closedAt = const Value.absent(),
    int? floatCents,
    Value<int?> expectedCashCents = const Value.absent(),
    Value<int?> countedCashCents = const Value.absent(),
    Value<String?> diffReason = const Value.absent(),
    Value<String?> snapshot = const Value.absent(),
  }) => CashSession(
    id: id ?? this.id,
    attendantId: attendantId ?? this.attendantId,
    openedAt: openedAt ?? this.openedAt,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    floatCents: floatCents ?? this.floatCents,
    expectedCashCents: expectedCashCents.present
        ? expectedCashCents.value
        : this.expectedCashCents,
    countedCashCents: countedCashCents.present
        ? countedCashCents.value
        : this.countedCashCents,
    diffReason: diffReason.present ? diffReason.value : this.diffReason,
    snapshot: snapshot.present ? snapshot.value : this.snapshot,
  );
  CashSession copyWithCompanion(CashSessionsCompanion data) {
    return CashSession(
      id: data.id.present ? data.id.value : this.id,
      attendantId: data.attendantId.present
          ? data.attendantId.value
          : this.attendantId,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      floatCents: data.floatCents.present
          ? data.floatCents.value
          : this.floatCents,
      expectedCashCents: data.expectedCashCents.present
          ? data.expectedCashCents.value
          : this.expectedCashCents,
      countedCashCents: data.countedCashCents.present
          ? data.countedCashCents.value
          : this.countedCashCents,
      diffReason: data.diffReason.present
          ? data.diffReason.value
          : this.diffReason,
      snapshot: data.snapshot.present ? data.snapshot.value : this.snapshot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashSession(')
          ..write('id: $id, ')
          ..write('attendantId: $attendantId, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('floatCents: $floatCents, ')
          ..write('expectedCashCents: $expectedCashCents, ')
          ..write('countedCashCents: $countedCashCents, ')
          ..write('diffReason: $diffReason, ')
          ..write('snapshot: $snapshot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    attendantId,
    openedAt,
    closedAt,
    floatCents,
    expectedCashCents,
    countedCashCents,
    diffReason,
    snapshot,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashSession &&
          other.id == this.id &&
          other.attendantId == this.attendantId &&
          other.openedAt == this.openedAt &&
          other.closedAt == this.closedAt &&
          other.floatCents == this.floatCents &&
          other.expectedCashCents == this.expectedCashCents &&
          other.countedCashCents == this.countedCashCents &&
          other.diffReason == this.diffReason &&
          other.snapshot == this.snapshot);
}

class CashSessionsCompanion extends UpdateCompanion<CashSession> {
  final Value<int> id;
  final Value<int> attendantId;
  final Value<DateTime> openedAt;
  final Value<DateTime?> closedAt;
  final Value<int> floatCents;
  final Value<int?> expectedCashCents;
  final Value<int?> countedCashCents;
  final Value<String?> diffReason;
  final Value<String?> snapshot;
  const CashSessionsCompanion({
    this.id = const Value.absent(),
    this.attendantId = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.floatCents = const Value.absent(),
    this.expectedCashCents = const Value.absent(),
    this.countedCashCents = const Value.absent(),
    this.diffReason = const Value.absent(),
    this.snapshot = const Value.absent(),
  });
  CashSessionsCompanion.insert({
    this.id = const Value.absent(),
    required int attendantId,
    this.openedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    required int floatCents,
    this.expectedCashCents = const Value.absent(),
    this.countedCashCents = const Value.absent(),
    this.diffReason = const Value.absent(),
    this.snapshot = const Value.absent(),
  }) : attendantId = Value(attendantId),
       floatCents = Value(floatCents);
  static Insertable<CashSession> custom({
    Expression<int>? id,
    Expression<int>? attendantId,
    Expression<DateTime>? openedAt,
    Expression<DateTime>? closedAt,
    Expression<int>? floatCents,
    Expression<int>? expectedCashCents,
    Expression<int>? countedCashCents,
    Expression<String>? diffReason,
    Expression<String>? snapshot,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (attendantId != null) 'attendant_id': attendantId,
      if (openedAt != null) 'opened_at': openedAt,
      if (closedAt != null) 'closed_at': closedAt,
      if (floatCents != null) 'float_cents': floatCents,
      if (expectedCashCents != null) 'expected_cash_cents': expectedCashCents,
      if (countedCashCents != null) 'counted_cash_cents': countedCashCents,
      if (diffReason != null) 'diff_reason': diffReason,
      if (snapshot != null) 'snapshot': snapshot,
    });
  }

  CashSessionsCompanion copyWith({
    Value<int>? id,
    Value<int>? attendantId,
    Value<DateTime>? openedAt,
    Value<DateTime?>? closedAt,
    Value<int>? floatCents,
    Value<int?>? expectedCashCents,
    Value<int?>? countedCashCents,
    Value<String?>? diffReason,
    Value<String?>? snapshot,
  }) {
    return CashSessionsCompanion(
      id: id ?? this.id,
      attendantId: attendantId ?? this.attendantId,
      openedAt: openedAt ?? this.openedAt,
      closedAt: closedAt ?? this.closedAt,
      floatCents: floatCents ?? this.floatCents,
      expectedCashCents: expectedCashCents ?? this.expectedCashCents,
      countedCashCents: countedCashCents ?? this.countedCashCents,
      diffReason: diffReason ?? this.diffReason,
      snapshot: snapshot ?? this.snapshot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (attendantId.present) {
      map['attendant_id'] = Variable<int>(attendantId.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (floatCents.present) {
      map['float_cents'] = Variable<int>(floatCents.value);
    }
    if (expectedCashCents.present) {
      map['expected_cash_cents'] = Variable<int>(expectedCashCents.value);
    }
    if (countedCashCents.present) {
      map['counted_cash_cents'] = Variable<int>(countedCashCents.value);
    }
    if (diffReason.present) {
      map['diff_reason'] = Variable<String>(diffReason.value);
    }
    if (snapshot.present) {
      map['snapshot'] = Variable<String>(snapshot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashSessionsCompanion(')
          ..write('id: $id, ')
          ..write('attendantId: $attendantId, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('floatCents: $floatCents, ')
          ..write('expectedCashCents: $expectedCashCents, ')
          ..write('countedCashCents: $countedCashCents, ')
          ..write('diffReason: $diffReason, ')
          ..write('snapshot: $snapshot')
          ..write(')'))
        .toString();
  }
}

class $SalesTable extends Sales with TableInfo<$SalesTable, Sale> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cash_sessions (id)',
    ),
  );
  static const VerificationMeta _totalCentsMeta = const VerificationMeta(
    'totalCents',
  );
  @override
  late final GeneratedColumn<int> totalCents = GeneratedColumn<int>(
    'total_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
    'paid_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _committedAtMeta = const VerificationMeta(
    'committedAt',
  );
  @override
  late final GeneratedColumn<DateTime> committedAt = GeneratedColumn<DateTime>(
    'committed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    status,
    sessionId,
    totalCents,
    createdAt,
    paidAt,
    committedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sales';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sale> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('total_cents')) {
      context.handle(
        _totalCentsMeta,
        totalCents.isAcceptableOrUnknown(data['total_cents']!, _totalCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalCentsMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    }
    if (data.containsKey('committed_at')) {
      context.handle(
        _committedAtMeta,
        committedAt.isAcceptableOrUnknown(
          data['committed_at']!,
          _committedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sale map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sale(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      ),
      totalCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_cents'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_at'],
      ),
      committedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}committed_at'],
      ),
    );
  }

  @override
  $SalesTable createAlias(String alias) {
    return $SalesTable(attachedDatabase, alias);
  }
}

class Sale extends DataClass implements Insertable<Sale> {
  final int id;
  final String status;
  final int? sessionId;
  final int totalCents;
  final DateTime createdAt;
  final DateTime? paidAt;
  final DateTime? committedAt;
  const Sale({
    required this.id,
    required this.status,
    this.sessionId,
    required this.totalCents,
    required this.createdAt,
    this.paidAt,
    this.committedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<int>(sessionId);
    }
    map['total_cents'] = Variable<int>(totalCents);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || paidAt != null) {
      map['paid_at'] = Variable<DateTime>(paidAt);
    }
    if (!nullToAbsent || committedAt != null) {
      map['committed_at'] = Variable<DateTime>(committedAt);
    }
    return map;
  }

  SalesCompanion toCompanion(bool nullToAbsent) {
    return SalesCompanion(
      id: Value(id),
      status: Value(status),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      totalCents: Value(totalCents),
      createdAt: Value(createdAt),
      paidAt: paidAt == null && nullToAbsent
          ? const Value.absent()
          : Value(paidAt),
      committedAt: committedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(committedAt),
    );
  }

  factory Sale.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sale(
      id: serializer.fromJson<int>(json['id']),
      status: serializer.fromJson<String>(json['status']),
      sessionId: serializer.fromJson<int?>(json['sessionId']),
      totalCents: serializer.fromJson<int>(json['totalCents']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      paidAt: serializer.fromJson<DateTime?>(json['paidAt']),
      committedAt: serializer.fromJson<DateTime?>(json['committedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'status': serializer.toJson<String>(status),
      'sessionId': serializer.toJson<int?>(sessionId),
      'totalCents': serializer.toJson<int>(totalCents),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'paidAt': serializer.toJson<DateTime?>(paidAt),
      'committedAt': serializer.toJson<DateTime?>(committedAt),
    };
  }

  Sale copyWith({
    int? id,
    String? status,
    Value<int?> sessionId = const Value.absent(),
    int? totalCents,
    DateTime? createdAt,
    Value<DateTime?> paidAt = const Value.absent(),
    Value<DateTime?> committedAt = const Value.absent(),
  }) => Sale(
    id: id ?? this.id,
    status: status ?? this.status,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    totalCents: totalCents ?? this.totalCents,
    createdAt: createdAt ?? this.createdAt,
    paidAt: paidAt.present ? paidAt.value : this.paidAt,
    committedAt: committedAt.present ? committedAt.value : this.committedAt,
  );
  Sale copyWithCompanion(SalesCompanion data) {
    return Sale(
      id: data.id.present ? data.id.value : this.id,
      status: data.status.present ? data.status.value : this.status,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      totalCents: data.totalCents.present
          ? data.totalCents.value
          : this.totalCents,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      committedAt: data.committedAt.present
          ? data.committedAt.value
          : this.committedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sale(')
          ..write('id: $id, ')
          ..write('status: $status, ')
          ..write('sessionId: $sessionId, ')
          ..write('totalCents: $totalCents, ')
          ..write('createdAt: $createdAt, ')
          ..write('paidAt: $paidAt, ')
          ..write('committedAt: $committedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    status,
    sessionId,
    totalCents,
    createdAt,
    paidAt,
    committedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sale &&
          other.id == this.id &&
          other.status == this.status &&
          other.sessionId == this.sessionId &&
          other.totalCents == this.totalCents &&
          other.createdAt == this.createdAt &&
          other.paidAt == this.paidAt &&
          other.committedAt == this.committedAt);
}

class SalesCompanion extends UpdateCompanion<Sale> {
  final Value<int> id;
  final Value<String> status;
  final Value<int?> sessionId;
  final Value<int> totalCents;
  final Value<DateTime> createdAt;
  final Value<DateTime?> paidAt;
  final Value<DateTime?> committedAt;
  const SalesCompanion({
    this.id = const Value.absent(),
    this.status = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.totalCents = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.committedAt = const Value.absent(),
  });
  SalesCompanion.insert({
    this.id = const Value.absent(),
    required String status,
    this.sessionId = const Value.absent(),
    required int totalCents,
    this.createdAt = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.committedAt = const Value.absent(),
  }) : status = Value(status),
       totalCents = Value(totalCents);
  static Insertable<Sale> custom({
    Expression<int>? id,
    Expression<String>? status,
    Expression<int>? sessionId,
    Expression<int>? totalCents,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? paidAt,
    Expression<DateTime>? committedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (status != null) 'status': status,
      if (sessionId != null) 'session_id': sessionId,
      if (totalCents != null) 'total_cents': totalCents,
      if (createdAt != null) 'created_at': createdAt,
      if (paidAt != null) 'paid_at': paidAt,
      if (committedAt != null) 'committed_at': committedAt,
    });
  }

  SalesCompanion copyWith({
    Value<int>? id,
    Value<String>? status,
    Value<int?>? sessionId,
    Value<int>? totalCents,
    Value<DateTime>? createdAt,
    Value<DateTime?>? paidAt,
    Value<DateTime?>? committedAt,
  }) {
    return SalesCompanion(
      id: id ?? this.id,
      status: status ?? this.status,
      sessionId: sessionId ?? this.sessionId,
      totalCents: totalCents ?? this.totalCents,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt ?? this.paidAt,
      committedAt: committedAt ?? this.committedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (totalCents.present) {
      map['total_cents'] = Variable<int>(totalCents.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    if (committedAt.present) {
      map['committed_at'] = Variable<DateTime>(committedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalesCompanion(')
          ..write('id: $id, ')
          ..write('status: $status, ')
          ..write('sessionId: $sessionId, ')
          ..write('totalCents: $totalCents, ')
          ..write('createdAt: $createdAt, ')
          ..write('paidAt: $paidAt, ')
          ..write('committedAt: $committedAt')
          ..write(')'))
        .toString();
  }
}

class $SaleItemsTable extends SaleItems
    with TableInfo<$SaleItemsTable, SaleItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<int> saleId = GeneratedColumn<int>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sales (id)',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtyMilliMeta = const VerificationMeta(
    'qtyMilli',
  );
  @override
  late final GeneratedColumn<int> qtyMilli = GeneratedColumn<int>(
    'qty_milli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitPriceCentsMeta = const VerificationMeta(
    'unitPriceCents',
  );
  @override
  late final GeneratedColumn<int> unitPriceCents = GeneratedColumn<int>(
    'unit_price_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalCentsMeta = const VerificationMeta(
    'totalCents',
  );
  @override
  late final GeneratedColumn<int> totalCents = GeneratedColumn<int>(
    'total_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitCostCentsMeta = const VerificationMeta(
    'unitCostCents',
  );
  @override
  late final GeneratedColumn<int> unitCostCents = GeneratedColumn<int>(
    'unit_cost_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    productId,
    name,
    qtyMilli,
    unitPriceCents,
    totalCents,
    unitCostCents,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('qty_milli')) {
      context.handle(
        _qtyMilliMeta,
        qtyMilli.isAcceptableOrUnknown(data['qty_milli']!, _qtyMilliMeta),
      );
    } else if (isInserting) {
      context.missing(_qtyMilliMeta);
    }
    if (data.containsKey('unit_price_cents')) {
      context.handle(
        _unitPriceCentsMeta,
        unitPriceCents.isAcceptableOrUnknown(
          data['unit_price_cents']!,
          _unitPriceCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitPriceCentsMeta);
    }
    if (data.containsKey('total_cents')) {
      context.handle(
        _totalCentsMeta,
        totalCents.isAcceptableOrUnknown(data['total_cents']!, _totalCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalCentsMeta);
    }
    if (data.containsKey('unit_cost_cents')) {
      context.handle(
        _unitCostCentsMeta,
        unitCostCents.isAcceptableOrUnknown(
          data['unit_cost_cents']!,
          _unitCostCentsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SaleItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      qtyMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qty_milli'],
      )!,
      unitPriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price_cents'],
      )!,
      totalCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_cents'],
      )!,
      unitCostCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_cost_cents'],
      ),
    );
  }

  @override
  $SaleItemsTable createAlias(String alias) {
    return $SaleItemsTable(attachedDatabase, alias);
  }
}

class SaleItem extends DataClass implements Insertable<SaleItem> {
  final int id;
  final int saleId;
  final int productId;
  final String name;
  final int qtyMilli;
  final int unitPriceCents;
  final int totalCents;
  final int? unitCostCents;
  const SaleItem({
    required this.id,
    required this.saleId,
    required this.productId,
    required this.name,
    required this.qtyMilli,
    required this.unitPriceCents,
    required this.totalCents,
    this.unitCostCents,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sale_id'] = Variable<int>(saleId);
    map['product_id'] = Variable<int>(productId);
    map['name'] = Variable<String>(name);
    map['qty_milli'] = Variable<int>(qtyMilli);
    map['unit_price_cents'] = Variable<int>(unitPriceCents);
    map['total_cents'] = Variable<int>(totalCents);
    if (!nullToAbsent || unitCostCents != null) {
      map['unit_cost_cents'] = Variable<int>(unitCostCents);
    }
    return map;
  }

  SaleItemsCompanion toCompanion(bool nullToAbsent) {
    return SaleItemsCompanion(
      id: Value(id),
      saleId: Value(saleId),
      productId: Value(productId),
      name: Value(name),
      qtyMilli: Value(qtyMilli),
      unitPriceCents: Value(unitPriceCents),
      totalCents: Value(totalCents),
      unitCostCents: unitCostCents == null && nullToAbsent
          ? const Value.absent()
          : Value(unitCostCents),
    );
  }

  factory SaleItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleItem(
      id: serializer.fromJson<int>(json['id']),
      saleId: serializer.fromJson<int>(json['saleId']),
      productId: serializer.fromJson<int>(json['productId']),
      name: serializer.fromJson<String>(json['name']),
      qtyMilli: serializer.fromJson<int>(json['qtyMilli']),
      unitPriceCents: serializer.fromJson<int>(json['unitPriceCents']),
      totalCents: serializer.fromJson<int>(json['totalCents']),
      unitCostCents: serializer.fromJson<int?>(json['unitCostCents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'saleId': serializer.toJson<int>(saleId),
      'productId': serializer.toJson<int>(productId),
      'name': serializer.toJson<String>(name),
      'qtyMilli': serializer.toJson<int>(qtyMilli),
      'unitPriceCents': serializer.toJson<int>(unitPriceCents),
      'totalCents': serializer.toJson<int>(totalCents),
      'unitCostCents': serializer.toJson<int?>(unitCostCents),
    };
  }

  SaleItem copyWith({
    int? id,
    int? saleId,
    int? productId,
    String? name,
    int? qtyMilli,
    int? unitPriceCents,
    int? totalCents,
    Value<int?> unitCostCents = const Value.absent(),
  }) => SaleItem(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    productId: productId ?? this.productId,
    name: name ?? this.name,
    qtyMilli: qtyMilli ?? this.qtyMilli,
    unitPriceCents: unitPriceCents ?? this.unitPriceCents,
    totalCents: totalCents ?? this.totalCents,
    unitCostCents: unitCostCents.present
        ? unitCostCents.value
        : this.unitCostCents,
  );
  SaleItem copyWithCompanion(SaleItemsCompanion data) {
    return SaleItem(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      productId: data.productId.present ? data.productId.value : this.productId,
      name: data.name.present ? data.name.value : this.name,
      qtyMilli: data.qtyMilli.present ? data.qtyMilli.value : this.qtyMilli,
      unitPriceCents: data.unitPriceCents.present
          ? data.unitPriceCents.value
          : this.unitPriceCents,
      totalCents: data.totalCents.present
          ? data.totalCents.value
          : this.totalCents,
      unitCostCents: data.unitCostCents.present
          ? data.unitCostCents.value
          : this.unitCostCents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleItem(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('productId: $productId, ')
          ..write('name: $name, ')
          ..write('qtyMilli: $qtyMilli, ')
          ..write('unitPriceCents: $unitPriceCents, ')
          ..write('totalCents: $totalCents, ')
          ..write('unitCostCents: $unitCostCents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    saleId,
    productId,
    name,
    qtyMilli,
    unitPriceCents,
    totalCents,
    unitCostCents,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleItem &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.productId == this.productId &&
          other.name == this.name &&
          other.qtyMilli == this.qtyMilli &&
          other.unitPriceCents == this.unitPriceCents &&
          other.totalCents == this.totalCents &&
          other.unitCostCents == this.unitCostCents);
}

class SaleItemsCompanion extends UpdateCompanion<SaleItem> {
  final Value<int> id;
  final Value<int> saleId;
  final Value<int> productId;
  final Value<String> name;
  final Value<int> qtyMilli;
  final Value<int> unitPriceCents;
  final Value<int> totalCents;
  final Value<int?> unitCostCents;
  const SaleItemsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.productId = const Value.absent(),
    this.name = const Value.absent(),
    this.qtyMilli = const Value.absent(),
    this.unitPriceCents = const Value.absent(),
    this.totalCents = const Value.absent(),
    this.unitCostCents = const Value.absent(),
  });
  SaleItemsCompanion.insert({
    this.id = const Value.absent(),
    required int saleId,
    required int productId,
    required String name,
    required int qtyMilli,
    required int unitPriceCents,
    required int totalCents,
    this.unitCostCents = const Value.absent(),
  }) : saleId = Value(saleId),
       productId = Value(productId),
       name = Value(name),
       qtyMilli = Value(qtyMilli),
       unitPriceCents = Value(unitPriceCents),
       totalCents = Value(totalCents);
  static Insertable<SaleItem> custom({
    Expression<int>? id,
    Expression<int>? saleId,
    Expression<int>? productId,
    Expression<String>? name,
    Expression<int>? qtyMilli,
    Expression<int>? unitPriceCents,
    Expression<int>? totalCents,
    Expression<int>? unitCostCents,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (productId != null) 'product_id': productId,
      if (name != null) 'name': name,
      if (qtyMilli != null) 'qty_milli': qtyMilli,
      if (unitPriceCents != null) 'unit_price_cents': unitPriceCents,
      if (totalCents != null) 'total_cents': totalCents,
      if (unitCostCents != null) 'unit_cost_cents': unitCostCents,
    });
  }

  SaleItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? saleId,
    Value<int>? productId,
    Value<String>? name,
    Value<int>? qtyMilli,
    Value<int>? unitPriceCents,
    Value<int>? totalCents,
    Value<int?>? unitCostCents,
  }) {
    return SaleItemsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      qtyMilli: qtyMilli ?? this.qtyMilli,
      unitPriceCents: unitPriceCents ?? this.unitPriceCents,
      totalCents: totalCents ?? this.totalCents,
      unitCostCents: unitCostCents ?? this.unitCostCents,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<int>(saleId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (qtyMilli.present) {
      map['qty_milli'] = Variable<int>(qtyMilli.value);
    }
    if (unitPriceCents.present) {
      map['unit_price_cents'] = Variable<int>(unitPriceCents.value);
    }
    if (totalCents.present) {
      map['total_cents'] = Variable<int>(totalCents.value);
    }
    if (unitCostCents.present) {
      map['unit_cost_cents'] = Variable<int>(unitCostCents.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleItemsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('productId: $productId, ')
          ..write('name: $name, ')
          ..write('qtyMilli: $qtyMilli, ')
          ..write('unitPriceCents: $unitPriceCents, ')
          ..write('totalCents: $totalCents, ')
          ..write('unitCostCents: $unitCostCents')
          ..write(')'))
        .toString();
  }
}

class $PaymentsTable extends Payments with TableInfo<$PaymentsTable, Payment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<int> saleId = GeneratedColumn<int>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sales (id)',
    ),
  );
  static const VerificationMeta _railMeta = const VerificationMeta('rail');
  @override
  late final GeneratedColumn<String> rail = GeneratedColumn<String>(
    'rail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changeCentsMeta = const VerificationMeta(
    'changeCents',
  );
  @override
  late final GeneratedColumn<int> changeCents = GeneratedColumn<int>(
    'change_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('settled'),
  );
  static const VerificationMeta _satsMeta = const VerificationMeta('sats');
  @override
  late final GeneratedColumn<int> sats = GeneratedColumn<int>(
    'sats',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rateCentsMeta = const VerificationMeta(
    'rateCents',
  );
  @override
  late final GeneratedColumn<int> rateCents = GeneratedColumn<int>(
    'rate_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _settledAtMeta = const VerificationMeta(
    'settledAt',
  );
  @override
  late final GeneratedColumn<DateTime> settledAt = GeneratedColumn<DateTime>(
    'settled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extIdMeta = const VerificationMeta('extId');
  @override
  late final GeneratedColumn<String> extId = GeneratedColumn<String>(
    'ext_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cash_sessions (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    rail,
    amountCents,
    changeCents,
    ref,
    createdAt,
    status,
    sats,
    rateCents,
    settledAt,
    extId,
    sessionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Payment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('rail')) {
      context.handle(
        _railMeta,
        rail.isAcceptableOrUnknown(data['rail']!, _railMeta),
      );
    } else if (isInserting) {
      context.missing(_railMeta);
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('change_cents')) {
      context.handle(
        _changeCentsMeta,
        changeCents.isAcceptableOrUnknown(
          data['change_cents']!,
          _changeCentsMeta,
        ),
      );
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('sats')) {
      context.handle(
        _satsMeta,
        sats.isAcceptableOrUnknown(data['sats']!, _satsMeta),
      );
    }
    if (data.containsKey('rate_cents')) {
      context.handle(
        _rateCentsMeta,
        rateCents.isAcceptableOrUnknown(data['rate_cents']!, _rateCentsMeta),
      );
    }
    if (data.containsKey('settled_at')) {
      context.handle(
        _settledAtMeta,
        settledAt.isAcceptableOrUnknown(data['settled_at']!, _settledAtMeta),
      );
    }
    if (data.containsKey('ext_id')) {
      context.handle(
        _extIdMeta,
        extId.isAcceptableOrUnknown(data['ext_id']!, _extIdMeta),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Payment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Payment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_id'],
      )!,
      rail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rail'],
      )!,
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      changeCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}change_cents'],
      )!,
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      sats: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sats'],
      ),
      rateCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_cents'],
      ),
      settledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}settled_at'],
      ),
      extId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ext_id'],
      ),
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      ),
    );
  }

  @override
  $PaymentsTable createAlias(String alias) {
    return $PaymentsTable(attachedDatabase, alias);
  }
}

class Payment extends DataClass implements Insertable<Payment> {
  final int id;
  final int saleId;
  final String rail;
  final int amountCents;
  final int changeCents;
  final String? ref;
  final DateTime createdAt;
  final String status;
  final int? sats;
  final int? rateCents;
  final DateTime? settledAt;
  final String? extId;
  final int? sessionId;
  const Payment({
    required this.id,
    required this.saleId,
    required this.rail,
    required this.amountCents,
    required this.changeCents,
    this.ref,
    required this.createdAt,
    required this.status,
    this.sats,
    this.rateCents,
    this.settledAt,
    this.extId,
    this.sessionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sale_id'] = Variable<int>(saleId);
    map['rail'] = Variable<String>(rail);
    map['amount_cents'] = Variable<int>(amountCents);
    map['change_cents'] = Variable<int>(changeCents);
    if (!nullToAbsent || ref != null) {
      map['ref'] = Variable<String>(ref);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || sats != null) {
      map['sats'] = Variable<int>(sats);
    }
    if (!nullToAbsent || rateCents != null) {
      map['rate_cents'] = Variable<int>(rateCents);
    }
    if (!nullToAbsent || settledAt != null) {
      map['settled_at'] = Variable<DateTime>(settledAt);
    }
    if (!nullToAbsent || extId != null) {
      map['ext_id'] = Variable<String>(extId);
    }
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<int>(sessionId);
    }
    return map;
  }

  PaymentsCompanion toCompanion(bool nullToAbsent) {
    return PaymentsCompanion(
      id: Value(id),
      saleId: Value(saleId),
      rail: Value(rail),
      amountCents: Value(amountCents),
      changeCents: Value(changeCents),
      ref: ref == null && nullToAbsent ? const Value.absent() : Value(ref),
      createdAt: Value(createdAt),
      status: Value(status),
      sats: sats == null && nullToAbsent ? const Value.absent() : Value(sats),
      rateCents: rateCents == null && nullToAbsent
          ? const Value.absent()
          : Value(rateCents),
      settledAt: settledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(settledAt),
      extId: extId == null && nullToAbsent
          ? const Value.absent()
          : Value(extId),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
    );
  }

  factory Payment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Payment(
      id: serializer.fromJson<int>(json['id']),
      saleId: serializer.fromJson<int>(json['saleId']),
      rail: serializer.fromJson<String>(json['rail']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      changeCents: serializer.fromJson<int>(json['changeCents']),
      ref: serializer.fromJson<String?>(json['ref']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      status: serializer.fromJson<String>(json['status']),
      sats: serializer.fromJson<int?>(json['sats']),
      rateCents: serializer.fromJson<int?>(json['rateCents']),
      settledAt: serializer.fromJson<DateTime?>(json['settledAt']),
      extId: serializer.fromJson<String?>(json['extId']),
      sessionId: serializer.fromJson<int?>(json['sessionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'saleId': serializer.toJson<int>(saleId),
      'rail': serializer.toJson<String>(rail),
      'amountCents': serializer.toJson<int>(amountCents),
      'changeCents': serializer.toJson<int>(changeCents),
      'ref': serializer.toJson<String?>(ref),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'status': serializer.toJson<String>(status),
      'sats': serializer.toJson<int?>(sats),
      'rateCents': serializer.toJson<int?>(rateCents),
      'settledAt': serializer.toJson<DateTime?>(settledAt),
      'extId': serializer.toJson<String?>(extId),
      'sessionId': serializer.toJson<int?>(sessionId),
    };
  }

  Payment copyWith({
    int? id,
    int? saleId,
    String? rail,
    int? amountCents,
    int? changeCents,
    Value<String?> ref = const Value.absent(),
    DateTime? createdAt,
    String? status,
    Value<int?> sats = const Value.absent(),
    Value<int?> rateCents = const Value.absent(),
    Value<DateTime?> settledAt = const Value.absent(),
    Value<String?> extId = const Value.absent(),
    Value<int?> sessionId = const Value.absent(),
  }) => Payment(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    rail: rail ?? this.rail,
    amountCents: amountCents ?? this.amountCents,
    changeCents: changeCents ?? this.changeCents,
    ref: ref.present ? ref.value : this.ref,
    createdAt: createdAt ?? this.createdAt,
    status: status ?? this.status,
    sats: sats.present ? sats.value : this.sats,
    rateCents: rateCents.present ? rateCents.value : this.rateCents,
    settledAt: settledAt.present ? settledAt.value : this.settledAt,
    extId: extId.present ? extId.value : this.extId,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
  );
  Payment copyWithCompanion(PaymentsCompanion data) {
    return Payment(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      rail: data.rail.present ? data.rail.value : this.rail,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      changeCents: data.changeCents.present
          ? data.changeCents.value
          : this.changeCents,
      ref: data.ref.present ? data.ref.value : this.ref,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      status: data.status.present ? data.status.value : this.status,
      sats: data.sats.present ? data.sats.value : this.sats,
      rateCents: data.rateCents.present ? data.rateCents.value : this.rateCents,
      settledAt: data.settledAt.present ? data.settledAt.value : this.settledAt,
      extId: data.extId.present ? data.extId.value : this.extId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Payment(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('rail: $rail, ')
          ..write('amountCents: $amountCents, ')
          ..write('changeCents: $changeCents, ')
          ..write('ref: $ref, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('sats: $sats, ')
          ..write('rateCents: $rateCents, ')
          ..write('settledAt: $settledAt, ')
          ..write('extId: $extId, ')
          ..write('sessionId: $sessionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    saleId,
    rail,
    amountCents,
    changeCents,
    ref,
    createdAt,
    status,
    sats,
    rateCents,
    settledAt,
    extId,
    sessionId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Payment &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.rail == this.rail &&
          other.amountCents == this.amountCents &&
          other.changeCents == this.changeCents &&
          other.ref == this.ref &&
          other.createdAt == this.createdAt &&
          other.status == this.status &&
          other.sats == this.sats &&
          other.rateCents == this.rateCents &&
          other.settledAt == this.settledAt &&
          other.extId == this.extId &&
          other.sessionId == this.sessionId);
}

class PaymentsCompanion extends UpdateCompanion<Payment> {
  final Value<int> id;
  final Value<int> saleId;
  final Value<String> rail;
  final Value<int> amountCents;
  final Value<int> changeCents;
  final Value<String?> ref;
  final Value<DateTime> createdAt;
  final Value<String> status;
  final Value<int?> sats;
  final Value<int?> rateCents;
  final Value<DateTime?> settledAt;
  final Value<String?> extId;
  final Value<int?> sessionId;
  const PaymentsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.rail = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.changeCents = const Value.absent(),
    this.ref = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
    this.sats = const Value.absent(),
    this.rateCents = const Value.absent(),
    this.settledAt = const Value.absent(),
    this.extId = const Value.absent(),
    this.sessionId = const Value.absent(),
  });
  PaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int saleId,
    required String rail,
    required int amountCents,
    this.changeCents = const Value.absent(),
    this.ref = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
    this.sats = const Value.absent(),
    this.rateCents = const Value.absent(),
    this.settledAt = const Value.absent(),
    this.extId = const Value.absent(),
    this.sessionId = const Value.absent(),
  }) : saleId = Value(saleId),
       rail = Value(rail),
       amountCents = Value(amountCents);
  static Insertable<Payment> custom({
    Expression<int>? id,
    Expression<int>? saleId,
    Expression<String>? rail,
    Expression<int>? amountCents,
    Expression<int>? changeCents,
    Expression<String>? ref,
    Expression<DateTime>? createdAt,
    Expression<String>? status,
    Expression<int>? sats,
    Expression<int>? rateCents,
    Expression<DateTime>? settledAt,
    Expression<String>? extId,
    Expression<int>? sessionId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (rail != null) 'rail': rail,
      if (amountCents != null) 'amount_cents': amountCents,
      if (changeCents != null) 'change_cents': changeCents,
      if (ref != null) 'ref': ref,
      if (createdAt != null) 'created_at': createdAt,
      if (status != null) 'status': status,
      if (sats != null) 'sats': sats,
      if (rateCents != null) 'rate_cents': rateCents,
      if (settledAt != null) 'settled_at': settledAt,
      if (extId != null) 'ext_id': extId,
      if (sessionId != null) 'session_id': sessionId,
    });
  }

  PaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? saleId,
    Value<String>? rail,
    Value<int>? amountCents,
    Value<int>? changeCents,
    Value<String?>? ref,
    Value<DateTime>? createdAt,
    Value<String>? status,
    Value<int?>? sats,
    Value<int?>? rateCents,
    Value<DateTime?>? settledAt,
    Value<String?>? extId,
    Value<int?>? sessionId,
  }) {
    return PaymentsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      rail: rail ?? this.rail,
      amountCents: amountCents ?? this.amountCents,
      changeCents: changeCents ?? this.changeCents,
      ref: ref ?? this.ref,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      sats: sats ?? this.sats,
      rateCents: rateCents ?? this.rateCents,
      settledAt: settledAt ?? this.settledAt,
      extId: extId ?? this.extId,
      sessionId: sessionId ?? this.sessionId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<int>(saleId.value);
    }
    if (rail.present) {
      map['rail'] = Variable<String>(rail.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
    }
    if (changeCents.present) {
      map['change_cents'] = Variable<int>(changeCents.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (sats.present) {
      map['sats'] = Variable<int>(sats.value);
    }
    if (rateCents.present) {
      map['rate_cents'] = Variable<int>(rateCents.value);
    }
    if (settledAt.present) {
      map['settled_at'] = Variable<DateTime>(settledAt.value);
    }
    if (extId.present) {
      map['ext_id'] = Variable<String>(extId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('rail: $rail, ')
          ..write('amountCents: $amountCents, ')
          ..write('changeCents: $changeCents, ')
          ..write('ref: $ref, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('sats: $sats, ')
          ..write('rateCents: $rateCents, ')
          ..write('settledAt: $settledAt, ')
          ..write('extId: $extId, ')
          ..write('sessionId: $sessionId')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StableChargesTable extends StableCharges
    with TableInfo<$StableChargesTable, StableCharge> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StableChargesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _paymentIdMeta = const VerificationMeta(
    'paymentId',
  );
  @override
  late final GeneratedColumn<int> paymentId = GeneratedColumn<int>(
    'payment_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES payments (id)',
    ),
  );
  static const VerificationMeta _chargeIdMeta = const VerificationMeta(
    'chargeId',
  );
  @override
  late final GeneratedColumn<String> chargeId = GeneratedColumn<String>(
    'charge_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tokenContractMeta = const VerificationMeta(
    'tokenContract',
  );
  @override
  late final GeneratedColumn<String> tokenContract = GeneratedColumn<String>(
    'token_contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payAddressMeta = const VerificationMeta(
    'payAddress',
  );
  @override
  late final GeneratedColumn<String> payAddress = GeneratedColumn<String>(
    'pay_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<String> units = GeneratedColumn<String>(
    'units',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feeUnitsMeta = const VerificationMeta(
    'feeUnits',
  );
  @override
  late final GeneratedColumn<String> feeUnits = GeneratedColumn<String>(
    'fee_units',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalUnitsMeta = const VerificationMeta(
    'totalUnits',
  );
  @override
  late final GeneratedColumn<String> totalUnits = GeneratedColumn<String>(
    'total_units',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creditedUnitsMeta = const VerificationMeta(
    'creditedUnits',
  );
  @override
  late final GeneratedColumn<String> creditedUnits = GeneratedColumn<String>(
    'credited_units',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('0'),
  );
  static const VerificationMeta _rateE6Meta = const VerificationMeta('rateE6');
  @override
  late final GeneratedColumn<int> rateE6 = GeneratedColumn<int>(
    'rate_e6',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startBlockMeta = const VerificationMeta(
    'startBlock',
  );
  @override
  late final GeneratedColumn<int> startBlock = GeneratedColumn<int>(
    'start_block',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _networkMeta = const VerificationMeta(
    'network',
  );
  @override
  late final GeneratedColumn<String> network = GeneratedColumn<String>(
    'network',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('polygon'),
  );
  static const VerificationMeta _shopMeta = const VerificationMeta('shop');
  @override
  late final GeneratedColumn<String> shop = GeneratedColumn<String>(
    'shop',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exchangeSlotMeta = const VerificationMeta(
    'exchangeSlot',
  );
  @override
  late final GeneratedColumn<int> exchangeSlot = GeneratedColumn<int>(
    'exchange_slot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    paymentId,
    chargeId,
    token,
    tokenContract,
    payAddress,
    units,
    feeUnits,
    totalUnits,
    creditedUnits,
    rateE6,
    expiresAt,
    startBlock,
    note,
    network,
    shop,
    exchangeSlot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stable_charges';
  @override
  VerificationContext validateIntegrity(
    Insertable<StableCharge> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('payment_id')) {
      context.handle(
        _paymentIdMeta,
        paymentId.isAcceptableOrUnknown(data['payment_id']!, _paymentIdMeta),
      );
    }
    if (data.containsKey('charge_id')) {
      context.handle(
        _chargeIdMeta,
        chargeId.isAcceptableOrUnknown(data['charge_id']!, _chargeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chargeIdMeta);
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('token_contract')) {
      context.handle(
        _tokenContractMeta,
        tokenContract.isAcceptableOrUnknown(
          data['token_contract']!,
          _tokenContractMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tokenContractMeta);
    }
    if (data.containsKey('pay_address')) {
      context.handle(
        _payAddressMeta,
        payAddress.isAcceptableOrUnknown(data['pay_address']!, _payAddressMeta),
      );
    } else if (isInserting) {
      context.missing(_payAddressMeta);
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    } else if (isInserting) {
      context.missing(_unitsMeta);
    }
    if (data.containsKey('fee_units')) {
      context.handle(
        _feeUnitsMeta,
        feeUnits.isAcceptableOrUnknown(data['fee_units']!, _feeUnitsMeta),
      );
    } else if (isInserting) {
      context.missing(_feeUnitsMeta);
    }
    if (data.containsKey('total_units')) {
      context.handle(
        _totalUnitsMeta,
        totalUnits.isAcceptableOrUnknown(data['total_units']!, _totalUnitsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalUnitsMeta);
    }
    if (data.containsKey('credited_units')) {
      context.handle(
        _creditedUnitsMeta,
        creditedUnits.isAcceptableOrUnknown(
          data['credited_units']!,
          _creditedUnitsMeta,
        ),
      );
    }
    if (data.containsKey('rate_e6')) {
      context.handle(
        _rateE6Meta,
        rateE6.isAcceptableOrUnknown(data['rate_e6']!, _rateE6Meta),
      );
    } else if (isInserting) {
      context.missing(_rateE6Meta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('start_block')) {
      context.handle(
        _startBlockMeta,
        startBlock.isAcceptableOrUnknown(data['start_block']!, _startBlockMeta),
      );
    } else if (isInserting) {
      context.missing(_startBlockMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('network')) {
      context.handle(
        _networkMeta,
        network.isAcceptableOrUnknown(data['network']!, _networkMeta),
      );
    }
    if (data.containsKey('shop')) {
      context.handle(
        _shopMeta,
        shop.isAcceptableOrUnknown(data['shop']!, _shopMeta),
      );
    }
    if (data.containsKey('exchange_slot')) {
      context.handle(
        _exchangeSlotMeta,
        exchangeSlot.isAcceptableOrUnknown(
          data['exchange_slot']!,
          _exchangeSlotMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {paymentId};
  @override
  StableCharge map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StableCharge(
      paymentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payment_id'],
      )!,
      chargeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}charge_id'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      tokenContract: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token_contract'],
      )!,
      payAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pay_address'],
      )!,
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}units'],
      )!,
      feeUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fee_units'],
      )!,
      totalUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}total_units'],
      )!,
      creditedUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}credited_units'],
      )!,
      rateE6: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_e6'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      )!,
      startBlock: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_block'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      network: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}network'],
      )!,
      shop: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop'],
      ),
      exchangeSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exchange_slot'],
      ),
    );
  }

  @override
  $StableChargesTable createAlias(String alias) {
    return $StableChargesTable(attachedDatabase, alias);
  }
}

class StableCharge extends DataClass implements Insertable<StableCharge> {
  final int paymentId;
  final String chargeId;
  final String token;
  final String tokenContract;
  final String payAddress;
  final String units;
  final String feeUnits;
  final String totalUnits;
  final String creditedUnits;
  final int rateE6;
  final DateTime expiresAt;
  final int startBlock;
  final String? note;
  final String network;
  final String? shop;
  final int? exchangeSlot;
  const StableCharge({
    required this.paymentId,
    required this.chargeId,
    required this.token,
    required this.tokenContract,
    required this.payAddress,
    required this.units,
    required this.feeUnits,
    required this.totalUnits,
    required this.creditedUnits,
    required this.rateE6,
    required this.expiresAt,
    required this.startBlock,
    this.note,
    required this.network,
    this.shop,
    this.exchangeSlot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['payment_id'] = Variable<int>(paymentId);
    map['charge_id'] = Variable<String>(chargeId);
    map['token'] = Variable<String>(token);
    map['token_contract'] = Variable<String>(tokenContract);
    map['pay_address'] = Variable<String>(payAddress);
    map['units'] = Variable<String>(units);
    map['fee_units'] = Variable<String>(feeUnits);
    map['total_units'] = Variable<String>(totalUnits);
    map['credited_units'] = Variable<String>(creditedUnits);
    map['rate_e6'] = Variable<int>(rateE6);
    map['expires_at'] = Variable<DateTime>(expiresAt);
    map['start_block'] = Variable<int>(startBlock);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['network'] = Variable<String>(network);
    if (!nullToAbsent || shop != null) {
      map['shop'] = Variable<String>(shop);
    }
    if (!nullToAbsent || exchangeSlot != null) {
      map['exchange_slot'] = Variable<int>(exchangeSlot);
    }
    return map;
  }

  StableChargesCompanion toCompanion(bool nullToAbsent) {
    return StableChargesCompanion(
      paymentId: Value(paymentId),
      chargeId: Value(chargeId),
      token: Value(token),
      tokenContract: Value(tokenContract),
      payAddress: Value(payAddress),
      units: Value(units),
      feeUnits: Value(feeUnits),
      totalUnits: Value(totalUnits),
      creditedUnits: Value(creditedUnits),
      rateE6: Value(rateE6),
      expiresAt: Value(expiresAt),
      startBlock: Value(startBlock),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      network: Value(network),
      shop: shop == null && nullToAbsent ? const Value.absent() : Value(shop),
      exchangeSlot: exchangeSlot == null && nullToAbsent
          ? const Value.absent()
          : Value(exchangeSlot),
    );
  }

  factory StableCharge.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StableCharge(
      paymentId: serializer.fromJson<int>(json['paymentId']),
      chargeId: serializer.fromJson<String>(json['chargeId']),
      token: serializer.fromJson<String>(json['token']),
      tokenContract: serializer.fromJson<String>(json['tokenContract']),
      payAddress: serializer.fromJson<String>(json['payAddress']),
      units: serializer.fromJson<String>(json['units']),
      feeUnits: serializer.fromJson<String>(json['feeUnits']),
      totalUnits: serializer.fromJson<String>(json['totalUnits']),
      creditedUnits: serializer.fromJson<String>(json['creditedUnits']),
      rateE6: serializer.fromJson<int>(json['rateE6']),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
      startBlock: serializer.fromJson<int>(json['startBlock']),
      note: serializer.fromJson<String?>(json['note']),
      network: serializer.fromJson<String>(json['network']),
      shop: serializer.fromJson<String?>(json['shop']),
      exchangeSlot: serializer.fromJson<int?>(json['exchangeSlot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'paymentId': serializer.toJson<int>(paymentId),
      'chargeId': serializer.toJson<String>(chargeId),
      'token': serializer.toJson<String>(token),
      'tokenContract': serializer.toJson<String>(tokenContract),
      'payAddress': serializer.toJson<String>(payAddress),
      'units': serializer.toJson<String>(units),
      'feeUnits': serializer.toJson<String>(feeUnits),
      'totalUnits': serializer.toJson<String>(totalUnits),
      'creditedUnits': serializer.toJson<String>(creditedUnits),
      'rateE6': serializer.toJson<int>(rateE6),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
      'startBlock': serializer.toJson<int>(startBlock),
      'note': serializer.toJson<String?>(note),
      'network': serializer.toJson<String>(network),
      'shop': serializer.toJson<String?>(shop),
      'exchangeSlot': serializer.toJson<int?>(exchangeSlot),
    };
  }

  StableCharge copyWith({
    int? paymentId,
    String? chargeId,
    String? token,
    String? tokenContract,
    String? payAddress,
    String? units,
    String? feeUnits,
    String? totalUnits,
    String? creditedUnits,
    int? rateE6,
    DateTime? expiresAt,
    int? startBlock,
    Value<String?> note = const Value.absent(),
    String? network,
    Value<String?> shop = const Value.absent(),
    Value<int?> exchangeSlot = const Value.absent(),
  }) => StableCharge(
    paymentId: paymentId ?? this.paymentId,
    chargeId: chargeId ?? this.chargeId,
    token: token ?? this.token,
    tokenContract: tokenContract ?? this.tokenContract,
    payAddress: payAddress ?? this.payAddress,
    units: units ?? this.units,
    feeUnits: feeUnits ?? this.feeUnits,
    totalUnits: totalUnits ?? this.totalUnits,
    creditedUnits: creditedUnits ?? this.creditedUnits,
    rateE6: rateE6 ?? this.rateE6,
    expiresAt: expiresAt ?? this.expiresAt,
    startBlock: startBlock ?? this.startBlock,
    note: note.present ? note.value : this.note,
    network: network ?? this.network,
    shop: shop.present ? shop.value : this.shop,
    exchangeSlot: exchangeSlot.present ? exchangeSlot.value : this.exchangeSlot,
  );
  StableCharge copyWithCompanion(StableChargesCompanion data) {
    return StableCharge(
      paymentId: data.paymentId.present ? data.paymentId.value : this.paymentId,
      chargeId: data.chargeId.present ? data.chargeId.value : this.chargeId,
      token: data.token.present ? data.token.value : this.token,
      tokenContract: data.tokenContract.present
          ? data.tokenContract.value
          : this.tokenContract,
      payAddress: data.payAddress.present
          ? data.payAddress.value
          : this.payAddress,
      units: data.units.present ? data.units.value : this.units,
      feeUnits: data.feeUnits.present ? data.feeUnits.value : this.feeUnits,
      totalUnits: data.totalUnits.present
          ? data.totalUnits.value
          : this.totalUnits,
      creditedUnits: data.creditedUnits.present
          ? data.creditedUnits.value
          : this.creditedUnits,
      rateE6: data.rateE6.present ? data.rateE6.value : this.rateE6,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      startBlock: data.startBlock.present
          ? data.startBlock.value
          : this.startBlock,
      note: data.note.present ? data.note.value : this.note,
      network: data.network.present ? data.network.value : this.network,
      shop: data.shop.present ? data.shop.value : this.shop,
      exchangeSlot: data.exchangeSlot.present
          ? data.exchangeSlot.value
          : this.exchangeSlot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StableCharge(')
          ..write('paymentId: $paymentId, ')
          ..write('chargeId: $chargeId, ')
          ..write('token: $token, ')
          ..write('tokenContract: $tokenContract, ')
          ..write('payAddress: $payAddress, ')
          ..write('units: $units, ')
          ..write('feeUnits: $feeUnits, ')
          ..write('totalUnits: $totalUnits, ')
          ..write('creditedUnits: $creditedUnits, ')
          ..write('rateE6: $rateE6, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('startBlock: $startBlock, ')
          ..write('note: $note, ')
          ..write('network: $network, ')
          ..write('shop: $shop, ')
          ..write('exchangeSlot: $exchangeSlot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    paymentId,
    chargeId,
    token,
    tokenContract,
    payAddress,
    units,
    feeUnits,
    totalUnits,
    creditedUnits,
    rateE6,
    expiresAt,
    startBlock,
    note,
    network,
    shop,
    exchangeSlot,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StableCharge &&
          other.paymentId == this.paymentId &&
          other.chargeId == this.chargeId &&
          other.token == this.token &&
          other.tokenContract == this.tokenContract &&
          other.payAddress == this.payAddress &&
          other.units == this.units &&
          other.feeUnits == this.feeUnits &&
          other.totalUnits == this.totalUnits &&
          other.creditedUnits == this.creditedUnits &&
          other.rateE6 == this.rateE6 &&
          other.expiresAt == this.expiresAt &&
          other.startBlock == this.startBlock &&
          other.note == this.note &&
          other.network == this.network &&
          other.shop == this.shop &&
          other.exchangeSlot == this.exchangeSlot);
}

class StableChargesCompanion extends UpdateCompanion<StableCharge> {
  final Value<int> paymentId;
  final Value<String> chargeId;
  final Value<String> token;
  final Value<String> tokenContract;
  final Value<String> payAddress;
  final Value<String> units;
  final Value<String> feeUnits;
  final Value<String> totalUnits;
  final Value<String> creditedUnits;
  final Value<int> rateE6;
  final Value<DateTime> expiresAt;
  final Value<int> startBlock;
  final Value<String?> note;
  final Value<String> network;
  final Value<String?> shop;
  final Value<int?> exchangeSlot;
  const StableChargesCompanion({
    this.paymentId = const Value.absent(),
    this.chargeId = const Value.absent(),
    this.token = const Value.absent(),
    this.tokenContract = const Value.absent(),
    this.payAddress = const Value.absent(),
    this.units = const Value.absent(),
    this.feeUnits = const Value.absent(),
    this.totalUnits = const Value.absent(),
    this.creditedUnits = const Value.absent(),
    this.rateE6 = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.startBlock = const Value.absent(),
    this.note = const Value.absent(),
    this.network = const Value.absent(),
    this.shop = const Value.absent(),
    this.exchangeSlot = const Value.absent(),
  });
  StableChargesCompanion.insert({
    this.paymentId = const Value.absent(),
    required String chargeId,
    required String token,
    required String tokenContract,
    required String payAddress,
    required String units,
    required String feeUnits,
    required String totalUnits,
    this.creditedUnits = const Value.absent(),
    required int rateE6,
    required DateTime expiresAt,
    required int startBlock,
    this.note = const Value.absent(),
    this.network = const Value.absent(),
    this.shop = const Value.absent(),
    this.exchangeSlot = const Value.absent(),
  }) : chargeId = Value(chargeId),
       token = Value(token),
       tokenContract = Value(tokenContract),
       payAddress = Value(payAddress),
       units = Value(units),
       feeUnits = Value(feeUnits),
       totalUnits = Value(totalUnits),
       rateE6 = Value(rateE6),
       expiresAt = Value(expiresAt),
       startBlock = Value(startBlock);
  static Insertable<StableCharge> custom({
    Expression<int>? paymentId,
    Expression<String>? chargeId,
    Expression<String>? token,
    Expression<String>? tokenContract,
    Expression<String>? payAddress,
    Expression<String>? units,
    Expression<String>? feeUnits,
    Expression<String>? totalUnits,
    Expression<String>? creditedUnits,
    Expression<int>? rateE6,
    Expression<DateTime>? expiresAt,
    Expression<int>? startBlock,
    Expression<String>? note,
    Expression<String>? network,
    Expression<String>? shop,
    Expression<int>? exchangeSlot,
  }) {
    return RawValuesInsertable({
      if (paymentId != null) 'payment_id': paymentId,
      if (chargeId != null) 'charge_id': chargeId,
      if (token != null) 'token': token,
      if (tokenContract != null) 'token_contract': tokenContract,
      if (payAddress != null) 'pay_address': payAddress,
      if (units != null) 'units': units,
      if (feeUnits != null) 'fee_units': feeUnits,
      if (totalUnits != null) 'total_units': totalUnits,
      if (creditedUnits != null) 'credited_units': creditedUnits,
      if (rateE6 != null) 'rate_e6': rateE6,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (startBlock != null) 'start_block': startBlock,
      if (note != null) 'note': note,
      if (network != null) 'network': network,
      if (shop != null) 'shop': shop,
      if (exchangeSlot != null) 'exchange_slot': exchangeSlot,
    });
  }

  StableChargesCompanion copyWith({
    Value<int>? paymentId,
    Value<String>? chargeId,
    Value<String>? token,
    Value<String>? tokenContract,
    Value<String>? payAddress,
    Value<String>? units,
    Value<String>? feeUnits,
    Value<String>? totalUnits,
    Value<String>? creditedUnits,
    Value<int>? rateE6,
    Value<DateTime>? expiresAt,
    Value<int>? startBlock,
    Value<String?>? note,
    Value<String>? network,
    Value<String?>? shop,
    Value<int?>? exchangeSlot,
  }) {
    return StableChargesCompanion(
      paymentId: paymentId ?? this.paymentId,
      chargeId: chargeId ?? this.chargeId,
      token: token ?? this.token,
      tokenContract: tokenContract ?? this.tokenContract,
      payAddress: payAddress ?? this.payAddress,
      units: units ?? this.units,
      feeUnits: feeUnits ?? this.feeUnits,
      totalUnits: totalUnits ?? this.totalUnits,
      creditedUnits: creditedUnits ?? this.creditedUnits,
      rateE6: rateE6 ?? this.rateE6,
      expiresAt: expiresAt ?? this.expiresAt,
      startBlock: startBlock ?? this.startBlock,
      note: note ?? this.note,
      network: network ?? this.network,
      shop: shop ?? this.shop,
      exchangeSlot: exchangeSlot ?? this.exchangeSlot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (paymentId.present) {
      map['payment_id'] = Variable<int>(paymentId.value);
    }
    if (chargeId.present) {
      map['charge_id'] = Variable<String>(chargeId.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (tokenContract.present) {
      map['token_contract'] = Variable<String>(tokenContract.value);
    }
    if (payAddress.present) {
      map['pay_address'] = Variable<String>(payAddress.value);
    }
    if (units.present) {
      map['units'] = Variable<String>(units.value);
    }
    if (feeUnits.present) {
      map['fee_units'] = Variable<String>(feeUnits.value);
    }
    if (totalUnits.present) {
      map['total_units'] = Variable<String>(totalUnits.value);
    }
    if (creditedUnits.present) {
      map['credited_units'] = Variable<String>(creditedUnits.value);
    }
    if (rateE6.present) {
      map['rate_e6'] = Variable<int>(rateE6.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (startBlock.present) {
      map['start_block'] = Variable<int>(startBlock.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (network.present) {
      map['network'] = Variable<String>(network.value);
    }
    if (shop.present) {
      map['shop'] = Variable<String>(shop.value);
    }
    if (exchangeSlot.present) {
      map['exchange_slot'] = Variable<int>(exchangeSlot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StableChargesCompanion(')
          ..write('paymentId: $paymentId, ')
          ..write('chargeId: $chargeId, ')
          ..write('token: $token, ')
          ..write('tokenContract: $tokenContract, ')
          ..write('payAddress: $payAddress, ')
          ..write('units: $units, ')
          ..write('feeUnits: $feeUnits, ')
          ..write('totalUnits: $totalUnits, ')
          ..write('creditedUnits: $creditedUnits, ')
          ..write('rateE6: $rateE6, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('startBlock: $startBlock, ')
          ..write('note: $note, ')
          ..write('network: $network, ')
          ..write('shop: $shop, ')
          ..write('exchangeSlot: $exchangeSlot')
          ..write(')'))
        .toString();
  }
}

class $StableTransfersTable extends StableTransfers
    with TableInfo<$StableTransfersTable, StableTransfer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StableTransfersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _txLogMeta = const VerificationMeta('txLog');
  @override
  late final GeneratedColumn<String> txLog = GeneratedColumn<String>(
    'tx_log',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chargeIdMeta = const VerificationMeta(
    'chargeId',
  );
  @override
  late final GeneratedColumn<String> chargeId = GeneratedColumn<String>(
    'charge_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stable_charges (charge_id)',
    ),
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<String> units = GeneratedColumn<String>(
    'units',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blockNumberMeta = const VerificationMeta(
    'blockNumber',
  );
  @override
  late final GeneratedColumn<int> blockNumber = GeneratedColumn<int>(
    'block_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lateMeta = const VerificationMeta('late');
  @override
  late final GeneratedColumn<bool> late = GeneratedColumn<bool>(
    'late',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("late" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    txLog,
    chargeId,
    units,
    blockNumber,
    late,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stable_transfers';
  @override
  VerificationContext validateIntegrity(
    Insertable<StableTransfer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tx_log')) {
      context.handle(
        _txLogMeta,
        txLog.isAcceptableOrUnknown(data['tx_log']!, _txLogMeta),
      );
    } else if (isInserting) {
      context.missing(_txLogMeta);
    }
    if (data.containsKey('charge_id')) {
      context.handle(
        _chargeIdMeta,
        chargeId.isAcceptableOrUnknown(data['charge_id']!, _chargeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chargeIdMeta);
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    } else if (isInserting) {
      context.missing(_unitsMeta);
    }
    if (data.containsKey('block_number')) {
      context.handle(
        _blockNumberMeta,
        blockNumber.isAcceptableOrUnknown(
          data['block_number']!,
          _blockNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_blockNumberMeta);
    }
    if (data.containsKey('late')) {
      context.handle(
        _lateMeta,
        late.isAcceptableOrUnknown(data['late']!, _lateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {txLog};
  @override
  StableTransfer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StableTransfer(
      txLog: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tx_log'],
      )!,
      chargeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}charge_id'],
      )!,
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}units'],
      )!,
      blockNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}block_number'],
      )!,
      late: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}late'],
      )!,
    );
  }

  @override
  $StableTransfersTable createAlias(String alias) {
    return $StableTransfersTable(attachedDatabase, alias);
  }
}

class StableTransfer extends DataClass implements Insertable<StableTransfer> {
  final String txLog;
  final String chargeId;
  final String units;
  final int blockNumber;
  final bool late;
  const StableTransfer({
    required this.txLog,
    required this.chargeId,
    required this.units,
    required this.blockNumber,
    required this.late,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tx_log'] = Variable<String>(txLog);
    map['charge_id'] = Variable<String>(chargeId);
    map['units'] = Variable<String>(units);
    map['block_number'] = Variable<int>(blockNumber);
    map['late'] = Variable<bool>(late);
    return map;
  }

  StableTransfersCompanion toCompanion(bool nullToAbsent) {
    return StableTransfersCompanion(
      txLog: Value(txLog),
      chargeId: Value(chargeId),
      units: Value(units),
      blockNumber: Value(blockNumber),
      late: Value(late),
    );
  }

  factory StableTransfer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StableTransfer(
      txLog: serializer.fromJson<String>(json['txLog']),
      chargeId: serializer.fromJson<String>(json['chargeId']),
      units: serializer.fromJson<String>(json['units']),
      blockNumber: serializer.fromJson<int>(json['blockNumber']),
      late: serializer.fromJson<bool>(json['late']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'txLog': serializer.toJson<String>(txLog),
      'chargeId': serializer.toJson<String>(chargeId),
      'units': serializer.toJson<String>(units),
      'blockNumber': serializer.toJson<int>(blockNumber),
      'late': serializer.toJson<bool>(late),
    };
  }

  StableTransfer copyWith({
    String? txLog,
    String? chargeId,
    String? units,
    int? blockNumber,
    bool? late,
  }) => StableTransfer(
    txLog: txLog ?? this.txLog,
    chargeId: chargeId ?? this.chargeId,
    units: units ?? this.units,
    blockNumber: blockNumber ?? this.blockNumber,
    late: late ?? this.late,
  );
  StableTransfer copyWithCompanion(StableTransfersCompanion data) {
    return StableTransfer(
      txLog: data.txLog.present ? data.txLog.value : this.txLog,
      chargeId: data.chargeId.present ? data.chargeId.value : this.chargeId,
      units: data.units.present ? data.units.value : this.units,
      blockNumber: data.blockNumber.present
          ? data.blockNumber.value
          : this.blockNumber,
      late: data.late.present ? data.late.value : this.late,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StableTransfer(')
          ..write('txLog: $txLog, ')
          ..write('chargeId: $chargeId, ')
          ..write('units: $units, ')
          ..write('blockNumber: $blockNumber, ')
          ..write('late: $late')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(txLog, chargeId, units, blockNumber, late);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StableTransfer &&
          other.txLog == this.txLog &&
          other.chargeId == this.chargeId &&
          other.units == this.units &&
          other.blockNumber == this.blockNumber &&
          other.late == this.late);
}

class StableTransfersCompanion extends UpdateCompanion<StableTransfer> {
  final Value<String> txLog;
  final Value<String> chargeId;
  final Value<String> units;
  final Value<int> blockNumber;
  final Value<bool> late;
  final Value<int> rowid;
  const StableTransfersCompanion({
    this.txLog = const Value.absent(),
    this.chargeId = const Value.absent(),
    this.units = const Value.absent(),
    this.blockNumber = const Value.absent(),
    this.late = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StableTransfersCompanion.insert({
    required String txLog,
    required String chargeId,
    required String units,
    required int blockNumber,
    this.late = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : txLog = Value(txLog),
       chargeId = Value(chargeId),
       units = Value(units),
       blockNumber = Value(blockNumber);
  static Insertable<StableTransfer> custom({
    Expression<String>? txLog,
    Expression<String>? chargeId,
    Expression<String>? units,
    Expression<int>? blockNumber,
    Expression<bool>? late,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (txLog != null) 'tx_log': txLog,
      if (chargeId != null) 'charge_id': chargeId,
      if (units != null) 'units': units,
      if (blockNumber != null) 'block_number': blockNumber,
      if (late != null) 'late': late,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StableTransfersCompanion copyWith({
    Value<String>? txLog,
    Value<String>? chargeId,
    Value<String>? units,
    Value<int>? blockNumber,
    Value<bool>? late,
    Value<int>? rowid,
  }) {
    return StableTransfersCompanion(
      txLog: txLog ?? this.txLog,
      chargeId: chargeId ?? this.chargeId,
      units: units ?? this.units,
      blockNumber: blockNumber ?? this.blockNumber,
      late: late ?? this.late,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (txLog.present) {
      map['tx_log'] = Variable<String>(txLog.value);
    }
    if (chargeId.present) {
      map['charge_id'] = Variable<String>(chargeId.value);
    }
    if (units.present) {
      map['units'] = Variable<String>(units.value);
    }
    if (blockNumber.present) {
      map['block_number'] = Variable<int>(blockNumber.value);
    }
    if (late.present) {
      map['late'] = Variable<bool>(late.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StableTransfersCompanion(')
          ..write('txLog: $txLog, ')
          ..write('chargeId: $chargeId, ')
          ..write('units: $units, ')
          ..write('blockNumber: $blockNumber, ')
          ..write('late: $late, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SolOffersTable extends SolOffers
    with TableInfo<$SolOffersTable, SolOffer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SolOffersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _signatureMeta = const VerificationMeta(
    'signature',
  );
  @override
  late final GeneratedColumn<String> signature = GeneratedColumn<String>(
    'signature',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chargeIdMeta = const VerificationMeta(
    'chargeId',
  );
  @override
  late final GeneratedColumn<String> chargeId = GeneratedColumn<String>(
    'charge_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stable_charges (charge_id)',
    ),
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<String> units = GeneratedColumn<String>(
    'units',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minedAtMeta = const VerificationMeta(
    'minedAt',
  );
  @override
  late final GeneratedColumn<DateTime> minedAt = GeneratedColumn<DateTime>(
    'mined_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('offered'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    signature,
    chargeId,
    units,
    minedAt,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sol_offers';
  @override
  VerificationContext validateIntegrity(
    Insertable<SolOffer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('signature')) {
      context.handle(
        _signatureMeta,
        signature.isAcceptableOrUnknown(data['signature']!, _signatureMeta),
      );
    } else if (isInserting) {
      context.missing(_signatureMeta);
    }
    if (data.containsKey('charge_id')) {
      context.handle(
        _chargeIdMeta,
        chargeId.isAcceptableOrUnknown(data['charge_id']!, _chargeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chargeIdMeta);
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    } else if (isInserting) {
      context.missing(_unitsMeta);
    }
    if (data.containsKey('mined_at')) {
      context.handle(
        _minedAtMeta,
        minedAt.isAcceptableOrUnknown(data['mined_at']!, _minedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_minedAtMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {signature, chargeId};
  @override
  SolOffer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SolOffer(
      signature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signature'],
      )!,
      chargeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}charge_id'],
      )!,
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}units'],
      )!,
      minedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}mined_at'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
    );
  }

  @override
  $SolOffersTable createAlias(String alias) {
    return $SolOffersTable(attachedDatabase, alias);
  }
}

class SolOffer extends DataClass implements Insertable<SolOffer> {
  final String signature;
  final String chargeId;
  final String units;
  final DateTime minedAt;
  final String state;
  const SolOffer({
    required this.signature,
    required this.chargeId,
    required this.units,
    required this.minedAt,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['signature'] = Variable<String>(signature);
    map['charge_id'] = Variable<String>(chargeId);
    map['units'] = Variable<String>(units);
    map['mined_at'] = Variable<DateTime>(minedAt);
    map['state'] = Variable<String>(state);
    return map;
  }

  SolOffersCompanion toCompanion(bool nullToAbsent) {
    return SolOffersCompanion(
      signature: Value(signature),
      chargeId: Value(chargeId),
      units: Value(units),
      minedAt: Value(minedAt),
      state: Value(state),
    );
  }

  factory SolOffer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SolOffer(
      signature: serializer.fromJson<String>(json['signature']),
      chargeId: serializer.fromJson<String>(json['chargeId']),
      units: serializer.fromJson<String>(json['units']),
      minedAt: serializer.fromJson<DateTime>(json['minedAt']),
      state: serializer.fromJson<String>(json['state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'signature': serializer.toJson<String>(signature),
      'chargeId': serializer.toJson<String>(chargeId),
      'units': serializer.toJson<String>(units),
      'minedAt': serializer.toJson<DateTime>(minedAt),
      'state': serializer.toJson<String>(state),
    };
  }

  SolOffer copyWith({
    String? signature,
    String? chargeId,
    String? units,
    DateTime? minedAt,
    String? state,
  }) => SolOffer(
    signature: signature ?? this.signature,
    chargeId: chargeId ?? this.chargeId,
    units: units ?? this.units,
    minedAt: minedAt ?? this.minedAt,
    state: state ?? this.state,
  );
  SolOffer copyWithCompanion(SolOffersCompanion data) {
    return SolOffer(
      signature: data.signature.present ? data.signature.value : this.signature,
      chargeId: data.chargeId.present ? data.chargeId.value : this.chargeId,
      units: data.units.present ? data.units.value : this.units,
      minedAt: data.minedAt.present ? data.minedAt.value : this.minedAt,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SolOffer(')
          ..write('signature: $signature, ')
          ..write('chargeId: $chargeId, ')
          ..write('units: $units, ')
          ..write('minedAt: $minedAt, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(signature, chargeId, units, minedAt, state);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SolOffer &&
          other.signature == this.signature &&
          other.chargeId == this.chargeId &&
          other.units == this.units &&
          other.minedAt == this.minedAt &&
          other.state == this.state);
}

class SolOffersCompanion extends UpdateCompanion<SolOffer> {
  final Value<String> signature;
  final Value<String> chargeId;
  final Value<String> units;
  final Value<DateTime> minedAt;
  final Value<String> state;
  final Value<int> rowid;
  const SolOffersCompanion({
    this.signature = const Value.absent(),
    this.chargeId = const Value.absent(),
    this.units = const Value.absent(),
    this.minedAt = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SolOffersCompanion.insert({
    required String signature,
    required String chargeId,
    required String units,
    required DateTime minedAt,
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : signature = Value(signature),
       chargeId = Value(chargeId),
       units = Value(units),
       minedAt = Value(minedAt);
  static Insertable<SolOffer> custom({
    Expression<String>? signature,
    Expression<String>? chargeId,
    Expression<String>? units,
    Expression<DateTime>? minedAt,
    Expression<String>? state,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (signature != null) 'signature': signature,
      if (chargeId != null) 'charge_id': chargeId,
      if (units != null) 'units': units,
      if (minedAt != null) 'mined_at': minedAt,
      if (state != null) 'state': state,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SolOffersCompanion copyWith({
    Value<String>? signature,
    Value<String>? chargeId,
    Value<String>? units,
    Value<DateTime>? minedAt,
    Value<String>? state,
    Value<int>? rowid,
  }) {
    return SolOffersCompanion(
      signature: signature ?? this.signature,
      chargeId: chargeId ?? this.chargeId,
      units: units ?? this.units,
      minedAt: minedAt ?? this.minedAt,
      state: state ?? this.state,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (signature.present) {
      map['signature'] = Variable<String>(signature.value);
    }
    if (chargeId.present) {
      map['charge_id'] = Variable<String>(chargeId.value);
    }
    if (units.present) {
      map['units'] = Variable<String>(units.value);
    }
    if (minedAt.present) {
      map['mined_at'] = Variable<DateTime>(minedAt.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SolOffersCompanion(')
          ..write('signature: $signature, ')
          ..write('chargeId: $chargeId, ')
          ..write('units: $units, ')
          ..write('minedAt: $minedAt, ')
          ..write('state: $state, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendantsTable extends Attendants
    with TableInfo<$AttendantsTable, Attendant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, active];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendants';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attendant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attendant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attendant(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $AttendantsTable createAlias(String alias) {
    return $AttendantsTable(attachedDatabase, alias);
  }
}

class Attendant extends DataClass implements Insertable<Attendant> {
  final int id;
  final String name;
  final bool active;
  const Attendant({required this.id, required this.name, required this.active});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['active'] = Variable<bool>(active);
    return map;
  }

  AttendantsCompanion toCompanion(bool nullToAbsent) {
    return AttendantsCompanion(
      id: Value(id),
      name: Value(name),
      active: Value(active),
    );
  }

  factory Attendant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attendant(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'active': serializer.toJson<bool>(active),
    };
  }

  Attendant copyWith({int? id, String? name, bool? active}) => Attendant(
    id: id ?? this.id,
    name: name ?? this.name,
    active: active ?? this.active,
  );
  Attendant copyWithCompanion(AttendantsCompanion data) {
    return Attendant(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attendant(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attendant &&
          other.id == this.id &&
          other.name == this.name &&
          other.active == this.active);
}

class AttendantsCompanion extends UpdateCompanion<Attendant> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> active;
  const AttendantsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.active = const Value.absent(),
  });
  AttendantsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.active = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Attendant> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? active,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (active != null) 'active': active,
    });
  }

  AttendantsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? active,
  }) {
    return AttendantsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      active: active ?? this.active,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendantsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }
}

class $CashMovesTable extends CashMoves
    with TableInfo<$CashMovesTable, CashMove> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashMovesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cash_sessions (id)',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    check: () => kind.isIn(['suprimento', 'sangria', 'refund']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    check: () => ComparableExpr(amountCents).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    check: () => ComparableExpr(reason.length).isBiggerThanValue(0),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    kind,
    amountCents,
    reason,
    at,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_moves';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashMove> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashMove map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashMove(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $CashMovesTable createAlias(String alias) {
    return $CashMovesTable(attachedDatabase, alias);
  }
}

class CashMove extends DataClass implements Insertable<CashMove> {
  final int id;
  final int sessionId;
  final String kind;
  final int amountCents;
  final String reason;
  final DateTime at;
  const CashMove({
    required this.id,
    required this.sessionId,
    required this.kind,
    required this.amountCents,
    required this.reason,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['kind'] = Variable<String>(kind);
    map['amount_cents'] = Variable<int>(amountCents);
    map['reason'] = Variable<String>(reason);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  CashMovesCompanion toCompanion(bool nullToAbsent) {
    return CashMovesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      kind: Value(kind),
      amountCents: Value(amountCents),
      reason: Value(reason),
      at: Value(at),
    );
  }

  factory CashMove.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashMove(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      kind: serializer.fromJson<String>(json['kind']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      reason: serializer.fromJson<String>(json['reason']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'kind': serializer.toJson<String>(kind),
      'amountCents': serializer.toJson<int>(amountCents),
      'reason': serializer.toJson<String>(reason),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  CashMove copyWith({
    int? id,
    int? sessionId,
    String? kind,
    int? amountCents,
    String? reason,
    DateTime? at,
  }) => CashMove(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    kind: kind ?? this.kind,
    amountCents: amountCents ?? this.amountCents,
    reason: reason ?? this.reason,
    at: at ?? this.at,
  );
  CashMove copyWithCompanion(CashMovesCompanion data) {
    return CashMove(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      reason: data.reason.present ? data.reason.value : this.reason,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashMove(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('kind: $kind, ')
          ..write('amountCents: $amountCents, ')
          ..write('reason: $reason, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sessionId, kind, amountCents, reason, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashMove &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.kind == this.kind &&
          other.amountCents == this.amountCents &&
          other.reason == this.reason &&
          other.at == this.at);
}

class CashMovesCompanion extends UpdateCompanion<CashMove> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<String> kind;
  final Value<int> amountCents;
  final Value<String> reason;
  final Value<DateTime> at;
  const CashMovesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.reason = const Value.absent(),
    this.at = const Value.absent(),
  });
  CashMovesCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required String kind,
    required int amountCents,
    required String reason,
    this.at = const Value.absent(),
  }) : sessionId = Value(sessionId),
       kind = Value(kind),
       amountCents = Value(amountCents),
       reason = Value(reason);
  static Insertable<CashMove> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<String>? kind,
    Expression<int>? amountCents,
    Expression<String>? reason,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (kind != null) 'kind': kind,
      if (amountCents != null) 'amount_cents': amountCents,
      if (reason != null) 'reason': reason,
      if (at != null) 'at': at,
    });
  }

  CashMovesCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<String>? kind,
    Value<int>? amountCents,
    Value<String>? reason,
    Value<DateTime>? at,
  }) {
    return CashMovesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      kind: kind ?? this.kind,
      amountCents: amountCents ?? this.amountCents,
      reason: reason ?? this.reason,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashMovesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('kind: $kind, ')
          ..write('amountCents: $amountCents, ')
          ..write('reason: $reason, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $StockLotsTable extends StockLots
    with TableInfo<$StockLotsTable, StockLot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockLotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _lotCodeMeta = const VerificationMeta(
    'lotCode',
  );
  @override
  late final GeneratedColumn<String> lotCode = GeneratedColumn<String>(
    'lot_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresOnMeta = const VerificationMeta(
    'expiresOn',
  );
  @override
  late final GeneratedColumn<DateTime> expiresOn = GeneratedColumn<DateTime>(
    'expires_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    lotCode,
    expiresOn,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_lots';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockLot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('lot_code')) {
      context.handle(
        _lotCodeMeta,
        lotCode.isAcceptableOrUnknown(data['lot_code']!, _lotCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_lotCodeMeta);
    }
    if (data.containsKey('expires_on')) {
      context.handle(
        _expiresOnMeta,
        expiresOn.isAcceptableOrUnknown(data['expires_on']!, _expiresOnMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {productId, lotCode},
  ];
  @override
  StockLot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockLot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      )!,
      lotCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_code'],
      )!,
      expiresOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_on'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StockLotsTable createAlias(String alias) {
    return $StockLotsTable(attachedDatabase, alias);
  }
}

class StockLot extends DataClass implements Insertable<StockLot> {
  final int id;
  final int productId;
  final String lotCode;
  final DateTime? expiresOn;
  final DateTime createdAt;
  const StockLot({
    required this.id,
    required this.productId,
    required this.lotCode,
    this.expiresOn,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['product_id'] = Variable<int>(productId);
    map['lot_code'] = Variable<String>(lotCode);
    if (!nullToAbsent || expiresOn != null) {
      map['expires_on'] = Variable<DateTime>(expiresOn);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StockLotsCompanion toCompanion(bool nullToAbsent) {
    return StockLotsCompanion(
      id: Value(id),
      productId: Value(productId),
      lotCode: Value(lotCode),
      expiresOn: expiresOn == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresOn),
      createdAt: Value(createdAt),
    );
  }

  factory StockLot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockLot(
      id: serializer.fromJson<int>(json['id']),
      productId: serializer.fromJson<int>(json['productId']),
      lotCode: serializer.fromJson<String>(json['lotCode']),
      expiresOn: serializer.fromJson<DateTime?>(json['expiresOn']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'productId': serializer.toJson<int>(productId),
      'lotCode': serializer.toJson<String>(lotCode),
      'expiresOn': serializer.toJson<DateTime?>(expiresOn),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StockLot copyWith({
    int? id,
    int? productId,
    String? lotCode,
    Value<DateTime?> expiresOn = const Value.absent(),
    DateTime? createdAt,
  }) => StockLot(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    lotCode: lotCode ?? this.lotCode,
    expiresOn: expiresOn.present ? expiresOn.value : this.expiresOn,
    createdAt: createdAt ?? this.createdAt,
  );
  StockLot copyWithCompanion(StockLotsCompanion data) {
    return StockLot(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      lotCode: data.lotCode.present ? data.lotCode.value : this.lotCode,
      expiresOn: data.expiresOn.present ? data.expiresOn.value : this.expiresOn,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockLot(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('lotCode: $lotCode, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, productId, lotCode, expiresOn, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockLot &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.lotCode == this.lotCode &&
          other.expiresOn == this.expiresOn &&
          other.createdAt == this.createdAt);
}

class StockLotsCompanion extends UpdateCompanion<StockLot> {
  final Value<int> id;
  final Value<int> productId;
  final Value<String> lotCode;
  final Value<DateTime?> expiresOn;
  final Value<DateTime> createdAt;
  const StockLotsCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.lotCode = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StockLotsCompanion.insert({
    this.id = const Value.absent(),
    required int productId,
    required String lotCode,
    this.expiresOn = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : productId = Value(productId),
       lotCode = Value(lotCode);
  static Insertable<StockLot> custom({
    Expression<int>? id,
    Expression<int>? productId,
    Expression<String>? lotCode,
    Expression<DateTime>? expiresOn,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (lotCode != null) 'lot_code': lotCode,
      if (expiresOn != null) 'expires_on': expiresOn,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StockLotsCompanion copyWith({
    Value<int>? id,
    Value<int>? productId,
    Value<String>? lotCode,
    Value<DateTime?>? expiresOn,
    Value<DateTime>? createdAt,
  }) {
    return StockLotsCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      lotCode: lotCode ?? this.lotCode,
      expiresOn: expiresOn ?? this.expiresOn,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (lotCode.present) {
      map['lot_code'] = Variable<String>(lotCode.value);
    }
    if (expiresOn.present) {
      map['expires_on'] = Variable<DateTime>(expiresOn.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockLotsCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('lotCode: $lotCode, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $StockMovesTable extends StockMoves
    with TableInfo<$StockMovesTable, StockMove> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _qtyMilliMeta = const VerificationMeta(
    'qtyMilli',
  );
  @override
  late final GeneratedColumn<int> qtyMilli = GeneratedColumn<int>(
    'qty_milli',
    aliasedName,
    false,
    check: () => BooleanExpressionOperators(qtyMilli.equals(0)).not(),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    check: () =>
        kind.isIn(['sale', 'purchase', 'adjust', 'loss', 'return', 'count']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cash_sessions (id)',
    ),
  );
  static const VerificationMeta _lotIdMeta = const VerificationMeta('lotId');
  @override
  late final GeneratedColumn<int> lotId = GeneratedColumn<int>(
    'lot_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stock_lots (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    qtyMilli,
    kind,
    ref,
    at,
    note,
    sessionId,
    lotId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_moves';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockMove> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('qty_milli')) {
      context.handle(
        _qtyMilliMeta,
        qtyMilli.isAcceptableOrUnknown(data['qty_milli']!, _qtyMilliMeta),
      );
    } else if (isInserting) {
      context.missing(_qtyMilliMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('lot_id')) {
      context.handle(
        _lotIdMeta,
        lotId.isAcceptableOrUnknown(data['lot_id']!, _lotIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockMove map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMove(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      )!,
      qtyMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qty_milli'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      ),
      lotId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lot_id'],
      ),
    );
  }

  @override
  $StockMovesTable createAlias(String alias) {
    return $StockMovesTable(attachedDatabase, alias);
  }
}

class StockMove extends DataClass implements Insertable<StockMove> {
  final int id;
  final int productId;
  final int qtyMilli;
  final String kind;
  final String? ref;
  final DateTime at;
  final String? note;
  final int? sessionId;
  final int? lotId;
  const StockMove({
    required this.id,
    required this.productId,
    required this.qtyMilli,
    required this.kind,
    this.ref,
    required this.at,
    this.note,
    this.sessionId,
    this.lotId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['product_id'] = Variable<int>(productId);
    map['qty_milli'] = Variable<int>(qtyMilli);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || ref != null) {
      map['ref'] = Variable<String>(ref);
    }
    map['at'] = Variable<DateTime>(at);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<int>(sessionId);
    }
    if (!nullToAbsent || lotId != null) {
      map['lot_id'] = Variable<int>(lotId);
    }
    return map;
  }

  StockMovesCompanion toCompanion(bool nullToAbsent) {
    return StockMovesCompanion(
      id: Value(id),
      productId: Value(productId),
      qtyMilli: Value(qtyMilli),
      kind: Value(kind),
      ref: ref == null && nullToAbsent ? const Value.absent() : Value(ref),
      at: Value(at),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      lotId: lotId == null && nullToAbsent
          ? const Value.absent()
          : Value(lotId),
    );
  }

  factory StockMove.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMove(
      id: serializer.fromJson<int>(json['id']),
      productId: serializer.fromJson<int>(json['productId']),
      qtyMilli: serializer.fromJson<int>(json['qtyMilli']),
      kind: serializer.fromJson<String>(json['kind']),
      ref: serializer.fromJson<String?>(json['ref']),
      at: serializer.fromJson<DateTime>(json['at']),
      note: serializer.fromJson<String?>(json['note']),
      sessionId: serializer.fromJson<int?>(json['sessionId']),
      lotId: serializer.fromJson<int?>(json['lotId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'productId': serializer.toJson<int>(productId),
      'qtyMilli': serializer.toJson<int>(qtyMilli),
      'kind': serializer.toJson<String>(kind),
      'ref': serializer.toJson<String?>(ref),
      'at': serializer.toJson<DateTime>(at),
      'note': serializer.toJson<String?>(note),
      'sessionId': serializer.toJson<int?>(sessionId),
      'lotId': serializer.toJson<int?>(lotId),
    };
  }

  StockMove copyWith({
    int? id,
    int? productId,
    int? qtyMilli,
    String? kind,
    Value<String?> ref = const Value.absent(),
    DateTime? at,
    Value<String?> note = const Value.absent(),
    Value<int?> sessionId = const Value.absent(),
    Value<int?> lotId = const Value.absent(),
  }) => StockMove(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    qtyMilli: qtyMilli ?? this.qtyMilli,
    kind: kind ?? this.kind,
    ref: ref.present ? ref.value : this.ref,
    at: at ?? this.at,
    note: note.present ? note.value : this.note,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    lotId: lotId.present ? lotId.value : this.lotId,
  );
  StockMove copyWithCompanion(StockMovesCompanion data) {
    return StockMove(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      qtyMilli: data.qtyMilli.present ? data.qtyMilli.value : this.qtyMilli,
      kind: data.kind.present ? data.kind.value : this.kind,
      ref: data.ref.present ? data.ref.value : this.ref,
      at: data.at.present ? data.at.value : this.at,
      note: data.note.present ? data.note.value : this.note,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      lotId: data.lotId.present ? data.lotId.value : this.lotId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMove(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('qtyMilli: $qtyMilli, ')
          ..write('kind: $kind, ')
          ..write('ref: $ref, ')
          ..write('at: $at, ')
          ..write('note: $note, ')
          ..write('sessionId: $sessionId, ')
          ..write('lotId: $lotId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productId,
    qtyMilli,
    kind,
    ref,
    at,
    note,
    sessionId,
    lotId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMove &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.qtyMilli == this.qtyMilli &&
          other.kind == this.kind &&
          other.ref == this.ref &&
          other.at == this.at &&
          other.note == this.note &&
          other.sessionId == this.sessionId &&
          other.lotId == this.lotId);
}

class StockMovesCompanion extends UpdateCompanion<StockMove> {
  final Value<int> id;
  final Value<int> productId;
  final Value<int> qtyMilli;
  final Value<String> kind;
  final Value<String?> ref;
  final Value<DateTime> at;
  final Value<String?> note;
  final Value<int?> sessionId;
  final Value<int?> lotId;
  const StockMovesCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.qtyMilli = const Value.absent(),
    this.kind = const Value.absent(),
    this.ref = const Value.absent(),
    this.at = const Value.absent(),
    this.note = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.lotId = const Value.absent(),
  });
  StockMovesCompanion.insert({
    this.id = const Value.absent(),
    required int productId,
    required int qtyMilli,
    required String kind,
    this.ref = const Value.absent(),
    this.at = const Value.absent(),
    this.note = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.lotId = const Value.absent(),
  }) : productId = Value(productId),
       qtyMilli = Value(qtyMilli),
       kind = Value(kind);
  static Insertable<StockMove> custom({
    Expression<int>? id,
    Expression<int>? productId,
    Expression<int>? qtyMilli,
    Expression<String>? kind,
    Expression<String>? ref,
    Expression<DateTime>? at,
    Expression<String>? note,
    Expression<int>? sessionId,
    Expression<int>? lotId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (qtyMilli != null) 'qty_milli': qtyMilli,
      if (kind != null) 'kind': kind,
      if (ref != null) 'ref': ref,
      if (at != null) 'at': at,
      if (note != null) 'note': note,
      if (sessionId != null) 'session_id': sessionId,
      if (lotId != null) 'lot_id': lotId,
    });
  }

  StockMovesCompanion copyWith({
    Value<int>? id,
    Value<int>? productId,
    Value<int>? qtyMilli,
    Value<String>? kind,
    Value<String?>? ref,
    Value<DateTime>? at,
    Value<String?>? note,
    Value<int?>? sessionId,
    Value<int?>? lotId,
  }) {
    return StockMovesCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      qtyMilli: qtyMilli ?? this.qtyMilli,
      kind: kind ?? this.kind,
      ref: ref ?? this.ref,
      at: at ?? this.at,
      note: note ?? this.note,
      sessionId: sessionId ?? this.sessionId,
      lotId: lotId ?? this.lotId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (qtyMilli.present) {
      map['qty_milli'] = Variable<int>(qtyMilli.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (lotId.present) {
      map['lot_id'] = Variable<int>(lotId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockMovesCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('qtyMilli: $qtyMilli, ')
          ..write('kind: $kind, ')
          ..write('ref: $ref, ')
          ..write('at: $at, ')
          ..write('note: $note, ')
          ..write('sessionId: $sessionId, ')
          ..write('lotId: $lotId')
          ..write(')'))
        .toString();
  }
}

class $RefundsTable extends Refunds with TableInfo<$RefundsTable, Refund> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RefundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<int> saleId = GeneratedColumn<int>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES sales (id)',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cash_sessions (id)',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalCentsMeta = const VerificationMeta(
    'totalCents',
  );
  @override
  late final GeneratedColumn<int> totalCents = GeneratedColumn<int>(
    'total_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    sessionId,
    at,
    reason,
    totalCents,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'refunds';
  @override
  VerificationContext validateIntegrity(
    Insertable<Refund> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('total_cents')) {
      context.handle(
        _totalCentsMeta,
        totalCents.isAcceptableOrUnknown(data['total_cents']!, _totalCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalCentsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Refund map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Refund(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      totalCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_cents'],
      )!,
    );
  }

  @override
  $RefundsTable createAlias(String alias) {
    return $RefundsTable(attachedDatabase, alias);
  }
}

class Refund extends DataClass implements Insertable<Refund> {
  final int id;
  final int saleId;
  final int? sessionId;
  final DateTime at;
  final String reason;
  final int totalCents;
  const Refund({
    required this.id,
    required this.saleId,
    this.sessionId,
    required this.at,
    required this.reason,
    required this.totalCents,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sale_id'] = Variable<int>(saleId);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<int>(sessionId);
    }
    map['at'] = Variable<DateTime>(at);
    map['reason'] = Variable<String>(reason);
    map['total_cents'] = Variable<int>(totalCents);
    return map;
  }

  RefundsCompanion toCompanion(bool nullToAbsent) {
    return RefundsCompanion(
      id: Value(id),
      saleId: Value(saleId),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      at: Value(at),
      reason: Value(reason),
      totalCents: Value(totalCents),
    );
  }

  factory Refund.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Refund(
      id: serializer.fromJson<int>(json['id']),
      saleId: serializer.fromJson<int>(json['saleId']),
      sessionId: serializer.fromJson<int?>(json['sessionId']),
      at: serializer.fromJson<DateTime>(json['at']),
      reason: serializer.fromJson<String>(json['reason']),
      totalCents: serializer.fromJson<int>(json['totalCents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'saleId': serializer.toJson<int>(saleId),
      'sessionId': serializer.toJson<int?>(sessionId),
      'at': serializer.toJson<DateTime>(at),
      'reason': serializer.toJson<String>(reason),
      'totalCents': serializer.toJson<int>(totalCents),
    };
  }

  Refund copyWith({
    int? id,
    int? saleId,
    Value<int?> sessionId = const Value.absent(),
    DateTime? at,
    String? reason,
    int? totalCents,
  }) => Refund(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    at: at ?? this.at,
    reason: reason ?? this.reason,
    totalCents: totalCents ?? this.totalCents,
  );
  Refund copyWithCompanion(RefundsCompanion data) {
    return Refund(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      at: data.at.present ? data.at.value : this.at,
      reason: data.reason.present ? data.reason.value : this.reason,
      totalCents: data.totalCents.present
          ? data.totalCents.value
          : this.totalCents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Refund(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('sessionId: $sessionId, ')
          ..write('at: $at, ')
          ..write('reason: $reason, ')
          ..write('totalCents: $totalCents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, saleId, sessionId, at, reason, totalCents);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Refund &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.sessionId == this.sessionId &&
          other.at == this.at &&
          other.reason == this.reason &&
          other.totalCents == this.totalCents);
}

class RefundsCompanion extends UpdateCompanion<Refund> {
  final Value<int> id;
  final Value<int> saleId;
  final Value<int?> sessionId;
  final Value<DateTime> at;
  final Value<String> reason;
  final Value<int> totalCents;
  const RefundsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.at = const Value.absent(),
    this.reason = const Value.absent(),
    this.totalCents = const Value.absent(),
  });
  RefundsCompanion.insert({
    this.id = const Value.absent(),
    required int saleId,
    this.sessionId = const Value.absent(),
    this.at = const Value.absent(),
    required String reason,
    required int totalCents,
  }) : saleId = Value(saleId),
       reason = Value(reason),
       totalCents = Value(totalCents);
  static Insertable<Refund> custom({
    Expression<int>? id,
    Expression<int>? saleId,
    Expression<int>? sessionId,
    Expression<DateTime>? at,
    Expression<String>? reason,
    Expression<int>? totalCents,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (sessionId != null) 'session_id': sessionId,
      if (at != null) 'at': at,
      if (reason != null) 'reason': reason,
      if (totalCents != null) 'total_cents': totalCents,
    });
  }

  RefundsCompanion copyWith({
    Value<int>? id,
    Value<int>? saleId,
    Value<int?>? sessionId,
    Value<DateTime>? at,
    Value<String>? reason,
    Value<int>? totalCents,
  }) {
    return RefundsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      sessionId: sessionId ?? this.sessionId,
      at: at ?? this.at,
      reason: reason ?? this.reason,
      totalCents: totalCents ?? this.totalCents,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<int>(saleId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (totalCents.present) {
      map['total_cents'] = Variable<int>(totalCents.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RefundsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('sessionId: $sessionId, ')
          ..write('at: $at, ')
          ..write('reason: $reason, ')
          ..write('totalCents: $totalCents')
          ..write(')'))
        .toString();
  }
}

class $RefundLinesTable extends RefundLines
    with TableInfo<$RefundLinesTable, RefundLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RefundLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _refundIdMeta = const VerificationMeta(
    'refundId',
  );
  @override
  late final GeneratedColumn<int> refundId = GeneratedColumn<int>(
    'refund_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES refunds (id)',
    ),
  );
  static const VerificationMeta _paymentIdMeta = const VerificationMeta(
    'paymentId',
  );
  @override
  late final GeneratedColumn<int> paymentId = GeneratedColumn<int>(
    'payment_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES payments (id)',
    ),
  );
  static const VerificationMeta _railMeta = const VerificationMeta('rail');
  @override
  late final GeneratedColumn<String> rail = GeneratedColumn<String>(
    'rail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    check: () => ComparableExpr(amountCents).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    check: () => method.isIn(['drawer', 'manual']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    check: () => status.isIn(['owed', 'done']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doneAtMeta = const VerificationMeta('doneAt');
  @override
  late final GeneratedColumn<DateTime> doneAt = GeneratedColumn<DateTime>(
    'done_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    refundId,
    paymentId,
    rail,
    amountCents,
    method,
    status,
    ref,
    doneAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'refund_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<RefundLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('refund_id')) {
      context.handle(
        _refundIdMeta,
        refundId.isAcceptableOrUnknown(data['refund_id']!, _refundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_refundIdMeta);
    }
    if (data.containsKey('payment_id')) {
      context.handle(
        _paymentIdMeta,
        paymentId.isAcceptableOrUnknown(data['payment_id']!, _paymentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_paymentIdMeta);
    }
    if (data.containsKey('rail')) {
      context.handle(
        _railMeta,
        rail.isAcceptableOrUnknown(data['rail']!, _railMeta),
      );
    } else if (isInserting) {
      context.missing(_railMeta);
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    }
    if (data.containsKey('done_at')) {
      context.handle(
        _doneAtMeta,
        doneAt.isAcceptableOrUnknown(data['done_at']!, _doneAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RefundLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RefundLine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      refundId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refund_id'],
      )!,
      paymentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payment_id'],
      )!,
      rail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rail'],
      )!,
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      ),
      doneAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}done_at'],
      ),
    );
  }

  @override
  $RefundLinesTable createAlias(String alias) {
    return $RefundLinesTable(attachedDatabase, alias);
  }
}

class RefundLine extends DataClass implements Insertable<RefundLine> {
  final int id;
  final int refundId;
  final int paymentId;
  final String rail;
  final int amountCents;
  final String method;
  final String status;
  final String? ref;
  final DateTime? doneAt;
  const RefundLine({
    required this.id,
    required this.refundId,
    required this.paymentId,
    required this.rail,
    required this.amountCents,
    required this.method,
    required this.status,
    this.ref,
    this.doneAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['refund_id'] = Variable<int>(refundId);
    map['payment_id'] = Variable<int>(paymentId);
    map['rail'] = Variable<String>(rail);
    map['amount_cents'] = Variable<int>(amountCents);
    map['method'] = Variable<String>(method);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || ref != null) {
      map['ref'] = Variable<String>(ref);
    }
    if (!nullToAbsent || doneAt != null) {
      map['done_at'] = Variable<DateTime>(doneAt);
    }
    return map;
  }

  RefundLinesCompanion toCompanion(bool nullToAbsent) {
    return RefundLinesCompanion(
      id: Value(id),
      refundId: Value(refundId),
      paymentId: Value(paymentId),
      rail: Value(rail),
      amountCents: Value(amountCents),
      method: Value(method),
      status: Value(status),
      ref: ref == null && nullToAbsent ? const Value.absent() : Value(ref),
      doneAt: doneAt == null && nullToAbsent
          ? const Value.absent()
          : Value(doneAt),
    );
  }

  factory RefundLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RefundLine(
      id: serializer.fromJson<int>(json['id']),
      refundId: serializer.fromJson<int>(json['refundId']),
      paymentId: serializer.fromJson<int>(json['paymentId']),
      rail: serializer.fromJson<String>(json['rail']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      method: serializer.fromJson<String>(json['method']),
      status: serializer.fromJson<String>(json['status']),
      ref: serializer.fromJson<String?>(json['ref']),
      doneAt: serializer.fromJson<DateTime?>(json['doneAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'refundId': serializer.toJson<int>(refundId),
      'paymentId': serializer.toJson<int>(paymentId),
      'rail': serializer.toJson<String>(rail),
      'amountCents': serializer.toJson<int>(amountCents),
      'method': serializer.toJson<String>(method),
      'status': serializer.toJson<String>(status),
      'ref': serializer.toJson<String?>(ref),
      'doneAt': serializer.toJson<DateTime?>(doneAt),
    };
  }

  RefundLine copyWith({
    int? id,
    int? refundId,
    int? paymentId,
    String? rail,
    int? amountCents,
    String? method,
    String? status,
    Value<String?> ref = const Value.absent(),
    Value<DateTime?> doneAt = const Value.absent(),
  }) => RefundLine(
    id: id ?? this.id,
    refundId: refundId ?? this.refundId,
    paymentId: paymentId ?? this.paymentId,
    rail: rail ?? this.rail,
    amountCents: amountCents ?? this.amountCents,
    method: method ?? this.method,
    status: status ?? this.status,
    ref: ref.present ? ref.value : this.ref,
    doneAt: doneAt.present ? doneAt.value : this.doneAt,
  );
  RefundLine copyWithCompanion(RefundLinesCompanion data) {
    return RefundLine(
      id: data.id.present ? data.id.value : this.id,
      refundId: data.refundId.present ? data.refundId.value : this.refundId,
      paymentId: data.paymentId.present ? data.paymentId.value : this.paymentId,
      rail: data.rail.present ? data.rail.value : this.rail,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      method: data.method.present ? data.method.value : this.method,
      status: data.status.present ? data.status.value : this.status,
      ref: data.ref.present ? data.ref.value : this.ref,
      doneAt: data.doneAt.present ? data.doneAt.value : this.doneAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RefundLine(')
          ..write('id: $id, ')
          ..write('refundId: $refundId, ')
          ..write('paymentId: $paymentId, ')
          ..write('rail: $rail, ')
          ..write('amountCents: $amountCents, ')
          ..write('method: $method, ')
          ..write('status: $status, ')
          ..write('ref: $ref, ')
          ..write('doneAt: $doneAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    refundId,
    paymentId,
    rail,
    amountCents,
    method,
    status,
    ref,
    doneAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RefundLine &&
          other.id == this.id &&
          other.refundId == this.refundId &&
          other.paymentId == this.paymentId &&
          other.rail == this.rail &&
          other.amountCents == this.amountCents &&
          other.method == this.method &&
          other.status == this.status &&
          other.ref == this.ref &&
          other.doneAt == this.doneAt);
}

class RefundLinesCompanion extends UpdateCompanion<RefundLine> {
  final Value<int> id;
  final Value<int> refundId;
  final Value<int> paymentId;
  final Value<String> rail;
  final Value<int> amountCents;
  final Value<String> method;
  final Value<String> status;
  final Value<String?> ref;
  final Value<DateTime?> doneAt;
  const RefundLinesCompanion({
    this.id = const Value.absent(),
    this.refundId = const Value.absent(),
    this.paymentId = const Value.absent(),
    this.rail = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.method = const Value.absent(),
    this.status = const Value.absent(),
    this.ref = const Value.absent(),
    this.doneAt = const Value.absent(),
  });
  RefundLinesCompanion.insert({
    this.id = const Value.absent(),
    required int refundId,
    required int paymentId,
    required String rail,
    required int amountCents,
    required String method,
    required String status,
    this.ref = const Value.absent(),
    this.doneAt = const Value.absent(),
  }) : refundId = Value(refundId),
       paymentId = Value(paymentId),
       rail = Value(rail),
       amountCents = Value(amountCents),
       method = Value(method),
       status = Value(status);
  static Insertable<RefundLine> custom({
    Expression<int>? id,
    Expression<int>? refundId,
    Expression<int>? paymentId,
    Expression<String>? rail,
    Expression<int>? amountCents,
    Expression<String>? method,
    Expression<String>? status,
    Expression<String>? ref,
    Expression<DateTime>? doneAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (refundId != null) 'refund_id': refundId,
      if (paymentId != null) 'payment_id': paymentId,
      if (rail != null) 'rail': rail,
      if (amountCents != null) 'amount_cents': amountCents,
      if (method != null) 'method': method,
      if (status != null) 'status': status,
      if (ref != null) 'ref': ref,
      if (doneAt != null) 'done_at': doneAt,
    });
  }

  RefundLinesCompanion copyWith({
    Value<int>? id,
    Value<int>? refundId,
    Value<int>? paymentId,
    Value<String>? rail,
    Value<int>? amountCents,
    Value<String>? method,
    Value<String>? status,
    Value<String?>? ref,
    Value<DateTime?>? doneAt,
  }) {
    return RefundLinesCompanion(
      id: id ?? this.id,
      refundId: refundId ?? this.refundId,
      paymentId: paymentId ?? this.paymentId,
      rail: rail ?? this.rail,
      amountCents: amountCents ?? this.amountCents,
      method: method ?? this.method,
      status: status ?? this.status,
      ref: ref ?? this.ref,
      doneAt: doneAt ?? this.doneAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (refundId.present) {
      map['refund_id'] = Variable<int>(refundId.value);
    }
    if (paymentId.present) {
      map['payment_id'] = Variable<int>(paymentId.value);
    }
    if (rail.present) {
      map['rail'] = Variable<String>(rail.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (doneAt.present) {
      map['done_at'] = Variable<DateTime>(doneAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RefundLinesCompanion(')
          ..write('id: $id, ')
          ..write('refundId: $refundId, ')
          ..write('paymentId: $paymentId, ')
          ..write('rail: $rail, ')
          ..write('amountCents: $amountCents, ')
          ..write('method: $method, ')
          ..write('status: $status, ')
          ..write('ref: $ref, ')
          ..write('doneAt: $doneAt')
          ..write(')'))
        .toString();
  }
}

class $ProductPacksTable extends ProductPacks
    with TableInfo<$ProductPacksTable, ProductPack> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductPacksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _factorMilliMeta = const VerificationMeta(
    'factorMilli',
  );
  @override
  late final GeneratedColumn<int> factorMilli = GeneratedColumn<int>(
    'factor_milli',
    aliasedName,
    false,
    check: () => ComparableExpr(factorMilli).isBiggerOrEqualValue(2000),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costCentsMeta = const VerificationMeta(
    'costCents',
  );
  @override
  late final GeneratedColumn<int> costCents = GeneratedColumn<int>(
    'cost_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    code,
    factorMilli,
    label,
    costCents,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_packs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductPack> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('factor_milli')) {
      context.handle(
        _factorMilliMeta,
        factorMilli.isAcceptableOrUnknown(
          data['factor_milli']!,
          _factorMilliMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_factorMilliMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('cost_cents')) {
      context.handle(
        _costCentsMeta,
        costCents.isAcceptableOrUnknown(data['cost_cents']!, _costCentsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductPack map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductPack(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      factorMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}factor_milli'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      costCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_cents'],
      ),
    );
  }

  @override
  $ProductPacksTable createAlias(String alias) {
    return $ProductPacksTable(attachedDatabase, alias);
  }
}

class ProductPack extends DataClass implements Insertable<ProductPack> {
  final int id;
  final int productId;
  final String code;
  final int factorMilli;
  final String? label;
  final int? costCents;
  const ProductPack({
    required this.id,
    required this.productId,
    required this.code,
    required this.factorMilli,
    this.label,
    this.costCents,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['product_id'] = Variable<int>(productId);
    map['code'] = Variable<String>(code);
    map['factor_milli'] = Variable<int>(factorMilli);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    if (!nullToAbsent || costCents != null) {
      map['cost_cents'] = Variable<int>(costCents);
    }
    return map;
  }

  ProductPacksCompanion toCompanion(bool nullToAbsent) {
    return ProductPacksCompanion(
      id: Value(id),
      productId: Value(productId),
      code: Value(code),
      factorMilli: Value(factorMilli),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      costCents: costCents == null && nullToAbsent
          ? const Value.absent()
          : Value(costCents),
    );
  }

  factory ProductPack.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductPack(
      id: serializer.fromJson<int>(json['id']),
      productId: serializer.fromJson<int>(json['productId']),
      code: serializer.fromJson<String>(json['code']),
      factorMilli: serializer.fromJson<int>(json['factorMilli']),
      label: serializer.fromJson<String?>(json['label']),
      costCents: serializer.fromJson<int?>(json['costCents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'productId': serializer.toJson<int>(productId),
      'code': serializer.toJson<String>(code),
      'factorMilli': serializer.toJson<int>(factorMilli),
      'label': serializer.toJson<String?>(label),
      'costCents': serializer.toJson<int?>(costCents),
    };
  }

  ProductPack copyWith({
    int? id,
    int? productId,
    String? code,
    int? factorMilli,
    Value<String?> label = const Value.absent(),
    Value<int?> costCents = const Value.absent(),
  }) => ProductPack(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    code: code ?? this.code,
    factorMilli: factorMilli ?? this.factorMilli,
    label: label.present ? label.value : this.label,
    costCents: costCents.present ? costCents.value : this.costCents,
  );
  ProductPack copyWithCompanion(ProductPacksCompanion data) {
    return ProductPack(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      code: data.code.present ? data.code.value : this.code,
      factorMilli: data.factorMilli.present
          ? data.factorMilli.value
          : this.factorMilli,
      label: data.label.present ? data.label.value : this.label,
      costCents: data.costCents.present ? data.costCents.value : this.costCents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductPack(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('code: $code, ')
          ..write('factorMilli: $factorMilli, ')
          ..write('label: $label, ')
          ..write('costCents: $costCents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, productId, code, factorMilli, label, costCents);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductPack &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.code == this.code &&
          other.factorMilli == this.factorMilli &&
          other.label == this.label &&
          other.costCents == this.costCents);
}

class ProductPacksCompanion extends UpdateCompanion<ProductPack> {
  final Value<int> id;
  final Value<int> productId;
  final Value<String> code;
  final Value<int> factorMilli;
  final Value<String?> label;
  final Value<int?> costCents;
  const ProductPacksCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.code = const Value.absent(),
    this.factorMilli = const Value.absent(),
    this.label = const Value.absent(),
    this.costCents = const Value.absent(),
  });
  ProductPacksCompanion.insert({
    this.id = const Value.absent(),
    required int productId,
    required String code,
    required int factorMilli,
    this.label = const Value.absent(),
    this.costCents = const Value.absent(),
  }) : productId = Value(productId),
       code = Value(code),
       factorMilli = Value(factorMilli);
  static Insertable<ProductPack> custom({
    Expression<int>? id,
    Expression<int>? productId,
    Expression<String>? code,
    Expression<int>? factorMilli,
    Expression<String>? label,
    Expression<int>? costCents,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (code != null) 'code': code,
      if (factorMilli != null) 'factor_milli': factorMilli,
      if (label != null) 'label': label,
      if (costCents != null) 'cost_cents': costCents,
    });
  }

  ProductPacksCompanion copyWith({
    Value<int>? id,
    Value<int>? productId,
    Value<String>? code,
    Value<int>? factorMilli,
    Value<String?>? label,
    Value<int?>? costCents,
  }) {
    return ProductPacksCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      code: code ?? this.code,
      factorMilli: factorMilli ?? this.factorMilli,
      label: label ?? this.label,
      costCents: costCents ?? this.costCents,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (factorMilli.present) {
      map['factor_milli'] = Variable<int>(factorMilli.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (costCents.present) {
      map['cost_cents'] = Variable<int>(costCents.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductPacksCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('code: $code, ')
          ..write('factorMilli: $factorMilli, ')
          ..write('label: $label, ')
          ..write('costCents: $costCents')
          ..write(')'))
        .toString();
  }
}

class $MailOutboxTable extends MailOutbox
    with TableInfo<$MailOutboxTable, MailOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MailOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _outboxIdMeta = const VerificationMeta(
    'outboxId',
  );
  @override
  late final GeneratedColumn<String> outboxId = GeneratedColumn<String>(
    'outbox_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _csvNameMeta = const VerificationMeta(
    'csvName',
  );
  @override
  late final GeneratedColumn<String> csvName = GeneratedColumn<String>(
    'csv_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _csvMeta = const VerificationMeta('csv');
  @override
  late final GeneratedColumn<Uint8List> csv = GeneratedColumn<Uint8List>(
    'csv',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<DateTime> sentAt = GeneratedColumn<DateTime>(
    'sent_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentToMeta = const VerificationMeta('sentTo');
  @override
  late final GeneratedColumn<String> sentTo = GeneratedColumn<String>(
    'sent_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _relayIdMeta = const VerificationMeta(
    'relayId',
  );
  @override
  late final GeneratedColumn<String> relayId = GeneratedColumn<String>(
    'relay_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    check: () => state.isIn(['pending', 'sent', 'dead']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    outboxId,
    kind,
    title,
    body,
    csvName,
    csv,
    createdAt,
    sentAt,
    attempts,
    lastError,
    sentTo,
    relayId,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mail_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<MailOutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('outbox_id')) {
      context.handle(
        _outboxIdMeta,
        outboxId.isAcceptableOrUnknown(data['outbox_id']!, _outboxIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outboxIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('csv_name')) {
      context.handle(
        _csvNameMeta,
        csvName.isAcceptableOrUnknown(data['csv_name']!, _csvNameMeta),
      );
    }
    if (data.containsKey('csv')) {
      context.handle(
        _csvMeta,
        csv.isAcceptableOrUnknown(data['csv']!, _csvMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('sent_at')) {
      context.handle(
        _sentAtMeta,
        sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('sent_to')) {
      context.handle(
        _sentToMeta,
        sentTo.isAcceptableOrUnknown(data['sent_to']!, _sentToMeta),
      );
    }
    if (data.containsKey('relay_id')) {
      context.handle(
        _relayIdMeta,
        relayId.isAcceptableOrUnknown(data['relay_id']!, _relayIdMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MailOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MailOutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      outboxId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outbox_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      csvName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}csv_name'],
      ),
      csv: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}csv'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sent_at'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      sentTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sent_to'],
      ),
      relayId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relay_id'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
    );
  }

  @override
  $MailOutboxTable createAlias(String alias) {
    return $MailOutboxTable(attachedDatabase, alias);
  }
}

class MailOutboxData extends DataClass implements Insertable<MailOutboxData> {
  final int id;
  final String outboxId;
  final String kind;
  final String title;
  final String body;
  final String? csvName;
  final Uint8List? csv;
  final DateTime createdAt;
  final DateTime? sentAt;
  final int attempts;
  final String? lastError;
  final String? sentTo;
  final String? relayId;
  final String state;
  const MailOutboxData({
    required this.id,
    required this.outboxId,
    required this.kind,
    required this.title,
    required this.body,
    this.csvName,
    this.csv,
    required this.createdAt,
    this.sentAt,
    required this.attempts,
    this.lastError,
    this.sentTo,
    this.relayId,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['outbox_id'] = Variable<String>(outboxId);
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || csvName != null) {
      map['csv_name'] = Variable<String>(csvName);
    }
    if (!nullToAbsent || csv != null) {
      map['csv'] = Variable<Uint8List>(csv);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || sentAt != null) {
      map['sent_at'] = Variable<DateTime>(sentAt);
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || sentTo != null) {
      map['sent_to'] = Variable<String>(sentTo);
    }
    if (!nullToAbsent || relayId != null) {
      map['relay_id'] = Variable<String>(relayId);
    }
    map['state'] = Variable<String>(state);
    return map;
  }

  MailOutboxCompanion toCompanion(bool nullToAbsent) {
    return MailOutboxCompanion(
      id: Value(id),
      outboxId: Value(outboxId),
      kind: Value(kind),
      title: Value(title),
      body: Value(body),
      csvName: csvName == null && nullToAbsent
          ? const Value.absent()
          : Value(csvName),
      csv: csv == null && nullToAbsent ? const Value.absent() : Value(csv),
      createdAt: Value(createdAt),
      sentAt: sentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sentAt),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      sentTo: sentTo == null && nullToAbsent
          ? const Value.absent()
          : Value(sentTo),
      relayId: relayId == null && nullToAbsent
          ? const Value.absent()
          : Value(relayId),
      state: Value(state),
    );
  }

  factory MailOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MailOutboxData(
      id: serializer.fromJson<int>(json['id']),
      outboxId: serializer.fromJson<String>(json['outboxId']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      csvName: serializer.fromJson<String?>(json['csvName']),
      csv: serializer.fromJson<Uint8List?>(json['csv']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      sentAt: serializer.fromJson<DateTime?>(json['sentAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      sentTo: serializer.fromJson<String?>(json['sentTo']),
      relayId: serializer.fromJson<String?>(json['relayId']),
      state: serializer.fromJson<String>(json['state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'outboxId': serializer.toJson<String>(outboxId),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'csvName': serializer.toJson<String?>(csvName),
      'csv': serializer.toJson<Uint8List?>(csv),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'sentAt': serializer.toJson<DateTime?>(sentAt),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'sentTo': serializer.toJson<String?>(sentTo),
      'relayId': serializer.toJson<String?>(relayId),
      'state': serializer.toJson<String>(state),
    };
  }

  MailOutboxData copyWith({
    int? id,
    String? outboxId,
    String? kind,
    String? title,
    String? body,
    Value<String?> csvName = const Value.absent(),
    Value<Uint8List?> csv = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> sentAt = const Value.absent(),
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    Value<String?> sentTo = const Value.absent(),
    Value<String?> relayId = const Value.absent(),
    String? state,
  }) => MailOutboxData(
    id: id ?? this.id,
    outboxId: outboxId ?? this.outboxId,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    body: body ?? this.body,
    csvName: csvName.present ? csvName.value : this.csvName,
    csv: csv.present ? csv.value : this.csv,
    createdAt: createdAt ?? this.createdAt,
    sentAt: sentAt.present ? sentAt.value : this.sentAt,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    sentTo: sentTo.present ? sentTo.value : this.sentTo,
    relayId: relayId.present ? relayId.value : this.relayId,
    state: state ?? this.state,
  );
  MailOutboxData copyWithCompanion(MailOutboxCompanion data) {
    return MailOutboxData(
      id: data.id.present ? data.id.value : this.id,
      outboxId: data.outboxId.present ? data.outboxId.value : this.outboxId,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      csvName: data.csvName.present ? data.csvName.value : this.csvName,
      csv: data.csv.present ? data.csv.value : this.csv,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      sentTo: data.sentTo.present ? data.sentTo.value : this.sentTo,
      relayId: data.relayId.present ? data.relayId.value : this.relayId,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MailOutboxData(')
          ..write('id: $id, ')
          ..write('outboxId: $outboxId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('csvName: $csvName, ')
          ..write('csv: $csv, ')
          ..write('createdAt: $createdAt, ')
          ..write('sentAt: $sentAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('sentTo: $sentTo, ')
          ..write('relayId: $relayId, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    outboxId,
    kind,
    title,
    body,
    csvName,
    $driftBlobEquality.hash(csv),
    createdAt,
    sentAt,
    attempts,
    lastError,
    sentTo,
    relayId,
    state,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MailOutboxData &&
          other.id == this.id &&
          other.outboxId == this.outboxId &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.body == this.body &&
          other.csvName == this.csvName &&
          $driftBlobEquality.equals(other.csv, this.csv) &&
          other.createdAt == this.createdAt &&
          other.sentAt == this.sentAt &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.sentTo == this.sentTo &&
          other.relayId == this.relayId &&
          other.state == this.state);
}

class MailOutboxCompanion extends UpdateCompanion<MailOutboxData> {
  final Value<int> id;
  final Value<String> outboxId;
  final Value<String> kind;
  final Value<String> title;
  final Value<String> body;
  final Value<String?> csvName;
  final Value<Uint8List?> csv;
  final Value<DateTime> createdAt;
  final Value<DateTime?> sentAt;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<String?> sentTo;
  final Value<String?> relayId;
  final Value<String> state;
  const MailOutboxCompanion({
    this.id = const Value.absent(),
    this.outboxId = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.csvName = const Value.absent(),
    this.csv = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.sentTo = const Value.absent(),
    this.relayId = const Value.absent(),
    this.state = const Value.absent(),
  });
  MailOutboxCompanion.insert({
    this.id = const Value.absent(),
    required String outboxId,
    required String kind,
    required String title,
    required String body,
    this.csvName = const Value.absent(),
    this.csv = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.sentTo = const Value.absent(),
    this.relayId = const Value.absent(),
    this.state = const Value.absent(),
  }) : outboxId = Value(outboxId),
       kind = Value(kind),
       title = Value(title),
       body = Value(body);
  static Insertable<MailOutboxData> custom({
    Expression<int>? id,
    Expression<String>? outboxId,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? csvName,
    Expression<Uint8List>? csv,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? sentAt,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<String>? sentTo,
    Expression<String>? relayId,
    Expression<String>? state,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (outboxId != null) 'outbox_id': outboxId,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (csvName != null) 'csv_name': csvName,
      if (csv != null) 'csv': csv,
      if (createdAt != null) 'created_at': createdAt,
      if (sentAt != null) 'sent_at': sentAt,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (sentTo != null) 'sent_to': sentTo,
      if (relayId != null) 'relay_id': relayId,
      if (state != null) 'state': state,
    });
  }

  MailOutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? outboxId,
    Value<String>? kind,
    Value<String>? title,
    Value<String>? body,
    Value<String?>? csvName,
    Value<Uint8List?>? csv,
    Value<DateTime>? createdAt,
    Value<DateTime?>? sentAt,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<String?>? sentTo,
    Value<String?>? relayId,
    Value<String>? state,
  }) {
    return MailOutboxCompanion(
      id: id ?? this.id,
      outboxId: outboxId ?? this.outboxId,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      body: body ?? this.body,
      csvName: csvName ?? this.csvName,
      csv: csv ?? this.csv,
      createdAt: createdAt ?? this.createdAt,
      sentAt: sentAt ?? this.sentAt,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      sentTo: sentTo ?? this.sentTo,
      relayId: relayId ?? this.relayId,
      state: state ?? this.state,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (outboxId.present) {
      map['outbox_id'] = Variable<String>(outboxId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (csvName.present) {
      map['csv_name'] = Variable<String>(csvName.value);
    }
    if (csv.present) {
      map['csv'] = Variable<Uint8List>(csv.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<DateTime>(sentAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (sentTo.present) {
      map['sent_to'] = Variable<String>(sentTo.value);
    }
    if (relayId.present) {
      map['relay_id'] = Variable<String>(relayId.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MailOutboxCompanion(')
          ..write('id: $id, ')
          ..write('outboxId: $outboxId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('csvName: $csvName, ')
          ..write('csv: $csv, ')
          ..write('createdAt: $createdAt, ')
          ..write('sentAt: $sentAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('sentTo: $sentTo, ')
          ..write('relayId: $relayId, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }
}

class $EventOutboxTable extends EventOutbox
    with TableInfo<$EventOutboxTable, EventOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    check: () => state.isIn(['pending', 'dead']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    payload,
    occurredAt,
    attempts,
    lastError,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventOutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventOutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
    );
  }

  @override
  $EventOutboxTable createAlias(String alias) {
    return $EventOutboxTable(attachedDatabase, alias);
  }
}

class EventOutboxData extends DataClass implements Insertable<EventOutboxData> {
  final int id;
  final String kind;
  final String payload;
  final DateTime occurredAt;
  final int attempts;
  final String? lastError;
  final String state;
  const EventOutboxData({
    required this.id,
    required this.kind,
    required this.payload,
    required this.occurredAt,
    required this.attempts,
    this.lastError,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['payload'] = Variable<String>(payload);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['state'] = Variable<String>(state);
    return map;
  }

  EventOutboxCompanion toCompanion(bool nullToAbsent) {
    return EventOutboxCompanion(
      id: Value(id),
      kind: Value(kind),
      payload: Value(payload),
      occurredAt: Value(occurredAt),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      state: Value(state),
    );
  }

  factory EventOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventOutboxData(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      payload: serializer.fromJson<String>(json['payload']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      state: serializer.fromJson<String>(json['state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'payload': serializer.toJson<String>(payload),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'state': serializer.toJson<String>(state),
    };
  }

  EventOutboxData copyWith({
    int? id,
    String? kind,
    String? payload,
    DateTime? occurredAt,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    String? state,
  }) => EventOutboxData(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    payload: payload ?? this.payload,
    occurredAt: occurredAt ?? this.occurredAt,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    state: state ?? this.state,
  );
  EventOutboxData copyWithCompanion(EventOutboxCompanion data) {
    return EventOutboxData(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      payload: data.payload.present ? data.payload.value : this.payload,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventOutboxData(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, kind, payload, occurredAt, attempts, lastError, state);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventOutboxData &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.payload == this.payload &&
          other.occurredAt == this.occurredAt &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.state == this.state);
}

class EventOutboxCompanion extends UpdateCompanion<EventOutboxData> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String> payload;
  final Value<DateTime> occurredAt;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<String> state;
  const EventOutboxCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.payload = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.state = const Value.absent(),
  });
  EventOutboxCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required String payload,
    required DateTime occurredAt,
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.state = const Value.absent(),
  }) : kind = Value(kind),
       payload = Value(payload),
       occurredAt = Value(occurredAt);
  static Insertable<EventOutboxData> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? payload,
    Expression<DateTime>? occurredAt,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<String>? state,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (payload != null) 'payload': payload,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (state != null) 'state': state,
    });
  }

  EventOutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<String>? payload,
    Value<DateTime>? occurredAt,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<String>? state,
  }) {
    return EventOutboxCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      occurredAt: occurredAt ?? this.occurredAt,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      state: state ?? this.state,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventOutboxCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }
}

class $DepixReversalsTable extends DepixReversals
    with TableInfo<$DepixReversalsTable, DepixReversal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DepixReversalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _qrIdMeta = const VerificationMeta('qrId');
  @override
  late final GeneratedColumn<String> qrId = GeneratedColumn<String>(
    'qr_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentIdMeta = const VerificationMeta(
    'paymentId',
  );
  @override
  late final GeneratedColumn<int> paymentId = GeneratedColumn<int>(
    'payment_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<int> saleId = GeneratedColumn<int>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detectedAtMeta = const VerificationMeta(
    'detectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> detectedAt = GeneratedColumn<DateTime>(
    'detected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _identityMeta = const VerificationMeta(
    'identity',
  );
  @override
  late final GeneratedColumn<String> identity = GeneratedColumn<String>(
    'identity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    qrId,
    paymentId,
    saleId,
    detectedAt,
    word,
    identity,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'depix_reversals';
  @override
  VerificationContext validateIntegrity(
    Insertable<DepixReversal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('qr_id')) {
      context.handle(
        _qrIdMeta,
        qrId.isAcceptableOrUnknown(data['qr_id']!, _qrIdMeta),
      );
    } else if (isInserting) {
      context.missing(_qrIdMeta);
    }
    if (data.containsKey('payment_id')) {
      context.handle(
        _paymentIdMeta,
        paymentId.isAcceptableOrUnknown(data['payment_id']!, _paymentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_paymentIdMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('detected_at')) {
      context.handle(
        _detectedAtMeta,
        detectedAt.isAcceptableOrUnknown(data['detected_at']!, _detectedAtMeta),
      );
    }
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('identity')) {
      context.handle(
        _identityMeta,
        identity.isAcceptableOrUnknown(data['identity']!, _identityMeta),
      );
    } else if (isInserting) {
      context.missing(_identityMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {qrId};
  @override
  DepixReversal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DepixReversal(
      qrId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}qr_id'],
      )!,
      paymentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payment_id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_id'],
      )!,
      detectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}detected_at'],
      )!,
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      identity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}identity'],
      )!,
    );
  }

  @override
  $DepixReversalsTable createAlias(String alias) {
    return $DepixReversalsTable(attachedDatabase, alias);
  }
}

class DepixReversal extends DataClass implements Insertable<DepixReversal> {
  final String qrId;
  final int paymentId;
  final int saleId;
  final DateTime detectedAt;
  final String word;
  final String identity;
  const DepixReversal({
    required this.qrId,
    required this.paymentId,
    required this.saleId,
    required this.detectedAt,
    required this.word,
    required this.identity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['qr_id'] = Variable<String>(qrId);
    map['payment_id'] = Variable<int>(paymentId);
    map['sale_id'] = Variable<int>(saleId);
    map['detected_at'] = Variable<DateTime>(detectedAt);
    map['word'] = Variable<String>(word);
    map['identity'] = Variable<String>(identity);
    return map;
  }

  DepixReversalsCompanion toCompanion(bool nullToAbsent) {
    return DepixReversalsCompanion(
      qrId: Value(qrId),
      paymentId: Value(paymentId),
      saleId: Value(saleId),
      detectedAt: Value(detectedAt),
      word: Value(word),
      identity: Value(identity),
    );
  }

  factory DepixReversal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DepixReversal(
      qrId: serializer.fromJson<String>(json['qrId']),
      paymentId: serializer.fromJson<int>(json['paymentId']),
      saleId: serializer.fromJson<int>(json['saleId']),
      detectedAt: serializer.fromJson<DateTime>(json['detectedAt']),
      word: serializer.fromJson<String>(json['word']),
      identity: serializer.fromJson<String>(json['identity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'qrId': serializer.toJson<String>(qrId),
      'paymentId': serializer.toJson<int>(paymentId),
      'saleId': serializer.toJson<int>(saleId),
      'detectedAt': serializer.toJson<DateTime>(detectedAt),
      'word': serializer.toJson<String>(word),
      'identity': serializer.toJson<String>(identity),
    };
  }

  DepixReversal copyWith({
    String? qrId,
    int? paymentId,
    int? saleId,
    DateTime? detectedAt,
    String? word,
    String? identity,
  }) => DepixReversal(
    qrId: qrId ?? this.qrId,
    paymentId: paymentId ?? this.paymentId,
    saleId: saleId ?? this.saleId,
    detectedAt: detectedAt ?? this.detectedAt,
    word: word ?? this.word,
    identity: identity ?? this.identity,
  );
  DepixReversal copyWithCompanion(DepixReversalsCompanion data) {
    return DepixReversal(
      qrId: data.qrId.present ? data.qrId.value : this.qrId,
      paymentId: data.paymentId.present ? data.paymentId.value : this.paymentId,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      detectedAt: data.detectedAt.present
          ? data.detectedAt.value
          : this.detectedAt,
      word: data.word.present ? data.word.value : this.word,
      identity: data.identity.present ? data.identity.value : this.identity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DepixReversal(')
          ..write('qrId: $qrId, ')
          ..write('paymentId: $paymentId, ')
          ..write('saleId: $saleId, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('word: $word, ')
          ..write('identity: $identity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(qrId, paymentId, saleId, detectedAt, word, identity);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DepixReversal &&
          other.qrId == this.qrId &&
          other.paymentId == this.paymentId &&
          other.saleId == this.saleId &&
          other.detectedAt == this.detectedAt &&
          other.word == this.word &&
          other.identity == this.identity);
}

class DepixReversalsCompanion extends UpdateCompanion<DepixReversal> {
  final Value<String> qrId;
  final Value<int> paymentId;
  final Value<int> saleId;
  final Value<DateTime> detectedAt;
  final Value<String> word;
  final Value<String> identity;
  final Value<int> rowid;
  const DepixReversalsCompanion({
    this.qrId = const Value.absent(),
    this.paymentId = const Value.absent(),
    this.saleId = const Value.absent(),
    this.detectedAt = const Value.absent(),
    this.word = const Value.absent(),
    this.identity = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DepixReversalsCompanion.insert({
    required String qrId,
    required int paymentId,
    required int saleId,
    this.detectedAt = const Value.absent(),
    required String word,
    required String identity,
    this.rowid = const Value.absent(),
  }) : qrId = Value(qrId),
       paymentId = Value(paymentId),
       saleId = Value(saleId),
       word = Value(word),
       identity = Value(identity);
  static Insertable<DepixReversal> custom({
    Expression<String>? qrId,
    Expression<int>? paymentId,
    Expression<int>? saleId,
    Expression<DateTime>? detectedAt,
    Expression<String>? word,
    Expression<String>? identity,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (qrId != null) 'qr_id': qrId,
      if (paymentId != null) 'payment_id': paymentId,
      if (saleId != null) 'sale_id': saleId,
      if (detectedAt != null) 'detected_at': detectedAt,
      if (word != null) 'word': word,
      if (identity != null) 'identity': identity,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DepixReversalsCompanion copyWith({
    Value<String>? qrId,
    Value<int>? paymentId,
    Value<int>? saleId,
    Value<DateTime>? detectedAt,
    Value<String>? word,
    Value<String>? identity,
    Value<int>? rowid,
  }) {
    return DepixReversalsCompanion(
      qrId: qrId ?? this.qrId,
      paymentId: paymentId ?? this.paymentId,
      saleId: saleId ?? this.saleId,
      detectedAt: detectedAt ?? this.detectedAt,
      word: word ?? this.word,
      identity: identity ?? this.identity,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (qrId.present) {
      map['qr_id'] = Variable<String>(qrId.value);
    }
    if (paymentId.present) {
      map['payment_id'] = Variable<int>(paymentId.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<int>(saleId.value);
    }
    if (detectedAt.present) {
      map['detected_at'] = Variable<DateTime>(detectedAt.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (identity.present) {
      map['identity'] = Variable<String>(identity.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DepixReversalsCompanion(')
          ..write('qrId: $qrId, ')
          ..write('paymentId: $paymentId, ')
          ..write('saleId: $saleId, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('word: $word, ')
          ..write('identity: $identity, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDb extends GeneratedDatabase {
  _$AppDb(QueryExecutor e) : super(e);
  $AppDbManager get managers => $AppDbManager(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $CashSessionsTable cashSessions = $CashSessionsTable(this);
  late final $SalesTable sales = $SalesTable(this);
  late final $SaleItemsTable saleItems = $SaleItemsTable(this);
  late final $PaymentsTable payments = $PaymentsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $StableChargesTable stableCharges = $StableChargesTable(this);
  late final $StableTransfersTable stableTransfers = $StableTransfersTable(
    this,
  );
  late final $SolOffersTable solOffers = $SolOffersTable(this);
  late final $AttendantsTable attendants = $AttendantsTable(this);
  late final $CashMovesTable cashMoves = $CashMovesTable(this);
  late final $StockLotsTable stockLots = $StockLotsTable(this);
  late final $StockMovesTable stockMoves = $StockMovesTable(this);
  late final $RefundsTable refunds = $RefundsTable(this);
  late final $RefundLinesTable refundLines = $RefundLinesTable(this);
  late final $ProductPacksTable productPacks = $ProductPacksTable(this);
  late final $MailOutboxTable mailOutbox = $MailOutboxTable(this);
  late final $EventOutboxTable eventOutbox = $EventOutboxTable(this);
  late final $DepixReversalsTable depixReversals = $DepixReversalsTable(this);
  late final Index paymentsExtIdUnique = Index(
    'payments_ext_id_unique',
    'CREATE UNIQUE INDEX payments_ext_id_unique ON payments (ext_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    products,
    cashSessions,
    sales,
    saleItems,
    payments,
    settings,
    stableCharges,
    stableTransfers,
    solOffers,
    attendants,
    cashMoves,
    stockLots,
    stockMoves,
    refunds,
    refundLines,
    productPacks,
    mailOutbox,
    eventOutbox,
    depixReversals,
    paymentsExtIdUnique,
  ];
}

typedef $$ProductsTableCreateCompanionBuilder = ProductsCompanion Function({
  Value<int> id,
  required String code,
  required String name,
  required int priceCents,
  Value<String> unit,
  Value<int> stockMilli,
  Value<int?> minStockMilli,
  Value<bool> trackLots,
  Value<int?> parentId,
  Value<String?> variantLabel,
  Value<bool> isGroup,
  Value<int?> costCents,
  Value<bool> active,
  Value<DateTime> createdAt,
  Value<String?> imagePath,
  Value<bool> tracksStock,
  Value<String?> category,
});
typedef $$ProductsTableUpdateCompanionBuilder = ProductsCompanion Function({
  Value<int> id,
  Value<String> code,
  Value<String> name,
  Value<int> priceCents,
  Value<String> unit,
  Value<int> stockMilli,
  Value<int?> minStockMilli,
  Value<bool> trackLots,
  Value<int?> parentId,
  Value<String?> variantLabel,
  Value<bool> isGroup,
  Value<int?> costCents,
  Value<bool> active,
  Value<DateTime> createdAt,
  Value<String?> imagePath,
  Value<bool> tracksStock,
  Value<String?> category,
});

final class $$ProductsTableReferences
    extends BaseReferences<_$AppDb, $ProductsTable, Product> {
  $$ProductsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProductsTable _parentIdTable(_$AppDb db) =>
      db.products.createAlias('products__parent_id__products__id');

  $$ProductsTableProcessedTableManager? get parentId {
    final $_column = $_itemColumn<int>('parent_id');
    if ($_column == null) return null;
    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SaleItemsTable, List<SaleItem>>
  _saleItemsRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.saleItems,
    aliasName: 'products__id__sale_items__product_id',
  );

  $$SaleItemsTableProcessedTableManager get saleItemsRefs {
    final manager = $$SaleItemsTableTableManager(
      $_db,
      $_db.saleItems,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_saleItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockLotsTable, List<StockLot>>
  _stockLotsRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.stockLots,
    aliasName: 'products__id__stock_lots__product_id',
  );

  $$StockLotsTableProcessedTableManager get stockLotsRefs {
    final manager = $$StockLotsTableTableManager(
      $_db,
      $_db.stockLots,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockLotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovesTable, List<StockMove>>
  _stockMovesRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.stockMoves,
    aliasName: 'products__id__stock_moves__product_id',
  );

  $$StockMovesTableProcessedTableManager get stockMovesRefs {
    final manager = $$StockMovesTableTableManager(
      $_db,
      $_db.stockMoves,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProductPacksTable, List<ProductPack>>
  _productPacksRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.productPacks,
    aliasName: 'products__id__product_packs__product_id',
  );

  $$ProductPacksTableProcessedTableManager get productPacksRefs {
    final manager = $$ProductPacksTableTableManager(
      $_db,
      $_db.productPacks,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_productPacksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductsTableFilterComposer extends Composer<_$AppDb, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceCents => $composableBuilder(
    column: $table.priceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stockMilli => $composableBuilder(
    column: $table.stockMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minStockMilli => $composableBuilder(
    column: $table.minStockMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get trackLots => $composableBuilder(
    column: $table.trackLots,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantLabel => $composableBuilder(
    column: $table.variantLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isGroup => $composableBuilder(
    column: $table.isGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tracksStock => $composableBuilder(
    column: $table.tracksStock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get parentId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> saleItemsRefs(
    Expression<bool> Function($$SaleItemsTableFilterComposer f) f,
  ) {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableFilterComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockLotsRefs(
    Expression<bool> Function($$StockLotsTableFilterComposer f) f,
  ) {
    final $$StockLotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockLots,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockLotsTableFilterComposer(
            $db: $db,
            $table: $db.stockLots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovesRefs(
    Expression<bool> Function($$StockMovesTableFilterComposer f) f,
  ) {
    final $$StockMovesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovesTableFilterComposer(
            $db: $db,
            $table: $db.stockMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> productPacksRefs(
    Expression<bool> Function($$ProductPacksTableFilterComposer f) f,
  ) {
    final $$ProductPacksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productPacks,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPacksTableFilterComposer(
            $db: $db,
            $table: $db.productPacks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDb, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceCents => $composableBuilder(
    column: $table.priceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stockMilli => $composableBuilder(
    column: $table.stockMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minStockMilli => $composableBuilder(
    column: $table.minStockMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get trackLots => $composableBuilder(
    column: $table.trackLots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantLabel => $composableBuilder(
    column: $table.variantLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isGroup => $composableBuilder(
    column: $table.isGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tracksStock => $composableBuilder(
    column: $table.tracksStock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get parentId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDb, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get priceCents => $composableBuilder(
    column: $table.priceCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get stockMilli => $composableBuilder(
    column: $table.stockMilli,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minStockMilli => $composableBuilder(
    column: $table.minStockMilli,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get trackLots =>
      $composableBuilder(column: $table.trackLots, builder: (column) => column);

  GeneratedColumn<String> get variantLabel => $composableBuilder(
    column: $table.variantLabel,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isGroup =>
      $composableBuilder(column: $table.isGroup, builder: (column) => column);

  GeneratedColumn<int> get costCents =>
      $composableBuilder(column: $table.costCents, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<bool> get tracksStock => $composableBuilder(
    column: $table.tracksStock,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  $$ProductsTableAnnotationComposer get parentId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> saleItemsRefs<T extends Object>(
    Expression<T> Function($$SaleItemsTableAnnotationComposer a) f,
  ) {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockLotsRefs<T extends Object>(
    Expression<T> Function($$StockLotsTableAnnotationComposer a) f,
  ) {
    final $$StockLotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockLots,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockLotsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockLots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockMovesRefs<T extends Object>(
    Expression<T> Function($$StockMovesTableAnnotationComposer a) f,
  ) {
    final $$StockMovesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovesTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> productPacksRefs<T extends Object>(
    Expression<T> Function($$ProductPacksTableAnnotationComposer a) f,
  ) {
    final $$ProductPacksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productPacks,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPacksTableAnnotationComposer(
            $db: $db,
            $table: $db.productPacks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $ProductsTable,
          Product,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (Product, $$ProductsTableReferences),
          Product,
          PrefetchHooks Function({
            bool parentId,
            bool saleItemsRefs,
            bool stockLotsRefs,
            bool stockMovesRefs,
            bool productPacksRefs,
          })
        > {
  $$ProductsTableTableManager(_$AppDb db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> priceCents = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<int> stockMilli = const Value.absent(),
                Value<int?> minStockMilli = const Value.absent(),
                Value<bool> trackLots = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                Value<String?> variantLabel = const Value.absent(),
                Value<bool> isGroup = const Value.absent(),
                Value<int?> costCents = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> tracksStock = const Value.absent(),
                Value<String?> category = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                code: code,
                name: name,
                priceCents: priceCents,
                unit: unit,
                stockMilli: stockMilli,
                minStockMilli: minStockMilli,
                trackLots: trackLots,
                parentId: parentId,
                variantLabel: variantLabel,
                isGroup: isGroup,
                costCents: costCents,
                active: active,
                createdAt: createdAt,
                imagePath: imagePath,
                tracksStock: tracksStock,
                category: category,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                required String name,
                required int priceCents,
                Value<String> unit = const Value.absent(),
                Value<int> stockMilli = const Value.absent(),
                Value<int?> minStockMilli = const Value.absent(),
                Value<bool> trackLots = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                Value<String?> variantLabel = const Value.absent(),
                Value<bool> isGroup = const Value.absent(),
                Value<int?> costCents = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> tracksStock = const Value.absent(),
                Value<String?> category = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                code: code,
                name: name,
                priceCents: priceCents,
                unit: unit,
                stockMilli: stockMilli,
                minStockMilli: minStockMilli,
                trackLots: trackLots,
                parentId: parentId,
                variantLabel: variantLabel,
                isGroup: isGroup,
                costCents: costCents,
                active: active,
                createdAt: createdAt,
                imagePath: imagePath,
                tracksStock: tracksStock,
                category: category,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductsTable, Product>(table),
                  $$ProductsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                parentId = false,
                saleItemsRefs = false,
                stockLotsRefs = false,
                stockMovesRefs = false,
                productPacksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (saleItemsRefs) db.saleItems,
                    if (stockLotsRefs) db.stockLots,
                    if (stockMovesRefs) db.stockMoves,
                    if (productPacksRefs) db.productPacks,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (parentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parentId,
                            referencedTable: $$ProductsTableReferences
                                ._parentIdTable(db),
                            referencedColumn: $$ProductsTableReferences
                                ._parentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (saleItemsRefs)
                        await $_getPrefetchedData<
                          Product,
                          $ProductsTable,
                          SaleItem
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._saleItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).saleItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (stockLotsRefs)
                        await $_getPrefetchedData<
                          Product,
                          $ProductsTable,
                          StockLot
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._stockLotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockLotsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (stockMovesRefs)
                        await $_getPrefetchedData<
                          Product,
                          $ProductsTable,
                          StockMove
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._stockMovesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (productPacksRefs)
                        await $_getPrefetchedData<
                          Product,
                          $ProductsTable,
                          ProductPack
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._productPacksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).productPacksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $ProductsTable,
      Product,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (Product, $$ProductsTableReferences),
      Product,
      PrefetchHooks Function({
        bool parentId,
        bool saleItemsRefs,
        bool stockLotsRefs,
        bool stockMovesRefs,
        bool productPacksRefs,
      })
    >;
typedef $$CashSessionsTableCreateCompanionBuilder =
    CashSessionsCompanion Function({
      Value<int> id,
      required int attendantId,
      Value<DateTime> openedAt,
      Value<DateTime?> closedAt,
      required int floatCents,
      Value<int?> expectedCashCents,
      Value<int?> countedCashCents,
      Value<String?> diffReason,
      Value<String?> snapshot,
    });
typedef $$CashSessionsTableUpdateCompanionBuilder =
    CashSessionsCompanion Function({
      Value<int> id,
      Value<int> attendantId,
      Value<DateTime> openedAt,
      Value<DateTime?> closedAt,
      Value<int> floatCents,
      Value<int?> expectedCashCents,
      Value<int?> countedCashCents,
      Value<String?> diffReason,
      Value<String?> snapshot,
    });

final class $$CashSessionsTableReferences
    extends BaseReferences<_$AppDb, $CashSessionsTable, CashSession> {
  $$CashSessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SalesTable, List<Sale>> _salesRefsTable(
    _$AppDb db,
  ) => MultiTypedResultKey.fromTable(
    db.sales,
    aliasName: 'cash_sessions__id__sales__session_id',
  );

  $$SalesTableProcessedTableManager get salesRefs {
    final manager = $$SalesTableTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_salesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PaymentsTable, List<Payment>> _paymentsRefsTable(
    _$AppDb db,
  ) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: 'cash_sessions__id__payments__session_id',
  );

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CashMovesTable, List<CashMove>>
  _cashMovesRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.cashMoves,
    aliasName: 'cash_sessions__id__cash_moves__session_id',
  );

  $$CashMovesTableProcessedTableManager get cashMovesRefs {
    final manager = $$CashMovesTableTableManager(
      $_db,
      $_db.cashMoves,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cashMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovesTable, List<StockMove>>
  _stockMovesRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.stockMoves,
    aliasName: 'cash_sessions__id__stock_moves__session_id',
  );

  $$StockMovesTableProcessedTableManager get stockMovesRefs {
    final manager = $$StockMovesTableTableManager(
      $_db,
      $_db.stockMoves,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RefundsTable, List<Refund>> _refundsRefsTable(
    _$AppDb db,
  ) => MultiTypedResultKey.fromTable(
    db.refunds,
    aliasName: 'cash_sessions__id__refunds__session_id',
  );

  $$RefundsTableProcessedTableManager get refundsRefs {
    final manager = $$RefundsTableTableManager(
      $_db,
      $_db.refunds,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_refundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CashSessionsTableFilterComposer
    extends Composer<_$AppDb, $CashSessionsTable> {
  $$CashSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attendantId => $composableBuilder(
    column: $table.attendantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get floatCents => $composableBuilder(
    column: $table.floatCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedCashCents => $composableBuilder(
    column: $table.expectedCashCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get countedCashCents => $composableBuilder(
    column: $table.countedCashCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diffReason => $composableBuilder(
    column: $table.diffReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> salesRefs(
    Expression<bool> Function($$SalesTableFilterComposer f) f,
  ) {
    final $$SalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableFilterComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paymentsRefs(
    Expression<bool> Function($$PaymentsTableFilterComposer f) f,
  ) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cashMovesRefs(
    Expression<bool> Function($$CashMovesTableFilterComposer f) f,
  ) {
    final $$CashMovesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashMoves,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashMovesTableFilterComposer(
            $db: $db,
            $table: $db.cashMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovesRefs(
    Expression<bool> Function($$StockMovesTableFilterComposer f) f,
  ) {
    final $$StockMovesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovesTableFilterComposer(
            $db: $db,
            $table: $db.stockMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> refundsRefs(
    Expression<bool> Function($$RefundsTableFilterComposer f) f,
  ) {
    final $$RefundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundsTableFilterComposer(
            $db: $db,
            $table: $db.refunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CashSessionsTableOrderingComposer
    extends Composer<_$AppDb, $CashSessionsTable> {
  $$CashSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attendantId => $composableBuilder(
    column: $table.attendantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get floatCents => $composableBuilder(
    column: $table.floatCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedCashCents => $composableBuilder(
    column: $table.expectedCashCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get countedCashCents => $composableBuilder(
    column: $table.countedCashCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diffReason => $composableBuilder(
    column: $table.diffReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashSessionsTableAnnotationComposer
    extends Composer<_$AppDb, $CashSessionsTable> {
  $$CashSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get attendantId => $composableBuilder(
    column: $table.attendantId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<int> get floatCents => $composableBuilder(
    column: $table.floatCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedCashCents => $composableBuilder(
    column: $table.expectedCashCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get countedCashCents => $composableBuilder(
    column: $table.countedCashCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get diffReason => $composableBuilder(
    column: $table.diffReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get snapshot =>
      $composableBuilder(column: $table.snapshot, builder: (column) => column);

  Expression<T> salesRefs<T extends Object>(
    Expression<T> Function($$SalesTableAnnotationComposer a) f,
  ) {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableAnnotationComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($$PaymentsTableAnnotationComposer a) f,
  ) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cashMovesRefs<T extends Object>(
    Expression<T> Function($$CashMovesTableAnnotationComposer a) f,
  ) {
    final $$CashMovesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashMoves,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashMovesTableAnnotationComposer(
            $db: $db,
            $table: $db.cashMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockMovesRefs<T extends Object>(
    Expression<T> Function($$StockMovesTableAnnotationComposer a) f,
  ) {
    final $$StockMovesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovesTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> refundsRefs<T extends Object>(
    Expression<T> Function($$RefundsTableAnnotationComposer a) f,
  ) {
    final $$RefundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundsTableAnnotationComposer(
            $db: $db,
            $table: $db.refunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CashSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $CashSessionsTable,
          CashSession,
          $$CashSessionsTableFilterComposer,
          $$CashSessionsTableOrderingComposer,
          $$CashSessionsTableAnnotationComposer,
          $$CashSessionsTableCreateCompanionBuilder,
          $$CashSessionsTableUpdateCompanionBuilder,
          (CashSession, $$CashSessionsTableReferences),
          CashSession,
          PrefetchHooks Function({
            bool salesRefs,
            bool paymentsRefs,
            bool cashMovesRefs,
            bool stockMovesRefs,
            bool refundsRefs,
          })
        > {
  $$CashSessionsTableTableManager(_$AppDb db, $CashSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> attendantId = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<int> floatCents = const Value.absent(),
                Value<int?> expectedCashCents = const Value.absent(),
                Value<int?> countedCashCents = const Value.absent(),
                Value<String?> diffReason = const Value.absent(),
                Value<String?> snapshot = const Value.absent(),
              }) => CashSessionsCompanion(
                id: id,
                attendantId: attendantId,
                openedAt: openedAt,
                closedAt: closedAt,
                floatCents: floatCents,
                expectedCashCents: expectedCashCents,
                countedCashCents: countedCashCents,
                diffReason: diffReason,
                snapshot: snapshot,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int attendantId,
                Value<DateTime> openedAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                required int floatCents,
                Value<int?> expectedCashCents = const Value.absent(),
                Value<int?> countedCashCents = const Value.absent(),
                Value<String?> diffReason = const Value.absent(),
                Value<String?> snapshot = const Value.absent(),
              }) => CashSessionsCompanion.insert(
                id: id,
                attendantId: attendantId,
                openedAt: openedAt,
                closedAt: closedAt,
                floatCents: floatCents,
                expectedCashCents: expectedCashCents,
                countedCashCents: countedCashCents,
                diffReason: diffReason,
                snapshot: snapshot,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CashSessionsTable, CashSession>(table),
                  $$CashSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                salesRefs = false,
                paymentsRefs = false,
                cashMovesRefs = false,
                stockMovesRefs = false,
                refundsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (salesRefs) db.sales,
                    if (paymentsRefs) db.payments,
                    if (cashMovesRefs) db.cashMoves,
                    if (stockMovesRefs) db.stockMoves,
                    if (refundsRefs) db.refunds,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (salesRefs)
                        await $_getPrefetchedData<
                          CashSession,
                          $CashSessionsTable,
                          Sale
                        >(
                          currentTable: table,
                          referencedTable: $$CashSessionsTableReferences
                              ._salesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CashSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).salesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sessionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (paymentsRefs)
                        await $_getPrefetchedData<
                          CashSession,
                          $CashSessionsTable,
                          Payment
                        >(
                          currentTable: table,
                          referencedTable: $$CashSessionsTableReferences
                              ._paymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CashSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sessionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (cashMovesRefs)
                        await $_getPrefetchedData<
                          CashSession,
                          $CashSessionsTable,
                          CashMove
                        >(
                          currentTable: table,
                          referencedTable: $$CashSessionsTableReferences
                              ._cashMovesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CashSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).cashMovesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sessionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (stockMovesRefs)
                        await $_getPrefetchedData<
                          CashSession,
                          $CashSessionsTable,
                          StockMove
                        >(
                          currentTable: table,
                          referencedTable: $$CashSessionsTableReferences
                              ._stockMovesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CashSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sessionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (refundsRefs)
                        await $_getPrefetchedData<
                          CashSession,
                          $CashSessionsTable,
                          Refund
                        >(
                          currentTable: table,
                          referencedTable: $$CashSessionsTableReferences
                              ._refundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CashSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).refundsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sessionId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CashSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $CashSessionsTable,
      CashSession,
      $$CashSessionsTableFilterComposer,
      $$CashSessionsTableOrderingComposer,
      $$CashSessionsTableAnnotationComposer,
      $$CashSessionsTableCreateCompanionBuilder,
      $$CashSessionsTableUpdateCompanionBuilder,
      (CashSession, $$CashSessionsTableReferences),
      CashSession,
      PrefetchHooks Function({
        bool salesRefs,
        bool paymentsRefs,
        bool cashMovesRefs,
        bool stockMovesRefs,
        bool refundsRefs,
      })
    >;
typedef $$SalesTableCreateCompanionBuilder = SalesCompanion Function({
  Value<int> id,
  required String status,
  Value<int?> sessionId,
  required int totalCents,
  Value<DateTime> createdAt,
  Value<DateTime?> paidAt,
  Value<DateTime?> committedAt,
});
typedef $$SalesTableUpdateCompanionBuilder = SalesCompanion Function({
  Value<int> id,
  Value<String> status,
  Value<int?> sessionId,
  Value<int> totalCents,
  Value<DateTime> createdAt,
  Value<DateTime?> paidAt,
  Value<DateTime?> committedAt,
});

final class $$SalesTableReferences
    extends BaseReferences<_$AppDb, $SalesTable, Sale> {
  $$SalesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CashSessionsTable _sessionIdTable(_$AppDb db) =>
      db.cashSessions.createAlias('sales__session_id__cash_sessions__id');

  $$CashSessionsTableProcessedTableManager? get sessionId {
    final $_column = $_itemColumn<int>('session_id');
    if ($_column == null) return null;
    final manager = $$CashSessionsTableTableManager(
      $_db,
      $_db.cashSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SaleItemsTable, List<SaleItem>>
  _saleItemsRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.saleItems,
    aliasName: 'sales__id__sale_items__sale_id',
  );

  $$SaleItemsTableProcessedTableManager get saleItemsRefs {
    final manager = $$SaleItemsTableTableManager(
      $_db,
      $_db.saleItems,
    ).filter((f) => f.saleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_saleItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PaymentsTable, List<Payment>> _paymentsRefsTable(
    _$AppDb db,
  ) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: 'sales__id__payments__sale_id',
  );

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.saleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RefundsTable, List<Refund>> _refundsRefsTable(
    _$AppDb db,
  ) => MultiTypedResultKey.fromTable(
    db.refunds,
    aliasName: 'sales__id__refunds__sale_id',
  );

  $$RefundsTableProcessedTableManager get refundsRefs {
    final manager = $$RefundsTableTableManager(
      $_db,
      $_db.refunds,
    ).filter((f) => f.saleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_refundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SalesTableFilterComposer extends Composer<_$AppDb, $SalesTable> {
  $$SalesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get committedAt => $composableBuilder(
    column: $table.committedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CashSessionsTableFilterComposer get sessionId {
    final $$CashSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableFilterComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> saleItemsRefs(
    Expression<bool> Function($$SaleItemsTableFilterComposer f) f,
  ) {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableFilterComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paymentsRefs(
    Expression<bool> Function($$PaymentsTableFilterComposer f) f,
  ) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> refundsRefs(
    Expression<bool> Function($$RefundsTableFilterComposer f) f,
  ) {
    final $$RefundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundsTableFilterComposer(
            $db: $db,
            $table: $db.refunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SalesTableOrderingComposer extends Composer<_$AppDb, $SalesTable> {
  $$SalesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get committedAt => $composableBuilder(
    column: $table.committedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CashSessionsTableOrderingComposer get sessionId {
    final $$CashSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SalesTableAnnotationComposer extends Composer<_$AppDb, $SalesTable> {
  $$SalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<DateTime> get committedAt => $composableBuilder(
    column: $table.committedAt,
    builder: (column) => column,
  );

  $$CashSessionsTableAnnotationComposer get sessionId {
    final $$CashSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> saleItemsRefs<T extends Object>(
    Expression<T> Function($$SaleItemsTableAnnotationComposer a) f,
  ) {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($$PaymentsTableAnnotationComposer a) f,
  ) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> refundsRefs<T extends Object>(
    Expression<T> Function($$RefundsTableAnnotationComposer a) f,
  ) {
    final $$RefundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundsTableAnnotationComposer(
            $db: $db,
            $table: $db.refunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SalesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SalesTable,
          Sale,
          $$SalesTableFilterComposer,
          $$SalesTableOrderingComposer,
          $$SalesTableAnnotationComposer,
          $$SalesTableCreateCompanionBuilder,
          $$SalesTableUpdateCompanionBuilder,
          (Sale, $$SalesTableReferences),
          Sale,
          PrefetchHooks Function({
            bool sessionId,
            bool saleItemsRefs,
            bool paymentsRefs,
            bool refundsRefs,
          })
        > {
  $$SalesTableTableManager(_$AppDb db, $SalesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> sessionId = const Value.absent(),
                Value<int> totalCents = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> paidAt = const Value.absent(),
                Value<DateTime?> committedAt = const Value.absent(),
              }) => SalesCompanion(
                id: id,
                status: status,
                sessionId: sessionId,
                totalCents: totalCents,
                createdAt: createdAt,
                paidAt: paidAt,
                committedAt: committedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String status,
                Value<int?> sessionId = const Value.absent(),
                required int totalCents,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> paidAt = const Value.absent(),
                Value<DateTime?> committedAt = const Value.absent(),
              }) => SalesCompanion.insert(
                id: id,
                status: status,
                sessionId: sessionId,
                totalCents: totalCents,
                createdAt: createdAt,
                paidAt: paidAt,
                committedAt: committedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SalesTable, Sale>(table),
                  $$SalesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessionId = false,
                saleItemsRefs = false,
                paymentsRefs = false,
                refundsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (saleItemsRefs) db.saleItems,
                    if (paymentsRefs) db.payments,
                    if (refundsRefs) db.refunds,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$SalesTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$SalesTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (saleItemsRefs)
                        await $_getPrefetchedData<Sale, $SalesTable, SaleItem>(
                          currentTable: table,
                          referencedTable: $$SalesTableReferences
                              ._saleItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SalesTableReferences(
                                db,
                                table,
                                p0,
                              ).saleItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.saleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (paymentsRefs)
                        await $_getPrefetchedData<Sale, $SalesTable, Payment>(
                          currentTable: table,
                          referencedTable: $$SalesTableReferences
                              ._paymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SalesTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.saleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (refundsRefs)
                        await $_getPrefetchedData<Sale, $SalesTable, Refund>(
                          currentTable: table,
                          referencedTable: $$SalesTableReferences
                              ._refundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SalesTableReferences(db, table, p0).refundsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.saleId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SalesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SalesTable,
      Sale,
      $$SalesTableFilterComposer,
      $$SalesTableOrderingComposer,
      $$SalesTableAnnotationComposer,
      $$SalesTableCreateCompanionBuilder,
      $$SalesTableUpdateCompanionBuilder,
      (Sale, $$SalesTableReferences),
      Sale,
      PrefetchHooks Function({
        bool sessionId,
        bool saleItemsRefs,
        bool paymentsRefs,
        bool refundsRefs,
      })
    >;
typedef $$SaleItemsTableCreateCompanionBuilder = SaleItemsCompanion Function({
  Value<int> id,
  required int saleId,
  required int productId,
  required String name,
  required int qtyMilli,
  required int unitPriceCents,
  required int totalCents,
  Value<int?> unitCostCents,
});
typedef $$SaleItemsTableUpdateCompanionBuilder = SaleItemsCompanion Function({
  Value<int> id,
  Value<int> saleId,
  Value<int> productId,
  Value<String> name,
  Value<int> qtyMilli,
  Value<int> unitPriceCents,
  Value<int> totalCents,
  Value<int?> unitCostCents,
});

final class $$SaleItemsTableReferences
    extends BaseReferences<_$AppDb, $SaleItemsTable, SaleItem> {
  $$SaleItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SalesTable _saleIdTable(_$AppDb db) =>
      db.sales.createAlias('sale_items__sale_id__sales__id');

  $$SalesTableProcessedTableManager get saleId {
    final $_column = $_itemColumn<int>('sale_id')!;

    final manager = $$SalesTableTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductsTable _productIdTable(_$AppDb db) =>
      db.products.createAlias('sale_items__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<int>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SaleItemsTableFilterComposer
    extends Composer<_$AppDb, $SaleItemsTable> {
  $$SaleItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qtyMilli => $composableBuilder(
    column: $table.qtyMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitCostCents => $composableBuilder(
    column: $table.unitCostCents,
    builder: (column) => ColumnFilters(column),
  );

  $$SalesTableFilterComposer get saleId {
    final $$SalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableFilterComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleItemsTableOrderingComposer
    extends Composer<_$AppDb, $SaleItemsTable> {
  $$SaleItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qtyMilli => $composableBuilder(
    column: $table.qtyMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitCostCents => $composableBuilder(
    column: $table.unitCostCents,
    builder: (column) => ColumnOrderings(column),
  );

  $$SalesTableOrderingComposer get saleId {
    final $$SalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableOrderingComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleItemsTableAnnotationComposer
    extends Composer<_$AppDb, $SaleItemsTable> {
  $$SaleItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get qtyMilli =>
      $composableBuilder(column: $table.qtyMilli, builder: (column) => column);

  GeneratedColumn<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitCostCents => $composableBuilder(
    column: $table.unitCostCents,
    builder: (column) => column,
  );

  $$SalesTableAnnotationComposer get saleId {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableAnnotationComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleItemsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SaleItemsTable,
          SaleItem,
          $$SaleItemsTableFilterComposer,
          $$SaleItemsTableOrderingComposer,
          $$SaleItemsTableAnnotationComposer,
          $$SaleItemsTableCreateCompanionBuilder,
          $$SaleItemsTableUpdateCompanionBuilder,
          (SaleItem, $$SaleItemsTableReferences),
          SaleItem,
          PrefetchHooks Function({bool saleId, bool productId})
        > {
  $$SaleItemsTableTableManager(_$AppDb db, $SaleItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> saleId = const Value.absent(),
                Value<int> productId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> qtyMilli = const Value.absent(),
                Value<int> unitPriceCents = const Value.absent(),
                Value<int> totalCents = const Value.absent(),
                Value<int?> unitCostCents = const Value.absent(),
              }) => SaleItemsCompanion(
                id: id,
                saleId: saleId,
                productId: productId,
                name: name,
                qtyMilli: qtyMilli,
                unitPriceCents: unitPriceCents,
                totalCents: totalCents,
                unitCostCents: unitCostCents,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int saleId,
                required int productId,
                required String name,
                required int qtyMilli,
                required int unitPriceCents,
                required int totalCents,
                Value<int?> unitCostCents = const Value.absent(),
              }) => SaleItemsCompanion.insert(
                id: id,
                saleId: saleId,
                productId: productId,
                name: name,
                qtyMilli: qtyMilli,
                unitPriceCents: unitPriceCents,
                totalCents: totalCents,
                unitCostCents: unitCostCents,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SaleItemsTable, SaleItem>(table),
                  $$SaleItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({saleId = false, productId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (saleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.saleId,
                        referencedTable: $$SaleItemsTableReferences
                            ._saleIdTable(db),
                        referencedColumn: $$SaleItemsTableReferences
                            ._saleIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (productId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productId,
                        referencedTable: $$SaleItemsTableReferences
                            ._productIdTable(db),
                        referencedColumn: $$SaleItemsTableReferences
                            ._productIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SaleItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SaleItemsTable,
      SaleItem,
      $$SaleItemsTableFilterComposer,
      $$SaleItemsTableOrderingComposer,
      $$SaleItemsTableAnnotationComposer,
      $$SaleItemsTableCreateCompanionBuilder,
      $$SaleItemsTableUpdateCompanionBuilder,
      (SaleItem, $$SaleItemsTableReferences),
      SaleItem,
      PrefetchHooks Function({bool saleId, bool productId})
    >;
typedef $$PaymentsTableCreateCompanionBuilder = PaymentsCompanion Function({
  Value<int> id,
  required int saleId,
  required String rail,
  required int amountCents,
  Value<int> changeCents,
  Value<String?> ref,
  Value<DateTime> createdAt,
  Value<String> status,
  Value<int?> sats,
  Value<int?> rateCents,
  Value<DateTime?> settledAt,
  Value<String?> extId,
  Value<int?> sessionId,
});
typedef $$PaymentsTableUpdateCompanionBuilder = PaymentsCompanion Function({
  Value<int> id,
  Value<int> saleId,
  Value<String> rail,
  Value<int> amountCents,
  Value<int> changeCents,
  Value<String?> ref,
  Value<DateTime> createdAt,
  Value<String> status,
  Value<int?> sats,
  Value<int?> rateCents,
  Value<DateTime?> settledAt,
  Value<String?> extId,
  Value<int?> sessionId,
});

final class $$PaymentsTableReferences
    extends BaseReferences<_$AppDb, $PaymentsTable, Payment> {
  $$PaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SalesTable _saleIdTable(_$AppDb db) =>
      db.sales.createAlias('payments__sale_id__sales__id');

  $$SalesTableProcessedTableManager get saleId {
    final $_column = $_itemColumn<int>('sale_id')!;

    final manager = $$SalesTableTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CashSessionsTable _sessionIdTable(_$AppDb db) =>
      db.cashSessions.createAlias('payments__session_id__cash_sessions__id');

  $$CashSessionsTableProcessedTableManager? get sessionId {
    final $_column = $_itemColumn<int>('session_id');
    if ($_column == null) return null;
    final manager = $$CashSessionsTableTableManager(
      $_db,
      $_db.cashSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StableChargesTable, List<StableCharge>>
  _stableChargesRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.stableCharges,
    aliasName: 'payments__id__stable_charges__payment_id',
  );

  $$StableChargesTableProcessedTableManager get stableChargesRefs {
    final manager = $$StableChargesTableTableManager(
      $_db,
      $_db.stableCharges,
    ).filter((f) => f.paymentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stableChargesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RefundLinesTable, List<RefundLine>>
  _refundLinesRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.refundLines,
    aliasName: 'payments__id__refund_lines__payment_id',
  );

  $$RefundLinesTableProcessedTableManager get refundLinesRefs {
    final manager = $$RefundLinesTableTableManager(
      $_db,
      $_db.refundLines,
    ).filter((f) => f.paymentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_refundLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PaymentsTableFilterComposer extends Composer<_$AppDb, $PaymentsTable> {
  $$PaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rail => $composableBuilder(
    column: $table.rail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changeCents => $composableBuilder(
    column: $table.changeCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sats => $composableBuilder(
    column: $table.sats,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rateCents => $composableBuilder(
    column: $table.rateCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get settledAt => $composableBuilder(
    column: $table.settledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extId => $composableBuilder(
    column: $table.extId,
    builder: (column) => ColumnFilters(column),
  );

  $$SalesTableFilterComposer get saleId {
    final $$SalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableFilterComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CashSessionsTableFilterComposer get sessionId {
    final $$CashSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableFilterComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> stableChargesRefs(
    Expression<bool> Function($$StableChargesTableFilterComposer f) f,
  ) {
    final $$StableChargesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stableCharges,
      getReferencedColumn: (t) => t.paymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StableChargesTableFilterComposer(
            $db: $db,
            $table: $db.stableCharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> refundLinesRefs(
    Expression<bool> Function($$RefundLinesTableFilterComposer f) f,
  ) {
    final $$RefundLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refundLines,
      getReferencedColumn: (t) => t.paymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundLinesTableFilterComposer(
            $db: $db,
            $table: $db.refundLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PaymentsTableOrderingComposer
    extends Composer<_$AppDb, $PaymentsTable> {
  $$PaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rail => $composableBuilder(
    column: $table.rail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changeCents => $composableBuilder(
    column: $table.changeCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sats => $composableBuilder(
    column: $table.sats,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rateCents => $composableBuilder(
    column: $table.rateCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get settledAt => $composableBuilder(
    column: $table.settledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extId => $composableBuilder(
    column: $table.extId,
    builder: (column) => ColumnOrderings(column),
  );

  $$SalesTableOrderingComposer get saleId {
    final $$SalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableOrderingComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CashSessionsTableOrderingComposer get sessionId {
    final $$CashSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentsTableAnnotationComposer
    extends Composer<_$AppDb, $PaymentsTable> {
  $$PaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rail =>
      $composableBuilder(column: $table.rail, builder: (column) => column);

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get changeCents => $composableBuilder(
    column: $table.changeCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get sats =>
      $composableBuilder(column: $table.sats, builder: (column) => column);

  GeneratedColumn<int> get rateCents =>
      $composableBuilder(column: $table.rateCents, builder: (column) => column);

  GeneratedColumn<DateTime> get settledAt =>
      $composableBuilder(column: $table.settledAt, builder: (column) => column);

  GeneratedColumn<String> get extId =>
      $composableBuilder(column: $table.extId, builder: (column) => column);

  $$SalesTableAnnotationComposer get saleId {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableAnnotationComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CashSessionsTableAnnotationComposer get sessionId {
    final $$CashSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> stableChargesRefs<T extends Object>(
    Expression<T> Function($$StableChargesTableAnnotationComposer a) f,
  ) {
    final $$StableChargesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stableCharges,
      getReferencedColumn: (t) => t.paymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StableChargesTableAnnotationComposer(
            $db: $db,
            $table: $db.stableCharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> refundLinesRefs<T extends Object>(
    Expression<T> Function($$RefundLinesTableAnnotationComposer a) f,
  ) {
    final $$RefundLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refundLines,
      getReferencedColumn: (t) => t.paymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.refundLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $PaymentsTable,
          Payment,
          $$PaymentsTableFilterComposer,
          $$PaymentsTableOrderingComposer,
          $$PaymentsTableAnnotationComposer,
          $$PaymentsTableCreateCompanionBuilder,
          $$PaymentsTableUpdateCompanionBuilder,
          (Payment, $$PaymentsTableReferences),
          Payment,
          PrefetchHooks Function({
            bool saleId,
            bool sessionId,
            bool stableChargesRefs,
            bool refundLinesRefs,
          })
        > {
  $$PaymentsTableTableManager(_$AppDb db, $PaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> saleId = const Value.absent(),
                Value<String> rail = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<int> changeCents = const Value.absent(),
                Value<String?> ref = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> sats = const Value.absent(),
                Value<int?> rateCents = const Value.absent(),
                Value<DateTime?> settledAt = const Value.absent(),
                Value<String?> extId = const Value.absent(),
                Value<int?> sessionId = const Value.absent(),
              }) => PaymentsCompanion(
                id: id,
                saleId: saleId,
                rail: rail,
                amountCents: amountCents,
                changeCents: changeCents,
                ref: ref,
                createdAt: createdAt,
                status: status,
                sats: sats,
                rateCents: rateCents,
                settledAt: settledAt,
                extId: extId,
                sessionId: sessionId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int saleId,
                required String rail,
                required int amountCents,
                Value<int> changeCents = const Value.absent(),
                Value<String?> ref = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> sats = const Value.absent(),
                Value<int?> rateCents = const Value.absent(),
                Value<DateTime?> settledAt = const Value.absent(),
                Value<String?> extId = const Value.absent(),
                Value<int?> sessionId = const Value.absent(),
              }) => PaymentsCompanion.insert(
                id: id,
                saleId: saleId,
                rail: rail,
                amountCents: amountCents,
                changeCents: changeCents,
                ref: ref,
                createdAt: createdAt,
                status: status,
                sats: sats,
                rateCents: rateCents,
                settledAt: settledAt,
                extId: extId,
                sessionId: sessionId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentsTable, Payment>(table),
                  $$PaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                saleId = false,
                sessionId = false,
                stableChargesRefs = false,
                refundLinesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (stableChargesRefs) db.stableCharges,
                    if (refundLinesRefs) db.refundLines,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (saleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.saleId,
                            referencedTable: $$PaymentsTableReferences
                                ._saleIdTable(db),
                            referencedColumn: $$PaymentsTableReferences
                                ._saleIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$PaymentsTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$PaymentsTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (stableChargesRefs)
                        await $_getPrefetchedData<
                          Payment,
                          $PaymentsTable,
                          StableCharge
                        >(
                          currentTable: table,
                          referencedTable: $$PaymentsTableReferences
                              ._stableChargesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PaymentsTableReferences(
                                db,
                                table,
                                p0,
                              ).stableChargesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.paymentId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (refundLinesRefs)
                        await $_getPrefetchedData<
                          Payment,
                          $PaymentsTable,
                          RefundLine
                        >(
                          currentTable: table,
                          referencedTable: $$PaymentsTableReferences
                              ._refundLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PaymentsTableReferences(
                                db,
                                table,
                                p0,
                              ).refundLinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.paymentId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $PaymentsTable,
      Payment,
      $$PaymentsTableFilterComposer,
      $$PaymentsTableOrderingComposer,
      $$PaymentsTableAnnotationComposer,
      $$PaymentsTableCreateCompanionBuilder,
      $$PaymentsTableUpdateCompanionBuilder,
      (Payment, $$PaymentsTableReferences),
      Payment,
      PrefetchHooks Function({
        bool saleId,
        bool sessionId,
        bool stableChargesRefs,
        bool refundLinesRefs,
      })
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer extends Composer<_$AppDb, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDb, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDb, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDb, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDb db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDb, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDb, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$StableChargesTableCreateCompanionBuilder =
    StableChargesCompanion Function({
      Value<int> paymentId,
      required String chargeId,
      required String token,
      required String tokenContract,
      required String payAddress,
      required String units,
      required String feeUnits,
      required String totalUnits,
      Value<String> creditedUnits,
      required int rateE6,
      required DateTime expiresAt,
      required int startBlock,
      Value<String?> note,
      Value<String> network,
      Value<String?> shop,
      Value<int?> exchangeSlot,
    });
typedef $$StableChargesTableUpdateCompanionBuilder =
    StableChargesCompanion Function({
      Value<int> paymentId,
      Value<String> chargeId,
      Value<String> token,
      Value<String> tokenContract,
      Value<String> payAddress,
      Value<String> units,
      Value<String> feeUnits,
      Value<String> totalUnits,
      Value<String> creditedUnits,
      Value<int> rateE6,
      Value<DateTime> expiresAt,
      Value<int> startBlock,
      Value<String?> note,
      Value<String> network,
      Value<String?> shop,
      Value<int?> exchangeSlot,
    });

final class $$StableChargesTableReferences
    extends BaseReferences<_$AppDb, $StableChargesTable, StableCharge> {
  $$StableChargesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PaymentsTable _paymentIdTable(_$AppDb db) =>
      db.payments.createAlias('stable_charges__payment_id__payments__id');

  $$PaymentsTableProcessedTableManager get paymentId {
    final $_column = $_itemColumn<int>('payment_id')!;

    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paymentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StableTransfersTable, List<StableTransfer>>
  _stableTransfersRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.stableTransfers,
    aliasName: 'stable_charges__charge_id__stable_transfers__charge_id',
  );

  $$StableTransfersTableProcessedTableManager get stableTransfersRefs {
    final manager =
        $$StableTransfersTableTableManager($_db, $_db.stableTransfers).filter(
          (f) =>
              f.chargeId.chargeId.sqlEquals($_itemColumn<String>('charge_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _stableTransfersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SolOffersTable, List<SolOffer>>
  _solOffersRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.solOffers,
    aliasName: 'stable_charges__charge_id__sol_offers__charge_id',
  );

  $$SolOffersTableProcessedTableManager get solOffersRefs {
    final manager = $$SolOffersTableTableManager($_db, $_db.solOffers).filter(
      (f) => f.chargeId.chargeId.sqlEquals($_itemColumn<String>('charge_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_solOffersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StableChargesTableFilterComposer
    extends Composer<_$AppDb, $StableChargesTable> {
  $$StableChargesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chargeId => $composableBuilder(
    column: $table.chargeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tokenContract => $composableBuilder(
    column: $table.tokenContract,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payAddress => $composableBuilder(
    column: $table.payAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feeUnits => $composableBuilder(
    column: $table.feeUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get totalUnits => $composableBuilder(
    column: $table.totalUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creditedUnits => $composableBuilder(
    column: $table.creditedUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rateE6 => $composableBuilder(
    column: $table.rateE6,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startBlock => $composableBuilder(
    column: $table.startBlock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get network => $composableBuilder(
    column: $table.network,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shop => $composableBuilder(
    column: $table.shop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exchangeSlot => $composableBuilder(
    column: $table.exchangeSlot,
    builder: (column) => ColumnFilters(column),
  );

  $$PaymentsTableFilterComposer get paymentId {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> stableTransfersRefs(
    Expression<bool> Function($$StableTransfersTableFilterComposer f) f,
  ) {
    final $$StableTransfersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chargeId,
      referencedTable: $db.stableTransfers,
      getReferencedColumn: (t) => t.chargeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StableTransfersTableFilterComposer(
            $db: $db,
            $table: $db.stableTransfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> solOffersRefs(
    Expression<bool> Function($$SolOffersTableFilterComposer f) f,
  ) {
    final $$SolOffersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chargeId,
      referencedTable: $db.solOffers,
      getReferencedColumn: (t) => t.chargeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SolOffersTableFilterComposer(
            $db: $db,
            $table: $db.solOffers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StableChargesTableOrderingComposer
    extends Composer<_$AppDb, $StableChargesTable> {
  $$StableChargesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chargeId => $composableBuilder(
    column: $table.chargeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tokenContract => $composableBuilder(
    column: $table.tokenContract,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payAddress => $composableBuilder(
    column: $table.payAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feeUnits => $composableBuilder(
    column: $table.feeUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get totalUnits => $composableBuilder(
    column: $table.totalUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creditedUnits => $composableBuilder(
    column: $table.creditedUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rateE6 => $composableBuilder(
    column: $table.rateE6,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startBlock => $composableBuilder(
    column: $table.startBlock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get network => $composableBuilder(
    column: $table.network,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shop => $composableBuilder(
    column: $table.shop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exchangeSlot => $composableBuilder(
    column: $table.exchangeSlot,
    builder: (column) => ColumnOrderings(column),
  );

  $$PaymentsTableOrderingComposer get paymentId {
    final $$PaymentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableOrderingComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StableChargesTableAnnotationComposer
    extends Composer<_$AppDb, $StableChargesTable> {
  $$StableChargesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chargeId =>
      $composableBuilder(column: $table.chargeId, builder: (column) => column);

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<String> get tokenContract => $composableBuilder(
    column: $table.tokenContract,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payAddress => $composableBuilder(
    column: $table.payAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<String> get feeUnits =>
      $composableBuilder(column: $table.feeUnits, builder: (column) => column);

  GeneratedColumn<String> get totalUnits => $composableBuilder(
    column: $table.totalUnits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get creditedUnits => $composableBuilder(
    column: $table.creditedUnits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rateE6 =>
      $composableBuilder(column: $table.rateE6, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<int> get startBlock => $composableBuilder(
    column: $table.startBlock,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get network =>
      $composableBuilder(column: $table.network, builder: (column) => column);

  GeneratedColumn<String> get shop =>
      $composableBuilder(column: $table.shop, builder: (column) => column);

  GeneratedColumn<int> get exchangeSlot => $composableBuilder(
    column: $table.exchangeSlot,
    builder: (column) => column,
  );

  $$PaymentsTableAnnotationComposer get paymentId {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> stableTransfersRefs<T extends Object>(
    Expression<T> Function($$StableTransfersTableAnnotationComposer a) f,
  ) {
    final $$StableTransfersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chargeId,
      referencedTable: $db.stableTransfers,
      getReferencedColumn: (t) => t.chargeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StableTransfersTableAnnotationComposer(
            $db: $db,
            $table: $db.stableTransfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> solOffersRefs<T extends Object>(
    Expression<T> Function($$SolOffersTableAnnotationComposer a) f,
  ) {
    final $$SolOffersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chargeId,
      referencedTable: $db.solOffers,
      getReferencedColumn: (t) => t.chargeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SolOffersTableAnnotationComposer(
            $db: $db,
            $table: $db.solOffers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StableChargesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $StableChargesTable,
          StableCharge,
          $$StableChargesTableFilterComposer,
          $$StableChargesTableOrderingComposer,
          $$StableChargesTableAnnotationComposer,
          $$StableChargesTableCreateCompanionBuilder,
          $$StableChargesTableUpdateCompanionBuilder,
          (StableCharge, $$StableChargesTableReferences),
          StableCharge,
          PrefetchHooks Function({
            bool paymentId,
            bool stableTransfersRefs,
            bool solOffersRefs,
          })
        > {
  $$StableChargesTableTableManager(_$AppDb db, $StableChargesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StableChargesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StableChargesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StableChargesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> paymentId = const Value.absent(),
                Value<String> chargeId = const Value.absent(),
                Value<String> token = const Value.absent(),
                Value<String> tokenContract = const Value.absent(),
                Value<String> payAddress = const Value.absent(),
                Value<String> units = const Value.absent(),
                Value<String> feeUnits = const Value.absent(),
                Value<String> totalUnits = const Value.absent(),
                Value<String> creditedUnits = const Value.absent(),
                Value<int> rateE6 = const Value.absent(),
                Value<DateTime> expiresAt = const Value.absent(),
                Value<int> startBlock = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> network = const Value.absent(),
                Value<String?> shop = const Value.absent(),
                Value<int?> exchangeSlot = const Value.absent(),
              }) => StableChargesCompanion(
                paymentId: paymentId,
                chargeId: chargeId,
                token: token,
                tokenContract: tokenContract,
                payAddress: payAddress,
                units: units,
                feeUnits: feeUnits,
                totalUnits: totalUnits,
                creditedUnits: creditedUnits,
                rateE6: rateE6,
                expiresAt: expiresAt,
                startBlock: startBlock,
                note: note,
                network: network,
                shop: shop,
                exchangeSlot: exchangeSlot,
              ),
          createCompanionCallback:
              ({
                Value<int> paymentId = const Value.absent(),
                required String chargeId,
                required String token,
                required String tokenContract,
                required String payAddress,
                required String units,
                required String feeUnits,
                required String totalUnits,
                Value<String> creditedUnits = const Value.absent(),
                required int rateE6,
                required DateTime expiresAt,
                required int startBlock,
                Value<String?> note = const Value.absent(),
                Value<String> network = const Value.absent(),
                Value<String?> shop = const Value.absent(),
                Value<int?> exchangeSlot = const Value.absent(),
              }) => StableChargesCompanion.insert(
                paymentId: paymentId,
                chargeId: chargeId,
                token: token,
                tokenContract: tokenContract,
                payAddress: payAddress,
                units: units,
                feeUnits: feeUnits,
                totalUnits: totalUnits,
                creditedUnits: creditedUnits,
                rateE6: rateE6,
                expiresAt: expiresAt,
                startBlock: startBlock,
                note: note,
                network: network,
                shop: shop,
                exchangeSlot: exchangeSlot,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StableChargesTable, StableCharge>(table),
                  $$StableChargesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                paymentId = false,
                stableTransfersRefs = false,
                solOffersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (stableTransfersRefs) db.stableTransfers,
                    if (solOffersRefs) db.solOffers,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (paymentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.paymentId,
                            referencedTable: $$StableChargesTableReferences
                                ._paymentIdTable(db),
                            referencedColumn: $$StableChargesTableReferences
                                ._paymentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (stableTransfersRefs)
                        await $_getPrefetchedData<
                          StableCharge,
                          $StableChargesTable,
                          StableTransfer
                        >(
                          currentTable: table,
                          referencedTable: $$StableChargesTableReferences
                              ._stableTransfersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StableChargesTableReferences(
                                db,
                                table,
                                p0,
                              ).stableTransfersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.chargeId == item.chargeId,
                              ),
                          typedResults: items,
                        ),
                      if (solOffersRefs)
                        await $_getPrefetchedData<
                          StableCharge,
                          $StableChargesTable,
                          SolOffer
                        >(
                          currentTable: table,
                          referencedTable: $$StableChargesTableReferences
                              ._solOffersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StableChargesTableReferences(
                                db,
                                table,
                                p0,
                              ).solOffersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.chargeId == item.chargeId,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$StableChargesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $StableChargesTable,
      StableCharge,
      $$StableChargesTableFilterComposer,
      $$StableChargesTableOrderingComposer,
      $$StableChargesTableAnnotationComposer,
      $$StableChargesTableCreateCompanionBuilder,
      $$StableChargesTableUpdateCompanionBuilder,
      (StableCharge, $$StableChargesTableReferences),
      StableCharge,
      PrefetchHooks Function({
        bool paymentId,
        bool stableTransfersRefs,
        bool solOffersRefs,
      })
    >;
typedef $$StableTransfersTableCreateCompanionBuilder =
    StableTransfersCompanion Function({
      required String txLog,
      required String chargeId,
      required String units,
      required int blockNumber,
      Value<bool> late,
      Value<int> rowid,
    });
typedef $$StableTransfersTableUpdateCompanionBuilder =
    StableTransfersCompanion Function({
      Value<String> txLog,
      Value<String> chargeId,
      Value<String> units,
      Value<int> blockNumber,
      Value<bool> late,
      Value<int> rowid,
    });

final class $$StableTransfersTableReferences
    extends BaseReferences<_$AppDb, $StableTransfersTable, StableTransfer> {
  $$StableTransfersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StableChargesTable _chargeIdTable(_$AppDb db) => db.stableCharges
      .createAlias('stable_transfers__charge_id__stable_charges__charge_id');

  $$StableChargesTableProcessedTableManager get chargeId {
    final $_column = $_itemColumn<String>('charge_id')!;

    final manager = $$StableChargesTableTableManager(
      $_db,
      $_db.stableCharges,
    ).filter((f) => f.chargeId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chargeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StableTransfersTableFilterComposer
    extends Composer<_$AppDb, $StableTransfersTable> {
  $$StableTransfersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get txLog => $composableBuilder(
    column: $table.txLog,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get blockNumber => $composableBuilder(
    column: $table.blockNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get late => $composableBuilder(
    column: $table.late,
    builder: (column) => ColumnFilters(column),
  );

  $$StableChargesTableFilterComposer get chargeId {
    final $$StableChargesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chargeId,
      referencedTable: $db.stableCharges,
      getReferencedColumn: (t) => t.chargeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StableChargesTableFilterComposer(
            $db: $db,
            $table: $db.stableCharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StableTransfersTableOrderingComposer
    extends Composer<_$AppDb, $StableTransfersTable> {
  $$StableTransfersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get txLog => $composableBuilder(
    column: $table.txLog,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get blockNumber => $composableBuilder(
    column: $table.blockNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get late => $composableBuilder(
    column: $table.late,
    builder: (column) => ColumnOrderings(column),
  );

  $$StableChargesTableOrderingComposer get chargeId {
    final $$StableChargesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chargeId,
      referencedTable: $db.stableCharges,
      getReferencedColumn: (t) => t.chargeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StableChargesTableOrderingComposer(
            $db: $db,
            $table: $db.stableCharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StableTransfersTableAnnotationComposer
    extends Composer<_$AppDb, $StableTransfersTable> {
  $$StableTransfersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get txLog =>
      $composableBuilder(column: $table.txLog, builder: (column) => column);

  GeneratedColumn<String> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<int> get blockNumber => $composableBuilder(
    column: $table.blockNumber,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get late =>
      $composableBuilder(column: $table.late, builder: (column) => column);

  $$StableChargesTableAnnotationComposer get chargeId {
    final $$StableChargesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chargeId,
      referencedTable: $db.stableCharges,
      getReferencedColumn: (t) => t.chargeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StableChargesTableAnnotationComposer(
            $db: $db,
            $table: $db.stableCharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StableTransfersTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $StableTransfersTable,
          StableTransfer,
          $$StableTransfersTableFilterComposer,
          $$StableTransfersTableOrderingComposer,
          $$StableTransfersTableAnnotationComposer,
          $$StableTransfersTableCreateCompanionBuilder,
          $$StableTransfersTableUpdateCompanionBuilder,
          (StableTransfer, $$StableTransfersTableReferences),
          StableTransfer,
          PrefetchHooks Function({bool chargeId})
        > {
  $$StableTransfersTableTableManager(_$AppDb db, $StableTransfersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StableTransfersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StableTransfersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StableTransfersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> txLog = const Value.absent(),
                Value<String> chargeId = const Value.absent(),
                Value<String> units = const Value.absent(),
                Value<int> blockNumber = const Value.absent(),
                Value<bool> late = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StableTransfersCompanion(
                txLog: txLog,
                chargeId: chargeId,
                units: units,
                blockNumber: blockNumber,
                late: late,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String txLog,
                required String chargeId,
                required String units,
                required int blockNumber,
                Value<bool> late = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StableTransfersCompanion.insert(
                txLog: txLog,
                chargeId: chargeId,
                units: units,
                blockNumber: blockNumber,
                late: late,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StableTransfersTable, StableTransfer>(table),
                  $$StableTransfersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({chargeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (chargeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.chargeId,
                        referencedTable: $$StableTransfersTableReferences
                            ._chargeIdTable(db),
                        referencedColumn: $$StableTransfersTableReferences
                            ._chargeIdTable(db)
                            .chargeId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StableTransfersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $StableTransfersTable,
      StableTransfer,
      $$StableTransfersTableFilterComposer,
      $$StableTransfersTableOrderingComposer,
      $$StableTransfersTableAnnotationComposer,
      $$StableTransfersTableCreateCompanionBuilder,
      $$StableTransfersTableUpdateCompanionBuilder,
      (StableTransfer, $$StableTransfersTableReferences),
      StableTransfer,
      PrefetchHooks Function({bool chargeId})
    >;
typedef $$SolOffersTableCreateCompanionBuilder = SolOffersCompanion Function({
  required String signature,
  required String chargeId,
  required String units,
  required DateTime minedAt,
  Value<String> state,
  Value<int> rowid,
});
typedef $$SolOffersTableUpdateCompanionBuilder = SolOffersCompanion Function({
  Value<String> signature,
  Value<String> chargeId,
  Value<String> units,
  Value<DateTime> minedAt,
  Value<String> state,
  Value<int> rowid,
});

final class $$SolOffersTableReferences
    extends BaseReferences<_$AppDb, $SolOffersTable, SolOffer> {
  $$SolOffersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StableChargesTable _chargeIdTable(_$AppDb db) => db.stableCharges
      .createAlias('sol_offers__charge_id__stable_charges__charge_id');

  $$StableChargesTableProcessedTableManager get chargeId {
    final $_column = $_itemColumn<String>('charge_id')!;

    final manager = $$StableChargesTableTableManager(
      $_db,
      $_db.stableCharges,
    ).filter((f) => f.chargeId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chargeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SolOffersTableFilterComposer
    extends Composer<_$AppDb, $SolOffersTable> {
  $$SolOffersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get minedAt => $composableBuilder(
    column: $table.minedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  $$StableChargesTableFilterComposer get chargeId {
    final $$StableChargesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chargeId,
      referencedTable: $db.stableCharges,
      getReferencedColumn: (t) => t.chargeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StableChargesTableFilterComposer(
            $db: $db,
            $table: $db.stableCharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SolOffersTableOrderingComposer
    extends Composer<_$AppDb, $SolOffersTable> {
  $$SolOffersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get minedAt => $composableBuilder(
    column: $table.minedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  $$StableChargesTableOrderingComposer get chargeId {
    final $$StableChargesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chargeId,
      referencedTable: $db.stableCharges,
      getReferencedColumn: (t) => t.chargeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StableChargesTableOrderingComposer(
            $db: $db,
            $table: $db.stableCharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SolOffersTableAnnotationComposer
    extends Composer<_$AppDb, $SolOffersTable> {
  $$SolOffersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => column);

  GeneratedColumn<String> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<DateTime> get minedAt =>
      $composableBuilder(column: $table.minedAt, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  $$StableChargesTableAnnotationComposer get chargeId {
    final $$StableChargesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chargeId,
      referencedTable: $db.stableCharges,
      getReferencedColumn: (t) => t.chargeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StableChargesTableAnnotationComposer(
            $db: $db,
            $table: $db.stableCharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SolOffersTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SolOffersTable,
          SolOffer,
          $$SolOffersTableFilterComposer,
          $$SolOffersTableOrderingComposer,
          $$SolOffersTableAnnotationComposer,
          $$SolOffersTableCreateCompanionBuilder,
          $$SolOffersTableUpdateCompanionBuilder,
          (SolOffer, $$SolOffersTableReferences),
          SolOffer,
          PrefetchHooks Function({bool chargeId})
        > {
  $$SolOffersTableTableManager(_$AppDb db, $SolOffersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SolOffersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SolOffersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SolOffersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> signature = const Value.absent(),
                Value<String> chargeId = const Value.absent(),
                Value<String> units = const Value.absent(),
                Value<DateTime> minedAt = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SolOffersCompanion(
                signature: signature,
                chargeId: chargeId,
                units: units,
                minedAt: minedAt,
                state: state,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String signature,
                required String chargeId,
                required String units,
                required DateTime minedAt,
                Value<String> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SolOffersCompanion.insert(
                signature: signature,
                chargeId: chargeId,
                units: units,
                minedAt: minedAt,
                state: state,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SolOffersTable, SolOffer>(table),
                  $$SolOffersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({chargeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (chargeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.chargeId,
                        referencedTable: $$SolOffersTableReferences
                            ._chargeIdTable(db),
                        referencedColumn: $$SolOffersTableReferences
                            ._chargeIdTable(db)
                            .chargeId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SolOffersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SolOffersTable,
      SolOffer,
      $$SolOffersTableFilterComposer,
      $$SolOffersTableOrderingComposer,
      $$SolOffersTableAnnotationComposer,
      $$SolOffersTableCreateCompanionBuilder,
      $$SolOffersTableUpdateCompanionBuilder,
      (SolOffer, $$SolOffersTableReferences),
      SolOffer,
      PrefetchHooks Function({bool chargeId})
    >;
typedef $$AttendantsTableCreateCompanionBuilder = AttendantsCompanion Function({
  Value<int> id,
  required String name,
  Value<bool> active,
});
typedef $$AttendantsTableUpdateCompanionBuilder = AttendantsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<bool> active,
});

class $$AttendantsTableFilterComposer
    extends Composer<_$AppDb, $AttendantsTable> {
  $$AttendantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttendantsTableOrderingComposer
    extends Composer<_$AppDb, $AttendantsTable> {
  $$AttendantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttendantsTableAnnotationComposer
    extends Composer<_$AppDb, $AttendantsTable> {
  $$AttendantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);
}

class $$AttendantsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $AttendantsTable,
          Attendant,
          $$AttendantsTableFilterComposer,
          $$AttendantsTableOrderingComposer,
          $$AttendantsTableAnnotationComposer,
          $$AttendantsTableCreateCompanionBuilder,
          $$AttendantsTableUpdateCompanionBuilder,
          (Attendant, BaseReferences<_$AppDb, $AttendantsTable, Attendant>),
          Attendant,
          PrefetchHooks Function()
        > {
  $$AttendantsTableTableManager(_$AppDb db, $AttendantsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<bool> active = const Value.absent(),
          }) => AttendantsCompanion(id: id, name: name, active: active),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<bool> active = const Value.absent(),
          }) => AttendantsCompanion.insert(id: id, name: name, active: active),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttendantsTable, Attendant>(table),
                  BaseReferences<_$AppDb, $AttendantsTable, Attendant>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttendantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $AttendantsTable,
      Attendant,
      $$AttendantsTableFilterComposer,
      $$AttendantsTableOrderingComposer,
      $$AttendantsTableAnnotationComposer,
      $$AttendantsTableCreateCompanionBuilder,
      $$AttendantsTableUpdateCompanionBuilder,
      (Attendant, BaseReferences<_$AppDb, $AttendantsTable, Attendant>),
      Attendant,
      PrefetchHooks Function()
    >;
typedef $$CashMovesTableCreateCompanionBuilder = CashMovesCompanion Function({
  Value<int> id,
  required int sessionId,
  required String kind,
  required int amountCents,
  required String reason,
  Value<DateTime> at,
});
typedef $$CashMovesTableUpdateCompanionBuilder = CashMovesCompanion Function({
  Value<int> id,
  Value<int> sessionId,
  Value<String> kind,
  Value<int> amountCents,
  Value<String> reason,
  Value<DateTime> at,
});

final class $$CashMovesTableReferences
    extends BaseReferences<_$AppDb, $CashMovesTable, CashMove> {
  $$CashMovesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CashSessionsTable _sessionIdTable(_$AppDb db) =>
      db.cashSessions.createAlias('cash_moves__session_id__cash_sessions__id');

  $$CashSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$CashSessionsTableTableManager(
      $_db,
      $_db.cashSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CashMovesTableFilterComposer
    extends Composer<_$AppDb, $CashMovesTable> {
  $$CashMovesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  $$CashSessionsTableFilterComposer get sessionId {
    final $$CashSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableFilterComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CashMovesTableOrderingComposer
    extends Composer<_$AppDb, $CashMovesTable> {
  $$CashMovesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  $$CashSessionsTableOrderingComposer get sessionId {
    final $$CashSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CashMovesTableAnnotationComposer
    extends Composer<_$AppDb, $CashMovesTable> {
  $$CashMovesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  $$CashSessionsTableAnnotationComposer get sessionId {
    final $$CashSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CashMovesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $CashMovesTable,
          CashMove,
          $$CashMovesTableFilterComposer,
          $$CashMovesTableOrderingComposer,
          $$CashMovesTableAnnotationComposer,
          $$CashMovesTableCreateCompanionBuilder,
          $$CashMovesTableUpdateCompanionBuilder,
          (CashMove, $$CashMovesTableReferences),
          CashMove,
          PrefetchHooks Function({bool sessionId})
        > {
  $$CashMovesTableTableManager(_$AppDb db, $CashMovesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashMovesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashMovesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashMovesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => CashMovesCompanion(
                id: id,
                sessionId: sessionId,
                kind: kind,
                amountCents: amountCents,
                reason: reason,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required String kind,
                required int amountCents,
                required String reason,
                Value<DateTime> at = const Value.absent(),
              }) => CashMovesCompanion.insert(
                id: id,
                sessionId: sessionId,
                kind: kind,
                amountCents: amountCents,
                reason: reason,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CashMovesTable, CashMove>(table),
                  $$CashMovesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$CashMovesTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$CashMovesTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CashMovesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $CashMovesTable,
      CashMove,
      $$CashMovesTableFilterComposer,
      $$CashMovesTableOrderingComposer,
      $$CashMovesTableAnnotationComposer,
      $$CashMovesTableCreateCompanionBuilder,
      $$CashMovesTableUpdateCompanionBuilder,
      (CashMove, $$CashMovesTableReferences),
      CashMove,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$StockLotsTableCreateCompanionBuilder = StockLotsCompanion Function({
  Value<int> id,
  required int productId,
  required String lotCode,
  Value<DateTime?> expiresOn,
  Value<DateTime> createdAt,
});
typedef $$StockLotsTableUpdateCompanionBuilder = StockLotsCompanion Function({
  Value<int> id,
  Value<int> productId,
  Value<String> lotCode,
  Value<DateTime?> expiresOn,
  Value<DateTime> createdAt,
});

final class $$StockLotsTableReferences
    extends BaseReferences<_$AppDb, $StockLotsTable, StockLot> {
  $$StockLotsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProductsTable _productIdTable(_$AppDb db) =>
      db.products.createAlias('stock_lots__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<int>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StockMovesTable, List<StockMove>>
  _stockMovesRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.stockMoves,
    aliasName: 'stock_lots__id__stock_moves__lot_id',
  );

  $$StockMovesTableProcessedTableManager get stockMovesRefs {
    final manager = $$StockMovesTableTableManager(
      $_db,
      $_db.stockMoves,
    ).filter((f) => f.lotId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StockLotsTableFilterComposer
    extends Composer<_$AppDb, $StockLotsTable> {
  $$StockLotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lotCode => $composableBuilder(
    column: $table.lotCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> stockMovesRefs(
    Expression<bool> Function($$StockMovesTableFilterComposer f) f,
  ) {
    final $$StockMovesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.lotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovesTableFilterComposer(
            $db: $db,
            $table: $db.stockMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StockLotsTableOrderingComposer
    extends Composer<_$AppDb, $StockLotsTable> {
  $$StockLotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lotCode => $composableBuilder(
    column: $table.lotCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockLotsTableAnnotationComposer
    extends Composer<_$AppDb, $StockLotsTable> {
  $$StockLotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lotCode =>
      $composableBuilder(column: $table.lotCode, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> stockMovesRefs<T extends Object>(
    Expression<T> Function($$StockMovesTableAnnotationComposer a) f,
  ) {
    final $$StockMovesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.lotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovesTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StockLotsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $StockLotsTable,
          StockLot,
          $$StockLotsTableFilterComposer,
          $$StockLotsTableOrderingComposer,
          $$StockLotsTableAnnotationComposer,
          $$StockLotsTableCreateCompanionBuilder,
          $$StockLotsTableUpdateCompanionBuilder,
          (StockLot, $$StockLotsTableReferences),
          StockLot,
          PrefetchHooks Function({bool productId, bool stockMovesRefs})
        > {
  $$StockLotsTableTableManager(_$AppDb db, $StockLotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockLotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockLotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockLotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> productId = const Value.absent(),
                Value<String> lotCode = const Value.absent(),
                Value<DateTime?> expiresOn = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StockLotsCompanion(
                id: id,
                productId: productId,
                lotCode: lotCode,
                expiresOn: expiresOn,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int productId,
                required String lotCode,
                Value<DateTime?> expiresOn = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StockLotsCompanion.insert(
                id: id,
                productId: productId,
                lotCode: lotCode,
                expiresOn: expiresOn,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StockLotsTable, StockLot>(table),
                  $$StockLotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productId = false, stockMovesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (stockMovesRefs) db.stockMoves],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productId,
                        referencedTable: $$StockLotsTableReferences
                            ._productIdTable(db),
                        referencedColumn: $$StockLotsTableReferences
                            ._productIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (stockMovesRefs)
                    await $_getPrefetchedData<
                      StockLot,
                      $StockLotsTable,
                      StockMove
                    >(
                      currentTable: table,
                      referencedTable: $$StockLotsTableReferences
                          ._stockMovesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$StockLotsTableReferences(
                            db,
                            table,
                            p0,
                          ).stockMovesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.lotId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$StockLotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $StockLotsTable,
      StockLot,
      $$StockLotsTableFilterComposer,
      $$StockLotsTableOrderingComposer,
      $$StockLotsTableAnnotationComposer,
      $$StockLotsTableCreateCompanionBuilder,
      $$StockLotsTableUpdateCompanionBuilder,
      (StockLot, $$StockLotsTableReferences),
      StockLot,
      PrefetchHooks Function({bool productId, bool stockMovesRefs})
    >;
typedef $$StockMovesTableCreateCompanionBuilder = StockMovesCompanion Function({
  Value<int> id,
  required int productId,
  required int qtyMilli,
  required String kind,
  Value<String?> ref,
  Value<DateTime> at,
  Value<String?> note,
  Value<int?> sessionId,
  Value<int?> lotId,
});
typedef $$StockMovesTableUpdateCompanionBuilder = StockMovesCompanion Function({
  Value<int> id,
  Value<int> productId,
  Value<int> qtyMilli,
  Value<String> kind,
  Value<String?> ref,
  Value<DateTime> at,
  Value<String?> note,
  Value<int?> sessionId,
  Value<int?> lotId,
});

final class $$StockMovesTableReferences
    extends BaseReferences<_$AppDb, $StockMovesTable, StockMove> {
  $$StockMovesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProductsTable _productIdTable(_$AppDb db) =>
      db.products.createAlias('stock_moves__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<int>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CashSessionsTable _sessionIdTable(_$AppDb db) =>
      db.cashSessions.createAlias('stock_moves__session_id__cash_sessions__id');

  $$CashSessionsTableProcessedTableManager? get sessionId {
    final $_column = $_itemColumn<int>('session_id');
    if ($_column == null) return null;
    final manager = $$CashSessionsTableTableManager(
      $_db,
      $_db.cashSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StockLotsTable _lotIdTable(_$AppDb db) =>
      db.stockLots.createAlias('stock_moves__lot_id__stock_lots__id');

  $$StockLotsTableProcessedTableManager? get lotId {
    final $_column = $_itemColumn<int>('lot_id');
    if ($_column == null) return null;
    final manager = $$StockLotsTableTableManager(
      $_db,
      $_db.stockLots,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lotIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StockMovesTableFilterComposer
    extends Composer<_$AppDb, $StockMovesTable> {
  $$StockMovesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qtyMilli => $composableBuilder(
    column: $table.qtyMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CashSessionsTableFilterComposer get sessionId {
    final $$CashSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableFilterComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StockLotsTableFilterComposer get lotId {
    final $$StockLotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lotId,
      referencedTable: $db.stockLots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockLotsTableFilterComposer(
            $db: $db,
            $table: $db.stockLots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovesTableOrderingComposer
    extends Composer<_$AppDb, $StockMovesTable> {
  $$StockMovesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qtyMilli => $composableBuilder(
    column: $table.qtyMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CashSessionsTableOrderingComposer get sessionId {
    final $$CashSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StockLotsTableOrderingComposer get lotId {
    final $$StockLotsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lotId,
      referencedTable: $db.stockLots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockLotsTableOrderingComposer(
            $db: $db,
            $table: $db.stockLots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovesTableAnnotationComposer
    extends Composer<_$AppDb, $StockMovesTable> {
  $$StockMovesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get qtyMilli =>
      $composableBuilder(column: $table.qtyMilli, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CashSessionsTableAnnotationComposer get sessionId {
    final $$CashSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StockLotsTableAnnotationComposer get lotId {
    final $$StockLotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lotId,
      referencedTable: $db.stockLots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockLotsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockLots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $StockMovesTable,
          StockMove,
          $$StockMovesTableFilterComposer,
          $$StockMovesTableOrderingComposer,
          $$StockMovesTableAnnotationComposer,
          $$StockMovesTableCreateCompanionBuilder,
          $$StockMovesTableUpdateCompanionBuilder,
          (StockMove, $$StockMovesTableReferences),
          StockMove,
          PrefetchHooks Function({bool productId, bool sessionId, bool lotId})
        > {
  $$StockMovesTableTableManager(_$AppDb db, $StockMovesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockMovesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockMovesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockMovesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> productId = const Value.absent(),
                Value<int> qtyMilli = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> ref = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> sessionId = const Value.absent(),
                Value<int?> lotId = const Value.absent(),
              }) => StockMovesCompanion(
                id: id,
                productId: productId,
                qtyMilli: qtyMilli,
                kind: kind,
                ref: ref,
                at: at,
                note: note,
                sessionId: sessionId,
                lotId: lotId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int productId,
                required int qtyMilli,
                required String kind,
                Value<String?> ref = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> sessionId = const Value.absent(),
                Value<int?> lotId = const Value.absent(),
              }) => StockMovesCompanion.insert(
                id: id,
                productId: productId,
                qtyMilli: qtyMilli,
                kind: kind,
                ref: ref,
                at: at,
                note: note,
                sessionId: sessionId,
                lotId: lotId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StockMovesTable, StockMove>(table),
                  $$StockMovesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({productId = false, sessionId = false, lotId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (productId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.productId,
                            referencedTable: $$StockMovesTableReferences
                                ._productIdTable(db),
                            referencedColumn: $$StockMovesTableReferences
                                ._productIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$StockMovesTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$StockMovesTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (lotId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.lotId,
                            referencedTable: $$StockMovesTableReferences
                                ._lotIdTable(db),
                            referencedColumn: $$StockMovesTableReferences
                                ._lotIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$StockMovesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $StockMovesTable,
      StockMove,
      $$StockMovesTableFilterComposer,
      $$StockMovesTableOrderingComposer,
      $$StockMovesTableAnnotationComposer,
      $$StockMovesTableCreateCompanionBuilder,
      $$StockMovesTableUpdateCompanionBuilder,
      (StockMove, $$StockMovesTableReferences),
      StockMove,
      PrefetchHooks Function({bool productId, bool sessionId, bool lotId})
    >;
typedef $$RefundsTableCreateCompanionBuilder = RefundsCompanion Function({
  Value<int> id,
  required int saleId,
  Value<int?> sessionId,
  Value<DateTime> at,
  required String reason,
  required int totalCents,
});
typedef $$RefundsTableUpdateCompanionBuilder = RefundsCompanion Function({
  Value<int> id,
  Value<int> saleId,
  Value<int?> sessionId,
  Value<DateTime> at,
  Value<String> reason,
  Value<int> totalCents,
});

final class $$RefundsTableReferences
    extends BaseReferences<_$AppDb, $RefundsTable, Refund> {
  $$RefundsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SalesTable _saleIdTable(_$AppDb db) =>
      db.sales.createAlias('refunds__sale_id__sales__id');

  $$SalesTableProcessedTableManager get saleId {
    final $_column = $_itemColumn<int>('sale_id')!;

    final manager = $$SalesTableTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CashSessionsTable _sessionIdTable(_$AppDb db) =>
      db.cashSessions.createAlias('refunds__session_id__cash_sessions__id');

  $$CashSessionsTableProcessedTableManager? get sessionId {
    final $_column = $_itemColumn<int>('session_id');
    if ($_column == null) return null;
    final manager = $$CashSessionsTableTableManager(
      $_db,
      $_db.cashSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RefundLinesTable, List<RefundLine>>
  _refundLinesRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.refundLines,
    aliasName: 'refunds__id__refund_lines__refund_id',
  );

  $$RefundLinesTableProcessedTableManager get refundLinesRefs {
    final manager = $$RefundLinesTableTableManager(
      $_db,
      $_db.refundLines,
    ).filter((f) => f.refundId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_refundLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RefundsTableFilterComposer extends Composer<_$AppDb, $RefundsTable> {
  $$RefundsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnFilters(column),
  );

  $$SalesTableFilterComposer get saleId {
    final $$SalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableFilterComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CashSessionsTableFilterComposer get sessionId {
    final $$CashSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableFilterComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> refundLinesRefs(
    Expression<bool> Function($$RefundLinesTableFilterComposer f) f,
  ) {
    final $$RefundLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refundLines,
      getReferencedColumn: (t) => t.refundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundLinesTableFilterComposer(
            $db: $db,
            $table: $db.refundLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RefundsTableOrderingComposer extends Composer<_$AppDb, $RefundsTable> {
  $$RefundsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnOrderings(column),
  );

  $$SalesTableOrderingComposer get saleId {
    final $$SalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableOrderingComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CashSessionsTableOrderingComposer get sessionId {
    final $$CashSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RefundsTableAnnotationComposer
    extends Composer<_$AppDb, $RefundsTable> {
  $$RefundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => column,
  );

  $$SalesTableAnnotationComposer get saleId {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableAnnotationComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CashSessionsTableAnnotationComposer get sessionId {
    final $$CashSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.cashSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.cashSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> refundLinesRefs<T extends Object>(
    Expression<T> Function($$RefundLinesTableAnnotationComposer a) f,
  ) {
    final $$RefundLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refundLines,
      getReferencedColumn: (t) => t.refundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.refundLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RefundsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $RefundsTable,
          Refund,
          $$RefundsTableFilterComposer,
          $$RefundsTableOrderingComposer,
          $$RefundsTableAnnotationComposer,
          $$RefundsTableCreateCompanionBuilder,
          $$RefundsTableUpdateCompanionBuilder,
          (Refund, $$RefundsTableReferences),
          Refund,
          PrefetchHooks Function({
            bool saleId,
            bool sessionId,
            bool refundLinesRefs,
          })
        > {
  $$RefundsTableTableManager(_$AppDb db, $RefundsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RefundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RefundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RefundsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> saleId = const Value.absent(),
                Value<int?> sessionId = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<int> totalCents = const Value.absent(),
              }) => RefundsCompanion(
                id: id,
                saleId: saleId,
                sessionId: sessionId,
                at: at,
                reason: reason,
                totalCents: totalCents,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int saleId,
                Value<int?> sessionId = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                required String reason,
                required int totalCents,
              }) => RefundsCompanion.insert(
                id: id,
                saleId: saleId,
                sessionId: sessionId,
                at: at,
                reason: reason,
                totalCents: totalCents,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RefundsTable, Refund>(table),
                  $$RefundsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({saleId = false, sessionId = false, refundLinesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (refundLinesRefs) db.refundLines,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (saleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.saleId,
                            referencedTable: $$RefundsTableReferences
                                ._saleIdTable(db),
                            referencedColumn: $$RefundsTableReferences
                                ._saleIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$RefundsTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$RefundsTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (refundLinesRefs)
                        await $_getPrefetchedData<
                          Refund,
                          $RefundsTable,
                          RefundLine
                        >(
                          currentTable: table,
                          referencedTable: $$RefundsTableReferences
                              ._refundLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RefundsTableReferences(
                                db,
                                table,
                                p0,
                              ).refundLinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.refundId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RefundsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $RefundsTable,
      Refund,
      $$RefundsTableFilterComposer,
      $$RefundsTableOrderingComposer,
      $$RefundsTableAnnotationComposer,
      $$RefundsTableCreateCompanionBuilder,
      $$RefundsTableUpdateCompanionBuilder,
      (Refund, $$RefundsTableReferences),
      Refund,
      PrefetchHooks Function({
        bool saleId,
        bool sessionId,
        bool refundLinesRefs,
      })
    >;
typedef $$RefundLinesTableCreateCompanionBuilder =
    RefundLinesCompanion Function({
      Value<int> id,
      required int refundId,
      required int paymentId,
      required String rail,
      required int amountCents,
      required String method,
      required String status,
      Value<String?> ref,
      Value<DateTime?> doneAt,
    });
typedef $$RefundLinesTableUpdateCompanionBuilder =
    RefundLinesCompanion Function({
      Value<int> id,
      Value<int> refundId,
      Value<int> paymentId,
      Value<String> rail,
      Value<int> amountCents,
      Value<String> method,
      Value<String> status,
      Value<String?> ref,
      Value<DateTime?> doneAt,
    });

final class $$RefundLinesTableReferences
    extends BaseReferences<_$AppDb, $RefundLinesTable, RefundLine> {
  $$RefundLinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RefundsTable _refundIdTable(_$AppDb db) =>
      db.refunds.createAlias('refund_lines__refund_id__refunds__id');

  $$RefundsTableProcessedTableManager get refundId {
    final $_column = $_itemColumn<int>('refund_id')!;

    final manager = $$RefundsTableTableManager(
      $_db,
      $_db.refunds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_refundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PaymentsTable _paymentIdTable(_$AppDb db) =>
      db.payments.createAlias('refund_lines__payment_id__payments__id');

  $$PaymentsTableProcessedTableManager get paymentId {
    final $_column = $_itemColumn<int>('payment_id')!;

    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paymentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RefundLinesTableFilterComposer
    extends Composer<_$AppDb, $RefundLinesTable> {
  $$RefundLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rail => $composableBuilder(
    column: $table.rail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => ColumnFilters(column),
  );

  $$RefundsTableFilterComposer get refundId {
    final $$RefundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refundId,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundsTableFilterComposer(
            $db: $db,
            $table: $db.refunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaymentsTableFilterComposer get paymentId {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RefundLinesTableOrderingComposer
    extends Composer<_$AppDb, $RefundLinesTable> {
  $$RefundLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rail => $composableBuilder(
    column: $table.rail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$RefundsTableOrderingComposer get refundId {
    final $$RefundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refundId,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundsTableOrderingComposer(
            $db: $db,
            $table: $db.refunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaymentsTableOrderingComposer get paymentId {
    final $$PaymentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableOrderingComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RefundLinesTableAnnotationComposer
    extends Composer<_$AppDb, $RefundLinesTable> {
  $$RefundLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rail =>
      $composableBuilder(column: $table.rail, builder: (column) => column);

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<DateTime> get doneAt =>
      $composableBuilder(column: $table.doneAt, builder: (column) => column);

  $$RefundsTableAnnotationComposer get refundId {
    final $$RefundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refundId,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RefundsTableAnnotationComposer(
            $db: $db,
            $table: $db.refunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaymentsTableAnnotationComposer get paymentId {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RefundLinesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $RefundLinesTable,
          RefundLine,
          $$RefundLinesTableFilterComposer,
          $$RefundLinesTableOrderingComposer,
          $$RefundLinesTableAnnotationComposer,
          $$RefundLinesTableCreateCompanionBuilder,
          $$RefundLinesTableUpdateCompanionBuilder,
          (RefundLine, $$RefundLinesTableReferences),
          RefundLine,
          PrefetchHooks Function({bool refundId, bool paymentId})
        > {
  $$RefundLinesTableTableManager(_$AppDb db, $RefundLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RefundLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RefundLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RefundLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> refundId = const Value.absent(),
                Value<int> paymentId = const Value.absent(),
                Value<String> rail = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> ref = const Value.absent(),
                Value<DateTime?> doneAt = const Value.absent(),
              }) => RefundLinesCompanion(
                id: id,
                refundId: refundId,
                paymentId: paymentId,
                rail: rail,
                amountCents: amountCents,
                method: method,
                status: status,
                ref: ref,
                doneAt: doneAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int refundId,
                required int paymentId,
                required String rail,
                required int amountCents,
                required String method,
                required String status,
                Value<String?> ref = const Value.absent(),
                Value<DateTime?> doneAt = const Value.absent(),
              }) => RefundLinesCompanion.insert(
                id: id,
                refundId: refundId,
                paymentId: paymentId,
                rail: rail,
                amountCents: amountCents,
                method: method,
                status: status,
                ref: ref,
                doneAt: doneAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RefundLinesTable, RefundLine>(table),
                  $$RefundLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({refundId = false, paymentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (refundId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.refundId,
                        referencedTable: $$RefundLinesTableReferences
                            ._refundIdTable(db),
                        referencedColumn: $$RefundLinesTableReferences
                            ._refundIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (paymentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.paymentId,
                        referencedTable: $$RefundLinesTableReferences
                            ._paymentIdTable(db),
                        referencedColumn: $$RefundLinesTableReferences
                            ._paymentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RefundLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $RefundLinesTable,
      RefundLine,
      $$RefundLinesTableFilterComposer,
      $$RefundLinesTableOrderingComposer,
      $$RefundLinesTableAnnotationComposer,
      $$RefundLinesTableCreateCompanionBuilder,
      $$RefundLinesTableUpdateCompanionBuilder,
      (RefundLine, $$RefundLinesTableReferences),
      RefundLine,
      PrefetchHooks Function({bool refundId, bool paymentId})
    >;
typedef $$ProductPacksTableCreateCompanionBuilder =
    ProductPacksCompanion Function({
      Value<int> id,
      required int productId,
      required String code,
      required int factorMilli,
      Value<String?> label,
      Value<int?> costCents,
    });
typedef $$ProductPacksTableUpdateCompanionBuilder =
    ProductPacksCompanion Function({
      Value<int> id,
      Value<int> productId,
      Value<String> code,
      Value<int> factorMilli,
      Value<String?> label,
      Value<int?> costCents,
    });

final class $$ProductPacksTableReferences
    extends BaseReferences<_$AppDb, $ProductPacksTable, ProductPack> {
  $$ProductPacksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProductsTable _productIdTable(_$AppDb db) =>
      db.products.createAlias('product_packs__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<int>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProductPacksTableFilterComposer
    extends Composer<_$AppDb, $ProductPacksTable> {
  $$ProductPacksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get factorMilli => $composableBuilder(
    column: $table.factorMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductPacksTableOrderingComposer
    extends Composer<_$AppDb, $ProductPacksTable> {
  $$ProductPacksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get factorMilli => $composableBuilder(
    column: $table.factorMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductPacksTableAnnotationComposer
    extends Composer<_$AppDb, $ProductPacksTable> {
  $$ProductPacksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get factorMilli => $composableBuilder(
    column: $table.factorMilli,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get costCents =>
      $composableBuilder(column: $table.costCents, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductPacksTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $ProductPacksTable,
          ProductPack,
          $$ProductPacksTableFilterComposer,
          $$ProductPacksTableOrderingComposer,
          $$ProductPacksTableAnnotationComposer,
          $$ProductPacksTableCreateCompanionBuilder,
          $$ProductPacksTableUpdateCompanionBuilder,
          (ProductPack, $$ProductPacksTableReferences),
          ProductPack,
          PrefetchHooks Function({bool productId})
        > {
  $$ProductPacksTableTableManager(_$AppDb db, $ProductPacksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductPacksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductPacksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductPacksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> productId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<int> factorMilli = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<int?> costCents = const Value.absent(),
              }) => ProductPacksCompanion(
                id: id,
                productId: productId,
                code: code,
                factorMilli: factorMilli,
                label: label,
                costCents: costCents,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int productId,
                required String code,
                required int factorMilli,
                Value<String?> label = const Value.absent(),
                Value<int?> costCents = const Value.absent(),
              }) => ProductPacksCompanion.insert(
                id: id,
                productId: productId,
                code: code,
                factorMilli: factorMilli,
                label: label,
                costCents: costCents,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductPacksTable, ProductPack>(table),
                  $$ProductPacksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productId,
                        referencedTable: $$ProductPacksTableReferences
                            ._productIdTable(db),
                        referencedColumn: $$ProductPacksTableReferences
                            ._productIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProductPacksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $ProductPacksTable,
      ProductPack,
      $$ProductPacksTableFilterComposer,
      $$ProductPacksTableOrderingComposer,
      $$ProductPacksTableAnnotationComposer,
      $$ProductPacksTableCreateCompanionBuilder,
      $$ProductPacksTableUpdateCompanionBuilder,
      (ProductPack, $$ProductPacksTableReferences),
      ProductPack,
      PrefetchHooks Function({bool productId})
    >;
typedef $$MailOutboxTableCreateCompanionBuilder = MailOutboxCompanion Function({
  Value<int> id,
  required String outboxId,
  required String kind,
  required String title,
  required String body,
  Value<String?> csvName,
  Value<Uint8List?> csv,
  Value<DateTime> createdAt,
  Value<DateTime?> sentAt,
  Value<int> attempts,
  Value<String?> lastError,
  Value<String?> sentTo,
  Value<String?> relayId,
  Value<String> state,
});
typedef $$MailOutboxTableUpdateCompanionBuilder = MailOutboxCompanion Function({
  Value<int> id,
  Value<String> outboxId,
  Value<String> kind,
  Value<String> title,
  Value<String> body,
  Value<String?> csvName,
  Value<Uint8List?> csv,
  Value<DateTime> createdAt,
  Value<DateTime?> sentAt,
  Value<int> attempts,
  Value<String?> lastError,
  Value<String?> sentTo,
  Value<String?> relayId,
  Value<String> state,
});

class $$MailOutboxTableFilterComposer
    extends Composer<_$AppDb, $MailOutboxTable> {
  $$MailOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outboxId => $composableBuilder(
    column: $table.outboxId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get csvName => $composableBuilder(
    column: $table.csvName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get csv => $composableBuilder(
    column: $table.csv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentTo => $composableBuilder(
    column: $table.sentTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relayId => $composableBuilder(
    column: $table.relayId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MailOutboxTableOrderingComposer
    extends Composer<_$AppDb, $MailOutboxTable> {
  $$MailOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outboxId => $composableBuilder(
    column: $table.outboxId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get csvName => $composableBuilder(
    column: $table.csvName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get csv => $composableBuilder(
    column: $table.csv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentTo => $composableBuilder(
    column: $table.sentTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relayId => $composableBuilder(
    column: $table.relayId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MailOutboxTableAnnotationComposer
    extends Composer<_$AppDb, $MailOutboxTable> {
  $$MailOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get outboxId =>
      $composableBuilder(column: $table.outboxId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get csvName =>
      $composableBuilder(column: $table.csvName, builder: (column) => column);

  GeneratedColumn<Uint8List> get csv =>
      $composableBuilder(column: $table.csv, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get sentTo =>
      $composableBuilder(column: $table.sentTo, builder: (column) => column);

  GeneratedColumn<String> get relayId =>
      $composableBuilder(column: $table.relayId, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);
}

class $$MailOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $MailOutboxTable,
          MailOutboxData,
          $$MailOutboxTableFilterComposer,
          $$MailOutboxTableOrderingComposer,
          $$MailOutboxTableAnnotationComposer,
          $$MailOutboxTableCreateCompanionBuilder,
          $$MailOutboxTableUpdateCompanionBuilder,
          (
            MailOutboxData,
            BaseReferences<_$AppDb, $MailOutboxTable, MailOutboxData>,
          ),
          MailOutboxData,
          PrefetchHooks Function()
        > {
  $$MailOutboxTableTableManager(_$AppDb db, $MailOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MailOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MailOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MailOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> outboxId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> csvName = const Value.absent(),
                Value<Uint8List?> csv = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> sentAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> sentTo = const Value.absent(),
                Value<String?> relayId = const Value.absent(),
                Value<String> state = const Value.absent(),
              }) => MailOutboxCompanion(
                id: id,
                outboxId: outboxId,
                kind: kind,
                title: title,
                body: body,
                csvName: csvName,
                csv: csv,
                createdAt: createdAt,
                sentAt: sentAt,
                attempts: attempts,
                lastError: lastError,
                sentTo: sentTo,
                relayId: relayId,
                state: state,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String outboxId,
                required String kind,
                required String title,
                required String body,
                Value<String?> csvName = const Value.absent(),
                Value<Uint8List?> csv = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> sentAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> sentTo = const Value.absent(),
                Value<String?> relayId = const Value.absent(),
                Value<String> state = const Value.absent(),
              }) => MailOutboxCompanion.insert(
                id: id,
                outboxId: outboxId,
                kind: kind,
                title: title,
                body: body,
                csvName: csvName,
                csv: csv,
                createdAt: createdAt,
                sentAt: sentAt,
                attempts: attempts,
                lastError: lastError,
                sentTo: sentTo,
                relayId: relayId,
                state: state,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MailOutboxTable, MailOutboxData>(table),
                  BaseReferences<_$AppDb, $MailOutboxTable, MailOutboxData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MailOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $MailOutboxTable,
      MailOutboxData,
      $$MailOutboxTableFilterComposer,
      $$MailOutboxTableOrderingComposer,
      $$MailOutboxTableAnnotationComposer,
      $$MailOutboxTableCreateCompanionBuilder,
      $$MailOutboxTableUpdateCompanionBuilder,
      (
        MailOutboxData,
        BaseReferences<_$AppDb, $MailOutboxTable, MailOutboxData>,
      ),
      MailOutboxData,
      PrefetchHooks Function()
    >;
typedef $$EventOutboxTableCreateCompanionBuilder =
    EventOutboxCompanion Function({
      Value<int> id,
      required String kind,
      required String payload,
      required DateTime occurredAt,
      Value<int> attempts,
      Value<String?> lastError,
      Value<String> state,
    });
typedef $$EventOutboxTableUpdateCompanionBuilder =
    EventOutboxCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<String> payload,
      Value<DateTime> occurredAt,
      Value<int> attempts,
      Value<String?> lastError,
      Value<String> state,
    });

class $$EventOutboxTableFilterComposer
    extends Composer<_$AppDb, $EventOutboxTable> {
  $$EventOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventOutboxTableOrderingComposer
    extends Composer<_$AppDb, $EventOutboxTable> {
  $$EventOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventOutboxTableAnnotationComposer
    extends Composer<_$AppDb, $EventOutboxTable> {
  $$EventOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);
}

class $$EventOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $EventOutboxTable,
          EventOutboxData,
          $$EventOutboxTableFilterComposer,
          $$EventOutboxTableOrderingComposer,
          $$EventOutboxTableAnnotationComposer,
          $$EventOutboxTableCreateCompanionBuilder,
          $$EventOutboxTableUpdateCompanionBuilder,
          (
            EventOutboxData,
            BaseReferences<_$AppDb, $EventOutboxTable, EventOutboxData>,
          ),
          EventOutboxData,
          PrefetchHooks Function()
        > {
  $$EventOutboxTableTableManager(_$AppDb db, $EventOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String> state = const Value.absent(),
              }) => EventOutboxCompanion(
                id: id,
                kind: kind,
                payload: payload,
                occurredAt: occurredAt,
                attempts: attempts,
                lastError: lastError,
                state: state,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required String payload,
                required DateTime occurredAt,
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String> state = const Value.absent(),
              }) => EventOutboxCompanion.insert(
                id: id,
                kind: kind,
                payload: payload,
                occurredAt: occurredAt,
                attempts: attempts,
                lastError: lastError,
                state: state,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventOutboxTable, EventOutboxData>(table),
                  BaseReferences<_$AppDb, $EventOutboxTable, EventOutboxData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $EventOutboxTable,
      EventOutboxData,
      $$EventOutboxTableFilterComposer,
      $$EventOutboxTableOrderingComposer,
      $$EventOutboxTableAnnotationComposer,
      $$EventOutboxTableCreateCompanionBuilder,
      $$EventOutboxTableUpdateCompanionBuilder,
      (
        EventOutboxData,
        BaseReferences<_$AppDb, $EventOutboxTable, EventOutboxData>,
      ),
      EventOutboxData,
      PrefetchHooks Function()
    >;
typedef $$DepixReversalsTableCreateCompanionBuilder =
    DepixReversalsCompanion Function({
      required String qrId,
      required int paymentId,
      required int saleId,
      Value<DateTime> detectedAt,
      required String word,
      required String identity,
      Value<int> rowid,
    });
typedef $$DepixReversalsTableUpdateCompanionBuilder =
    DepixReversalsCompanion Function({
      Value<String> qrId,
      Value<int> paymentId,
      Value<int> saleId,
      Value<DateTime> detectedAt,
      Value<String> word,
      Value<String> identity,
      Value<int> rowid,
    });

class $$DepixReversalsTableFilterComposer
    extends Composer<_$AppDb, $DepixReversalsTable> {
  $$DepixReversalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get qrId => $composableBuilder(
    column: $table.qrId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paymentId => $composableBuilder(
    column: $table.paymentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get identity => $composableBuilder(
    column: $table.identity,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DepixReversalsTableOrderingComposer
    extends Composer<_$AppDb, $DepixReversalsTable> {
  $$DepixReversalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get qrId => $composableBuilder(
    column: $table.qrId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paymentId => $composableBuilder(
    column: $table.paymentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get identity => $composableBuilder(
    column: $table.identity,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DepixReversalsTableAnnotationComposer
    extends Composer<_$AppDb, $DepixReversalsTable> {
  $$DepixReversalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get qrId =>
      $composableBuilder(column: $table.qrId, builder: (column) => column);

  GeneratedColumn<int> get paymentId =>
      $composableBuilder(column: $table.paymentId, builder: (column) => column);

  GeneratedColumn<int> get saleId =>
      $composableBuilder(column: $table.saleId, builder: (column) => column);

  GeneratedColumn<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get identity =>
      $composableBuilder(column: $table.identity, builder: (column) => column);
}

class $$DepixReversalsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $DepixReversalsTable,
          DepixReversal,
          $$DepixReversalsTableFilterComposer,
          $$DepixReversalsTableOrderingComposer,
          $$DepixReversalsTableAnnotationComposer,
          $$DepixReversalsTableCreateCompanionBuilder,
          $$DepixReversalsTableUpdateCompanionBuilder,
          (
            DepixReversal,
            BaseReferences<_$AppDb, $DepixReversalsTable, DepixReversal>,
          ),
          DepixReversal,
          PrefetchHooks Function()
        > {
  $$DepixReversalsTableTableManager(_$AppDb db, $DepixReversalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DepixReversalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DepixReversalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DepixReversalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> qrId = const Value.absent(),
                Value<int> paymentId = const Value.absent(),
                Value<int> saleId = const Value.absent(),
                Value<DateTime> detectedAt = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<String> identity = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DepixReversalsCompanion(
                qrId: qrId,
                paymentId: paymentId,
                saleId: saleId,
                detectedAt: detectedAt,
                word: word,
                identity: identity,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String qrId,
                required int paymentId,
                required int saleId,
                Value<DateTime> detectedAt = const Value.absent(),
                required String word,
                required String identity,
                Value<int> rowid = const Value.absent(),
              }) => DepixReversalsCompanion.insert(
                qrId: qrId,
                paymentId: paymentId,
                saleId: saleId,
                detectedAt: detectedAt,
                word: word,
                identity: identity,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DepixReversalsTable, DepixReversal>(table),
                  BaseReferences<_$AppDb, $DepixReversalsTable, DepixReversal>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DepixReversalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $DepixReversalsTable,
      DepixReversal,
      $$DepixReversalsTableFilterComposer,
      $$DepixReversalsTableOrderingComposer,
      $$DepixReversalsTableAnnotationComposer,
      $$DepixReversalsTableCreateCompanionBuilder,
      $$DepixReversalsTableUpdateCompanionBuilder,
      (
        DepixReversal,
        BaseReferences<_$AppDb, $DepixReversalsTable, DepixReversal>,
      ),
      DepixReversal,
      PrefetchHooks Function()
    >;

class $AppDbManager {
  final _$AppDb _db;
  $AppDbManager(this._db);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$CashSessionsTableTableManager get cashSessions =>
      $$CashSessionsTableTableManager(_db, _db.cashSessions);
  $$SalesTableTableManager get sales =>
      $$SalesTableTableManager(_db, _db.sales);
  $$SaleItemsTableTableManager get saleItems =>
      $$SaleItemsTableTableManager(_db, _db.saleItems);
  $$PaymentsTableTableManager get payments =>
      $$PaymentsTableTableManager(_db, _db.payments);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$StableChargesTableTableManager get stableCharges =>
      $$StableChargesTableTableManager(_db, _db.stableCharges);
  $$StableTransfersTableTableManager get stableTransfers =>
      $$StableTransfersTableTableManager(_db, _db.stableTransfers);
  $$SolOffersTableTableManager get solOffers =>
      $$SolOffersTableTableManager(_db, _db.solOffers);
  $$AttendantsTableTableManager get attendants =>
      $$AttendantsTableTableManager(_db, _db.attendants);
  $$CashMovesTableTableManager get cashMoves =>
      $$CashMovesTableTableManager(_db, _db.cashMoves);
  $$StockLotsTableTableManager get stockLots =>
      $$StockLotsTableTableManager(_db, _db.stockLots);
  $$StockMovesTableTableManager get stockMoves =>
      $$StockMovesTableTableManager(_db, _db.stockMoves);
  $$RefundsTableTableManager get refunds =>
      $$RefundsTableTableManager(_db, _db.refunds);
  $$RefundLinesTableTableManager get refundLines =>
      $$RefundLinesTableTableManager(_db, _db.refundLines);
  $$ProductPacksTableTableManager get productPacks =>
      $$ProductPacksTableTableManager(_db, _db.productPacks);
  $$MailOutboxTableTableManager get mailOutbox =>
      $$MailOutboxTableTableManager(_db, _db.mailOutbox);
  $$EventOutboxTableTableManager get eventOutbox =>
      $$EventOutboxTableTableManager(_db, _db.eventOutbox);
  $$DepixReversalsTableTableManager get depixReversals =>
      $$DepixReversalsTableTableManager(_db, _db.depixReversals);
}
