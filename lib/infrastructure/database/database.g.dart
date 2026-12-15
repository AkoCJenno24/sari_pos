// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class Stores extends Table with TableInfo<Stores, Store> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Stores(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _singletonMeta = const VerificationMeta(
    'singleton',
  );
  late final GeneratedColumn<int> singleton = GeneratedColumn<int>(
    'singleton',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE CHECK (singleton = 1)',
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, singleton, timeZone];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stores';
  @override
  VerificationContext validateIntegrity(
    Insertable<Store> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('singleton')) {
      context.handle(
        _singletonMeta,
        singleton.isAcceptableOrUnknown(data['singleton']!, _singletonMeta),
      );
    } else if (isInserting) {
      context.missing(_singletonMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Store map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Store(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      singleton: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}singleton'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
    );
  }

  @override
  Stores createAlias(String alias) {
    return Stores(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Store extends DataClass implements Insertable<Store> {
  final String id;
  final int singleton;
  final String timeZone;
  const Store({
    required this.id,
    required this.singleton,
    required this.timeZone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['singleton'] = Variable<int>(singleton);
    map['time_zone'] = Variable<String>(timeZone);
    return map;
  }

  StoresCompanion toCompanion(bool nullToAbsent) {
    return StoresCompanion(
      id: Value(id),
      singleton: Value(singleton),
      timeZone: Value(timeZone),
    );
  }

  factory Store.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Store(
      id: serializer.fromJson<String>(json['id']),
      singleton: serializer.fromJson<int>(json['singleton']),
      timeZone: serializer.fromJson<String>(json['time_zone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'singleton': serializer.toJson<int>(singleton),
      'time_zone': serializer.toJson<String>(timeZone),
    };
  }

  Store copyWith({String? id, int? singleton, String? timeZone}) => Store(
    id: id ?? this.id,
    singleton: singleton ?? this.singleton,
    timeZone: timeZone ?? this.timeZone,
  );
  Store copyWithCompanion(StoresCompanion data) {
    return Store(
      id: data.id.present ? data.id.value : this.id,
      singleton: data.singleton.present ? data.singleton.value : this.singleton,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Store(')
          ..write('id: $id, ')
          ..write('singleton: $singleton, ')
          ..write('timeZone: $timeZone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, singleton, timeZone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Store &&
          other.id == this.id &&
          other.singleton == this.singleton &&
          other.timeZone == this.timeZone);
}

class StoresCompanion extends UpdateCompanion<Store> {
  final Value<String> id;
  final Value<int> singleton;
  final Value<String> timeZone;
  final Value<int> rowid;
  const StoresCompanion({
    this.id = const Value.absent(),
    this.singleton = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoresCompanion.insert({
    required String id,
    required int singleton,
    required String timeZone,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       singleton = Value(singleton),
       timeZone = Value(timeZone);
  static Insertable<Store> custom({
    Expression<String>? id,
    Expression<int>? singleton,
    Expression<String>? timeZone,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (singleton != null) 'singleton': singleton,
      if (timeZone != null) 'time_zone': timeZone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoresCompanion copyWith({
    Value<String>? id,
    Value<int>? singleton,
    Value<String>? timeZone,
    Value<int>? rowid,
  }) {
    return StoresCompanion(
      id: id ?? this.id,
      singleton: singleton ?? this.singleton,
      timeZone: timeZone ?? this.timeZone,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (singleton.present) {
      map['singleton'] = Variable<int>(singleton.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoresCompanion(')
          ..write('id: $id, ')
          ..write('singleton: $singleton, ')
          ..write('timeZone: $timeZone, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Operations extends Table with TableInfo<Operations, Operation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Operations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES stores(id)',
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (kind IN (\'opening\', \'sale\'))',
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  late final GeneratedColumn<int> recordedAt = GeneratedColumn<int>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _businessDateMeta = const VerificationMeta(
    'businessDate',
  );
  late final GeneratedColumn<String> businessDate = GeneratedColumn<String>(
    'business_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _requestDigestMeta = const VerificationMeta(
    'requestDigest',
  );
  late final GeneratedColumn<String> requestDigest = GeneratedColumn<String>(
    'request_digest',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    seq,
    kind,
    recordedAt,
    businessDate,
    requestDigest,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Operation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('business_date')) {
      context.handle(
        _businessDateMeta,
        businessDate.isAcceptableOrUnknown(
          data['business_date']!,
          _businessDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessDateMeta);
    }
    if (data.containsKey('request_digest')) {
      context.handle(
        _requestDigestMeta,
        requestDigest.isAcceptableOrUnknown(
          data['request_digest']!,
          _requestDigestMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestDigestMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Operation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Operation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at'],
      )!,
      businessDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_date'],
      )!,
      requestDigest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}request_digest'],
      )!,
    );
  }

  @override
  Operations createAlias(String alias) {
    return Operations(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Operation extends DataClass implements Insertable<Operation> {
  final String id;
  final String storeId;
  final int seq;
  final String kind;
  final int recordedAt;
  final String businessDate;
  final String requestDigest;
  const Operation({
    required this.id,
    required this.storeId,
    required this.seq,
    required this.kind,
    required this.recordedAt,
    required this.businessDate,
    required this.requestDigest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['seq'] = Variable<int>(seq);
    map['kind'] = Variable<String>(kind);
    map['recorded_at'] = Variable<int>(recordedAt);
    map['business_date'] = Variable<String>(businessDate);
    map['request_digest'] = Variable<String>(requestDigest);
    return map;
  }

  OperationsCompanion toCompanion(bool nullToAbsent) {
    return OperationsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      seq: Value(seq),
      kind: Value(kind),
      recordedAt: Value(recordedAt),
      businessDate: Value(businessDate),
      requestDigest: Value(requestDigest),
    );
  }

  factory Operation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Operation(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['store_id']),
      seq: serializer.fromJson<int>(json['seq']),
      kind: serializer.fromJson<String>(json['kind']),
      recordedAt: serializer.fromJson<int>(json['recorded_at']),
      businessDate: serializer.fromJson<String>(json['business_date']),
      requestDigest: serializer.fromJson<String>(json['request_digest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'store_id': serializer.toJson<String>(storeId),
      'seq': serializer.toJson<int>(seq),
      'kind': serializer.toJson<String>(kind),
      'recorded_at': serializer.toJson<int>(recordedAt),
      'business_date': serializer.toJson<String>(businessDate),
      'request_digest': serializer.toJson<String>(requestDigest),
    };
  }

  Operation copyWith({
    String? id,
    String? storeId,
    int? seq,
    String? kind,
    int? recordedAt,
    String? businessDate,
    String? requestDigest,
  }) => Operation(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    seq: seq ?? this.seq,
    kind: kind ?? this.kind,
    recordedAt: recordedAt ?? this.recordedAt,
    businessDate: businessDate ?? this.businessDate,
    requestDigest: requestDigest ?? this.requestDigest,
  );
  Operation copyWithCompanion(OperationsCompanion data) {
    return Operation(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      seq: data.seq.present ? data.seq.value : this.seq,
      kind: data.kind.present ? data.kind.value : this.kind,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      businessDate: data.businessDate.present
          ? data.businessDate.value
          : this.businessDate,
      requestDigest: data.requestDigest.present
          ? data.requestDigest.value
          : this.requestDigest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Operation(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('seq: $seq, ')
          ..write('kind: $kind, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('businessDate: $businessDate, ')
          ..write('requestDigest: $requestDigest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    seq,
    kind,
    recordedAt,
    businessDate,
    requestDigest,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Operation &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.seq == this.seq &&
          other.kind == this.kind &&
          other.recordedAt == this.recordedAt &&
          other.businessDate == this.businessDate &&
          other.requestDigest == this.requestDigest);
}

class OperationsCompanion extends UpdateCompanion<Operation> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<int> seq;
  final Value<String> kind;
  final Value<int> recordedAt;
  final Value<String> businessDate;
  final Value<String> requestDigest;
  final Value<int> rowid;
  const OperationsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.seq = const Value.absent(),
    this.kind = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.businessDate = const Value.absent(),
    this.requestDigest = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OperationsCompanion.insert({
    required String id,
    required String storeId,
    required int seq,
    required String kind,
    required int recordedAt,
    required String businessDate,
    required String requestDigest,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       seq = Value(seq),
       kind = Value(kind),
       recordedAt = Value(recordedAt),
       businessDate = Value(businessDate),
       requestDigest = Value(requestDigest);
  static Insertable<Operation> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<int>? seq,
    Expression<String>? kind,
    Expression<int>? recordedAt,
    Expression<String>? businessDate,
    Expression<String>? requestDigest,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (seq != null) 'seq': seq,
      if (kind != null) 'kind': kind,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (businessDate != null) 'business_date': businessDate,
      if (requestDigest != null) 'request_digest': requestDigest,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OperationsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<int>? seq,
    Value<String>? kind,
    Value<int>? recordedAt,
    Value<String>? businessDate,
    Value<String>? requestDigest,
    Value<int>? rowid,
  }) {
    return OperationsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      seq: seq ?? this.seq,
      kind: kind ?? this.kind,
      recordedAt: recordedAt ?? this.recordedAt,
      businessDate: businessDate ?? this.businessDate,
      requestDigest: requestDigest ?? this.requestDigest,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<int>(recordedAt.value);
    }
    if (businessDate.present) {
      map['business_date'] = Variable<String>(businessDate.value);
    }
    if (requestDigest.present) {
      map['request_digest'] = Variable<String>(requestDigest.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OperationsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('seq: $seq, ')
          ..write('kind: $kind, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('businessDate: $businessDate, ')
          ..write('requestDigest: $requestDigest, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Products extends Table with TableInfo<Products, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Products(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _trackedMeta = const VerificationMeta(
    'tracked',
  );
  late final GeneratedColumn<int> tracked = GeneratedColumn<int>(
    'tracked',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (tracked IN (0, 1))',
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  late final GeneratedColumn<int> favorite = GeneratedColumn<int>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (favorite IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _imageKeyMeta = const VerificationMeta(
    'imageKey',
  );
  late final GeneratedColumn<String> imageKey = GeneratedColumn<String>(
    'image_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _lowStockThresholdMeta = const VerificationMeta(
    'lowStockThreshold',
  );
  late final GeneratedColumn<int> lowStockThreshold = GeneratedColumn<int>(
    'low_stock_threshold',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (low_stock_threshold IS NULL OR low_stock_threshold >= 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    tracked,
    category,
    favorite,
    imageKey,
    lowStockThreshold,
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('tracked')) {
      context.handle(
        _trackedMeta,
        tracked.isAcceptableOrUnknown(data['tracked']!, _trackedMeta),
      );
    } else if (isInserting) {
      context.missing(_trackedMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    if (data.containsKey('image_key')) {
      context.handle(
        _imageKeyMeta,
        imageKey.isAcceptableOrUnknown(data['image_key']!, _imageKeyMeta),
      );
    }
    if (data.containsKey('low_stock_threshold')) {
      context.handle(
        _lowStockThresholdMeta,
        lowStockThreshold.isAcceptableOrUnknown(
          data['low_stock_threshold']!,
          _lowStockThresholdMeta,
        ),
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
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      tracked: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tracked'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}favorite'],
      )!,
      imageKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_key'],
      ),
      lowStockThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}low_stock_threshold'],
      ),
    );
  }

  @override
  Products createAlias(String alias) {
    return Products(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Product extends DataClass implements Insertable<Product> {
  final String id;
  final String name;
  final int tracked;
  final String? category;
  final int favorite;
  final String? imageKey;
  final int? lowStockThreshold;
  const Product({
    required this.id,
    required this.name,
    required this.tracked,
    this.category,
    required this.favorite,
    this.imageKey,
    this.lowStockThreshold,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['tracked'] = Variable<int>(tracked);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['favorite'] = Variable<int>(favorite);
    if (!nullToAbsent || imageKey != null) {
      map['image_key'] = Variable<String>(imageKey);
    }
    if (!nullToAbsent || lowStockThreshold != null) {
      map['low_stock_threshold'] = Variable<int>(lowStockThreshold);
    }
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      name: Value(name),
      tracked: Value(tracked),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      favorite: Value(favorite),
      imageKey: imageKey == null && nullToAbsent
          ? const Value.absent()
          : Value(imageKey),
      lowStockThreshold: lowStockThreshold == null && nullToAbsent
          ? const Value.absent()
          : Value(lowStockThreshold),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      tracked: serializer.fromJson<int>(json['tracked']),
      category: serializer.fromJson<String?>(json['category']),
      favorite: serializer.fromJson<int>(json['favorite']),
      imageKey: serializer.fromJson<String?>(json['image_key']),
      lowStockThreshold: serializer.fromJson<int?>(json['low_stock_threshold']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'tracked': serializer.toJson<int>(tracked),
      'category': serializer.toJson<String?>(category),
      'favorite': serializer.toJson<int>(favorite),
      'image_key': serializer.toJson<String?>(imageKey),
      'low_stock_threshold': serializer.toJson<int?>(lowStockThreshold),
    };
  }

  Product copyWith({
    String? id,
    String? name,
    int? tracked,
    Value<String?> category = const Value.absent(),
    int? favorite,
    Value<String?> imageKey = const Value.absent(),
    Value<int?> lowStockThreshold = const Value.absent(),
  }) => Product(
    id: id ?? this.id,
    name: name ?? this.name,
    tracked: tracked ?? this.tracked,
    category: category.present ? category.value : this.category,
    favorite: favorite ?? this.favorite,
    imageKey: imageKey.present ? imageKey.value : this.imageKey,
    lowStockThreshold: lowStockThreshold.present
        ? lowStockThreshold.value
        : this.lowStockThreshold,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      tracked: data.tracked.present ? data.tracked.value : this.tracked,
      category: data.category.present ? data.category.value : this.category,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      imageKey: data.imageKey.present ? data.imageKey.value : this.imageKey,
      lowStockThreshold: data.lowStockThreshold.present
          ? data.lowStockThreshold.value
          : this.lowStockThreshold,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('tracked: $tracked, ')
          ..write('category: $category, ')
          ..write('favorite: $favorite, ')
          ..write('imageKey: $imageKey, ')
          ..write('lowStockThreshold: $lowStockThreshold')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    tracked,
    category,
    favorite,
    imageKey,
    lowStockThreshold,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.name == this.name &&
          other.tracked == this.tracked &&
          other.category == this.category &&
          other.favorite == this.favorite &&
          other.imageKey == this.imageKey &&
          other.lowStockThreshold == this.lowStockThreshold);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> tracked;
  final Value<String?> category;
  final Value<int> favorite;
  final Value<String?> imageKey;
  final Value<int?> lowStockThreshold;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.tracked = const Value.absent(),
    this.category = const Value.absent(),
    this.favorite = const Value.absent(),
    this.imageKey = const Value.absent(),
    this.lowStockThreshold = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String id,
    required String name,
    required int tracked,
    this.category = const Value.absent(),
    this.favorite = const Value.absent(),
    this.imageKey = const Value.absent(),
    this.lowStockThreshold = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       tracked = Value(tracked);
  static Insertable<Product> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? tracked,
    Expression<String>? category,
    Expression<int>? favorite,
    Expression<String>? imageKey,
    Expression<int>? lowStockThreshold,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (tracked != null) 'tracked': tracked,
      if (category != null) 'category': category,
      if (favorite != null) 'favorite': favorite,
      if (imageKey != null) 'image_key': imageKey,
      if (lowStockThreshold != null) 'low_stock_threshold': lowStockThreshold,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? tracked,
    Value<String?>? category,
    Value<int>? favorite,
    Value<String?>? imageKey,
    Value<int?>? lowStockThreshold,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      tracked: tracked ?? this.tracked,
      category: category ?? this.category,
      favorite: favorite ?? this.favorite,
      imageKey: imageKey ?? this.imageKey,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (tracked.present) {
      map['tracked'] = Variable<int>(tracked.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<int>(favorite.value);
    }
    if (imageKey.present) {
      map['image_key'] = Variable<String>(imageKey.value);
    }
    if (lowStockThreshold.present) {
      map['low_stock_threshold'] = Variable<int>(lowStockThreshold.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('tracked: $tracked, ')
          ..write('category: $category, ')
          ..write('favorite: $favorite, ')
          ..write('imageKey: $imageKey, ')
          ..write('lowStockThreshold: $lowStockThreshold, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Units extends Table with TableInfo<Units, Unit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Units(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES products(id)',
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _piecesPerUnitMeta = const VerificationMeta(
    'piecesPerUnit',
  );
  late final GeneratedColumn<int> piecesPerUnit = GeneratedColumn<int>(
    'pieces_per_unit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (pieces_per_unit > 0)',
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (price >= 0)',
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (barcode IS NULL OR length(trim(barcode)) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    label,
    piecesPerUnit,
    price,
    barcode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'units';
  @override
  VerificationContext validateIntegrity(
    Insertable<Unit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('pieces_per_unit')) {
      context.handle(
        _piecesPerUnitMeta,
        piecesPerUnit.isAcceptableOrUnknown(
          data['pieces_per_unit']!,
          _piecesPerUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_piecesPerUnitMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {productId, label},
    {id, productId},
  ];
  @override
  Unit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Unit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      piecesPerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pieces_per_unit'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
    );
  }

  @override
  Units createAlias(String alias) {
    return Units(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE (product_id, label)',
    'UNIQUE (id, product_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Unit extends DataClass implements Insertable<Unit> {
  final String id;
  final String productId;
  final String label;
  final int piecesPerUnit;
  final int price;
  final String? barcode;
  const Unit({
    required this.id,
    required this.productId,
    required this.label,
    required this.piecesPerUnit,
    required this.price,
    this.barcode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    map['label'] = Variable<String>(label);
    map['pieces_per_unit'] = Variable<int>(piecesPerUnit);
    map['price'] = Variable<int>(price);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    return map;
  }

  UnitsCompanion toCompanion(bool nullToAbsent) {
    return UnitsCompanion(
      id: Value(id),
      productId: Value(productId),
      label: Value(label),
      piecesPerUnit: Value(piecesPerUnit),
      price: Value(price),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
    );
  }

  factory Unit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Unit(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['product_id']),
      label: serializer.fromJson<String>(json['label']),
      piecesPerUnit: serializer.fromJson<int>(json['pieces_per_unit']),
      price: serializer.fromJson<int>(json['price']),
      barcode: serializer.fromJson<String?>(json['barcode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'product_id': serializer.toJson<String>(productId),
      'label': serializer.toJson<String>(label),
      'pieces_per_unit': serializer.toJson<int>(piecesPerUnit),
      'price': serializer.toJson<int>(price),
      'barcode': serializer.toJson<String?>(barcode),
    };
  }

  Unit copyWith({
    String? id,
    String? productId,
    String? label,
    int? piecesPerUnit,
    int? price,
    Value<String?> barcode = const Value.absent(),
  }) => Unit(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    label: label ?? this.label,
    piecesPerUnit: piecesPerUnit ?? this.piecesPerUnit,
    price: price ?? this.price,
    barcode: barcode.present ? barcode.value : this.barcode,
  );
  Unit copyWithCompanion(UnitsCompanion data) {
    return Unit(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      label: data.label.present ? data.label.value : this.label,
      piecesPerUnit: data.piecesPerUnit.present
          ? data.piecesPerUnit.value
          : this.piecesPerUnit,
      price: data.price.present ? data.price.value : this.price,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Unit(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('label: $label, ')
          ..write('piecesPerUnit: $piecesPerUnit, ')
          ..write('price: $price, ')
          ..write('barcode: $barcode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, productId, label, piecesPerUnit, price, barcode);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Unit &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.label == this.label &&
          other.piecesPerUnit == this.piecesPerUnit &&
          other.price == this.price &&
          other.barcode == this.barcode);
}

class UnitsCompanion extends UpdateCompanion<Unit> {
  final Value<String> id;
  final Value<String> productId;
  final Value<String> label;
  final Value<int> piecesPerUnit;
  final Value<int> price;
  final Value<String?> barcode;
  final Value<int> rowid;
  const UnitsCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.label = const Value.absent(),
    this.piecesPerUnit = const Value.absent(),
    this.price = const Value.absent(),
    this.barcode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnitsCompanion.insert({
    required String id,
    required String productId,
    required String label,
    required int piecesPerUnit,
    required int price,
    this.barcode = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productId = Value(productId),
       label = Value(label),
       piecesPerUnit = Value(piecesPerUnit),
       price = Value(price);
  static Insertable<Unit> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<String>? label,
    Expression<int>? piecesPerUnit,
    Expression<int>? price,
    Expression<String>? barcode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (label != null) 'label': label,
      if (piecesPerUnit != null) 'pieces_per_unit': piecesPerUnit,
      if (price != null) 'price': price,
      if (barcode != null) 'barcode': barcode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnitsCompanion copyWith({
    Value<String>? id,
    Value<String>? productId,
    Value<String>? label,
    Value<int>? piecesPerUnit,
    Value<int>? price,
    Value<String?>? barcode,
    Value<int>? rowid,
  }) {
    return UnitsCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      label: label ?? this.label,
      piecesPerUnit: piecesPerUnit ?? this.piecesPerUnit,
      price: price ?? this.price,
      barcode: barcode ?? this.barcode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (piecesPerUnit.present) {
      map['pieces_per_unit'] = Variable<int>(piecesPerUnit.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnitsCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('label: $label, ')
          ..write('piecesPerUnit: $piecesPerUnit, ')
          ..write('price: $price, ')
          ..write('barcode: $barcode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Sales extends Table with TableInfo<Sales, Sale> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Sales(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL REFERENCES operations(id)',
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (total >= 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [id, total];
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, total},
  ];
  @override
  Sale map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sale(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
    );
  }

  @override
  Sales createAlias(String alias) {
    return Sales(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE (id, total)'];
  @override
  bool get dontWriteConstraints => true;
}

class Sale extends DataClass implements Insertable<Sale> {
  final String id;
  final int total;
  const Sale({required this.id, required this.total});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['total'] = Variable<int>(total);
    return map;
  }

  SalesCompanion toCompanion(bool nullToAbsent) {
    return SalesCompanion(id: Value(id), total: Value(total));
  }

  factory Sale.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sale(
      id: serializer.fromJson<String>(json['id']),
      total: serializer.fromJson<int>(json['total']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'total': serializer.toJson<int>(total),
    };
  }

  Sale copyWith({String? id, int? total}) =>
      Sale(id: id ?? this.id, total: total ?? this.total);
  Sale copyWithCompanion(SalesCompanion data) {
    return Sale(
      id: data.id.present ? data.id.value : this.id,
      total: data.total.present ? data.total.value : this.total,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sale(')
          ..write('id: $id, ')
          ..write('total: $total')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, total);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sale && other.id == this.id && other.total == this.total);
}

class SalesCompanion extends UpdateCompanion<Sale> {
  final Value<String> id;
  final Value<int> total;
  final Value<int> rowid;
  const SalesCompanion({
    this.id = const Value.absent(),
    this.total = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SalesCompanion.insert({
    required String id,
    required int total,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       total = Value(total);
  static Insertable<Sale> custom({
    Expression<String>? id,
    Expression<int>? total,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (total != null) 'total': total,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SalesCompanion copyWith({
    Value<String>? id,
    Value<int>? total,
    Value<int>? rowid,
  }) {
    return SalesCompanion(
      id: id ?? this.id,
      total: total ?? this.total,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalesCompanion(')
          ..write('id: $id, ')
          ..write('total: $total, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SaleLines extends Table with TableInfo<SaleLines, SaleLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SaleLines(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES sales(id)',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _nameSnapshotMeta = const VerificationMeta(
    'nameSnapshot',
  );
  late final GeneratedColumn<String> nameSnapshot = GeneratedColumn<String>(
    'name_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _unitLabelMeta = const VerificationMeta(
    'unitLabel',
  );
  late final GeneratedColumn<String> unitLabel = GeneratedColumn<String>(
    'unit_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _factorMeta = const VerificationMeta('factor');
  late final GeneratedColumn<int> factor = GeneratedColumn<int>(
    'factor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (factor > 0)',
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (quantity > 0)',
  );
  static const VerificationMeta _unitPriceMeta = const VerificationMeta(
    'unitPrice',
  );
  late final GeneratedColumn<int> unitPrice = GeneratedColumn<int>(
    'unit_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (unit_price >= 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    position,
    unitId,
    productId,
    nameSnapshot,
    unitLabel,
    factor,
    quantity,
    unitPrice,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('name_snapshot')) {
      context.handle(
        _nameSnapshotMeta,
        nameSnapshot.isAcceptableOrUnknown(
          data['name_snapshot']!,
          _nameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameSnapshotMeta);
    }
    if (data.containsKey('unit_label')) {
      context.handle(
        _unitLabelMeta,
        unitLabel.isAcceptableOrUnknown(data['unit_label']!, _unitLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_unitLabelMeta);
    }
    if (data.containsKey('factor')) {
      context.handle(
        _factorMeta,
        factor.isAcceptableOrUnknown(data['factor']!, _factorMeta),
      );
    } else if (isInserting) {
      context.missing(_factorMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit_price')) {
      context.handle(
        _unitPriceMeta,
        unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_unitPriceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {saleId, position},
    {id, saleId, productId},
  ];
  @override
  SaleLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleLine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      ),
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      nameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_snapshot'],
      )!,
      unitLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_label'],
      )!,
      factor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}factor'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      unitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price'],
      )!,
    );
  }

  @override
  SaleLines createAlias(String alias) {
    return SaleLines(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK ((unit_id IS NULL AND product_id IS NULL) OR (unit_id IS NOT NULL AND product_id IS NOT NULL))',
    'FOREIGN KEY (unit_id, product_id) REFERENCES units(id, product_id)',
    'UNIQUE (sale_id, position)',
    'UNIQUE (id, sale_id, product_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SaleLine extends DataClass implements Insertable<SaleLine> {
  final String id;
  final String saleId;
  final int position;
  final String? unitId;
  final String? productId;
  final String nameSnapshot;
  final String unitLabel;
  final int factor;
  final int quantity;
  final int unitPrice;
  const SaleLine({
    required this.id,
    required this.saleId,
    required this.position,
    this.unitId,
    this.productId,
    required this.nameSnapshot,
    required this.unitLabel,
    required this.factor,
    required this.quantity,
    required this.unitPrice,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sale_id'] = Variable<String>(saleId);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || unitId != null) {
      map['unit_id'] = Variable<String>(unitId);
    }
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    map['name_snapshot'] = Variable<String>(nameSnapshot);
    map['unit_label'] = Variable<String>(unitLabel);
    map['factor'] = Variable<int>(factor);
    map['quantity'] = Variable<int>(quantity);
    map['unit_price'] = Variable<int>(unitPrice);
    return map;
  }

  SaleLinesCompanion toCompanion(bool nullToAbsent) {
    return SaleLinesCompanion(
      id: Value(id),
      saleId: Value(saleId),
      position: Value(position),
      unitId: unitId == null && nullToAbsent
          ? const Value.absent()
          : Value(unitId),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      nameSnapshot: Value(nameSnapshot),
      unitLabel: Value(unitLabel),
      factor: Value(factor),
      quantity: Value(quantity),
      unitPrice: Value(unitPrice),
    );
  }

  factory SaleLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleLine(
      id: serializer.fromJson<String>(json['id']),
      saleId: serializer.fromJson<String>(json['sale_id']),
      position: serializer.fromJson<int>(json['position']),
      unitId: serializer.fromJson<String?>(json['unit_id']),
      productId: serializer.fromJson<String?>(json['product_id']),
      nameSnapshot: serializer.fromJson<String>(json['name_snapshot']),
      unitLabel: serializer.fromJson<String>(json['unit_label']),
      factor: serializer.fromJson<int>(json['factor']),
      quantity: serializer.fromJson<int>(json['quantity']),
      unitPrice: serializer.fromJson<int>(json['unit_price']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sale_id': serializer.toJson<String>(saleId),
      'position': serializer.toJson<int>(position),
      'unit_id': serializer.toJson<String?>(unitId),
      'product_id': serializer.toJson<String?>(productId),
      'name_snapshot': serializer.toJson<String>(nameSnapshot),
      'unit_label': serializer.toJson<String>(unitLabel),
      'factor': serializer.toJson<int>(factor),
      'quantity': serializer.toJson<int>(quantity),
      'unit_price': serializer.toJson<int>(unitPrice),
    };
  }

  SaleLine copyWith({
    String? id,
    String? saleId,
    int? position,
    Value<String?> unitId = const Value.absent(),
    Value<String?> productId = const Value.absent(),
    String? nameSnapshot,
    String? unitLabel,
    int? factor,
    int? quantity,
    int? unitPrice,
  }) => SaleLine(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    position: position ?? this.position,
    unitId: unitId.present ? unitId.value : this.unitId,
    productId: productId.present ? productId.value : this.productId,
    nameSnapshot: nameSnapshot ?? this.nameSnapshot,
    unitLabel: unitLabel ?? this.unitLabel,
    factor: factor ?? this.factor,
    quantity: quantity ?? this.quantity,
    unitPrice: unitPrice ?? this.unitPrice,
  );
  SaleLine copyWithCompanion(SaleLinesCompanion data) {
    return SaleLine(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      position: data.position.present ? data.position.value : this.position,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      productId: data.productId.present ? data.productId.value : this.productId,
      nameSnapshot: data.nameSnapshot.present
          ? data.nameSnapshot.value
          : this.nameSnapshot,
      unitLabel: data.unitLabel.present ? data.unitLabel.value : this.unitLabel,
      factor: data.factor.present ? data.factor.value : this.factor,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleLine(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('position: $position, ')
          ..write('unitId: $unitId, ')
          ..write('productId: $productId, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('factor: $factor, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    saleId,
    position,
    unitId,
    productId,
    nameSnapshot,
    unitLabel,
    factor,
    quantity,
    unitPrice,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleLine &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.position == this.position &&
          other.unitId == this.unitId &&
          other.productId == this.productId &&
          other.nameSnapshot == this.nameSnapshot &&
          other.unitLabel == this.unitLabel &&
          other.factor == this.factor &&
          other.quantity == this.quantity &&
          other.unitPrice == this.unitPrice);
}

class SaleLinesCompanion extends UpdateCompanion<SaleLine> {
  final Value<String> id;
  final Value<String> saleId;
  final Value<int> position;
  final Value<String?> unitId;
  final Value<String?> productId;
  final Value<String> nameSnapshot;
  final Value<String> unitLabel;
  final Value<int> factor;
  final Value<int> quantity;
  final Value<int> unitPrice;
  final Value<int> rowid;
  const SaleLinesCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.position = const Value.absent(),
    this.unitId = const Value.absent(),
    this.productId = const Value.absent(),
    this.nameSnapshot = const Value.absent(),
    this.unitLabel = const Value.absent(),
    this.factor = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SaleLinesCompanion.insert({
    required String id,
    required String saleId,
    required int position,
    this.unitId = const Value.absent(),
    this.productId = const Value.absent(),
    required String nameSnapshot,
    required String unitLabel,
    required int factor,
    required int quantity,
    required int unitPrice,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       saleId = Value(saleId),
       position = Value(position),
       nameSnapshot = Value(nameSnapshot),
       unitLabel = Value(unitLabel),
       factor = Value(factor),
       quantity = Value(quantity),
       unitPrice = Value(unitPrice);
  static Insertable<SaleLine> custom({
    Expression<String>? id,
    Expression<String>? saleId,
    Expression<int>? position,
    Expression<String>? unitId,
    Expression<String>? productId,
    Expression<String>? nameSnapshot,
    Expression<String>? unitLabel,
    Expression<int>? factor,
    Expression<int>? quantity,
    Expression<int>? unitPrice,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (position != null) 'position': position,
      if (unitId != null) 'unit_id': unitId,
      if (productId != null) 'product_id': productId,
      if (nameSnapshot != null) 'name_snapshot': nameSnapshot,
      if (unitLabel != null) 'unit_label': unitLabel,
      if (factor != null) 'factor': factor,
      if (quantity != null) 'quantity': quantity,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SaleLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? saleId,
    Value<int>? position,
    Value<String?>? unitId,
    Value<String?>? productId,
    Value<String>? nameSnapshot,
    Value<String>? unitLabel,
    Value<int>? factor,
    Value<int>? quantity,
    Value<int>? unitPrice,
    Value<int>? rowid,
  }) {
    return SaleLinesCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      position: position ?? this.position,
      unitId: unitId ?? this.unitId,
      productId: productId ?? this.productId,
      nameSnapshot: nameSnapshot ?? this.nameSnapshot,
      unitLabel: unitLabel ?? this.unitLabel,
      factor: factor ?? this.factor,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (nameSnapshot.present) {
      map['name_snapshot'] = Variable<String>(nameSnapshot.value);
    }
    if (unitLabel.present) {
      map['unit_label'] = Variable<String>(unitLabel.value);
    }
    if (factor.present) {
      map['factor'] = Variable<int>(factor.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<int>(unitPrice.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleLinesCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('position: $position, ')
          ..write('unitId: $unitId, ')
          ..write('productId: $productId, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('factor: $factor, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CostParts extends Table with TableInfo<CostParts, CostPart> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CostParts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _lineIdMeta = const VerificationMeta('lineId');
  late final GeneratedColumn<String> lineId = GeneratedColumn<String>(
    'line_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES sale_lines(id)',
  );
  static const VerificationMeta _partNoMeta = const VerificationMeta('partNo');
  late final GeneratedColumn<int> partNo = GeneratedColumn<int>(
    'part_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _piecesMeta = const VerificationMeta('pieces');
  late final GeneratedColumn<int> pieces = GeneratedColumn<int>(
    'pieces',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (pieces > 0)',
  );
  static const VerificationMeta _revenueMeta = const VerificationMeta(
    'revenue',
  );
  late final GeneratedColumn<int> revenue = GeneratedColumn<int>(
    'revenue',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (revenue >= 0)',
  );
  static const VerificationMeta _costTotalMeta = const VerificationMeta(
    'costTotal',
  );
  late final GeneratedColumn<int> costTotal = GeneratedColumn<int>(
    'cost_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lineId,
    partNo,
    pieces,
    revenue,
    costTotal,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cost_parts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CostPart> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('line_id')) {
      context.handle(
        _lineIdMeta,
        lineId.isAcceptableOrUnknown(data['line_id']!, _lineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lineIdMeta);
    }
    if (data.containsKey('part_no')) {
      context.handle(
        _partNoMeta,
        partNo.isAcceptableOrUnknown(data['part_no']!, _partNoMeta),
      );
    } else if (isInserting) {
      context.missing(_partNoMeta);
    }
    if (data.containsKey('pieces')) {
      context.handle(
        _piecesMeta,
        pieces.isAcceptableOrUnknown(data['pieces']!, _piecesMeta),
      );
    } else if (isInserting) {
      context.missing(_piecesMeta);
    }
    if (data.containsKey('revenue')) {
      context.handle(
        _revenueMeta,
        revenue.isAcceptableOrUnknown(data['revenue']!, _revenueMeta),
      );
    } else if (isInserting) {
      context.missing(_revenueMeta);
    }
    if (data.containsKey('cost_total')) {
      context.handle(
        _costTotalMeta,
        costTotal.isAcceptableOrUnknown(data['cost_total']!, _costTotalMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {lineId, partNo},
  ];
  @override
  CostPart map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CostPart(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      lineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}line_id'],
      )!,
      partNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}part_no'],
      )!,
      pieces: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pieces'],
      )!,
      revenue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revenue'],
      )!,
      costTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_total'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  CostParts createAlias(String alias) {
    return CostParts(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK ((status = \'known\' AND cost_total IS NOT NULL AND cost_total >= 0) OR (status IN (\'unknown\', \'shortage\') AND cost_total IS NULL))',
    'UNIQUE (line_id, part_no)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CostPart extends DataClass implements Insertable<CostPart> {
  final String id;
  final String lineId;
  final int partNo;
  final int pieces;
  final int revenue;
  final int? costTotal;
  final String status;
  const CostPart({
    required this.id,
    required this.lineId,
    required this.partNo,
    required this.pieces,
    required this.revenue,
    this.costTotal,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['line_id'] = Variable<String>(lineId);
    map['part_no'] = Variable<int>(partNo);
    map['pieces'] = Variable<int>(pieces);
    map['revenue'] = Variable<int>(revenue);
    if (!nullToAbsent || costTotal != null) {
      map['cost_total'] = Variable<int>(costTotal);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  CostPartsCompanion toCompanion(bool nullToAbsent) {
    return CostPartsCompanion(
      id: Value(id),
      lineId: Value(lineId),
      partNo: Value(partNo),
      pieces: Value(pieces),
      revenue: Value(revenue),
      costTotal: costTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(costTotal),
      status: Value(status),
    );
  }

  factory CostPart.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CostPart(
      id: serializer.fromJson<String>(json['id']),
      lineId: serializer.fromJson<String>(json['line_id']),
      partNo: serializer.fromJson<int>(json['part_no']),
      pieces: serializer.fromJson<int>(json['pieces']),
      revenue: serializer.fromJson<int>(json['revenue']),
      costTotal: serializer.fromJson<int?>(json['cost_total']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'line_id': serializer.toJson<String>(lineId),
      'part_no': serializer.toJson<int>(partNo),
      'pieces': serializer.toJson<int>(pieces),
      'revenue': serializer.toJson<int>(revenue),
      'cost_total': serializer.toJson<int?>(costTotal),
      'status': serializer.toJson<String>(status),
    };
  }

  CostPart copyWith({
    String? id,
    String? lineId,
    int? partNo,
    int? pieces,
    int? revenue,
    Value<int?> costTotal = const Value.absent(),
    String? status,
  }) => CostPart(
    id: id ?? this.id,
    lineId: lineId ?? this.lineId,
    partNo: partNo ?? this.partNo,
    pieces: pieces ?? this.pieces,
    revenue: revenue ?? this.revenue,
    costTotal: costTotal.present ? costTotal.value : this.costTotal,
    status: status ?? this.status,
  );
  CostPart copyWithCompanion(CostPartsCompanion data) {
    return CostPart(
      id: data.id.present ? data.id.value : this.id,
      lineId: data.lineId.present ? data.lineId.value : this.lineId,
      partNo: data.partNo.present ? data.partNo.value : this.partNo,
      pieces: data.pieces.present ? data.pieces.value : this.pieces,
      revenue: data.revenue.present ? data.revenue.value : this.revenue,
      costTotal: data.costTotal.present ? data.costTotal.value : this.costTotal,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CostPart(')
          ..write('id: $id, ')
          ..write('lineId: $lineId, ')
          ..write('partNo: $partNo, ')
          ..write('pieces: $pieces, ')
          ..write('revenue: $revenue, ')
          ..write('costTotal: $costTotal, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, lineId, partNo, pieces, revenue, costTotal, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CostPart &&
          other.id == this.id &&
          other.lineId == this.lineId &&
          other.partNo == this.partNo &&
          other.pieces == this.pieces &&
          other.revenue == this.revenue &&
          other.costTotal == this.costTotal &&
          other.status == this.status);
}

class CostPartsCompanion extends UpdateCompanion<CostPart> {
  final Value<String> id;
  final Value<String> lineId;
  final Value<int> partNo;
  final Value<int> pieces;
  final Value<int> revenue;
  final Value<int?> costTotal;
  final Value<String> status;
  final Value<int> rowid;
  const CostPartsCompanion({
    this.id = const Value.absent(),
    this.lineId = const Value.absent(),
    this.partNo = const Value.absent(),
    this.pieces = const Value.absent(),
    this.revenue = const Value.absent(),
    this.costTotal = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CostPartsCompanion.insert({
    required String id,
    required String lineId,
    required int partNo,
    required int pieces,
    required int revenue,
    this.costTotal = const Value.absent(),
    required String status,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       lineId = Value(lineId),
       partNo = Value(partNo),
       pieces = Value(pieces),
       revenue = Value(revenue),
       status = Value(status);
  static Insertable<CostPart> custom({
    Expression<String>? id,
    Expression<String>? lineId,
    Expression<int>? partNo,
    Expression<int>? pieces,
    Expression<int>? revenue,
    Expression<int>? costTotal,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lineId != null) 'line_id': lineId,
      if (partNo != null) 'part_no': partNo,
      if (pieces != null) 'pieces': pieces,
      if (revenue != null) 'revenue': revenue,
      if (costTotal != null) 'cost_total': costTotal,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CostPartsCompanion copyWith({
    Value<String>? id,
    Value<String>? lineId,
    Value<int>? partNo,
    Value<int>? pieces,
    Value<int>? revenue,
    Value<int?>? costTotal,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return CostPartsCompanion(
      id: id ?? this.id,
      lineId: lineId ?? this.lineId,
      partNo: partNo ?? this.partNo,
      pieces: pieces ?? this.pieces,
      revenue: revenue ?? this.revenue,
      costTotal: costTotal ?? this.costTotal,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (lineId.present) {
      map['line_id'] = Variable<String>(lineId.value);
    }
    if (partNo.present) {
      map['part_no'] = Variable<int>(partNo.value);
    }
    if (pieces.present) {
      map['pieces'] = Variable<int>(pieces.value);
    }
    if (revenue.present) {
      map['revenue'] = Variable<int>(revenue.value);
    }
    if (costTotal.present) {
      map['cost_total'] = Variable<int>(costTotal.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CostPartsCompanion(')
          ..write('id: $id, ')
          ..write('lineId: $lineId, ')
          ..write('partNo: $partNo, ')
          ..write('pieces: $pieces, ')
          ..write('revenue: $revenue, ')
          ..write('costTotal: $costTotal, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Payments extends Table with TableInfo<Payments, Payment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Payments(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (method IN (\'cash\', \'gcash\', \'maya\'))',
  );
  static const VerificationMeta _receivedMeta = const VerificationMeta(
    'received',
  );
  late final GeneratedColumn<int> received = GeneratedColumn<int>(
    'received',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (received >= 0)',
  );
  static const VerificationMeta _appliedMeta = const VerificationMeta(
    'applied',
  );
  late final GeneratedColumn<int> applied = GeneratedColumn<int>(
    'applied',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (applied >= 0)',
  );
  static const VerificationMeta _changeGivenMeta = const VerificationMeta(
    'changeGiven',
  );
  late final GeneratedColumn<int> changeGiven = GeneratedColumn<int>(
    'change_given',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (change_given >= 0 AND received = applied + change_given)',
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (reference IS NULL OR length(trim(reference)) > 0)',
  );
  static const VerificationMeta _verifiedByOwnerMeta = const VerificationMeta(
    'verifiedByOwner',
  );
  late final GeneratedColumn<int> verifiedByOwner = GeneratedColumn<int>(
    'verified_by_owner',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 0 CHECK (verified_by_owner IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    method,
    received,
    applied,
    changeGiven,
    reference,
    verifiedByOwner,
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('received')) {
      context.handle(
        _receivedMeta,
        received.isAcceptableOrUnknown(data['received']!, _receivedMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedMeta);
    }
    if (data.containsKey('applied')) {
      context.handle(
        _appliedMeta,
        applied.isAcceptableOrUnknown(data['applied']!, _appliedMeta),
      );
    } else if (isInserting) {
      context.missing(_appliedMeta);
    }
    if (data.containsKey('change_given')) {
      context.handle(
        _changeGivenMeta,
        changeGiven.isAcceptableOrUnknown(
          data['change_given']!,
          _changeGivenMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_changeGivenMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('verified_by_owner')) {
      context.handle(
        _verifiedByOwnerMeta,
        verifiedByOwner.isAcceptableOrUnknown(
          data['verified_by_owner']!,
          _verifiedByOwnerMeta,
        ),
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
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      received: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received'],
      )!,
      applied: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}applied'],
      )!,
      changeGiven: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}change_given'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      verifiedByOwner: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verified_by_owner'],
      )!,
    );
  }

  @override
  Payments createAlias(String alias) {
    return Payments(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK ((method = \'cash\' AND reference IS NULL) OR (method IN (\'gcash\', \'maya\') AND verified_by_owner = 1 AND change_given = 0))',
    'FOREIGN KEY (id, applied) REFERENCES sales(id, total)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Payment extends DataClass implements Insertable<Payment> {
  final String id;
  final String method;
  final int received;
  final int applied;
  final int changeGiven;
  final String? reference;
  final int verifiedByOwner;
  const Payment({
    required this.id,
    required this.method,
    required this.received,
    required this.applied,
    required this.changeGiven,
    this.reference,
    required this.verifiedByOwner,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['method'] = Variable<String>(method);
    map['received'] = Variable<int>(received);
    map['applied'] = Variable<int>(applied);
    map['change_given'] = Variable<int>(changeGiven);
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    map['verified_by_owner'] = Variable<int>(verifiedByOwner);
    return map;
  }

  PaymentsCompanion toCompanion(bool nullToAbsent) {
    return PaymentsCompanion(
      id: Value(id),
      method: Value(method),
      received: Value(received),
      applied: Value(applied),
      changeGiven: Value(changeGiven),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      verifiedByOwner: Value(verifiedByOwner),
    );
  }

  factory Payment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Payment(
      id: serializer.fromJson<String>(json['id']),
      method: serializer.fromJson<String>(json['method']),
      received: serializer.fromJson<int>(json['received']),
      applied: serializer.fromJson<int>(json['applied']),
      changeGiven: serializer.fromJson<int>(json['change_given']),
      reference: serializer.fromJson<String?>(json['reference']),
      verifiedByOwner: serializer.fromJson<int>(json['verified_by_owner']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'method': serializer.toJson<String>(method),
      'received': serializer.toJson<int>(received),
      'applied': serializer.toJson<int>(applied),
      'change_given': serializer.toJson<int>(changeGiven),
      'reference': serializer.toJson<String?>(reference),
      'verified_by_owner': serializer.toJson<int>(verifiedByOwner),
    };
  }

  Payment copyWith({
    String? id,
    String? method,
    int? received,
    int? applied,
    int? changeGiven,
    Value<String?> reference = const Value.absent(),
    int? verifiedByOwner,
  }) => Payment(
    id: id ?? this.id,
    method: method ?? this.method,
    received: received ?? this.received,
    applied: applied ?? this.applied,
    changeGiven: changeGiven ?? this.changeGiven,
    reference: reference.present ? reference.value : this.reference,
    verifiedByOwner: verifiedByOwner ?? this.verifiedByOwner,
  );
  Payment copyWithCompanion(PaymentsCompanion data) {
    return Payment(
      id: data.id.present ? data.id.value : this.id,
      method: data.method.present ? data.method.value : this.method,
      received: data.received.present ? data.received.value : this.received,
      applied: data.applied.present ? data.applied.value : this.applied,
      changeGiven: data.changeGiven.present
          ? data.changeGiven.value
          : this.changeGiven,
      reference: data.reference.present ? data.reference.value : this.reference,
      verifiedByOwner: data.verifiedByOwner.present
          ? data.verifiedByOwner.value
          : this.verifiedByOwner,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Payment(')
          ..write('id: $id, ')
          ..write('method: $method, ')
          ..write('received: $received, ')
          ..write('applied: $applied, ')
          ..write('changeGiven: $changeGiven, ')
          ..write('reference: $reference, ')
          ..write('verifiedByOwner: $verifiedByOwner')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    method,
    received,
    applied,
    changeGiven,
    reference,
    verifiedByOwner,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Payment &&
          other.id == this.id &&
          other.method == this.method &&
          other.received == this.received &&
          other.applied == this.applied &&
          other.changeGiven == this.changeGiven &&
          other.reference == this.reference &&
          other.verifiedByOwner == this.verifiedByOwner);
}

class PaymentsCompanion extends UpdateCompanion<Payment> {
  final Value<String> id;
  final Value<String> method;
  final Value<int> received;
  final Value<int> applied;
  final Value<int> changeGiven;
  final Value<String?> reference;
  final Value<int> verifiedByOwner;
  final Value<int> rowid;
  const PaymentsCompanion({
    this.id = const Value.absent(),
    this.method = const Value.absent(),
    this.received = const Value.absent(),
    this.applied = const Value.absent(),
    this.changeGiven = const Value.absent(),
    this.reference = const Value.absent(),
    this.verifiedByOwner = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentsCompanion.insert({
    required String id,
    required String method,
    required int received,
    required int applied,
    required int changeGiven,
    this.reference = const Value.absent(),
    this.verifiedByOwner = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       method = Value(method),
       received = Value(received),
       applied = Value(applied),
       changeGiven = Value(changeGiven);
  static Insertable<Payment> custom({
    Expression<String>? id,
    Expression<String>? method,
    Expression<int>? received,
    Expression<int>? applied,
    Expression<int>? changeGiven,
    Expression<String>? reference,
    Expression<int>? verifiedByOwner,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (method != null) 'method': method,
      if (received != null) 'received': received,
      if (applied != null) 'applied': applied,
      if (changeGiven != null) 'change_given': changeGiven,
      if (reference != null) 'reference': reference,
      if (verifiedByOwner != null) 'verified_by_owner': verifiedByOwner,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentsCompanion copyWith({
    Value<String>? id,
    Value<String>? method,
    Value<int>? received,
    Value<int>? applied,
    Value<int>? changeGiven,
    Value<String?>? reference,
    Value<int>? verifiedByOwner,
    Value<int>? rowid,
  }) {
    return PaymentsCompanion(
      id: id ?? this.id,
      method: method ?? this.method,
      received: received ?? this.received,
      applied: applied ?? this.applied,
      changeGiven: changeGiven ?? this.changeGiven,
      reference: reference ?? this.reference,
      verifiedByOwner: verifiedByOwner ?? this.verifiedByOwner,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (received.present) {
      map['received'] = Variable<int>(received.value);
    }
    if (applied.present) {
      map['applied'] = Variable<int>(applied.value);
    }
    if (changeGiven.present) {
      map['change_given'] = Variable<int>(changeGiven.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (verifiedByOwner.present) {
      map['verified_by_owner'] = Variable<int>(verifiedByOwner.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsCompanion(')
          ..write('id: $id, ')
          ..write('method: $method, ')
          ..write('received: $received, ')
          ..write('applied: $applied, ')
          ..write('changeGiven: $changeGiven, ')
          ..write('reference: $reference, ')
          ..write('verifiedByOwner: $verifiedByOwner, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class StockMoves extends Table with TableInfo<StockMoves, StockMove> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  StockMoves(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES operations(id)',
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES products(id)',
  );
  static const VerificationMeta _saleLineIdMeta = const VerificationMeta(
    'saleLineId',
  );
  late final GeneratedColumn<String> saleLineId = GeneratedColumn<String>(
    'sale_line_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'UNIQUE',
  );
  static const VerificationMeta _piecesDeltaMeta = const VerificationMeta(
    'piecesDelta',
  );
  late final GeneratedColumn<int> piecesDelta = GeneratedColumn<int>(
    'pieces_delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _valueDeltaMeta = const VerificationMeta(
    'valueDelta',
  );
  late final GeneratedColumn<int> valueDelta = GeneratedColumn<int>(
    'value_delta',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    operationId,
    productId,
    saleLineId,
    piecesDelta,
    valueDelta,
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('sale_line_id')) {
      context.handle(
        _saleLineIdMeta,
        saleLineId.isAcceptableOrUnknown(
          data['sale_line_id']!,
          _saleLineIdMeta,
        ),
      );
    }
    if (data.containsKey('pieces_delta')) {
      context.handle(
        _piecesDeltaMeta,
        piecesDelta.isAcceptableOrUnknown(
          data['pieces_delta']!,
          _piecesDeltaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_piecesDeltaMeta);
    }
    if (data.containsKey('value_delta')) {
      context.handle(
        _valueDeltaMeta,
        valueDelta.isAcceptableOrUnknown(data['value_delta']!, _valueDeltaMeta),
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
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      saleLineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_line_id'],
      ),
      piecesDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pieces_delta'],
      )!,
      valueDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_delta'],
      ),
    );
  }

  @override
  StockMoves createAlias(String alias) {
    return StockMoves(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK ((sale_line_id IS NULL AND pieces_delta >= 0) OR (sale_line_id IS NOT NULL AND pieces_delta < 0))',
    'FOREIGN KEY (sale_line_id, operation_id, product_id) REFERENCES sale_lines(id, sale_id, product_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class StockMove extends DataClass implements Insertable<StockMove> {
  final String id;
  final String operationId;
  final String productId;
  final String? saleLineId;
  final int piecesDelta;
  final int? valueDelta;
  const StockMove({
    required this.id,
    required this.operationId,
    required this.productId,
    this.saleLineId,
    required this.piecesDelta,
    this.valueDelta,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['operation_id'] = Variable<String>(operationId);
    map['product_id'] = Variable<String>(productId);
    if (!nullToAbsent || saleLineId != null) {
      map['sale_line_id'] = Variable<String>(saleLineId);
    }
    map['pieces_delta'] = Variable<int>(piecesDelta);
    if (!nullToAbsent || valueDelta != null) {
      map['value_delta'] = Variable<int>(valueDelta);
    }
    return map;
  }

  StockMovesCompanion toCompanion(bool nullToAbsent) {
    return StockMovesCompanion(
      id: Value(id),
      operationId: Value(operationId),
      productId: Value(productId),
      saleLineId: saleLineId == null && nullToAbsent
          ? const Value.absent()
          : Value(saleLineId),
      piecesDelta: Value(piecesDelta),
      valueDelta: valueDelta == null && nullToAbsent
          ? const Value.absent()
          : Value(valueDelta),
    );
  }

  factory StockMove.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMove(
      id: serializer.fromJson<String>(json['id']),
      operationId: serializer.fromJson<String>(json['operation_id']),
      productId: serializer.fromJson<String>(json['product_id']),
      saleLineId: serializer.fromJson<String?>(json['sale_line_id']),
      piecesDelta: serializer.fromJson<int>(json['pieces_delta']),
      valueDelta: serializer.fromJson<int?>(json['value_delta']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'operation_id': serializer.toJson<String>(operationId),
      'product_id': serializer.toJson<String>(productId),
      'sale_line_id': serializer.toJson<String?>(saleLineId),
      'pieces_delta': serializer.toJson<int>(piecesDelta),
      'value_delta': serializer.toJson<int?>(valueDelta),
    };
  }

  StockMove copyWith({
    String? id,
    String? operationId,
    String? productId,
    Value<String?> saleLineId = const Value.absent(),
    int? piecesDelta,
    Value<int?> valueDelta = const Value.absent(),
  }) => StockMove(
    id: id ?? this.id,
    operationId: operationId ?? this.operationId,
    productId: productId ?? this.productId,
    saleLineId: saleLineId.present ? saleLineId.value : this.saleLineId,
    piecesDelta: piecesDelta ?? this.piecesDelta,
    valueDelta: valueDelta.present ? valueDelta.value : this.valueDelta,
  );
  StockMove copyWithCompanion(StockMovesCompanion data) {
    return StockMove(
      id: data.id.present ? data.id.value : this.id,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      productId: data.productId.present ? data.productId.value : this.productId,
      saleLineId: data.saleLineId.present
          ? data.saleLineId.value
          : this.saleLineId,
      piecesDelta: data.piecesDelta.present
          ? data.piecesDelta.value
          : this.piecesDelta,
      valueDelta: data.valueDelta.present
          ? data.valueDelta.value
          : this.valueDelta,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMove(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('productId: $productId, ')
          ..write('saleLineId: $saleLineId, ')
          ..write('piecesDelta: $piecesDelta, ')
          ..write('valueDelta: $valueDelta')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    operationId,
    productId,
    saleLineId,
    piecesDelta,
    valueDelta,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMove &&
          other.id == this.id &&
          other.operationId == this.operationId &&
          other.productId == this.productId &&
          other.saleLineId == this.saleLineId &&
          other.piecesDelta == this.piecesDelta &&
          other.valueDelta == this.valueDelta);
}

class StockMovesCompanion extends UpdateCompanion<StockMove> {
  final Value<String> id;
  final Value<String> operationId;
  final Value<String> productId;
  final Value<String?> saleLineId;
  final Value<int> piecesDelta;
  final Value<int?> valueDelta;
  final Value<int> rowid;
  const StockMovesCompanion({
    this.id = const Value.absent(),
    this.operationId = const Value.absent(),
    this.productId = const Value.absent(),
    this.saleLineId = const Value.absent(),
    this.piecesDelta = const Value.absent(),
    this.valueDelta = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockMovesCompanion.insert({
    required String id,
    required String operationId,
    required String productId,
    this.saleLineId = const Value.absent(),
    required int piecesDelta,
    this.valueDelta = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       operationId = Value(operationId),
       productId = Value(productId),
       piecesDelta = Value(piecesDelta);
  static Insertable<StockMove> custom({
    Expression<String>? id,
    Expression<String>? operationId,
    Expression<String>? productId,
    Expression<String>? saleLineId,
    Expression<int>? piecesDelta,
    Expression<int>? valueDelta,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operationId != null) 'operation_id': operationId,
      if (productId != null) 'product_id': productId,
      if (saleLineId != null) 'sale_line_id': saleLineId,
      if (piecesDelta != null) 'pieces_delta': piecesDelta,
      if (valueDelta != null) 'value_delta': valueDelta,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockMovesCompanion copyWith({
    Value<String>? id,
    Value<String>? operationId,
    Value<String>? productId,
    Value<String?>? saleLineId,
    Value<int>? piecesDelta,
    Value<int?>? valueDelta,
    Value<int>? rowid,
  }) {
    return StockMovesCompanion(
      id: id ?? this.id,
      operationId: operationId ?? this.operationId,
      productId: productId ?? this.productId,
      saleLineId: saleLineId ?? this.saleLineId,
      piecesDelta: piecesDelta ?? this.piecesDelta,
      valueDelta: valueDelta ?? this.valueDelta,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (saleLineId.present) {
      map['sale_line_id'] = Variable<String>(saleLineId.value);
    }
    if (piecesDelta.present) {
      map['pieces_delta'] = Variable<int>(piecesDelta.value);
    }
    if (valueDelta.present) {
      map['value_delta'] = Variable<int>(valueDelta.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockMovesCompanion(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('productId: $productId, ')
          ..write('saleLineId: $saleLineId, ')
          ..write('piecesDelta: $piecesDelta, ')
          ..write('valueDelta: $valueDelta, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$StoreDatabase extends GeneratedDatabase {
  _$StoreDatabase(QueryExecutor e) : super(e);
  $StoreDatabaseManager get managers => $StoreDatabaseManager(this);
  late final Stores stores = Stores(this);
  late final Operations operations = Operations(this);
  late final Index byDate = Index(
    'by_date',
    'CREATE INDEX by_date ON operations (business_date, seq)',
  );
  late final Products products = Products(this);
  late final Units units = Units(this);
  late final Index basePiece = Index(
    'base_piece',
    'CREATE UNIQUE INDEX base_piece ON units (product_id) WHERE pieces_per_unit = 1',
  );
  late final Index unitBarcode = Index(
    'unit_barcode',
    'CREATE UNIQUE INDEX unit_barcode ON units (barcode) WHERE barcode IS NOT NULL',
  );
  late final Sales sales = Sales(this);
  late final SaleLines saleLines = SaleLines(this);
  late final Index soldUnit = Index(
    'sold_unit',
    'CREATE INDEX sold_unit ON sale_lines (unit_id)',
  );
  late final CostParts costParts = CostParts(this);
  late final Payments payments = Payments(this);
  late final StockMoves stockMoves = StockMoves(this);
  late final Index stockHistory = Index(
    'stock_history',
    'CREATE INDEX stock_history ON stock_moves (product_id, operation_id)',
  );
  Selectable<CatalogRowsResult> catalogRows() {
    return customSelect(
      'SELECT u.id, u.product_id, p.name, u.price, p.tracked, u.label, u.pieces_per_unit, p.category, p.favorite, p.image_key, p.low_stock_threshold, u.barcode, (SELECT SUM(m.pieces_delta) FROM stock_moves AS m WHERE m.product_id = p.id) AS available FROM units AS u JOIN products AS p ON u.product_id = p.id ORDER BY p.favorite DESC, p.name',
      variables: [],
      readsFrom: {this.units, this.products, this.stockMoves},
    ).map(
      (QueryRow row) => CatalogRowsResult(
        id: row.read<String>('id'),
        productId: row.read<String>('product_id'),
        name: row.read<String>('name'),
        price: row.read<int>('price'),
        tracked: row.read<int>('tracked'),
        label: row.read<String>('label'),
        piecesPerUnit: row.read<int>('pieces_per_unit'),
        category: row.readNullable<String>('category'),
        favorite: row.read<int>('favorite'),
        imageKey: row.readNullable<String>('image_key'),
        lowStockThreshold: row.readNullable<int>('low_stock_threshold'),
        barcode: row.readNullable<String>('barcode'),
        available: row.readNullable<int>('available'),
      ),
    );
  }

  Selectable<LatestReceiptResult> latestReceipt() {
    return customSelect(
      'SELECT o.id, o.seq, s.total, p.received, p.change_given FROM operations AS o JOIN sales AS s ON s.id = o.id JOIN payments AS p ON p.id = o.id ORDER BY o.seq DESC LIMIT 1',
      variables: [],
      readsFrom: {this.operations, this.sales, this.payments},
    ).map(
      (QueryRow row) => LatestReceiptResult(
        id: row.read<String>('id'),
        seq: row.read<int>('seq'),
        total: row.read<int>('total'),
        received: row.read<int>('received'),
        changeGiven: row.read<int>('change_given'),
      ),
    );
  }

  Selectable<DailySalesSummaryResult> dailySalesSummary(String businessDate) {
    return customSelect(
      'SELECT COUNT(s.id) AS sale_count, COALESCE(SUM(s.total), 0) AS sales_total, COALESCE(SUM(CASE WHEN p.method = \'cash\' THEN p.applied ELSE 0 END), 0) AS cash_applied, COALESCE(SUM(CASE WHEN p.method = \'gcash\' THEN p.applied ELSE 0 END), 0) AS gcash_total, COALESCE(SUM(CASE WHEN p.method = \'maya\' THEN p.applied ELSE 0 END), 0) AS maya_total FROM operations AS o JOIN sales AS s ON s.id = o.id LEFT JOIN payments AS p ON p.id = o.id WHERE o.kind = \'sale\' AND o.business_date = ?1',
      variables: [Variable<String>(businessDate)],
      readsFrom: {this.sales, this.payments, this.operations},
    ).map(
      (QueryRow row) => DailySalesSummaryResult(
        saleCount: row.read<int>('sale_count'),
        salesTotal: row.read<int>('sales_total'),
        cashApplied: row.read<int>('cash_applied'),
        gcashTotal: row.read<int>('gcash_total'),
        mayaTotal: row.read<int>('maya_total'),
      ),
    );
  }

  Selectable<DailyCostSummaryResult> dailyCostSummary(String businessDate) {
    return customSelect(
      'SELECT COALESCE(SUM(CASE WHEN c.status = \'known\' THEN c.revenue - c.cost_total ELSE 0 END), 0) AS known_profit, COALESCE(SUM(CASE WHEN c.status != \'known\' THEN c.revenue ELSE 0 END), 0) AS unknown_cost_sales FROM operations AS o JOIN sale_lines AS l ON l.sale_id = o.id JOIN cost_parts AS c ON c.line_id = l.id WHERE o.kind = \'sale\' AND o.business_date = ?1',
      variables: [Variable<String>(businessDate)],
      readsFrom: {this.costParts, this.operations, this.saleLines},
    ).map(
      (QueryRow row) => DailyCostSummaryResult(
        knownProfit: row.read<int>('known_profit'),
        unknownCostSales: row.read<int>('unknown_cost_sales'),
      ),
    );
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    stores,
    operations,
    byDate,
    products,
    units,
    basePiece,
    unitBarcode,
    sales,
    saleLines,
    soldUnit,
    costParts,
    payments,
    stockMoves,
    stockHistory,
  ];
}

typedef $StoresCreateCompanionBuilder = StoresCompanion Function({
  required String id,
  required int singleton,
  required String timeZone,
  Value<int> rowid,
});
typedef $StoresUpdateCompanionBuilder = StoresCompanion Function({
  Value<String> id,
  Value<int> singleton,
  Value<String> timeZone,
  Value<int> rowid,
});

final class $StoresReferences
    extends BaseReferences<_$StoreDatabase, Stores, Store> {
  $StoresReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Operations, List<Operation>> _operationsRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.operations,
    aliasName: 'stores__id__operations__store_id',
  );

  $OperationsProcessedTableManager get operationsRefs {
    final manager = $OperationsTableManager(
      $_db,
      $_db.operations,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_operationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $StoresFilterComposer extends Composer<_$StoreDatabase, Stores> {
  $StoresFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> operationsRefs(
    Expression<bool> Function($OperationsFilterComposer f) f,
  ) {
    final $OperationsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OperationsFilterComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $StoresOrderingComposer extends Composer<_$StoreDatabase, Stores> {
  $StoresOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $StoresAnnotationComposer extends Composer<_$StoreDatabase, Stores> {
  $StoresAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get singleton =>
      $composableBuilder(column: $table.singleton, builder: (column) => column);

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  Expression<T> operationsRefs<T extends Object>(
    Expression<T> Function($OperationsAnnotationComposer a) f,
  ) {
    final $OperationsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OperationsAnnotationComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $StoresTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          Stores,
          Store,
          $StoresFilterComposer,
          $StoresOrderingComposer,
          $StoresAnnotationComposer,
          $StoresCreateCompanionBuilder,
          $StoresUpdateCompanionBuilder,
          (Store, $StoresReferences),
          Store,
          PrefetchHooks Function({bool operationsRefs})
        > {
  $StoresTableManager(_$StoreDatabase db, Stores table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $StoresFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $StoresOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $StoresAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> singleton = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoresCompanion(
                id: id,
                singleton: singleton,
                timeZone: timeZone,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int singleton,
                required String timeZone,
                Value<int> rowid = const Value.absent(),
              }) => StoresCompanion.insert(
                id: id,
                singleton: singleton,
                timeZone: timeZone,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Stores, Store>(table),
                  $StoresReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({operationsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (operationsRefs) db.operations],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (operationsRefs)
                    await $_getPrefetchedDataByColumns<
                      Store,
                      Stores,
                      Operation,
                      Operations
                    >(
                      currentTable: table,
                      referencedTable: $StoresReferences._operationsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $StoresReferences(db, table, p0).operationsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'store_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $StoresProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      Stores,
      Store,
      $StoresFilterComposer,
      $StoresOrderingComposer,
      $StoresAnnotationComposer,
      $StoresCreateCompanionBuilder,
      $StoresUpdateCompanionBuilder,
      (Store, $StoresReferences),
      Store,
      PrefetchHooks Function({bool operationsRefs})
    >;
typedef $OperationsCreateCompanionBuilder = OperationsCompanion Function({
  required String id,
  required String storeId,
  required int seq,
  required String kind,
  required int recordedAt,
  required String businessDate,
  required String requestDigest,
  Value<int> rowid,
});
typedef $OperationsUpdateCompanionBuilder = OperationsCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<int> seq,
  Value<String> kind,
  Value<int> recordedAt,
  Value<String> businessDate,
  Value<String> requestDigest,
  Value<int> rowid,
});

final class $OperationsReferences
    extends BaseReferences<_$StoreDatabase, Operations, Operation> {
  $OperationsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Stores _storeIdTable(_$StoreDatabase db) =>
      db.stores.createAlias('operations__store_id__stores__id');

  $StoresProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $StoresTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<Sales, List<Sale>> _salesRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sales,
    aliasName: 'operations__id__sales__id',
  );

  $SalesProcessedTableManager get salesRefs {
    final manager = $SalesTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.id.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_salesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<StockMoves, List<StockMove>> _stockMovesRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.stockMoves,
    aliasName: 'operations__id__stock_moves__operation_id',
  );

  $StockMovesProcessedTableManager get stockMovesRefs {
    final manager = $StockMovesTableManager(
      $_db,
      $_db.stockMoves,
    ).filter((f) => f.operationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $OperationsFilterComposer extends Composer<_$StoreDatabase, Operations> {
  $OperationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestDigest => $composableBuilder(
    column: $table.requestDigest,
    builder: (column) => ColumnFilters(column),
  );

  $StoresFilterComposer get storeId {
    final $StoresFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StoresFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> salesRefs(
    Expression<bool> Function($SalesFilterComposer f) f,
  ) {
    final $SalesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SalesFilterComposer(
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

  Expression<bool> stockMovesRefs(
    Expression<bool> Function($StockMovesFilterComposer f) f,
  ) {
    final $StockMovesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StockMovesFilterComposer(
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

class $OperationsOrderingComposer
    extends Composer<_$StoreDatabase, Operations> {
  $OperationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestDigest => $composableBuilder(
    column: $table.requestDigest,
    builder: (column) => ColumnOrderings(column),
  );

  $StoresOrderingComposer get storeId {
    final $StoresOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StoresOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OperationsAnnotationComposer
    extends Composer<_$StoreDatabase, Operations> {
  $OperationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get requestDigest => $composableBuilder(
    column: $table.requestDigest,
    builder: (column) => column,
  );

  $StoresAnnotationComposer get storeId {
    final $StoresAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StoresAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> salesRefs<T extends Object>(
    Expression<T> Function($SalesAnnotationComposer a) f,
  ) {
    final $SalesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SalesAnnotationComposer(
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

  Expression<T> stockMovesRefs<T extends Object>(
    Expression<T> Function($StockMovesAnnotationComposer a) f,
  ) {
    final $StockMovesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StockMovesAnnotationComposer(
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

class $OperationsTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          Operations,
          Operation,
          $OperationsFilterComposer,
          $OperationsOrderingComposer,
          $OperationsAnnotationComposer,
          $OperationsCreateCompanionBuilder,
          $OperationsUpdateCompanionBuilder,
          (Operation, $OperationsReferences),
          Operation,
          PrefetchHooks Function({
            bool storeId,
            bool salesRefs,
            bool stockMovesRefs,
          })
        > {
  $OperationsTableManager(_$StoreDatabase db, Operations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OperationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OperationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OperationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> recordedAt = const Value.absent(),
                Value<String> businessDate = const Value.absent(),
                Value<String> requestDigest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OperationsCompanion(
                id: id,
                storeId: storeId,
                seq: seq,
                kind: kind,
                recordedAt: recordedAt,
                businessDate: businessDate,
                requestDigest: requestDigest,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required int seq,
                required String kind,
                required int recordedAt,
                required String businessDate,
                required String requestDigest,
                Value<int> rowid = const Value.absent(),
              }) => OperationsCompanion.insert(
                id: id,
                storeId: storeId,
                seq: seq,
                kind: kind,
                recordedAt: recordedAt,
                businessDate: businessDate,
                requestDigest: requestDigest,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Operations, Operation>(table),
                  $OperationsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({storeId = false, salesRefs = false, stockMovesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (salesRefs) db.sales,
                    if (stockMovesRefs) db.stockMoves,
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
                        if (storeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.storeId,
                            referencedTable: $OperationsReferences
                                ._storeIdTable(db),
                            referencedColumn: $OperationsReferences
                                ._storeIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (salesRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          Sale,
                          Sales
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._salesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OperationsReferences(db, table, p0).salesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'id',
                          typedResults: items,
                        ),
                      if (stockMovesRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          StockMove,
                          StockMoves
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._stockMovesRefsTable(db),
                          managerFromTypedResult: (p0) => $OperationsReferences(
                            db,
                            table,
                            p0,
                          ).stockMovesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'operation_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $OperationsProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      Operations,
      Operation,
      $OperationsFilterComposer,
      $OperationsOrderingComposer,
      $OperationsAnnotationComposer,
      $OperationsCreateCompanionBuilder,
      $OperationsUpdateCompanionBuilder,
      (Operation, $OperationsReferences),
      Operation,
      PrefetchHooks Function({
        bool storeId,
        bool salesRefs,
        bool stockMovesRefs,
      })
    >;
typedef $ProductsCreateCompanionBuilder = ProductsCompanion Function({
  required String id,
  required String name,
  required int tracked,
  Value<String?> category,
  Value<int> favorite,
  Value<String?> imageKey,
  Value<int?> lowStockThreshold,
  Value<int> rowid,
});
typedef $ProductsUpdateCompanionBuilder = ProductsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> tracked,
  Value<String?> category,
  Value<int> favorite,
  Value<String?> imageKey,
  Value<int?> lowStockThreshold,
  Value<int> rowid,
});

final class $ProductsReferences
    extends BaseReferences<_$StoreDatabase, Products, Product> {
  $ProductsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Units, List<Unit>> _unitsRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.units,
    aliasName: 'products__id__units__product_id',
  );

  $UnitsProcessedTableManager get unitsRefs {
    final manager = $UnitsTableManager(
      $_db,
      $_db.units,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_unitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<StockMoves, List<StockMove>> _stockMovesRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.stockMoves,
    aliasName: 'products__id__stock_moves__product_id',
  );

  $StockMovesProcessedTableManager get stockMovesRefs {
    final manager = $StockMovesTableManager(
      $_db,
      $_db.stockMoves,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $ProductsFilterComposer extends Composer<_$StoreDatabase, Products> {
  $ProductsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tracked => $composableBuilder(
    column: $table.tracked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageKey => $composableBuilder(
    column: $table.imageKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> unitsRefs(
    Expression<bool> Function($UnitsFilterComposer f) f,
  ) {
    final $UnitsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.units,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UnitsFilterComposer(
            $db: $db,
            $table: $db.units,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovesRefs(
    Expression<bool> Function($StockMovesFilterComposer f) f,
  ) {
    final $StockMovesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StockMovesFilterComposer(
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

class $ProductsOrderingComposer extends Composer<_$StoreDatabase, Products> {
  $ProductsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tracked => $composableBuilder(
    column: $table.tracked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageKey => $composableBuilder(
    column: $table.imageKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ProductsAnnotationComposer extends Composer<_$StoreDatabase, Products> {
  $ProductsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get tracked =>
      $composableBuilder(column: $table.tracked, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<String> get imageKey =>
      $composableBuilder(column: $table.imageKey, builder: (column) => column);

  GeneratedColumn<int> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => column,
  );

  Expression<T> unitsRefs<T extends Object>(
    Expression<T> Function($UnitsAnnotationComposer a) f,
  ) {
    final $UnitsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.units,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UnitsAnnotationComposer(
            $db: $db,
            $table: $db.units,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockMovesRefs<T extends Object>(
    Expression<T> Function($StockMovesAnnotationComposer a) f,
  ) {
    final $StockMovesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StockMovesAnnotationComposer(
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

class $ProductsTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          Products,
          Product,
          $ProductsFilterComposer,
          $ProductsOrderingComposer,
          $ProductsAnnotationComposer,
          $ProductsCreateCompanionBuilder,
          $ProductsUpdateCompanionBuilder,
          (Product, $ProductsReferences),
          Product,
          PrefetchHooks Function({bool unitsRefs, bool stockMovesRefs})
        > {
  $ProductsTableManager(_$StoreDatabase db, Products table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ProductsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ProductsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ProductsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> tracked = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<int> favorite = const Value.absent(),
                Value<String?> imageKey = const Value.absent(),
                Value<int?> lowStockThreshold = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                name: name,
                tracked: tracked,
                category: category,
                favorite: favorite,
                imageKey: imageKey,
                lowStockThreshold: lowStockThreshold,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int tracked,
                Value<String?> category = const Value.absent(),
                Value<int> favorite = const Value.absent(),
                Value<String?> imageKey = const Value.absent(),
                Value<int?> lowStockThreshold = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                name: name,
                tracked: tracked,
                category: category,
                favorite: favorite,
                imageKey: imageKey,
                lowStockThreshold: lowStockThreshold,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Products, Product>(table),
                  $ProductsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({unitsRefs = false, stockMovesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (unitsRefs) db.units,
                if (stockMovesRefs) db.stockMoves,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (unitsRefs)
                    await $_getPrefetchedDataByColumns<
                      Product,
                      Products,
                      Unit,
                      Units
                    >(
                      currentTable: table,
                      referencedTable: $ProductsReferences._unitsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $ProductsReferences(db, table, p0).unitsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'product_id',
                      typedResults: items,
                    ),
                  if (stockMovesRefs)
                    await $_getPrefetchedDataByColumns<
                      Product,
                      Products,
                      StockMove,
                      StockMoves
                    >(
                      currentTable: table,
                      referencedTable: $ProductsReferences._stockMovesRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $ProductsReferences(db, table, p0).stockMovesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'product_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $ProductsProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      Products,
      Product,
      $ProductsFilterComposer,
      $ProductsOrderingComposer,
      $ProductsAnnotationComposer,
      $ProductsCreateCompanionBuilder,
      $ProductsUpdateCompanionBuilder,
      (Product, $ProductsReferences),
      Product,
      PrefetchHooks Function({bool unitsRefs, bool stockMovesRefs})
    >;
typedef $UnitsCreateCompanionBuilder = UnitsCompanion Function({
  required String id,
  required String productId,
  required String label,
  required int piecesPerUnit,
  required int price,
  Value<String?> barcode,
  Value<int> rowid,
});
typedef $UnitsUpdateCompanionBuilder = UnitsCompanion Function({
  Value<String> id,
  Value<String> productId,
  Value<String> label,
  Value<int> piecesPerUnit,
  Value<int> price,
  Value<String?> barcode,
  Value<int> rowid,
});

final class $UnitsReferences
    extends BaseReferences<_$StoreDatabase, Units, Unit> {
  $UnitsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Products _productIdTable(_$StoreDatabase db) =>
      db.products.createAlias('units__product_id__products__id');

  $ProductsProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $ProductsTableManager(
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

class $UnitsFilterComposer extends Composer<_$StoreDatabase, Units> {
  $UnitsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get piecesPerUnit => $composableBuilder(
    column: $table.piecesPerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  $ProductsFilterComposer get productId {
    final $ProductsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsFilterComposer(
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

class $UnitsOrderingComposer extends Composer<_$StoreDatabase, Units> {
  $UnitsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get piecesPerUnit => $composableBuilder(
    column: $table.piecesPerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  $ProductsOrderingComposer get productId {
    final $ProductsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsOrderingComposer(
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

class $UnitsAnnotationComposer extends Composer<_$StoreDatabase, Units> {
  $UnitsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get piecesPerUnit => $composableBuilder(
    column: $table.piecesPerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  $ProductsAnnotationComposer get productId {
    final $ProductsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsAnnotationComposer(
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

class $UnitsTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          Units,
          Unit,
          $UnitsFilterComposer,
          $UnitsOrderingComposer,
          $UnitsAnnotationComposer,
          $UnitsCreateCompanionBuilder,
          $UnitsUpdateCompanionBuilder,
          (Unit, $UnitsReferences),
          Unit,
          PrefetchHooks Function({bool productId})
        > {
  $UnitsTableManager(_$StoreDatabase db, Units table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $UnitsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $UnitsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $UnitsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> piecesPerUnit = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitsCompanion(
                id: id,
                productId: productId,
                label: label,
                piecesPerUnit: piecesPerUnit,
                price: price,
                barcode: barcode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productId,
                required String label,
                required int piecesPerUnit,
                required int price,
                Value<String?> barcode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitsCompanion.insert(
                id: id,
                productId: productId,
                label: label,
                piecesPerUnit: piecesPerUnit,
                price: price,
                barcode: barcode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Units, Unit>(table),
                  $UnitsReferences(db, table, e),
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
                        referencedTable: $UnitsReferences._productIdTable(db),
                        referencedColumn: $UnitsReferences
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

typedef $UnitsProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      Units,
      Unit,
      $UnitsFilterComposer,
      $UnitsOrderingComposer,
      $UnitsAnnotationComposer,
      $UnitsCreateCompanionBuilder,
      $UnitsUpdateCompanionBuilder,
      (Unit, $UnitsReferences),
      Unit,
      PrefetchHooks Function({bool productId})
    >;
typedef $SalesCreateCompanionBuilder = SalesCompanion Function({
  required String id,
  required int total,
  Value<int> rowid,
});
typedef $SalesUpdateCompanionBuilder = SalesCompanion Function({
  Value<String> id,
  Value<int> total,
  Value<int> rowid,
});

final class $SalesReferences
    extends BaseReferences<_$StoreDatabase, Sales, Sale> {
  $SalesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _idTable(_$StoreDatabase db) =>
      db.operations.createAlias('sales__id__operations__id');

  $OperationsProcessedTableManager get id {
    final $_column = $_itemColumn<String>('id')!;

    final manager = $OperationsTableManager(
      $_db,
      $_db.operations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_idTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $SalesFilterComposer extends Composer<_$StoreDatabase, Sales> {
  $SalesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  $OperationsFilterComposer get id {
    final $OperationsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OperationsFilterComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SalesOrderingComposer extends Composer<_$StoreDatabase, Sales> {
  $SalesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  $OperationsOrderingComposer get id {
    final $OperationsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OperationsOrderingComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SalesAnnotationComposer extends Composer<_$StoreDatabase, Sales> {
  $SalesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  $OperationsAnnotationComposer get id {
    final $OperationsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OperationsAnnotationComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SalesTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          Sales,
          Sale,
          $SalesFilterComposer,
          $SalesOrderingComposer,
          $SalesAnnotationComposer,
          $SalesCreateCompanionBuilder,
          $SalesUpdateCompanionBuilder,
          (Sale, $SalesReferences),
          Sale,
          PrefetchHooks Function({bool id})
        > {
  $SalesTableManager(_$StoreDatabase db, Sales table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SalesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SalesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SalesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> total = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SalesCompanion(id: id, total: total, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required int total,
            Value<int> rowid = const Value.absent(),
          }) => SalesCompanion.insert(id: id, total: total, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Sales, Sale>(table),
                  $SalesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({id = false}) {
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
                    if (id) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.id,
                        referencedTable: $SalesReferences._idTable(db),
                        referencedColumn: $SalesReferences._idTable(db).id,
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

typedef $SalesProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      Sales,
      Sale,
      $SalesFilterComposer,
      $SalesOrderingComposer,
      $SalesAnnotationComposer,
      $SalesCreateCompanionBuilder,
      $SalesUpdateCompanionBuilder,
      (Sale, $SalesReferences),
      Sale,
      PrefetchHooks Function({bool id})
    >;
typedef $SaleLinesCreateCompanionBuilder = SaleLinesCompanion Function({
  required String id,
  required String saleId,
  required int position,
  Value<String?> unitId,
  Value<String?> productId,
  required String nameSnapshot,
  required String unitLabel,
  required int factor,
  required int quantity,
  required int unitPrice,
  Value<int> rowid,
});
typedef $SaleLinesUpdateCompanionBuilder = SaleLinesCompanion Function({
  Value<String> id,
  Value<String> saleId,
  Value<int> position,
  Value<String?> unitId,
  Value<String?> productId,
  Value<String> nameSnapshot,
  Value<String> unitLabel,
  Value<int> factor,
  Value<int> quantity,
  Value<int> unitPrice,
  Value<int> rowid,
});

final class $SaleLinesReferences
    extends BaseReferences<_$StoreDatabase, SaleLines, SaleLine> {
  $SaleLinesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<CostParts, List<CostPart>> _costPartsRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.costParts,
    aliasName: 'sale_lines__id__cost_parts__line_id',
  );

  $CostPartsProcessedTableManager get costPartsRefs {
    final manager = $CostPartsTableManager(
      $_db,
      $_db.costParts,
    ).filter((f) => f.lineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_costPartsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $SaleLinesFilterComposer extends Composer<_$StoreDatabase, SaleLines> {
  $SaleLinesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitLabel => $composableBuilder(
    column: $table.unitLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get factor => $composableBuilder(
    column: $table.factor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> costPartsRefs(
    Expression<bool> Function($CostPartsFilterComposer f) f,
  ) {
    final $CostPartsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.costParts,
      getReferencedColumn: (t) => t.lineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostPartsFilterComposer(
            $db: $db,
            $table: $db.costParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $SaleLinesOrderingComposer extends Composer<_$StoreDatabase, SaleLines> {
  $SaleLinesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitLabel => $composableBuilder(
    column: $table.unitLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get factor => $composableBuilder(
    column: $table.factor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SaleLinesAnnotationComposer
    extends Composer<_$StoreDatabase, SaleLines> {
  $SaleLinesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitLabel =>
      $composableBuilder(column: $table.unitLabel, builder: (column) => column);

  GeneratedColumn<int> get factor =>
      $composableBuilder(column: $table.factor, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  Expression<T> costPartsRefs<T extends Object>(
    Expression<T> Function($CostPartsAnnotationComposer a) f,
  ) {
    final $CostPartsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.costParts,
      getReferencedColumn: (t) => t.lineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostPartsAnnotationComposer(
            $db: $db,
            $table: $db.costParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $SaleLinesTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          SaleLines,
          SaleLine,
          $SaleLinesFilterComposer,
          $SaleLinesOrderingComposer,
          $SaleLinesAnnotationComposer,
          $SaleLinesCreateCompanionBuilder,
          $SaleLinesUpdateCompanionBuilder,
          (SaleLine, $SaleLinesReferences),
          SaleLine,
          PrefetchHooks Function({bool costPartsRefs})
        > {
  $SaleLinesTableManager(_$StoreDatabase db, SaleLines table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SaleLinesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SaleLinesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SaleLinesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> saleId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> unitId = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String> nameSnapshot = const Value.absent(),
                Value<String> unitLabel = const Value.absent(),
                Value<int> factor = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<int> unitPrice = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SaleLinesCompanion(
                id: id,
                saleId: saleId,
                position: position,
                unitId: unitId,
                productId: productId,
                nameSnapshot: nameSnapshot,
                unitLabel: unitLabel,
                factor: factor,
                quantity: quantity,
                unitPrice: unitPrice,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String saleId,
                required int position,
                Value<String?> unitId = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                required String nameSnapshot,
                required String unitLabel,
                required int factor,
                required int quantity,
                required int unitPrice,
                Value<int> rowid = const Value.absent(),
              }) => SaleLinesCompanion.insert(
                id: id,
                saleId: saleId,
                position: position,
                unitId: unitId,
                productId: productId,
                nameSnapshot: nameSnapshot,
                unitLabel: unitLabel,
                factor: factor,
                quantity: quantity,
                unitPrice: unitPrice,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SaleLines, SaleLine>(table),
                  $SaleLinesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({costPartsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (costPartsRefs) db.costParts],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (costPartsRefs)
                    await $_getPrefetchedDataByColumns<
                      SaleLine,
                      SaleLines,
                      CostPart,
                      CostParts
                    >(
                      currentTable: table,
                      referencedTable: $SaleLinesReferences._costPartsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $SaleLinesReferences(db, table, p0).costPartsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'line_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $SaleLinesProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      SaleLines,
      SaleLine,
      $SaleLinesFilterComposer,
      $SaleLinesOrderingComposer,
      $SaleLinesAnnotationComposer,
      $SaleLinesCreateCompanionBuilder,
      $SaleLinesUpdateCompanionBuilder,
      (SaleLine, $SaleLinesReferences),
      SaleLine,
      PrefetchHooks Function({bool costPartsRefs})
    >;
typedef $CostPartsCreateCompanionBuilder = CostPartsCompanion Function({
  required String id,
  required String lineId,
  required int partNo,
  required int pieces,
  required int revenue,
  Value<int?> costTotal,
  required String status,
  Value<int> rowid,
});
typedef $CostPartsUpdateCompanionBuilder = CostPartsCompanion Function({
  Value<String> id,
  Value<String> lineId,
  Value<int> partNo,
  Value<int> pieces,
  Value<int> revenue,
  Value<int?> costTotal,
  Value<String> status,
  Value<int> rowid,
});

final class $CostPartsReferences
    extends BaseReferences<_$StoreDatabase, CostParts, CostPart> {
  $CostPartsReferences(super.$_db, super.$_table, super.$_typedResult);

  static SaleLines _lineIdTable(_$StoreDatabase db) =>
      db.saleLines.createAlias('cost_parts__line_id__sale_lines__id');

  $SaleLinesProcessedTableManager get lineId {
    final $_column = $_itemColumn<String>('line_id')!;

    final manager = $SaleLinesTableManager(
      $_db,
      $_db.saleLines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CostPartsFilterComposer extends Composer<_$StoreDatabase, CostParts> {
  $CostPartsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get partNo => $composableBuilder(
    column: $table.partNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pieces => $composableBuilder(
    column: $table.pieces,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revenue => $composableBuilder(
    column: $table.revenue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costTotal => $composableBuilder(
    column: $table.costTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  $SaleLinesFilterComposer get lineId {
    final $SaleLinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lineId,
      referencedTable: $db.saleLines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SaleLinesFilterComposer(
            $db: $db,
            $table: $db.saleLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CostPartsOrderingComposer extends Composer<_$StoreDatabase, CostParts> {
  $CostPartsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get partNo => $composableBuilder(
    column: $table.partNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pieces => $composableBuilder(
    column: $table.pieces,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revenue => $composableBuilder(
    column: $table.revenue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costTotal => $composableBuilder(
    column: $table.costTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  $SaleLinesOrderingComposer get lineId {
    final $SaleLinesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lineId,
      referencedTable: $db.saleLines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SaleLinesOrderingComposer(
            $db: $db,
            $table: $db.saleLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CostPartsAnnotationComposer
    extends Composer<_$StoreDatabase, CostParts> {
  $CostPartsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get partNo =>
      $composableBuilder(column: $table.partNo, builder: (column) => column);

  GeneratedColumn<int> get pieces =>
      $composableBuilder(column: $table.pieces, builder: (column) => column);

  GeneratedColumn<int> get revenue =>
      $composableBuilder(column: $table.revenue, builder: (column) => column);

  GeneratedColumn<int> get costTotal =>
      $composableBuilder(column: $table.costTotal, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  $SaleLinesAnnotationComposer get lineId {
    final $SaleLinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lineId,
      referencedTable: $db.saleLines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SaleLinesAnnotationComposer(
            $db: $db,
            $table: $db.saleLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CostPartsTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          CostParts,
          CostPart,
          $CostPartsFilterComposer,
          $CostPartsOrderingComposer,
          $CostPartsAnnotationComposer,
          $CostPartsCreateCompanionBuilder,
          $CostPartsUpdateCompanionBuilder,
          (CostPart, $CostPartsReferences),
          CostPart,
          PrefetchHooks Function({bool lineId})
        > {
  $CostPartsTableManager(_$StoreDatabase db, CostParts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CostPartsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CostPartsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CostPartsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> lineId = const Value.absent(),
                Value<int> partNo = const Value.absent(),
                Value<int> pieces = const Value.absent(),
                Value<int> revenue = const Value.absent(),
                Value<int?> costTotal = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CostPartsCompanion(
                id: id,
                lineId: lineId,
                partNo: partNo,
                pieces: pieces,
                revenue: revenue,
                costTotal: costTotal,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String lineId,
                required int partNo,
                required int pieces,
                required int revenue,
                Value<int?> costTotal = const Value.absent(),
                required String status,
                Value<int> rowid = const Value.absent(),
              }) => CostPartsCompanion.insert(
                id: id,
                lineId: lineId,
                partNo: partNo,
                pieces: pieces,
                revenue: revenue,
                costTotal: costTotal,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CostParts, CostPart>(table),
                  $CostPartsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lineId = false}) {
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
                    if (lineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lineId,
                        referencedTable: $CostPartsReferences._lineIdTable(db),
                        referencedColumn: $CostPartsReferences
                            ._lineIdTable(db)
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

typedef $CostPartsProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      CostParts,
      CostPart,
      $CostPartsFilterComposer,
      $CostPartsOrderingComposer,
      $CostPartsAnnotationComposer,
      $CostPartsCreateCompanionBuilder,
      $CostPartsUpdateCompanionBuilder,
      (CostPart, $CostPartsReferences),
      CostPart,
      PrefetchHooks Function({bool lineId})
    >;
typedef $PaymentsCreateCompanionBuilder = PaymentsCompanion Function({
  required String id,
  required String method,
  required int received,
  required int applied,
  required int changeGiven,
  Value<String?> reference,
  Value<int> verifiedByOwner,
  Value<int> rowid,
});
typedef $PaymentsUpdateCompanionBuilder = PaymentsCompanion Function({
  Value<String> id,
  Value<String> method,
  Value<int> received,
  Value<int> applied,
  Value<int> changeGiven,
  Value<String?> reference,
  Value<int> verifiedByOwner,
  Value<int> rowid,
});

class $PaymentsFilterComposer extends Composer<_$StoreDatabase, Payments> {
  $PaymentsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get received => $composableBuilder(
    column: $table.received,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get applied => $composableBuilder(
    column: $table.applied,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changeGiven => $composableBuilder(
    column: $table.changeGiven,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get verifiedByOwner => $composableBuilder(
    column: $table.verifiedByOwner,
    builder: (column) => ColumnFilters(column),
  );
}

class $PaymentsOrderingComposer extends Composer<_$StoreDatabase, Payments> {
  $PaymentsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get received => $composableBuilder(
    column: $table.received,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get applied => $composableBuilder(
    column: $table.applied,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changeGiven => $composableBuilder(
    column: $table.changeGiven,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get verifiedByOwner => $composableBuilder(
    column: $table.verifiedByOwner,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PaymentsAnnotationComposer extends Composer<_$StoreDatabase, Payments> {
  $PaymentsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<int> get received =>
      $composableBuilder(column: $table.received, builder: (column) => column);

  GeneratedColumn<int> get applied =>
      $composableBuilder(column: $table.applied, builder: (column) => column);

  GeneratedColumn<int> get changeGiven => $composableBuilder(
    column: $table.changeGiven,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<int> get verifiedByOwner => $composableBuilder(
    column: $table.verifiedByOwner,
    builder: (column) => column,
  );
}

class $PaymentsTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          Payments,
          Payment,
          $PaymentsFilterComposer,
          $PaymentsOrderingComposer,
          $PaymentsAnnotationComposer,
          $PaymentsCreateCompanionBuilder,
          $PaymentsUpdateCompanionBuilder,
          (Payment, BaseReferences<_$StoreDatabase, Payments, Payment>),
          Payment,
          PrefetchHooks Function()
        > {
  $PaymentsTableManager(_$StoreDatabase db, Payments table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PaymentsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PaymentsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PaymentsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<int> received = const Value.absent(),
                Value<int> applied = const Value.absent(),
                Value<int> changeGiven = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<int> verifiedByOwner = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentsCompanion(
                id: id,
                method: method,
                received: received,
                applied: applied,
                changeGiven: changeGiven,
                reference: reference,
                verifiedByOwner: verifiedByOwner,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String method,
                required int received,
                required int applied,
                required int changeGiven,
                Value<String?> reference = const Value.absent(),
                Value<int> verifiedByOwner = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentsCompanion.insert(
                id: id,
                method: method,
                received: received,
                applied: applied,
                changeGiven: changeGiven,
                reference: reference,
                verifiedByOwner: verifiedByOwner,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Payments, Payment>(table),
                  BaseReferences<_$StoreDatabase, Payments, Payment>(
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

typedef $PaymentsProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      Payments,
      Payment,
      $PaymentsFilterComposer,
      $PaymentsOrderingComposer,
      $PaymentsAnnotationComposer,
      $PaymentsCreateCompanionBuilder,
      $PaymentsUpdateCompanionBuilder,
      (Payment, BaseReferences<_$StoreDatabase, Payments, Payment>),
      Payment,
      PrefetchHooks Function()
    >;
typedef $StockMovesCreateCompanionBuilder = StockMovesCompanion Function({
  required String id,
  required String operationId,
  required String productId,
  Value<String?> saleLineId,
  required int piecesDelta,
  Value<int?> valueDelta,
  Value<int> rowid,
});
typedef $StockMovesUpdateCompanionBuilder = StockMovesCompanion Function({
  Value<String> id,
  Value<String> operationId,
  Value<String> productId,
  Value<String?> saleLineId,
  Value<int> piecesDelta,
  Value<int?> valueDelta,
  Value<int> rowid,
});

final class $StockMovesReferences
    extends BaseReferences<_$StoreDatabase, StockMoves, StockMove> {
  $StockMovesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _operationIdTable(_$StoreDatabase db) =>
      db.operations.createAlias('stock_moves__operation_id__operations__id');

  $OperationsProcessedTableManager get operationId {
    final $_column = $_itemColumn<String>('operation_id')!;

    final manager = $OperationsTableManager(
      $_db,
      $_db.operations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_operationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Products _productIdTable(_$StoreDatabase db) =>
      db.products.createAlias('stock_moves__product_id__products__id');

  $ProductsProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $ProductsTableManager(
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

class $StockMovesFilterComposer extends Composer<_$StoreDatabase, StockMoves> {
  $StockMovesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get saleLineId => $composableBuilder(
    column: $table.saleLineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get piecesDelta => $composableBuilder(
    column: $table.piecesDelta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueDelta => $composableBuilder(
    column: $table.valueDelta,
    builder: (column) => ColumnFilters(column),
  );

  $OperationsFilterComposer get operationId {
    final $OperationsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OperationsFilterComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProductsFilterComposer get productId {
    final $ProductsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsFilterComposer(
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

class $StockMovesOrderingComposer
    extends Composer<_$StoreDatabase, StockMoves> {
  $StockMovesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get saleLineId => $composableBuilder(
    column: $table.saleLineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get piecesDelta => $composableBuilder(
    column: $table.piecesDelta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueDelta => $composableBuilder(
    column: $table.valueDelta,
    builder: (column) => ColumnOrderings(column),
  );

  $OperationsOrderingComposer get operationId {
    final $OperationsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OperationsOrderingComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProductsOrderingComposer get productId {
    final $ProductsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsOrderingComposer(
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

class $StockMovesAnnotationComposer
    extends Composer<_$StoreDatabase, StockMoves> {
  $StockMovesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get saleLineId => $composableBuilder(
    column: $table.saleLineId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get piecesDelta => $composableBuilder(
    column: $table.piecesDelta,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valueDelta => $composableBuilder(
    column: $table.valueDelta,
    builder: (column) => column,
  );

  $OperationsAnnotationComposer get operationId {
    final $OperationsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.operations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OperationsAnnotationComposer(
            $db: $db,
            $table: $db.operations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProductsAnnotationComposer get productId {
    final $ProductsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsAnnotationComposer(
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

class $StockMovesTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          StockMoves,
          StockMove,
          $StockMovesFilterComposer,
          $StockMovesOrderingComposer,
          $StockMovesAnnotationComposer,
          $StockMovesCreateCompanionBuilder,
          $StockMovesUpdateCompanionBuilder,
          (StockMove, $StockMovesReferences),
          StockMove,
          PrefetchHooks Function({bool operationId, bool productId})
        > {
  $StockMovesTableManager(_$StoreDatabase db, StockMoves table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $StockMovesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $StockMovesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $StockMovesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String?> saleLineId = const Value.absent(),
                Value<int> piecesDelta = const Value.absent(),
                Value<int?> valueDelta = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovesCompanion(
                id: id,
                operationId: operationId,
                productId: productId,
                saleLineId: saleLineId,
                piecesDelta: piecesDelta,
                valueDelta: valueDelta,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String operationId,
                required String productId,
                Value<String?> saleLineId = const Value.absent(),
                required int piecesDelta,
                Value<int?> valueDelta = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovesCompanion.insert(
                id: id,
                operationId: operationId,
                productId: productId,
                saleLineId: saleLineId,
                piecesDelta: piecesDelta,
                valueDelta: valueDelta,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<StockMoves, StockMove>(table),
                  $StockMovesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({operationId = false, productId = false}) {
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
                    if (operationId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.operationId,
                        referencedTable: $StockMovesReferences
                            ._operationIdTable(db),
                        referencedColumn: $StockMovesReferences
                            ._operationIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (productId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productId,
                        referencedTable: $StockMovesReferences._productIdTable(
                          db,
                        ),
                        referencedColumn: $StockMovesReferences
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

typedef $StockMovesProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      StockMoves,
      StockMove,
      $StockMovesFilterComposer,
      $StockMovesOrderingComposer,
      $StockMovesAnnotationComposer,
      $StockMovesCreateCompanionBuilder,
      $StockMovesUpdateCompanionBuilder,
      (StockMove, $StockMovesReferences),
      StockMove,
      PrefetchHooks Function({bool operationId, bool productId})
    >;

class $StoreDatabaseManager {
  final _$StoreDatabase _db;
  $StoreDatabaseManager(this._db);
  $StoresTableManager get stores => $StoresTableManager(_db, _db.stores);
  $OperationsTableManager get operations =>
      $OperationsTableManager(_db, _db.operations);
  $ProductsTableManager get products =>
      $ProductsTableManager(_db, _db.products);
  $UnitsTableManager get units => $UnitsTableManager(_db, _db.units);
  $SalesTableManager get sales => $SalesTableManager(_db, _db.sales);
  $SaleLinesTableManager get saleLines =>
      $SaleLinesTableManager(_db, _db.saleLines);
  $CostPartsTableManager get costParts =>
      $CostPartsTableManager(_db, _db.costParts);
  $PaymentsTableManager get payments =>
      $PaymentsTableManager(_db, _db.payments);
  $StockMovesTableManager get stockMoves =>
      $StockMovesTableManager(_db, _db.stockMoves);
}

class CatalogRowsResult {
  final String id;
  final String productId;
  final String name;
  final int price;
  final int tracked;
  final String label;
  final int piecesPerUnit;
  final String? category;
  final int favorite;
  final String? imageKey;
  final int? lowStockThreshold;
  final String? barcode;
  final int? available;
  CatalogRowsResult({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.tracked,
    required this.label,
    required this.piecesPerUnit,
    this.category,
    required this.favorite,
    this.imageKey,
    this.lowStockThreshold,
    this.barcode,
    this.available,
  });
}

class LatestReceiptResult {
  final String id;
  final int seq;
  final int total;
  final int received;
  final int changeGiven;
  LatestReceiptResult({
    required this.id,
    required this.seq,
    required this.total,
    required this.received,
    required this.changeGiven,
  });
}

class DailySalesSummaryResult {
  final int saleCount;
  final int salesTotal;
  final int cashApplied;
  final int gcashTotal;
  final int mayaTotal;
  DailySalesSummaryResult({
    required this.saleCount,
    required this.salesTotal,
    required this.cashApplied,
    required this.gcashTotal,
    required this.mayaTotal,
  });
}

class DailyCostSummaryResult {
  final int knownProfit;
  final int unknownCostSales;
  DailyCostSummaryResult({
    required this.knownProfit,
    required this.unknownCostSales,
  });
}
