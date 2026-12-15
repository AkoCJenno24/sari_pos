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
    $customConstraints: 'NOT NULL CHECK (kind IN (\'opening\', \'sale\', \'purchase\', \'price_change\', \'stock_adjustment\', \'debt_opening\', \'debt_correction\', \'repayment\', \'repayment_reversal\', \'expense\', \'day_count\', \'owner_move\', \'sale_void\', \'sale_return\', \'refund_settlement\', \'cost_revision\', \'expense_correction\'))',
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
  static const VerificationMeta _reasonCodeMeta = const VerificationMeta(
    'reasonCode',
  );
  late final GeneratedColumn<String> reasonCode = GeneratedColumn<String>(
    'reason_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (notes IS NULL OR length(trim(notes)) > 0)',
  );
  static const VerificationMeta _reversesIdMeta = const VerificationMeta(
    'reversesId',
  );
  late final GeneratedColumn<String> reversesId = GeneratedColumn<String>(
    'reverses_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'UNIQUE REFERENCES operations(id)',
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
    reasonCode,
    notes,
    reversesId,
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
    if (data.containsKey('reason_code')) {
      context.handle(
        _reasonCodeMeta,
        reasonCode.isAcceptableOrUnknown(data['reason_code']!, _reasonCodeMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('reverses_id')) {
      context.handle(
        _reversesIdMeta,
        reversesId.isAcceptableOrUnknown(data['reverses_id']!, _reversesIdMeta),
      );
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
      reasonCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_code'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      reversesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reverses_id'],
      ),
    );
  }

  @override
  Operations createAlias(String alias) {
    return Operations(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK (kind != \'stock_adjustment\' OR reason_code IN (\'expired\', \'damaged\', \'missing\', \'count_correction\'))',
    'CHECK (kind != \'debt_correction\' OR reason_code IN (\'notebook_overstatement\', \'notebook_understatement\', \'entry_error\'))',
    'CHECK (kind != \'repayment_reversal\' OR (reverses_id IS NOT NULL AND reason_code IN (\'wrong_amount\', \'wrong_customer\', \'wrong_method\', \'duplicate_entry\')))',
    'CHECK (kind != \'sale_void\' OR (reverses_id IS NOT NULL AND reason_code IN (\'wrong_items\', \'wrong_quantity\', \'wrong_payment\', \'customer_cancelled\')))',
    'CHECK (kind != \'cost_revision\' OR reason_code IN (\'late_supplier_receipt\', \'missing_opening_cost\', \'cost_entry_error\'))',
    'CHECK (kind != \'expense_correction\' OR (reverses_id IS NOT NULL AND reason_code IN (\'wrong_amount\', \'wrong_category\', \'wrong_method\', \'duplicate_entry\')))',
  ];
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
  final String? reasonCode;
  final String? notes;
  final String? reversesId;
  const Operation({
    required this.id,
    required this.storeId,
    required this.seq,
    required this.kind,
    required this.recordedAt,
    required this.businessDate,
    required this.requestDigest,
    this.reasonCode,
    this.notes,
    this.reversesId,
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
    if (!nullToAbsent || reasonCode != null) {
      map['reason_code'] = Variable<String>(reasonCode);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || reversesId != null) {
      map['reverses_id'] = Variable<String>(reversesId);
    }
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
      reasonCode: reasonCode == null && nullToAbsent
          ? const Value.absent()
          : Value(reasonCode),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      reversesId: reversesId == null && nullToAbsent
          ? const Value.absent()
          : Value(reversesId),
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
      reasonCode: serializer.fromJson<String?>(json['reason_code']),
      notes: serializer.fromJson<String?>(json['notes']),
      reversesId: serializer.fromJson<String?>(json['reverses_id']),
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
      'reason_code': serializer.toJson<String?>(reasonCode),
      'notes': serializer.toJson<String?>(notes),
      'reverses_id': serializer.toJson<String?>(reversesId),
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
    Value<String?> reasonCode = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> reversesId = const Value.absent(),
  }) => Operation(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    seq: seq ?? this.seq,
    kind: kind ?? this.kind,
    recordedAt: recordedAt ?? this.recordedAt,
    businessDate: businessDate ?? this.businessDate,
    requestDigest: requestDigest ?? this.requestDigest,
    reasonCode: reasonCode.present ? reasonCode.value : this.reasonCode,
    notes: notes.present ? notes.value : this.notes,
    reversesId: reversesId.present ? reversesId.value : this.reversesId,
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
      reasonCode: data.reasonCode.present
          ? data.reasonCode.value
          : this.reasonCode,
      notes: data.notes.present ? data.notes.value : this.notes,
      reversesId: data.reversesId.present
          ? data.reversesId.value
          : this.reversesId,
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
          ..write('requestDigest: $requestDigest, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('notes: $notes, ')
          ..write('reversesId: $reversesId')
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
    reasonCode,
    notes,
    reversesId,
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
          other.requestDigest == this.requestDigest &&
          other.reasonCode == this.reasonCode &&
          other.notes == this.notes &&
          other.reversesId == this.reversesId);
}

class OperationsCompanion extends UpdateCompanion<Operation> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<int> seq;
  final Value<String> kind;
  final Value<int> recordedAt;
  final Value<String> businessDate;
  final Value<String> requestDigest;
  final Value<String?> reasonCode;
  final Value<String?> notes;
  final Value<String?> reversesId;
  final Value<int> rowid;
  const OperationsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.seq = const Value.absent(),
    this.kind = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.businessDate = const Value.absent(),
    this.requestDigest = const Value.absent(),
    this.reasonCode = const Value.absent(),
    this.notes = const Value.absent(),
    this.reversesId = const Value.absent(),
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
    this.reasonCode = const Value.absent(),
    this.notes = const Value.absent(),
    this.reversesId = const Value.absent(),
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
    Expression<String>? reasonCode,
    Expression<String>? notes,
    Expression<String>? reversesId,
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
      if (reasonCode != null) 'reason_code': reasonCode,
      if (notes != null) 'notes': notes,
      if (reversesId != null) 'reverses_id': reversesId,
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
    Value<String?>? reasonCode,
    Value<String?>? notes,
    Value<String?>? reversesId,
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
      reasonCode: reasonCode ?? this.reasonCode,
      notes: notes ?? this.notes,
      reversesId: reversesId ?? this.reversesId,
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
    if (reasonCode.present) {
      map['reason_code'] = Variable<String>(reasonCode.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (reversesId.present) {
      map['reverses_id'] = Variable<String>(reversesId.value);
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
          ..write('reasonCode: $reasonCode, ')
          ..write('notes: $notes, ')
          ..write('reversesId: $reversesId, ')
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
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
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
    archivedAt,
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
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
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
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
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
  final int? archivedAt;
  const Product({
    required this.id,
    required this.name,
    required this.tracked,
    this.category,
    required this.favorite,
    this.imageKey,
    this.lowStockThreshold,
    this.archivedAt,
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
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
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
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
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
      archivedAt: serializer.fromJson<int?>(json['archived_at']),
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
      'archived_at': serializer.toJson<int?>(archivedAt),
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
    Value<int?> archivedAt = const Value.absent(),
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
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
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
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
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
          ..write('lowStockThreshold: $lowStockThreshold, ')
          ..write('archivedAt: $archivedAt')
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
    archivedAt,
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
          other.lowStockThreshold == this.lowStockThreshold &&
          other.archivedAt == this.archivedAt);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> tracked;
  final Value<String?> category;
  final Value<int> favorite;
  final Value<String?> imageKey;
  final Value<int?> lowStockThreshold;
  final Value<int?> archivedAt;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.tracked = const Value.absent(),
    this.category = const Value.absent(),
    this.favorite = const Value.absent(),
    this.imageKey = const Value.absent(),
    this.lowStockThreshold = const Value.absent(),
    this.archivedAt = const Value.absent(),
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
    this.archivedAt = const Value.absent(),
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
    Expression<int>? archivedAt,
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
      if (archivedAt != null) 'archived_at': archivedAt,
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
    Value<int?>? archivedAt,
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
      archivedAt: archivedAt ?? this.archivedAt,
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
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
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
          ..write('archivedAt: $archivedAt, ')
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

class Customers extends Table with TableInfo<Customers, Customer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Customers(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(nickname)) > 0)',
  );
  static const VerificationMeta _mobileMeta = const VerificationMeta('mobile');
  late final GeneratedColumn<String> mobile = GeneratedColumn<String>(
    'mobile',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (mobile IS NULL OR length(trim(mobile)) > 0)',
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (address IS NULL OR length(trim(address)) > 0)',
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (notes IS NULL OR length(trim(notes)) > 0)',
  );
  static const VerificationMeta _creditLimitMeta = const VerificationMeta(
    'creditLimit',
  );
  late final GeneratedColumn<int> creditLimit = GeneratedColumn<int>(
    'credit_limit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (credit_limit IS NULL OR credit_limit >= 0)',
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nickname,
    mobile,
    address,
    notes,
    creditLimit,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Customer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    } else if (isInserting) {
      context.missing(_nicknameMeta);
    }
    if (data.containsKey('mobile')) {
      context.handle(
        _mobileMeta,
        mobile.isAcceptableOrUnknown(data['mobile']!, _mobileMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('credit_limit')) {
      context.handle(
        _creditLimitMeta,
        creditLimit.isAcceptableOrUnknown(
          data['credit_limit']!,
          _creditLimitMeta,
        ),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Customer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Customer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      )!,
      mobile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mobile'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      creditLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_limit'],
      ),
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
      ),
    );
  }

  @override
  Customers createAlias(String alias) {
    return Customers(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Customer extends DataClass implements Insertable<Customer> {
  final String id;
  final String nickname;
  final String? mobile;
  final String? address;
  final String? notes;
  final int? creditLimit;
  final int? archivedAt;
  const Customer({
    required this.id,
    required this.nickname,
    this.mobile,
    this.address,
    this.notes,
    this.creditLimit,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nickname'] = Variable<String>(nickname);
    if (!nullToAbsent || mobile != null) {
      map['mobile'] = Variable<String>(mobile);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || creditLimit != null) {
      map['credit_limit'] = Variable<int>(creditLimit);
    }
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      nickname: Value(nickname),
      mobile: mobile == null && nullToAbsent
          ? const Value.absent()
          : Value(mobile),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      creditLimit: creditLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimit),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
    );
  }

  factory Customer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Customer(
      id: serializer.fromJson<String>(json['id']),
      nickname: serializer.fromJson<String>(json['nickname']),
      mobile: serializer.fromJson<String?>(json['mobile']),
      address: serializer.fromJson<String?>(json['address']),
      notes: serializer.fromJson<String?>(json['notes']),
      creditLimit: serializer.fromJson<int?>(json['credit_limit']),
      archivedAt: serializer.fromJson<int?>(json['archived_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nickname': serializer.toJson<String>(nickname),
      'mobile': serializer.toJson<String?>(mobile),
      'address': serializer.toJson<String?>(address),
      'notes': serializer.toJson<String?>(notes),
      'credit_limit': serializer.toJson<int?>(creditLimit),
      'archived_at': serializer.toJson<int?>(archivedAt),
    };
  }

  Customer copyWith({
    String? id,
    String? nickname,
    Value<String?> mobile = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<int?> creditLimit = const Value.absent(),
    Value<int?> archivedAt = const Value.absent(),
  }) => Customer(
    id: id ?? this.id,
    nickname: nickname ?? this.nickname,
    mobile: mobile.present ? mobile.value : this.mobile,
    address: address.present ? address.value : this.address,
    notes: notes.present ? notes.value : this.notes,
    creditLimit: creditLimit.present ? creditLimit.value : this.creditLimit,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  Customer copyWithCompanion(CustomersCompanion data) {
    return Customer(
      id: data.id.present ? data.id.value : this.id,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      mobile: data.mobile.present ? data.mobile.value : this.mobile,
      address: data.address.present ? data.address.value : this.address,
      notes: data.notes.present ? data.notes.value : this.notes,
      creditLimit: data.creditLimit.present
          ? data.creditLimit.value
          : this.creditLimit,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Customer(')
          ..write('id: $id, ')
          ..write('nickname: $nickname, ')
          ..write('mobile: $mobile, ')
          ..write('address: $address, ')
          ..write('notes: $notes, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nickname,
    mobile,
    address,
    notes,
    creditLimit,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Customer &&
          other.id == this.id &&
          other.nickname == this.nickname &&
          other.mobile == this.mobile &&
          other.address == this.address &&
          other.notes == this.notes &&
          other.creditLimit == this.creditLimit &&
          other.archivedAt == this.archivedAt);
}

class CustomersCompanion extends UpdateCompanion<Customer> {
  final Value<String> id;
  final Value<String> nickname;
  final Value<String?> mobile;
  final Value<String?> address;
  final Value<String?> notes;
  final Value<int?> creditLimit;
  final Value<int?> archivedAt;
  final Value<int> rowid;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.nickname = const Value.absent(),
    this.mobile = const Value.absent(),
    this.address = const Value.absent(),
    this.notes = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    required String id,
    required String nickname,
    this.mobile = const Value.absent(),
    this.address = const Value.absent(),
    this.notes = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nickname = Value(nickname);
  static Insertable<Customer> custom({
    Expression<String>? id,
    Expression<String>? nickname,
    Expression<String>? mobile,
    Expression<String>? address,
    Expression<String>? notes,
    Expression<int>? creditLimit,
    Expression<int>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nickname != null) 'nickname': nickname,
      if (mobile != null) 'mobile': mobile,
      if (address != null) 'address': address,
      if (notes != null) 'notes': notes,
      if (creditLimit != null) 'credit_limit': creditLimit,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith({
    Value<String>? id,
    Value<String>? nickname,
    Value<String?>? mobile,
    Value<String?>? address,
    Value<String?>? notes,
    Value<int?>? creditLimit,
    Value<int?>? archivedAt,
    Value<int>? rowid,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      mobile: mobile ?? this.mobile,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      creditLimit: creditLimit ?? this.creditLimit,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (mobile.present) {
      map['mobile'] = Variable<String>(mobile.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (creditLimit.present) {
      map['credit_limit'] = Variable<int>(creditLimit.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('nickname: $nickname, ')
          ..write('mobile: $mobile, ')
          ..write('address: $address, ')
          ..write('notes: $notes, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('archivedAt: $archivedAt, ')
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
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES customers(id)',
  );
  @override
  List<GeneratedColumn> get $columns => [id, total, customerId];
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
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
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
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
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
  final String? customerId;
  const Sale({required this.id, required this.total, this.customerId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['total'] = Variable<int>(total);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    return map;
  }

  SalesCompanion toCompanion(bool nullToAbsent) {
    return SalesCompanion(
      id: Value(id),
      total: Value(total),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
    );
  }

  factory Sale.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sale(
      id: serializer.fromJson<String>(json['id']),
      total: serializer.fromJson<int>(json['total']),
      customerId: serializer.fromJson<String?>(json['customer_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'total': serializer.toJson<int>(total),
      'customer_id': serializer.toJson<String?>(customerId),
    };
  }

  Sale copyWith({
    String? id,
    int? total,
    Value<String?> customerId = const Value.absent(),
  }) => Sale(
    id: id ?? this.id,
    total: total ?? this.total,
    customerId: customerId.present ? customerId.value : this.customerId,
  );
  Sale copyWithCompanion(SalesCompanion data) {
    return Sale(
      id: data.id.present ? data.id.value : this.id,
      total: data.total.present ? data.total.value : this.total,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sale(')
          ..write('id: $id, ')
          ..write('total: $total, ')
          ..write('customerId: $customerId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, total, customerId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sale &&
          other.id == this.id &&
          other.total == this.total &&
          other.customerId == this.customerId);
}

class SalesCompanion extends UpdateCompanion<Sale> {
  final Value<String> id;
  final Value<int> total;
  final Value<String?> customerId;
  final Value<int> rowid;
  const SalesCompanion({
    this.id = const Value.absent(),
    this.total = const Value.absent(),
    this.customerId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SalesCompanion.insert({
    required String id,
    required int total,
    this.customerId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       total = Value(total);
  static Insertable<Sale> custom({
    Expression<String>? id,
    Expression<int>? total,
    Expression<String>? customerId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (total != null) 'total': total,
      if (customerId != null) 'customer_id': customerId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SalesCompanion copyWith({
    Value<String>? id,
    Value<int>? total,
    Value<String?>? customerId,
    Value<int>? rowid,
  }) {
    return SalesCompanion(
      id: id ?? this.id,
      total: total ?? this.total,
      customerId: customerId ?? this.customerId,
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
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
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
          ..write('customerId: $customerId, ')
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
    $customConstraints: 'PRIMARY KEY NOT NULL REFERENCES operations(id)',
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
    $customConstraints: 'NOT NULL CHECK (applied > 0)',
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
    $customConstraints: 'NOT NULL CHECK (change_given >= 0)',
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
    'CHECK ((method = \'cash\' AND reference IS NULL AND received = applied + change_given) OR (method IN (\'gcash\', \'maya\') AND verified_by_owner = 1 AND change_given = 0 AND received >= applied))',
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

class Purchases extends Table with TableInfo<Purchases, Purchase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Purchases(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL REFERENCES operations(id)',
  );
  static const VerificationMeta _supplierMeta = const VerificationMeta(
    'supplier',
  );
  late final GeneratedColumn<String> supplier = GeneratedColumn<String>(
    'supplier',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (supplier IS NULL OR length(trim(supplier)) > 0)',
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
  List<GeneratedColumn> get $columns => [id, supplier, method, total];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchases';
  @override
  VerificationContext validateIntegrity(
    Insertable<Purchase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('supplier')) {
      context.handle(
        _supplierMeta,
        supplier.isAcceptableOrUnknown(data['supplier']!, _supplierMeta),
      );
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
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
  Purchase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Purchase(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      supplier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier'],
      ),
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
    );
  }

  @override
  Purchases createAlias(String alias) {
    return Purchases(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Purchase extends DataClass implements Insertable<Purchase> {
  final String id;
  final String? supplier;
  final String method;
  final int total;
  const Purchase({
    required this.id,
    this.supplier,
    required this.method,
    required this.total,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || supplier != null) {
      map['supplier'] = Variable<String>(supplier);
    }
    map['method'] = Variable<String>(method);
    map['total'] = Variable<int>(total);
    return map;
  }

  PurchasesCompanion toCompanion(bool nullToAbsent) {
    return PurchasesCompanion(
      id: Value(id),
      supplier: supplier == null && nullToAbsent
          ? const Value.absent()
          : Value(supplier),
      method: Value(method),
      total: Value(total),
    );
  }

  factory Purchase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Purchase(
      id: serializer.fromJson<String>(json['id']),
      supplier: serializer.fromJson<String?>(json['supplier']),
      method: serializer.fromJson<String>(json['method']),
      total: serializer.fromJson<int>(json['total']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'supplier': serializer.toJson<String?>(supplier),
      'method': serializer.toJson<String>(method),
      'total': serializer.toJson<int>(total),
    };
  }

  Purchase copyWith({
    String? id,
    Value<String?> supplier = const Value.absent(),
    String? method,
    int? total,
  }) => Purchase(
    id: id ?? this.id,
    supplier: supplier.present ? supplier.value : this.supplier,
    method: method ?? this.method,
    total: total ?? this.total,
  );
  Purchase copyWithCompanion(PurchasesCompanion data) {
    return Purchase(
      id: data.id.present ? data.id.value : this.id,
      supplier: data.supplier.present ? data.supplier.value : this.supplier,
      method: data.method.present ? data.method.value : this.method,
      total: data.total.present ? data.total.value : this.total,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Purchase(')
          ..write('id: $id, ')
          ..write('supplier: $supplier, ')
          ..write('method: $method, ')
          ..write('total: $total')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, supplier, method, total);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Purchase &&
          other.id == this.id &&
          other.supplier == this.supplier &&
          other.method == this.method &&
          other.total == this.total);
}

class PurchasesCompanion extends UpdateCompanion<Purchase> {
  final Value<String> id;
  final Value<String?> supplier;
  final Value<String> method;
  final Value<int> total;
  final Value<int> rowid;
  const PurchasesCompanion({
    this.id = const Value.absent(),
    this.supplier = const Value.absent(),
    this.method = const Value.absent(),
    this.total = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchasesCompanion.insert({
    required String id,
    this.supplier = const Value.absent(),
    required String method,
    required int total,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       method = Value(method),
       total = Value(total);
  static Insertable<Purchase> custom({
    Expression<String>? id,
    Expression<String>? supplier,
    Expression<String>? method,
    Expression<int>? total,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (supplier != null) 'supplier': supplier,
      if (method != null) 'method': method,
      if (total != null) 'total': total,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchasesCompanion copyWith({
    Value<String>? id,
    Value<String?>? supplier,
    Value<String>? method,
    Value<int>? total,
    Value<int>? rowid,
  }) {
    return PurchasesCompanion(
      id: id ?? this.id,
      supplier: supplier ?? this.supplier,
      method: method ?? this.method,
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
    if (supplier.present) {
      map['supplier'] = Variable<String>(supplier.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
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
    return (StringBuffer('PurchasesCompanion(')
          ..write('id: $id, ')
          ..write('supplier: $supplier, ')
          ..write('method: $method, ')
          ..write('total: $total, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PurchaseLines extends Table with TableInfo<PurchaseLines, PurchaseLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PurchaseLines(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _purchaseIdMeta = const VerificationMeta(
    'purchaseId',
  );
  late final GeneratedColumn<String> purchaseId = GeneratedColumn<String>(
    'purchase_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES purchases(id)',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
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
  static const VerificationMeta _costTotalMeta = const VerificationMeta(
    'costTotal',
  );
  late final GeneratedColumn<int> costTotal = GeneratedColumn<int>(
    'cost_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (cost_total >= 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    purchaseId,
    position,
    unitId,
    productId,
    unitLabel,
    factor,
    quantity,
    costTotal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchaseLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('purchase_id')) {
      context.handle(
        _purchaseIdMeta,
        purchaseId.isAcceptableOrUnknown(data['purchase_id']!, _purchaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_purchaseIdMeta);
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
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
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
    if (data.containsKey('cost_total')) {
      context.handle(
        _costTotalMeta,
        costTotal.isAcceptableOrUnknown(data['cost_total']!, _costTotalMeta),
      );
    } else if (isInserting) {
      context.missing(_costTotalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {purchaseId, position},
    {id, purchaseId, productId},
  ];
  @override
  PurchaseLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseLine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      purchaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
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
      costTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_total'],
      )!,
    );
  }

  @override
  PurchaseLines createAlias(String alias) {
    return PurchaseLines(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY (unit_id, product_id) REFERENCES units(id, product_id)',
    'UNIQUE (purchase_id, position)',
    'UNIQUE (id, purchase_id, product_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PurchaseLine extends DataClass implements Insertable<PurchaseLine> {
  final String id;
  final String purchaseId;
  final int position;
  final String unitId;
  final String productId;
  final String unitLabel;
  final int factor;
  final int quantity;
  final int costTotal;
  const PurchaseLine({
    required this.id,
    required this.purchaseId,
    required this.position,
    required this.unitId,
    required this.productId,
    required this.unitLabel,
    required this.factor,
    required this.quantity,
    required this.costTotal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['purchase_id'] = Variable<String>(purchaseId);
    map['position'] = Variable<int>(position);
    map['unit_id'] = Variable<String>(unitId);
    map['product_id'] = Variable<String>(productId);
    map['unit_label'] = Variable<String>(unitLabel);
    map['factor'] = Variable<int>(factor);
    map['quantity'] = Variable<int>(quantity);
    map['cost_total'] = Variable<int>(costTotal);
    return map;
  }

  PurchaseLinesCompanion toCompanion(bool nullToAbsent) {
    return PurchaseLinesCompanion(
      id: Value(id),
      purchaseId: Value(purchaseId),
      position: Value(position),
      unitId: Value(unitId),
      productId: Value(productId),
      unitLabel: Value(unitLabel),
      factor: Value(factor),
      quantity: Value(quantity),
      costTotal: Value(costTotal),
    );
  }

  factory PurchaseLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseLine(
      id: serializer.fromJson<String>(json['id']),
      purchaseId: serializer.fromJson<String>(json['purchase_id']),
      position: serializer.fromJson<int>(json['position']),
      unitId: serializer.fromJson<String>(json['unit_id']),
      productId: serializer.fromJson<String>(json['product_id']),
      unitLabel: serializer.fromJson<String>(json['unit_label']),
      factor: serializer.fromJson<int>(json['factor']),
      quantity: serializer.fromJson<int>(json['quantity']),
      costTotal: serializer.fromJson<int>(json['cost_total']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'purchase_id': serializer.toJson<String>(purchaseId),
      'position': serializer.toJson<int>(position),
      'unit_id': serializer.toJson<String>(unitId),
      'product_id': serializer.toJson<String>(productId),
      'unit_label': serializer.toJson<String>(unitLabel),
      'factor': serializer.toJson<int>(factor),
      'quantity': serializer.toJson<int>(quantity),
      'cost_total': serializer.toJson<int>(costTotal),
    };
  }

  PurchaseLine copyWith({
    String? id,
    String? purchaseId,
    int? position,
    String? unitId,
    String? productId,
    String? unitLabel,
    int? factor,
    int? quantity,
    int? costTotal,
  }) => PurchaseLine(
    id: id ?? this.id,
    purchaseId: purchaseId ?? this.purchaseId,
    position: position ?? this.position,
    unitId: unitId ?? this.unitId,
    productId: productId ?? this.productId,
    unitLabel: unitLabel ?? this.unitLabel,
    factor: factor ?? this.factor,
    quantity: quantity ?? this.quantity,
    costTotal: costTotal ?? this.costTotal,
  );
  PurchaseLine copyWithCompanion(PurchaseLinesCompanion data) {
    return PurchaseLine(
      id: data.id.present ? data.id.value : this.id,
      purchaseId: data.purchaseId.present
          ? data.purchaseId.value
          : this.purchaseId,
      position: data.position.present ? data.position.value : this.position,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      productId: data.productId.present ? data.productId.value : this.productId,
      unitLabel: data.unitLabel.present ? data.unitLabel.value : this.unitLabel,
      factor: data.factor.present ? data.factor.value : this.factor,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      costTotal: data.costTotal.present ? data.costTotal.value : this.costTotal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseLine(')
          ..write('id: $id, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('position: $position, ')
          ..write('unitId: $unitId, ')
          ..write('productId: $productId, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('factor: $factor, ')
          ..write('quantity: $quantity, ')
          ..write('costTotal: $costTotal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    purchaseId,
    position,
    unitId,
    productId,
    unitLabel,
    factor,
    quantity,
    costTotal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseLine &&
          other.id == this.id &&
          other.purchaseId == this.purchaseId &&
          other.position == this.position &&
          other.unitId == this.unitId &&
          other.productId == this.productId &&
          other.unitLabel == this.unitLabel &&
          other.factor == this.factor &&
          other.quantity == this.quantity &&
          other.costTotal == this.costTotal);
}

class PurchaseLinesCompanion extends UpdateCompanion<PurchaseLine> {
  final Value<String> id;
  final Value<String> purchaseId;
  final Value<int> position;
  final Value<String> unitId;
  final Value<String> productId;
  final Value<String> unitLabel;
  final Value<int> factor;
  final Value<int> quantity;
  final Value<int> costTotal;
  final Value<int> rowid;
  const PurchaseLinesCompanion({
    this.id = const Value.absent(),
    this.purchaseId = const Value.absent(),
    this.position = const Value.absent(),
    this.unitId = const Value.absent(),
    this.productId = const Value.absent(),
    this.unitLabel = const Value.absent(),
    this.factor = const Value.absent(),
    this.quantity = const Value.absent(),
    this.costTotal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchaseLinesCompanion.insert({
    required String id,
    required String purchaseId,
    required int position,
    required String unitId,
    required String productId,
    required String unitLabel,
    required int factor,
    required int quantity,
    required int costTotal,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       purchaseId = Value(purchaseId),
       position = Value(position),
       unitId = Value(unitId),
       productId = Value(productId),
       unitLabel = Value(unitLabel),
       factor = Value(factor),
       quantity = Value(quantity),
       costTotal = Value(costTotal);
  static Insertable<PurchaseLine> custom({
    Expression<String>? id,
    Expression<String>? purchaseId,
    Expression<int>? position,
    Expression<String>? unitId,
    Expression<String>? productId,
    Expression<String>? unitLabel,
    Expression<int>? factor,
    Expression<int>? quantity,
    Expression<int>? costTotal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (purchaseId != null) 'purchase_id': purchaseId,
      if (position != null) 'position': position,
      if (unitId != null) 'unit_id': unitId,
      if (productId != null) 'product_id': productId,
      if (unitLabel != null) 'unit_label': unitLabel,
      if (factor != null) 'factor': factor,
      if (quantity != null) 'quantity': quantity,
      if (costTotal != null) 'cost_total': costTotal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchaseLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? purchaseId,
    Value<int>? position,
    Value<String>? unitId,
    Value<String>? productId,
    Value<String>? unitLabel,
    Value<int>? factor,
    Value<int>? quantity,
    Value<int>? costTotal,
    Value<int>? rowid,
  }) {
    return PurchaseLinesCompanion(
      id: id ?? this.id,
      purchaseId: purchaseId ?? this.purchaseId,
      position: position ?? this.position,
      unitId: unitId ?? this.unitId,
      productId: productId ?? this.productId,
      unitLabel: unitLabel ?? this.unitLabel,
      factor: factor ?? this.factor,
      quantity: quantity ?? this.quantity,
      costTotal: costTotal ?? this.costTotal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (purchaseId.present) {
      map['purchase_id'] = Variable<String>(purchaseId.value);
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
    if (unitLabel.present) {
      map['unit_label'] = Variable<String>(unitLabel.value);
    }
    if (factor.present) {
      map['factor'] = Variable<int>(factor.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (costTotal.present) {
      map['cost_total'] = Variable<int>(costTotal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseLinesCompanion(')
          ..write('id: $id, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('position: $position, ')
          ..write('unitId: $unitId, ')
          ..write('productId: $productId, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('factor: $factor, ')
          ..write('quantity: $quantity, ')
          ..write('costTotal: $costTotal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PriceChanges extends Table with TableInfo<PriceChanges, PriceChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PriceChanges(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES units(id)',
  );
  static const VerificationMeta _oldPriceMeta = const VerificationMeta(
    'oldPrice',
  );
  late final GeneratedColumn<int> oldPrice = GeneratedColumn<int>(
    'old_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (old_price >= 0)',
  );
  static const VerificationMeta _newPriceMeta = const VerificationMeta(
    'newPrice',
  );
  late final GeneratedColumn<int> newPrice = GeneratedColumn<int>(
    'new_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (new_price >= 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    operationId,
    unitId,
    oldPrice,
    newPrice,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceChange> instance, {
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
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('old_price')) {
      context.handle(
        _oldPriceMeta,
        oldPrice.isAcceptableOrUnknown(data['old_price']!, _oldPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_oldPriceMeta);
    }
    if (data.containsKey('new_price')) {
      context.handle(
        _newPriceMeta,
        newPrice.isAcceptableOrUnknown(data['new_price']!, _newPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_newPriceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PriceChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceChange(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      oldPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}old_price'],
      )!,
      newPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_price'],
      )!,
    );
  }

  @override
  PriceChanges createAlias(String alias) {
    return PriceChanges(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class PriceChange extends DataClass implements Insertable<PriceChange> {
  final String id;
  final String operationId;
  final String unitId;
  final int oldPrice;
  final int newPrice;
  const PriceChange({
    required this.id,
    required this.operationId,
    required this.unitId,
    required this.oldPrice,
    required this.newPrice,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['operation_id'] = Variable<String>(operationId);
    map['unit_id'] = Variable<String>(unitId);
    map['old_price'] = Variable<int>(oldPrice);
    map['new_price'] = Variable<int>(newPrice);
    return map;
  }

  PriceChangesCompanion toCompanion(bool nullToAbsent) {
    return PriceChangesCompanion(
      id: Value(id),
      operationId: Value(operationId),
      unitId: Value(unitId),
      oldPrice: Value(oldPrice),
      newPrice: Value(newPrice),
    );
  }

  factory PriceChange.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceChange(
      id: serializer.fromJson<String>(json['id']),
      operationId: serializer.fromJson<String>(json['operation_id']),
      unitId: serializer.fromJson<String>(json['unit_id']),
      oldPrice: serializer.fromJson<int>(json['old_price']),
      newPrice: serializer.fromJson<int>(json['new_price']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'operation_id': serializer.toJson<String>(operationId),
      'unit_id': serializer.toJson<String>(unitId),
      'old_price': serializer.toJson<int>(oldPrice),
      'new_price': serializer.toJson<int>(newPrice),
    };
  }

  PriceChange copyWith({
    String? id,
    String? operationId,
    String? unitId,
    int? oldPrice,
    int? newPrice,
  }) => PriceChange(
    id: id ?? this.id,
    operationId: operationId ?? this.operationId,
    unitId: unitId ?? this.unitId,
    oldPrice: oldPrice ?? this.oldPrice,
    newPrice: newPrice ?? this.newPrice,
  );
  PriceChange copyWithCompanion(PriceChangesCompanion data) {
    return PriceChange(
      id: data.id.present ? data.id.value : this.id,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      oldPrice: data.oldPrice.present ? data.oldPrice.value : this.oldPrice,
      newPrice: data.newPrice.present ? data.newPrice.value : this.newPrice,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceChange(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('unitId: $unitId, ')
          ..write('oldPrice: $oldPrice, ')
          ..write('newPrice: $newPrice')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, operationId, unitId, oldPrice, newPrice);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceChange &&
          other.id == this.id &&
          other.operationId == this.operationId &&
          other.unitId == this.unitId &&
          other.oldPrice == this.oldPrice &&
          other.newPrice == this.newPrice);
}

class PriceChangesCompanion extends UpdateCompanion<PriceChange> {
  final Value<String> id;
  final Value<String> operationId;
  final Value<String> unitId;
  final Value<int> oldPrice;
  final Value<int> newPrice;
  final Value<int> rowid;
  const PriceChangesCompanion({
    this.id = const Value.absent(),
    this.operationId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.oldPrice = const Value.absent(),
    this.newPrice = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PriceChangesCompanion.insert({
    required String id,
    required String operationId,
    required String unitId,
    required int oldPrice,
    required int newPrice,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       operationId = Value(operationId),
       unitId = Value(unitId),
       oldPrice = Value(oldPrice),
       newPrice = Value(newPrice);
  static Insertable<PriceChange> custom({
    Expression<String>? id,
    Expression<String>? operationId,
    Expression<String>? unitId,
    Expression<int>? oldPrice,
    Expression<int>? newPrice,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operationId != null) 'operation_id': operationId,
      if (unitId != null) 'unit_id': unitId,
      if (oldPrice != null) 'old_price': oldPrice,
      if (newPrice != null) 'new_price': newPrice,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PriceChangesCompanion copyWith({
    Value<String>? id,
    Value<String>? operationId,
    Value<String>? unitId,
    Value<int>? oldPrice,
    Value<int>? newPrice,
    Value<int>? rowid,
  }) {
    return PriceChangesCompanion(
      id: id ?? this.id,
      operationId: operationId ?? this.operationId,
      unitId: unitId ?? this.unitId,
      oldPrice: oldPrice ?? this.oldPrice,
      newPrice: newPrice ?? this.newPrice,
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
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (oldPrice.present) {
      map['old_price'] = Variable<int>(oldPrice.value);
    }
    if (newPrice.present) {
      map['new_price'] = Variable<int>(newPrice.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceChangesCompanion(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('unitId: $unitId, ')
          ..write('oldPrice: $oldPrice, ')
          ..write('newPrice: $newPrice, ')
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
  static const VerificationMeta _purchaseLineIdMeta = const VerificationMeta(
    'purchaseLineId',
  );
  late final GeneratedColumn<String> purchaseLineId = GeneratedColumn<String>(
    'purchase_line_id',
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
  static const VerificationMeta _shortageOverrideMeta = const VerificationMeta(
    'shortageOverride',
  );
  late final GeneratedColumn<int> shortageOverride = GeneratedColumn<int>(
    'shortage_override',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 0 CHECK (shortage_override IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _adjustmentKindMeta = const VerificationMeta(
    'adjustmentKind',
  );
  late final GeneratedColumn<String> adjustmentKind = GeneratedColumn<String>(
    'adjustment_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (adjustment_kind IS NULL OR adjustment_kind IN (\'expired\', \'damaged\', \'missing\', \'count_correction\', \'personal_consumption\', \'sale_void\', \'sale_return\'))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    operationId,
    productId,
    saleLineId,
    purchaseLineId,
    piecesDelta,
    valueDelta,
    shortageOverride,
    adjustmentKind,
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
    if (data.containsKey('purchase_line_id')) {
      context.handle(
        _purchaseLineIdMeta,
        purchaseLineId.isAcceptableOrUnknown(
          data['purchase_line_id']!,
          _purchaseLineIdMeta,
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
    if (data.containsKey('shortage_override')) {
      context.handle(
        _shortageOverrideMeta,
        shortageOverride.isAcceptableOrUnknown(
          data['shortage_override']!,
          _shortageOverrideMeta,
        ),
      );
    }
    if (data.containsKey('adjustment_kind')) {
      context.handle(
        _adjustmentKindMeta,
        adjustmentKind.isAcceptableOrUnknown(
          data['adjustment_kind']!,
          _adjustmentKindMeta,
        ),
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
      purchaseLineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_line_id'],
      ),
      piecesDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pieces_delta'],
      )!,
      valueDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_delta'],
      ),
      shortageOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shortage_override'],
      )!,
      adjustmentKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adjustment_kind'],
      ),
    );
  }

  @override
  StockMoves createAlias(String alias) {
    return StockMoves(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK (NOT (sale_line_id IS NOT NULL AND purchase_line_id IS NOT NULL))',
    'CHECK ((sale_line_id IS NOT NULL AND pieces_delta < 0 AND adjustment_kind IS NULL) OR (purchase_line_id IS NOT NULL AND pieces_delta > 0 AND value_delta IS NOT NULL AND value_delta >= 0 AND adjustment_kind IS NULL AND shortage_override = 0) OR (sale_line_id IS NULL AND purchase_line_id IS NULL AND adjustment_kind IS NOT NULL AND pieces_delta != 0 AND shortage_override = 0 AND (adjustment_kind IN (\'count_correction\', \'sale_void\', \'sale_return\') OR pieces_delta < 0)) OR (sale_line_id IS NULL AND purchase_line_id IS NULL AND adjustment_kind IS NULL AND pieces_delta >= 0 AND shortage_override = 0))',
    'FOREIGN KEY (sale_line_id, operation_id, product_id) REFERENCES sale_lines(id, sale_id, product_id)',
    'FOREIGN KEY (purchase_line_id, operation_id, product_id) REFERENCES purchase_lines(id, purchase_id, product_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class StockMove extends DataClass implements Insertable<StockMove> {
  final String id;
  final String operationId;
  final String productId;
  final String? saleLineId;
  final String? purchaseLineId;
  final int piecesDelta;
  final int? valueDelta;
  final int shortageOverride;
  final String? adjustmentKind;
  const StockMove({
    required this.id,
    required this.operationId,
    required this.productId,
    this.saleLineId,
    this.purchaseLineId,
    required this.piecesDelta,
    this.valueDelta,
    required this.shortageOverride,
    this.adjustmentKind,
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
    if (!nullToAbsent || purchaseLineId != null) {
      map['purchase_line_id'] = Variable<String>(purchaseLineId);
    }
    map['pieces_delta'] = Variable<int>(piecesDelta);
    if (!nullToAbsent || valueDelta != null) {
      map['value_delta'] = Variable<int>(valueDelta);
    }
    map['shortage_override'] = Variable<int>(shortageOverride);
    if (!nullToAbsent || adjustmentKind != null) {
      map['adjustment_kind'] = Variable<String>(adjustmentKind);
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
      purchaseLineId: purchaseLineId == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseLineId),
      piecesDelta: Value(piecesDelta),
      valueDelta: valueDelta == null && nullToAbsent
          ? const Value.absent()
          : Value(valueDelta),
      shortageOverride: Value(shortageOverride),
      adjustmentKind: adjustmentKind == null && nullToAbsent
          ? const Value.absent()
          : Value(adjustmentKind),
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
      purchaseLineId: serializer.fromJson<String?>(json['purchase_line_id']),
      piecesDelta: serializer.fromJson<int>(json['pieces_delta']),
      valueDelta: serializer.fromJson<int?>(json['value_delta']),
      shortageOverride: serializer.fromJson<int>(json['shortage_override']),
      adjustmentKind: serializer.fromJson<String?>(json['adjustment_kind']),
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
      'purchase_line_id': serializer.toJson<String?>(purchaseLineId),
      'pieces_delta': serializer.toJson<int>(piecesDelta),
      'value_delta': serializer.toJson<int?>(valueDelta),
      'shortage_override': serializer.toJson<int>(shortageOverride),
      'adjustment_kind': serializer.toJson<String?>(adjustmentKind),
    };
  }

  StockMove copyWith({
    String? id,
    String? operationId,
    String? productId,
    Value<String?> saleLineId = const Value.absent(),
    Value<String?> purchaseLineId = const Value.absent(),
    int? piecesDelta,
    Value<int?> valueDelta = const Value.absent(),
    int? shortageOverride,
    Value<String?> adjustmentKind = const Value.absent(),
  }) => StockMove(
    id: id ?? this.id,
    operationId: operationId ?? this.operationId,
    productId: productId ?? this.productId,
    saleLineId: saleLineId.present ? saleLineId.value : this.saleLineId,
    purchaseLineId: purchaseLineId.present
        ? purchaseLineId.value
        : this.purchaseLineId,
    piecesDelta: piecesDelta ?? this.piecesDelta,
    valueDelta: valueDelta.present ? valueDelta.value : this.valueDelta,
    shortageOverride: shortageOverride ?? this.shortageOverride,
    adjustmentKind: adjustmentKind.present
        ? adjustmentKind.value
        : this.adjustmentKind,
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
      purchaseLineId: data.purchaseLineId.present
          ? data.purchaseLineId.value
          : this.purchaseLineId,
      piecesDelta: data.piecesDelta.present
          ? data.piecesDelta.value
          : this.piecesDelta,
      valueDelta: data.valueDelta.present
          ? data.valueDelta.value
          : this.valueDelta,
      shortageOverride: data.shortageOverride.present
          ? data.shortageOverride.value
          : this.shortageOverride,
      adjustmentKind: data.adjustmentKind.present
          ? data.adjustmentKind.value
          : this.adjustmentKind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMove(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('productId: $productId, ')
          ..write('saleLineId: $saleLineId, ')
          ..write('purchaseLineId: $purchaseLineId, ')
          ..write('piecesDelta: $piecesDelta, ')
          ..write('valueDelta: $valueDelta, ')
          ..write('shortageOverride: $shortageOverride, ')
          ..write('adjustmentKind: $adjustmentKind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    operationId,
    productId,
    saleLineId,
    purchaseLineId,
    piecesDelta,
    valueDelta,
    shortageOverride,
    adjustmentKind,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMove &&
          other.id == this.id &&
          other.operationId == this.operationId &&
          other.productId == this.productId &&
          other.saleLineId == this.saleLineId &&
          other.purchaseLineId == this.purchaseLineId &&
          other.piecesDelta == this.piecesDelta &&
          other.valueDelta == this.valueDelta &&
          other.shortageOverride == this.shortageOverride &&
          other.adjustmentKind == this.adjustmentKind);
}

class StockMovesCompanion extends UpdateCompanion<StockMove> {
  final Value<String> id;
  final Value<String> operationId;
  final Value<String> productId;
  final Value<String?> saleLineId;
  final Value<String?> purchaseLineId;
  final Value<int> piecesDelta;
  final Value<int?> valueDelta;
  final Value<int> shortageOverride;
  final Value<String?> adjustmentKind;
  final Value<int> rowid;
  const StockMovesCompanion({
    this.id = const Value.absent(),
    this.operationId = const Value.absent(),
    this.productId = const Value.absent(),
    this.saleLineId = const Value.absent(),
    this.purchaseLineId = const Value.absent(),
    this.piecesDelta = const Value.absent(),
    this.valueDelta = const Value.absent(),
    this.shortageOverride = const Value.absent(),
    this.adjustmentKind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockMovesCompanion.insert({
    required String id,
    required String operationId,
    required String productId,
    this.saleLineId = const Value.absent(),
    this.purchaseLineId = const Value.absent(),
    required int piecesDelta,
    this.valueDelta = const Value.absent(),
    this.shortageOverride = const Value.absent(),
    this.adjustmentKind = const Value.absent(),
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
    Expression<String>? purchaseLineId,
    Expression<int>? piecesDelta,
    Expression<int>? valueDelta,
    Expression<int>? shortageOverride,
    Expression<String>? adjustmentKind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operationId != null) 'operation_id': operationId,
      if (productId != null) 'product_id': productId,
      if (saleLineId != null) 'sale_line_id': saleLineId,
      if (purchaseLineId != null) 'purchase_line_id': purchaseLineId,
      if (piecesDelta != null) 'pieces_delta': piecesDelta,
      if (valueDelta != null) 'value_delta': valueDelta,
      if (shortageOverride != null) 'shortage_override': shortageOverride,
      if (adjustmentKind != null) 'adjustment_kind': adjustmentKind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockMovesCompanion copyWith({
    Value<String>? id,
    Value<String>? operationId,
    Value<String>? productId,
    Value<String?>? saleLineId,
    Value<String?>? purchaseLineId,
    Value<int>? piecesDelta,
    Value<int?>? valueDelta,
    Value<int>? shortageOverride,
    Value<String?>? adjustmentKind,
    Value<int>? rowid,
  }) {
    return StockMovesCompanion(
      id: id ?? this.id,
      operationId: operationId ?? this.operationId,
      productId: productId ?? this.productId,
      saleLineId: saleLineId ?? this.saleLineId,
      purchaseLineId: purchaseLineId ?? this.purchaseLineId,
      piecesDelta: piecesDelta ?? this.piecesDelta,
      valueDelta: valueDelta ?? this.valueDelta,
      shortageOverride: shortageOverride ?? this.shortageOverride,
      adjustmentKind: adjustmentKind ?? this.adjustmentKind,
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
    if (purchaseLineId.present) {
      map['purchase_line_id'] = Variable<String>(purchaseLineId.value);
    }
    if (piecesDelta.present) {
      map['pieces_delta'] = Variable<int>(piecesDelta.value);
    }
    if (valueDelta.present) {
      map['value_delta'] = Variable<int>(valueDelta.value);
    }
    if (shortageOverride.present) {
      map['shortage_override'] = Variable<int>(shortageOverride.value);
    }
    if (adjustmentKind.present) {
      map['adjustment_kind'] = Variable<String>(adjustmentKind.value);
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
          ..write('purchaseLineId: $purchaseLineId, ')
          ..write('piecesDelta: $piecesDelta, ')
          ..write('valueDelta: $valueDelta, ')
          ..write('shortageOverride: $shortageOverride, ')
          ..write('adjustmentKind: $adjustmentKind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class DebtEntries extends Table with TableInfo<DebtEntries, DebtEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DebtEntries(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES customers(id)',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (kind IN (\'opening_balance\', \'sale\', \'balance_correction\', \'repayment\', \'repayment_reversal\', \'sale_void\', \'return_credit\'))',
  );
  static const VerificationMeta _amountDeltaMeta = const VerificationMeta(
    'amountDelta',
  );
  late final GeneratedColumn<int> amountDelta = GeneratedColumn<int>(
    'amount_delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (amount_delta != 0)',
  );
  static const VerificationMeta _limitOverrideMeta = const VerificationMeta(
    'limitOverride',
  );
  late final GeneratedColumn<int> limitOverride = GeneratedColumn<int>(
    'limit_override',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (limit_override IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    operationId,
    customerId,
    kind,
    amountDelta,
    limitOverride,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'debt_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DebtEntry> instance, {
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
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount_delta')) {
      context.handle(
        _amountDeltaMeta,
        amountDelta.isAcceptableOrUnknown(
          data['amount_delta']!,
          _amountDeltaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountDeltaMeta);
    }
    if (data.containsKey('limit_override')) {
      context.handle(
        _limitOverrideMeta,
        limitOverride.isAcceptableOrUnknown(
          data['limit_override']!,
          _limitOverrideMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DebtEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DebtEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amountDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_delta'],
      )!,
      limitOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limit_override'],
      )!,
    );
  }

  @override
  DebtEntries createAlias(String alias) {
    return DebtEntries(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class DebtEntry extends DataClass implements Insertable<DebtEntry> {
  final String id;
  final String operationId;
  final String customerId;
  final String kind;
  final int amountDelta;
  final int limitOverride;
  const DebtEntry({
    required this.id,
    required this.operationId,
    required this.customerId,
    required this.kind,
    required this.amountDelta,
    required this.limitOverride,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['operation_id'] = Variable<String>(operationId);
    map['customer_id'] = Variable<String>(customerId);
    map['kind'] = Variable<String>(kind);
    map['amount_delta'] = Variable<int>(amountDelta);
    map['limit_override'] = Variable<int>(limitOverride);
    return map;
  }

  DebtEntriesCompanion toCompanion(bool nullToAbsent) {
    return DebtEntriesCompanion(
      id: Value(id),
      operationId: Value(operationId),
      customerId: Value(customerId),
      kind: Value(kind),
      amountDelta: Value(amountDelta),
      limitOverride: Value(limitOverride),
    );
  }

  factory DebtEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DebtEntry(
      id: serializer.fromJson<String>(json['id']),
      operationId: serializer.fromJson<String>(json['operation_id']),
      customerId: serializer.fromJson<String>(json['customer_id']),
      kind: serializer.fromJson<String>(json['kind']),
      amountDelta: serializer.fromJson<int>(json['amount_delta']),
      limitOverride: serializer.fromJson<int>(json['limit_override']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'operation_id': serializer.toJson<String>(operationId),
      'customer_id': serializer.toJson<String>(customerId),
      'kind': serializer.toJson<String>(kind),
      'amount_delta': serializer.toJson<int>(amountDelta),
      'limit_override': serializer.toJson<int>(limitOverride),
    };
  }

  DebtEntry copyWith({
    String? id,
    String? operationId,
    String? customerId,
    String? kind,
    int? amountDelta,
    int? limitOverride,
  }) => DebtEntry(
    id: id ?? this.id,
    operationId: operationId ?? this.operationId,
    customerId: customerId ?? this.customerId,
    kind: kind ?? this.kind,
    amountDelta: amountDelta ?? this.amountDelta,
    limitOverride: limitOverride ?? this.limitOverride,
  );
  DebtEntry copyWithCompanion(DebtEntriesCompanion data) {
    return DebtEntry(
      id: data.id.present ? data.id.value : this.id,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amountDelta: data.amountDelta.present
          ? data.amountDelta.value
          : this.amountDelta,
      limitOverride: data.limitOverride.present
          ? data.limitOverride.value
          : this.limitOverride,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DebtEntry(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('customerId: $customerId, ')
          ..write('kind: $kind, ')
          ..write('amountDelta: $amountDelta, ')
          ..write('limitOverride: $limitOverride')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    operationId,
    customerId,
    kind,
    amountDelta,
    limitOverride,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DebtEntry &&
          other.id == this.id &&
          other.operationId == this.operationId &&
          other.customerId == this.customerId &&
          other.kind == this.kind &&
          other.amountDelta == this.amountDelta &&
          other.limitOverride == this.limitOverride);
}

class DebtEntriesCompanion extends UpdateCompanion<DebtEntry> {
  final Value<String> id;
  final Value<String> operationId;
  final Value<String> customerId;
  final Value<String> kind;
  final Value<int> amountDelta;
  final Value<int> limitOverride;
  final Value<int> rowid;
  const DebtEntriesCompanion({
    this.id = const Value.absent(),
    this.operationId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amountDelta = const Value.absent(),
    this.limitOverride = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DebtEntriesCompanion.insert({
    required String id,
    required String operationId,
    required String customerId,
    required String kind,
    required int amountDelta,
    this.limitOverride = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       operationId = Value(operationId),
       customerId = Value(customerId),
       kind = Value(kind),
       amountDelta = Value(amountDelta);
  static Insertable<DebtEntry> custom({
    Expression<String>? id,
    Expression<String>? operationId,
    Expression<String>? customerId,
    Expression<String>? kind,
    Expression<int>? amountDelta,
    Expression<int>? limitOverride,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operationId != null) 'operation_id': operationId,
      if (customerId != null) 'customer_id': customerId,
      if (kind != null) 'kind': kind,
      if (amountDelta != null) 'amount_delta': amountDelta,
      if (limitOverride != null) 'limit_override': limitOverride,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DebtEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? operationId,
    Value<String>? customerId,
    Value<String>? kind,
    Value<int>? amountDelta,
    Value<int>? limitOverride,
    Value<int>? rowid,
  }) {
    return DebtEntriesCompanion(
      id: id ?? this.id,
      operationId: operationId ?? this.operationId,
      customerId: customerId ?? this.customerId,
      kind: kind ?? this.kind,
      amountDelta: amountDelta ?? this.amountDelta,
      limitOverride: limitOverride ?? this.limitOverride,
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
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amountDelta.present) {
      map['amount_delta'] = Variable<int>(amountDelta.value);
    }
    if (limitOverride.present) {
      map['limit_override'] = Variable<int>(limitOverride.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DebtEntriesCompanion(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('customerId: $customerId, ')
          ..write('kind: $kind, ')
          ..write('amountDelta: $amountDelta, ')
          ..write('limitOverride: $limitOverride, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Expenses extends Table with TableInfo<Expenses, Expense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Expenses(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL REFERENCES operations(id)',
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(category)) > 0)',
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (amount > 0)',
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (notes IS NULL OR length(trim(notes)) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [id, category, method, amount, notes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Expense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Expense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Expense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  Expenses createAlias(String alias) {
    return Expenses(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Expense extends DataClass implements Insertable<Expense> {
  final String id;
  final String category;
  final String method;
  final int amount;
  final String? notes;
  const Expense({
    required this.id,
    required this.category,
    required this.method,
    required this.amount,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category'] = Variable<String>(category);
    map['method'] = Variable<String>(method);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      category: Value(category),
      method: Value(method),
      amount: Value(amount),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory Expense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Expense(
      id: serializer.fromJson<String>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      method: serializer.fromJson<String>(json['method']),
      amount: serializer.fromJson<int>(json['amount']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'category': serializer.toJson<String>(category),
      'method': serializer.toJson<String>(method),
      'amount': serializer.toJson<int>(amount),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  Expense copyWith({
    String? id,
    String? category,
    String? method,
    int? amount,
    Value<String?> notes = const Value.absent(),
  }) => Expense(
    id: id ?? this.id,
    category: category ?? this.category,
    method: method ?? this.method,
    amount: amount ?? this.amount,
    notes: notes.present ? notes.value : this.notes,
  );
  Expense copyWithCompanion(ExpensesCompanion data) {
    return Expense(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      method: data.method.present ? data.method.value : this.method,
      amount: data.amount.present ? data.amount.value : this.amount,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Expense(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('method: $method, ')
          ..write('amount: $amount, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, category, method, amount, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Expense &&
          other.id == this.id &&
          other.category == this.category &&
          other.method == this.method &&
          other.amount == this.amount &&
          other.notes == this.notes);
}

class ExpensesCompanion extends UpdateCompanion<Expense> {
  final Value<String> id;
  final Value<String> category;
  final Value<String> method;
  final Value<int> amount;
  final Value<String?> notes;
  final Value<int> rowid;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.method = const Value.absent(),
    this.amount = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensesCompanion.insert({
    required String id,
    required String category,
    required String method,
    required int amount,
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       category = Value(category),
       method = Value(method),
       amount = Value(amount);
  static Insertable<Expense> custom({
    Expression<String>? id,
    Expression<String>? category,
    Expression<String>? method,
    Expression<int>? amount,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (method != null) 'method': method,
      if (amount != null) 'amount': amount,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensesCompanion copyWith({
    Value<String>? id,
    Value<String>? category,
    Value<String>? method,
    Value<int>? amount,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      method: method ?? this.method,
      amount: amount ?? this.amount,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('method: $method, ')
          ..write('amount: $amount, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class OwnerMoves extends Table with TableInfo<OwnerMoves, OwnerMove> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  OwnerMoves(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL REFERENCES operations(id)',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (kind IN (\'capital_in\', \'cash_withdrawal\', \'personal_consumption\'))',
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (amount IS NULL OR amount >= 0)',
  );
  static const VerificationMeta _stockMoveIdMeta = const VerificationMeta(
    'stockMoveId',
  );
  late final GeneratedColumn<String> stockMoveId = GeneratedColumn<String>(
    'stock_move_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'UNIQUE REFERENCES stock_moves(id)',
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (notes IS NULL OR length(trim(notes)) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, amount, stockMoveId, notes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'owner_moves';
  @override
  VerificationContext validateIntegrity(
    Insertable<OwnerMove> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('stock_move_id')) {
      context.handle(
        _stockMoveIdMeta,
        stockMoveId.isAcceptableOrUnknown(
          data['stock_move_id']!,
          _stockMoveIdMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OwnerMove map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OwnerMove(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      stockMoveId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stock_move_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  OwnerMoves createAlias(String alias) {
    return OwnerMoves(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK ((kind IN (\'capital_in\', \'cash_withdrawal\') AND amount IS NOT NULL AND amount > 0 AND stock_move_id IS NULL) OR (kind = \'personal_consumption\' AND stock_move_id IS NOT NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class OwnerMove extends DataClass implements Insertable<OwnerMove> {
  final String id;
  final String kind;
  final int? amount;
  final String? stockMoveId;
  final String? notes;
  const OwnerMove({
    required this.id,
    required this.kind,
    this.amount,
    this.stockMoveId,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    if (!nullToAbsent || stockMoveId != null) {
      map['stock_move_id'] = Variable<String>(stockMoveId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  OwnerMovesCompanion toCompanion(bool nullToAbsent) {
    return OwnerMovesCompanion(
      id: Value(id),
      kind: Value(kind),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      stockMoveId: stockMoveId == null && nullToAbsent
          ? const Value.absent()
          : Value(stockMoveId),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory OwnerMove.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OwnerMove(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      amount: serializer.fromJson<int?>(json['amount']),
      stockMoveId: serializer.fromJson<String?>(json['stock_move_id']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'amount': serializer.toJson<int?>(amount),
      'stock_move_id': serializer.toJson<String?>(stockMoveId),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  OwnerMove copyWith({
    String? id,
    String? kind,
    Value<int?> amount = const Value.absent(),
    Value<String?> stockMoveId = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => OwnerMove(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    amount: amount.present ? amount.value : this.amount,
    stockMoveId: stockMoveId.present ? stockMoveId.value : this.stockMoveId,
    notes: notes.present ? notes.value : this.notes,
  );
  OwnerMove copyWithCompanion(OwnerMovesCompanion data) {
    return OwnerMove(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      stockMoveId: data.stockMoveId.present
          ? data.stockMoveId.value
          : this.stockMoveId,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OwnerMove(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('stockMoveId: $stockMoveId, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, amount, stockMoveId, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OwnerMove &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.stockMoveId == this.stockMoveId &&
          other.notes == this.notes);
}

class OwnerMovesCompanion extends UpdateCompanion<OwnerMove> {
  final Value<String> id;
  final Value<String> kind;
  final Value<int?> amount;
  final Value<String?> stockMoveId;
  final Value<String?> notes;
  final Value<int> rowid;
  const OwnerMovesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.stockMoveId = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OwnerMovesCompanion.insert({
    required String id,
    required String kind,
    this.amount = const Value.absent(),
    this.stockMoveId = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind);
  static Insertable<OwnerMove> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<String>? stockMoveId,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (stockMoveId != null) 'stock_move_id': stockMoveId,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OwnerMovesCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<int?>? amount,
    Value<String?>? stockMoveId,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return OwnerMovesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      stockMoveId: stockMoveId ?? this.stockMoveId,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (stockMoveId.present) {
      map['stock_move_id'] = Variable<String>(stockMoveId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwnerMovesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('stockMoveId: $stockMoveId, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class DayCounts extends Table with TableInfo<DayCounts, DayCount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DayCounts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _businessDateMeta = const VerificationMeta(
    'businessDate',
  );
  late final GeneratedColumn<String> businessDate = GeneratedColumn<String>(
    'business_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _openingCashMeta = const VerificationMeta(
    'openingCash',
  );
  late final GeneratedColumn<int> openingCash = GeneratedColumn<int>(
    'opening_cash',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (opening_cash IS NULL OR opening_cash >= 0)',
  );
  static const VerificationMeta _closingCashMeta = const VerificationMeta(
    'closingCash',
  );
  late final GeneratedColumn<int> closingCash = GeneratedColumn<int>(
    'closing_cash',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (closing_cash IS NULL OR closing_cash >= 0)',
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
  @override
  List<GeneratedColumn> get $columns => [
    businessDate,
    openingCash,
    closingCash,
    operationId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_counts';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayCount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('opening_cash')) {
      context.handle(
        _openingCashMeta,
        openingCash.isAcceptableOrUnknown(
          data['opening_cash']!,
          _openingCashMeta,
        ),
      );
    }
    if (data.containsKey('closing_cash')) {
      context.handle(
        _closingCashMeta,
        closingCash.isAcceptableOrUnknown(
          data['closing_cash']!,
          _closingCashMeta,
        ),
      );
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {businessDate};
  @override
  DayCount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayCount(
      businessDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_date'],
      )!,
      openingCash: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_cash'],
      ),
      closingCash: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}closing_cash'],
      ),
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
    );
  }

  @override
  DayCounts createAlias(String alias) {
    return DayCounts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class DayCount extends DataClass implements Insertable<DayCount> {
  final String businessDate;
  final int? openingCash;
  final int? closingCash;
  final String operationId;
  const DayCount({
    required this.businessDate,
    this.openingCash,
    this.closingCash,
    required this.operationId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['business_date'] = Variable<String>(businessDate);
    if (!nullToAbsent || openingCash != null) {
      map['opening_cash'] = Variable<int>(openingCash);
    }
    if (!nullToAbsent || closingCash != null) {
      map['closing_cash'] = Variable<int>(closingCash);
    }
    map['operation_id'] = Variable<String>(operationId);
    return map;
  }

  DayCountsCompanion toCompanion(bool nullToAbsent) {
    return DayCountsCompanion(
      businessDate: Value(businessDate),
      openingCash: openingCash == null && nullToAbsent
          ? const Value.absent()
          : Value(openingCash),
      closingCash: closingCash == null && nullToAbsent
          ? const Value.absent()
          : Value(closingCash),
      operationId: Value(operationId),
    );
  }

  factory DayCount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayCount(
      businessDate: serializer.fromJson<String>(json['business_date']),
      openingCash: serializer.fromJson<int?>(json['opening_cash']),
      closingCash: serializer.fromJson<int?>(json['closing_cash']),
      operationId: serializer.fromJson<String>(json['operation_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'business_date': serializer.toJson<String>(businessDate),
      'opening_cash': serializer.toJson<int?>(openingCash),
      'closing_cash': serializer.toJson<int?>(closingCash),
      'operation_id': serializer.toJson<String>(operationId),
    };
  }

  DayCount copyWith({
    String? businessDate,
    Value<int?> openingCash = const Value.absent(),
    Value<int?> closingCash = const Value.absent(),
    String? operationId,
  }) => DayCount(
    businessDate: businessDate ?? this.businessDate,
    openingCash: openingCash.present ? openingCash.value : this.openingCash,
    closingCash: closingCash.present ? closingCash.value : this.closingCash,
    operationId: operationId ?? this.operationId,
  );
  DayCount copyWithCompanion(DayCountsCompanion data) {
    return DayCount(
      businessDate: data.businessDate.present
          ? data.businessDate.value
          : this.businessDate,
      openingCash: data.openingCash.present
          ? data.openingCash.value
          : this.openingCash,
      closingCash: data.closingCash.present
          ? data.closingCash.value
          : this.closingCash,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayCount(')
          ..write('businessDate: $businessDate, ')
          ..write('openingCash: $openingCash, ')
          ..write('closingCash: $closingCash, ')
          ..write('operationId: $operationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(businessDate, openingCash, closingCash, operationId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayCount &&
          other.businessDate == this.businessDate &&
          other.openingCash == this.openingCash &&
          other.closingCash == this.closingCash &&
          other.operationId == this.operationId);
}

class DayCountsCompanion extends UpdateCompanion<DayCount> {
  final Value<String> businessDate;
  final Value<int?> openingCash;
  final Value<int?> closingCash;
  final Value<String> operationId;
  final Value<int> rowid;
  const DayCountsCompanion({
    this.businessDate = const Value.absent(),
    this.openingCash = const Value.absent(),
    this.closingCash = const Value.absent(),
    this.operationId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayCountsCompanion.insert({
    required String businessDate,
    this.openingCash = const Value.absent(),
    this.closingCash = const Value.absent(),
    required String operationId,
    this.rowid = const Value.absent(),
  }) : businessDate = Value(businessDate),
       operationId = Value(operationId);
  static Insertable<DayCount> custom({
    Expression<String>? businessDate,
    Expression<int>? openingCash,
    Expression<int>? closingCash,
    Expression<String>? operationId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (businessDate != null) 'business_date': businessDate,
      if (openingCash != null) 'opening_cash': openingCash,
      if (closingCash != null) 'closing_cash': closingCash,
      if (operationId != null) 'operation_id': operationId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayCountsCompanion copyWith({
    Value<String>? businessDate,
    Value<int?>? openingCash,
    Value<int?>? closingCash,
    Value<String>? operationId,
    Value<int>? rowid,
  }) {
    return DayCountsCompanion(
      businessDate: businessDate ?? this.businessDate,
      openingCash: openingCash ?? this.openingCash,
      closingCash: closingCash ?? this.closingCash,
      operationId: operationId ?? this.operationId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (businessDate.present) {
      map['business_date'] = Variable<String>(businessDate.value);
    }
    if (openingCash.present) {
      map['opening_cash'] = Variable<int>(openingCash.value);
    }
    if (closingCash.present) {
      map['closing_cash'] = Variable<int>(closingCash.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayCountsCompanion(')
          ..write('businessDate: $businessDate, ')
          ..write('openingCash: $openingCash, ')
          ..write('closingCash: $closingCash, ')
          ..write('operationId: $operationId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Returns extends Table with TableInfo<Returns, Return> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Returns(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL REFERENCES operations(id)',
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
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (total > 0)',
  );
  static const VerificationMeta _debtAppliedMeta = const VerificationMeta(
    'debtApplied',
  );
  late final GeneratedColumn<int> debtApplied = GeneratedColumn<int>(
    'debt_applied',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (debt_applied >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _refundDueMeta = const VerificationMeta(
    'refundDue',
  );
  late final GeneratedColumn<int> refundDue = GeneratedColumn<int>(
    'refund_due',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (refund_due >= 0 AND total = debt_applied + refund_due)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _cashRefundedMeta = const VerificationMeta(
    'cashRefunded',
  );
  late final GeneratedColumn<int> cashRefunded = GeneratedColumn<int>(
    'cash_refunded',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (cash_refunded >= 0 AND cash_refunded <= refund_due)',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    total,
    debtApplied,
    refundDue,
    cashRefunded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'returns';
  @override
  VerificationContext validateIntegrity(
    Insertable<Return> instance, {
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
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('debt_applied')) {
      context.handle(
        _debtAppliedMeta,
        debtApplied.isAcceptableOrUnknown(
          data['debt_applied']!,
          _debtAppliedMeta,
        ),
      );
    }
    if (data.containsKey('refund_due')) {
      context.handle(
        _refundDueMeta,
        refundDue.isAcceptableOrUnknown(data['refund_due']!, _refundDueMeta),
      );
    }
    if (data.containsKey('cash_refunded')) {
      context.handle(
        _cashRefundedMeta,
        cashRefunded.isAcceptableOrUnknown(
          data['cash_refunded']!,
          _cashRefundedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Return map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Return(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      debtApplied: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}debt_applied'],
      )!,
      refundDue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refund_due'],
      )!,
      cashRefunded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cash_refunded'],
      )!,
    );
  }

  @override
  Returns createAlias(String alias) {
    return Returns(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Return extends DataClass implements Insertable<Return> {
  final String id;
  final String saleId;
  final int total;
  final int debtApplied;
  final int refundDue;
  final int cashRefunded;
  const Return({
    required this.id,
    required this.saleId,
    required this.total,
    required this.debtApplied,
    required this.refundDue,
    required this.cashRefunded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sale_id'] = Variable<String>(saleId);
    map['total'] = Variable<int>(total);
    map['debt_applied'] = Variable<int>(debtApplied);
    map['refund_due'] = Variable<int>(refundDue);
    map['cash_refunded'] = Variable<int>(cashRefunded);
    return map;
  }

  ReturnsCompanion toCompanion(bool nullToAbsent) {
    return ReturnsCompanion(
      id: Value(id),
      saleId: Value(saleId),
      total: Value(total),
      debtApplied: Value(debtApplied),
      refundDue: Value(refundDue),
      cashRefunded: Value(cashRefunded),
    );
  }

  factory Return.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Return(
      id: serializer.fromJson<String>(json['id']),
      saleId: serializer.fromJson<String>(json['sale_id']),
      total: serializer.fromJson<int>(json['total']),
      debtApplied: serializer.fromJson<int>(json['debt_applied']),
      refundDue: serializer.fromJson<int>(json['refund_due']),
      cashRefunded: serializer.fromJson<int>(json['cash_refunded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sale_id': serializer.toJson<String>(saleId),
      'total': serializer.toJson<int>(total),
      'debt_applied': serializer.toJson<int>(debtApplied),
      'refund_due': serializer.toJson<int>(refundDue),
      'cash_refunded': serializer.toJson<int>(cashRefunded),
    };
  }

  Return copyWith({
    String? id,
    String? saleId,
    int? total,
    int? debtApplied,
    int? refundDue,
    int? cashRefunded,
  }) => Return(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    total: total ?? this.total,
    debtApplied: debtApplied ?? this.debtApplied,
    refundDue: refundDue ?? this.refundDue,
    cashRefunded: cashRefunded ?? this.cashRefunded,
  );
  Return copyWithCompanion(ReturnsCompanion data) {
    return Return(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      total: data.total.present ? data.total.value : this.total,
      debtApplied: data.debtApplied.present
          ? data.debtApplied.value
          : this.debtApplied,
      refundDue: data.refundDue.present ? data.refundDue.value : this.refundDue,
      cashRefunded: data.cashRefunded.present
          ? data.cashRefunded.value
          : this.cashRefunded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Return(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('total: $total, ')
          ..write('debtApplied: $debtApplied, ')
          ..write('refundDue: $refundDue, ')
          ..write('cashRefunded: $cashRefunded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, saleId, total, debtApplied, refundDue, cashRefunded);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Return &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.total == this.total &&
          other.debtApplied == this.debtApplied &&
          other.refundDue == this.refundDue &&
          other.cashRefunded == this.cashRefunded);
}

class ReturnsCompanion extends UpdateCompanion<Return> {
  final Value<String> id;
  final Value<String> saleId;
  final Value<int> total;
  final Value<int> debtApplied;
  final Value<int> refundDue;
  final Value<int> cashRefunded;
  final Value<int> rowid;
  const ReturnsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.total = const Value.absent(),
    this.debtApplied = const Value.absent(),
    this.refundDue = const Value.absent(),
    this.cashRefunded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReturnsCompanion.insert({
    required String id,
    required String saleId,
    required int total,
    this.debtApplied = const Value.absent(),
    this.refundDue = const Value.absent(),
    this.cashRefunded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       saleId = Value(saleId),
       total = Value(total);
  static Insertable<Return> custom({
    Expression<String>? id,
    Expression<String>? saleId,
    Expression<int>? total,
    Expression<int>? debtApplied,
    Expression<int>? refundDue,
    Expression<int>? cashRefunded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (total != null) 'total': total,
      if (debtApplied != null) 'debt_applied': debtApplied,
      if (refundDue != null) 'refund_due': refundDue,
      if (cashRefunded != null) 'cash_refunded': cashRefunded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReturnsCompanion copyWith({
    Value<String>? id,
    Value<String>? saleId,
    Value<int>? total,
    Value<int>? debtApplied,
    Value<int>? refundDue,
    Value<int>? cashRefunded,
    Value<int>? rowid,
  }) {
    return ReturnsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      total: total ?? this.total,
      debtApplied: debtApplied ?? this.debtApplied,
      refundDue: refundDue ?? this.refundDue,
      cashRefunded: cashRefunded ?? this.cashRefunded,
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
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (debtApplied.present) {
      map['debt_applied'] = Variable<int>(debtApplied.value);
    }
    if (refundDue.present) {
      map['refund_due'] = Variable<int>(refundDue.value);
    }
    if (cashRefunded.present) {
      map['cash_refunded'] = Variable<int>(cashRefunded.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReturnsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('total: $total, ')
          ..write('debtApplied: $debtApplied, ')
          ..write('refundDue: $refundDue, ')
          ..write('cashRefunded: $cashRefunded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ReturnLines extends Table with TableInfo<ReturnLines, ReturnLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ReturnLines(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _returnIdMeta = const VerificationMeta(
    'returnId',
  );
  late final GeneratedColumn<String> returnId = GeneratedColumn<String>(
    'return_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES returns(id)',
  );
  static const VerificationMeta _saleLineIdMeta = const VerificationMeta(
    'saleLineId',
  );
  late final GeneratedColumn<String> saleLineId = GeneratedColumn<String>(
    'sale_line_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES sale_lines(id)',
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
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (reason IN (\'damaged\', \'expired\', \'wrong_item\', \'customer_changed_mind\'))',
  );
  static const VerificationMeta _resalableMeta = const VerificationMeta(
    'resalable',
  );
  late final GeneratedColumn<int> resalable = GeneratedColumn<int>(
    'resalable',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (resalable IN (0, 1))',
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (amount >= 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    returnId,
    saleLineId,
    quantity,
    reason,
    resalable,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'return_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReturnLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('return_id')) {
      context.handle(
        _returnIdMeta,
        returnId.isAcceptableOrUnknown(data['return_id']!, _returnIdMeta),
      );
    } else if (isInserting) {
      context.missing(_returnIdMeta);
    }
    if (data.containsKey('sale_line_id')) {
      context.handle(
        _saleLineIdMeta,
        saleLineId.isAcceptableOrUnknown(
          data['sale_line_id']!,
          _saleLineIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_saleLineIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('resalable')) {
      context.handle(
        _resalableMeta,
        resalable.isAcceptableOrUnknown(data['resalable']!, _resalableMeta),
      );
    } else if (isInserting) {
      context.missing(_resalableMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReturnLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReturnLine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      returnId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}return_id'],
      )!,
      saleLineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_line_id'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      resalable: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resalable'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  ReturnLines createAlias(String alias) {
    return ReturnLines(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class ReturnLine extends DataClass implements Insertable<ReturnLine> {
  final String id;
  final String returnId;
  final String saleLineId;
  final int quantity;
  final String reason;
  final int resalable;
  final int amount;
  const ReturnLine({
    required this.id,
    required this.returnId,
    required this.saleLineId,
    required this.quantity,
    required this.reason,
    required this.resalable,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['return_id'] = Variable<String>(returnId);
    map['sale_line_id'] = Variable<String>(saleLineId);
    map['quantity'] = Variable<int>(quantity);
    map['reason'] = Variable<String>(reason);
    map['resalable'] = Variable<int>(resalable);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  ReturnLinesCompanion toCompanion(bool nullToAbsent) {
    return ReturnLinesCompanion(
      id: Value(id),
      returnId: Value(returnId),
      saleLineId: Value(saleLineId),
      quantity: Value(quantity),
      reason: Value(reason),
      resalable: Value(resalable),
      amount: Value(amount),
    );
  }

  factory ReturnLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReturnLine(
      id: serializer.fromJson<String>(json['id']),
      returnId: serializer.fromJson<String>(json['return_id']),
      saleLineId: serializer.fromJson<String>(json['sale_line_id']),
      quantity: serializer.fromJson<int>(json['quantity']),
      reason: serializer.fromJson<String>(json['reason']),
      resalable: serializer.fromJson<int>(json['resalable']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'return_id': serializer.toJson<String>(returnId),
      'sale_line_id': serializer.toJson<String>(saleLineId),
      'quantity': serializer.toJson<int>(quantity),
      'reason': serializer.toJson<String>(reason),
      'resalable': serializer.toJson<int>(resalable),
      'amount': serializer.toJson<int>(amount),
    };
  }

  ReturnLine copyWith({
    String? id,
    String? returnId,
    String? saleLineId,
    int? quantity,
    String? reason,
    int? resalable,
    int? amount,
  }) => ReturnLine(
    id: id ?? this.id,
    returnId: returnId ?? this.returnId,
    saleLineId: saleLineId ?? this.saleLineId,
    quantity: quantity ?? this.quantity,
    reason: reason ?? this.reason,
    resalable: resalable ?? this.resalable,
    amount: amount ?? this.amount,
  );
  ReturnLine copyWithCompanion(ReturnLinesCompanion data) {
    return ReturnLine(
      id: data.id.present ? data.id.value : this.id,
      returnId: data.returnId.present ? data.returnId.value : this.returnId,
      saleLineId: data.saleLineId.present
          ? data.saleLineId.value
          : this.saleLineId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      reason: data.reason.present ? data.reason.value : this.reason,
      resalable: data.resalable.present ? data.resalable.value : this.resalable,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReturnLine(')
          ..write('id: $id, ')
          ..write('returnId: $returnId, ')
          ..write('saleLineId: $saleLineId, ')
          ..write('quantity: $quantity, ')
          ..write('reason: $reason, ')
          ..write('resalable: $resalable, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    returnId,
    saleLineId,
    quantity,
    reason,
    resalable,
    amount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReturnLine &&
          other.id == this.id &&
          other.returnId == this.returnId &&
          other.saleLineId == this.saleLineId &&
          other.quantity == this.quantity &&
          other.reason == this.reason &&
          other.resalable == this.resalable &&
          other.amount == this.amount);
}

class ReturnLinesCompanion extends UpdateCompanion<ReturnLine> {
  final Value<String> id;
  final Value<String> returnId;
  final Value<String> saleLineId;
  final Value<int> quantity;
  final Value<String> reason;
  final Value<int> resalable;
  final Value<int> amount;
  final Value<int> rowid;
  const ReturnLinesCompanion({
    this.id = const Value.absent(),
    this.returnId = const Value.absent(),
    this.saleLineId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.reason = const Value.absent(),
    this.resalable = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReturnLinesCompanion.insert({
    required String id,
    required String returnId,
    required String saleLineId,
    required int quantity,
    required String reason,
    required int resalable,
    required int amount,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       returnId = Value(returnId),
       saleLineId = Value(saleLineId),
       quantity = Value(quantity),
       reason = Value(reason),
       resalable = Value(resalable),
       amount = Value(amount);
  static Insertable<ReturnLine> custom({
    Expression<String>? id,
    Expression<String>? returnId,
    Expression<String>? saleLineId,
    Expression<int>? quantity,
    Expression<String>? reason,
    Expression<int>? resalable,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (returnId != null) 'return_id': returnId,
      if (saleLineId != null) 'sale_line_id': saleLineId,
      if (quantity != null) 'quantity': quantity,
      if (reason != null) 'reason': reason,
      if (resalable != null) 'resalable': resalable,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReturnLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? returnId,
    Value<String>? saleLineId,
    Value<int>? quantity,
    Value<String>? reason,
    Value<int>? resalable,
    Value<int>? amount,
    Value<int>? rowid,
  }) {
    return ReturnLinesCompanion(
      id: id ?? this.id,
      returnId: returnId ?? this.returnId,
      saleLineId: saleLineId ?? this.saleLineId,
      quantity: quantity ?? this.quantity,
      reason: reason ?? this.reason,
      resalable: resalable ?? this.resalable,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (returnId.present) {
      map['return_id'] = Variable<String>(returnId.value);
    }
    if (saleLineId.present) {
      map['sale_line_id'] = Variable<String>(saleLineId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (resalable.present) {
      map['resalable'] = Variable<int>(resalable.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReturnLinesCompanion(')
          ..write('id: $id, ')
          ..write('returnId: $returnId, ')
          ..write('saleLineId: $saleLineId, ')
          ..write('quantity: $quantity, ')
          ..write('reason: $reason, ')
          ..write('resalable: $resalable, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AppSettings extends Table with TableInfo<AppSettings, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AppSettings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _settingKeyMeta = const VerificationMeta(
    'settingKey',
  );
  late final GeneratedColumn<String> settingKey = GeneratedColumn<String>(
    'setting_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL',
  );
  static const VerificationMeta _settingValueMeta = const VerificationMeta(
    'settingValue',
  );
  late final GeneratedColumn<String> settingValue = GeneratedColumn<String>(
    'setting_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [settingKey, settingValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('setting_key')) {
      context.handle(
        _settingKeyMeta,
        settingKey.isAcceptableOrUnknown(data['setting_key']!, _settingKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_settingKeyMeta);
    }
    if (data.containsKey('setting_value')) {
      context.handle(
        _settingValueMeta,
        settingValue.isAcceptableOrUnknown(
          data['setting_value']!,
          _settingValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_settingValueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {settingKey};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      settingKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setting_key'],
      )!,
      settingValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setting_value'],
      )!,
    );
  }

  @override
  AppSettings createAlias(String alias) {
    return AppSettings(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String settingKey;
  final String settingValue;
  const AppSetting({required this.settingKey, required this.settingValue});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['setting_key'] = Variable<String>(settingKey);
    map['setting_value'] = Variable<String>(settingValue);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      settingKey: Value(settingKey),
      settingValue: Value(settingValue),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      settingKey: serializer.fromJson<String>(json['setting_key']),
      settingValue: serializer.fromJson<String>(json['setting_value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'setting_key': serializer.toJson<String>(settingKey),
      'setting_value': serializer.toJson<String>(settingValue),
    };
  }

  AppSetting copyWith({String? settingKey, String? settingValue}) => AppSetting(
    settingKey: settingKey ?? this.settingKey,
    settingValue: settingValue ?? this.settingValue,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      settingKey: data.settingKey.present
          ? data.settingKey.value
          : this.settingKey,
      settingValue: data.settingValue.present
          ? data.settingValue.value
          : this.settingValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('settingKey: $settingKey, ')
          ..write('settingValue: $settingValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(settingKey, settingValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.settingKey == this.settingKey &&
          other.settingValue == this.settingValue);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> settingKey;
  final Value<String> settingValue;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.settingKey = const Value.absent(),
    this.settingValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String settingKey,
    required String settingValue,
    this.rowid = const Value.absent(),
  }) : settingKey = Value(settingKey),
       settingValue = Value(settingValue);
  static Insertable<AppSetting> custom({
    Expression<String>? settingKey,
    Expression<String>? settingValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (settingKey != null) 'setting_key': settingKey,
      if (settingValue != null) 'setting_value': settingValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? settingKey,
    Value<String>? settingValue,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      settingKey: settingKey ?? this.settingKey,
      settingValue: settingValue ?? this.settingValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (settingKey.present) {
      map['setting_key'] = Variable<String>(settingKey.value);
    }
    if (settingValue.present) {
      map['setting_value'] = Variable<String>(settingValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('settingKey: $settingKey, ')
          ..write('settingValue: $settingValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Refunds extends Table with TableInfo<Refunds, Refund> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Refunds(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL REFERENCES operations(id)',
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES customers(id)',
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (method IN (\'gcash\', \'maya\'))',
  );
  static const VerificationMeta _amountDueMeta = const VerificationMeta(
    'amountDue',
  );
  late final GeneratedColumn<int> amountDue = GeneratedColumn<int>(
    'amount_due',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (amount_due > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [id, customerId, method, amountDue];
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('amount_due')) {
      context.handle(
        _amountDueMeta,
        amountDue.isAcceptableOrUnknown(data['amount_due']!, _amountDueMeta),
      );
    } else if (isInserting) {
      context.missing(_amountDueMeta);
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
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      amountDue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_due'],
      )!,
    );
  }

  @override
  Refunds createAlias(String alias) {
    return Refunds(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Refund extends DataClass implements Insertable<Refund> {
  final String id;
  final String customerId;
  final String method;
  final int amountDue;
  const Refund({
    required this.id,
    required this.customerId,
    required this.method,
    required this.amountDue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['customer_id'] = Variable<String>(customerId);
    map['method'] = Variable<String>(method);
    map['amount_due'] = Variable<int>(amountDue);
    return map;
  }

  RefundsCompanion toCompanion(bool nullToAbsent) {
    return RefundsCompanion(
      id: Value(id),
      customerId: Value(customerId),
      method: Value(method),
      amountDue: Value(amountDue),
    );
  }

  factory Refund.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Refund(
      id: serializer.fromJson<String>(json['id']),
      customerId: serializer.fromJson<String>(json['customer_id']),
      method: serializer.fromJson<String>(json['method']),
      amountDue: serializer.fromJson<int>(json['amount_due']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customer_id': serializer.toJson<String>(customerId),
      'method': serializer.toJson<String>(method),
      'amount_due': serializer.toJson<int>(amountDue),
    };
  }

  Refund copyWith({
    String? id,
    String? customerId,
    String? method,
    int? amountDue,
  }) => Refund(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    method: method ?? this.method,
    amountDue: amountDue ?? this.amountDue,
  );
  Refund copyWithCompanion(RefundsCompanion data) {
    return Refund(
      id: data.id.present ? data.id.value : this.id,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      method: data.method.present ? data.method.value : this.method,
      amountDue: data.amountDue.present ? data.amountDue.value : this.amountDue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Refund(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('method: $method, ')
          ..write('amountDue: $amountDue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, customerId, method, amountDue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Refund &&
          other.id == this.id &&
          other.customerId == this.customerId &&
          other.method == this.method &&
          other.amountDue == this.amountDue);
}

class RefundsCompanion extends UpdateCompanion<Refund> {
  final Value<String> id;
  final Value<String> customerId;
  final Value<String> method;
  final Value<int> amountDue;
  final Value<int> rowid;
  const RefundsCompanion({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.method = const Value.absent(),
    this.amountDue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RefundsCompanion.insert({
    required String id,
    required String customerId,
    required String method,
    required int amountDue,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       customerId = Value(customerId),
       method = Value(method),
       amountDue = Value(amountDue);
  static Insertable<Refund> custom({
    Expression<String>? id,
    Expression<String>? customerId,
    Expression<String>? method,
    Expression<int>? amountDue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerId != null) 'customer_id': customerId,
      if (method != null) 'method': method,
      if (amountDue != null) 'amount_due': amountDue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RefundsCompanion copyWith({
    Value<String>? id,
    Value<String>? customerId,
    Value<String>? method,
    Value<int>? amountDue,
    Value<int>? rowid,
  }) {
    return RefundsCompanion(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      method: method ?? this.method,
      amountDue: amountDue ?? this.amountDue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (amountDue.present) {
      map['amount_due'] = Variable<int>(amountDue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RefundsCompanion(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('method: $method, ')
          ..write('amountDue: $amountDue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Settlements extends Table with TableInfo<Settlements, Settlement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Settlements(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'PRIMARY KEY NOT NULL REFERENCES operations(id)',
  );
  static const VerificationMeta _refundIdMeta = const VerificationMeta(
    'refundId',
  );
  late final GeneratedColumn<String> refundId = GeneratedColumn<String>(
    'refund_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE REFERENCES refunds(id)',
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (method IN (\'gcash\', \'maya\'))',
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (amount > 0)',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    refundId,
    method,
    amount,
    reference,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settlements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Settlement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('refund_id')) {
      context.handle(
        _refundIdMeta,
        refundId.isAcceptableOrUnknown(data['refund_id']!, _refundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_refundIdMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Settlement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Settlement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      refundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}refund_id'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
    );
  }

  @override
  Settlements createAlias(String alias) {
    return Settlements(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Settlement extends DataClass implements Insertable<Settlement> {
  final String id;
  final String refundId;
  final String method;
  final int amount;
  final String? reference;
  const Settlement({
    required this.id,
    required this.refundId,
    required this.method,
    required this.amount,
    this.reference,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['refund_id'] = Variable<String>(refundId);
    map['method'] = Variable<String>(method);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    return map;
  }

  SettlementsCompanion toCompanion(bool nullToAbsent) {
    return SettlementsCompanion(
      id: Value(id),
      refundId: Value(refundId),
      method: Value(method),
      amount: Value(amount),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
    );
  }

  factory Settlement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Settlement(
      id: serializer.fromJson<String>(json['id']),
      refundId: serializer.fromJson<String>(json['refund_id']),
      method: serializer.fromJson<String>(json['method']),
      amount: serializer.fromJson<int>(json['amount']),
      reference: serializer.fromJson<String?>(json['reference']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'refund_id': serializer.toJson<String>(refundId),
      'method': serializer.toJson<String>(method),
      'amount': serializer.toJson<int>(amount),
      'reference': serializer.toJson<String?>(reference),
    };
  }

  Settlement copyWith({
    String? id,
    String? refundId,
    String? method,
    int? amount,
    Value<String?> reference = const Value.absent(),
  }) => Settlement(
    id: id ?? this.id,
    refundId: refundId ?? this.refundId,
    method: method ?? this.method,
    amount: amount ?? this.amount,
    reference: reference.present ? reference.value : this.reference,
  );
  Settlement copyWithCompanion(SettlementsCompanion data) {
    return Settlement(
      id: data.id.present ? data.id.value : this.id,
      refundId: data.refundId.present ? data.refundId.value : this.refundId,
      method: data.method.present ? data.method.value : this.method,
      amount: data.amount.present ? data.amount.value : this.amount,
      reference: data.reference.present ? data.reference.value : this.reference,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Settlement(')
          ..write('id: $id, ')
          ..write('refundId: $refundId, ')
          ..write('method: $method, ')
          ..write('amount: $amount, ')
          ..write('reference: $reference')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, refundId, method, amount, reference);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Settlement &&
          other.id == this.id &&
          other.refundId == this.refundId &&
          other.method == this.method &&
          other.amount == this.amount &&
          other.reference == this.reference);
}

class SettlementsCompanion extends UpdateCompanion<Settlement> {
  final Value<String> id;
  final Value<String> refundId;
  final Value<String> method;
  final Value<int> amount;
  final Value<String?> reference;
  final Value<int> rowid;
  const SettlementsCompanion({
    this.id = const Value.absent(),
    this.refundId = const Value.absent(),
    this.method = const Value.absent(),
    this.amount = const Value.absent(),
    this.reference = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettlementsCompanion.insert({
    required String id,
    required String refundId,
    required String method,
    required int amount,
    this.reference = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       refundId = Value(refundId),
       method = Value(method),
       amount = Value(amount);
  static Insertable<Settlement> custom({
    Expression<String>? id,
    Expression<String>? refundId,
    Expression<String>? method,
    Expression<int>? amount,
    Expression<String>? reference,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (refundId != null) 'refund_id': refundId,
      if (method != null) 'method': method,
      if (amount != null) 'amount': amount,
      if (reference != null) 'reference': reference,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettlementsCompanion copyWith({
    Value<String>? id,
    Value<String>? refundId,
    Value<String>? method,
    Value<int>? amount,
    Value<String?>? reference,
    Value<int>? rowid,
  }) {
    return SettlementsCompanion(
      id: id ?? this.id,
      refundId: refundId ?? this.refundId,
      method: method ?? this.method,
      amount: amount ?? this.amount,
      reference: reference ?? this.reference,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (refundId.present) {
      map['refund_id'] = Variable<String>(refundId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettlementsCompanion(')
          ..write('id: $id, ')
          ..write('refundId: $refundId, ')
          ..write('method: $method, ')
          ..write('amount: $amount, ')
          ..write('reference: $reference, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CostRevisions extends Table with TableInfo<CostRevisions, CostRevision> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CostRevisions(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _partIdMeta = const VerificationMeta('partId');
  late final GeneratedColumn<String> partId = GeneratedColumn<String>(
    'part_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES cost_parts(id)',
  );
  static const VerificationMeta _priorStatusMeta = const VerificationMeta(
    'priorStatus',
  );
  late final GeneratedColumn<String> priorStatus = GeneratedColumn<String>(
    'prior_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _priorCostMeta = const VerificationMeta(
    'priorCost',
  );
  late final GeneratedColumn<int> priorCost = GeneratedColumn<int>(
    'prior_cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _revisedCostMeta = const VerificationMeta(
    'revisedCost',
  );
  late final GeneratedColumn<int> revisedCost = GeneratedColumn<int>(
    'revised_cost',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (revised_cost >= 0)',
  );
  static const VerificationMeta _priorProfitMeta = const VerificationMeta(
    'priorProfit',
  );
  late final GeneratedColumn<int> priorProfit = GeneratedColumn<int>(
    'prior_profit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _revisedProfitMeta = const VerificationMeta(
    'revisedProfit',
  );
  late final GeneratedColumn<int> revisedProfit = GeneratedColumn<int>(
    'revised_profit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    operationId,
    partId,
    priorStatus,
    priorCost,
    revisedCost,
    priorProfit,
    revisedProfit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cost_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CostRevision> instance, {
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
    if (data.containsKey('part_id')) {
      context.handle(
        _partIdMeta,
        partId.isAcceptableOrUnknown(data['part_id']!, _partIdMeta),
      );
    } else if (isInserting) {
      context.missing(_partIdMeta);
    }
    if (data.containsKey('prior_status')) {
      context.handle(
        _priorStatusMeta,
        priorStatus.isAcceptableOrUnknown(
          data['prior_status']!,
          _priorStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_priorStatusMeta);
    }
    if (data.containsKey('prior_cost')) {
      context.handle(
        _priorCostMeta,
        priorCost.isAcceptableOrUnknown(data['prior_cost']!, _priorCostMeta),
      );
    }
    if (data.containsKey('revised_cost')) {
      context.handle(
        _revisedCostMeta,
        revisedCost.isAcceptableOrUnknown(
          data['revised_cost']!,
          _revisedCostMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revisedCostMeta);
    }
    if (data.containsKey('prior_profit')) {
      context.handle(
        _priorProfitMeta,
        priorProfit.isAcceptableOrUnknown(
          data['prior_profit']!,
          _priorProfitMeta,
        ),
      );
    }
    if (data.containsKey('revised_profit')) {
      context.handle(
        _revisedProfitMeta,
        revisedProfit.isAcceptableOrUnknown(
          data['revised_profit']!,
          _revisedProfitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revisedProfitMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {operationId, partId},
  ];
  @override
  CostRevision map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CostRevision(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      partId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_id'],
      )!,
      priorStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prior_status'],
      )!,
      priorCost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prior_cost'],
      ),
      revisedCost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revised_cost'],
      )!,
      priorProfit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prior_profit'],
      ),
      revisedProfit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revised_profit'],
      )!,
    );
  }

  @override
  CostRevisions createAlias(String alias) {
    return CostRevisions(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE (operation_id, part_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CostRevision extends DataClass implements Insertable<CostRevision> {
  final String id;
  final String operationId;
  final String partId;
  final String priorStatus;
  final int? priorCost;
  final int revisedCost;
  final int? priorProfit;
  final int revisedProfit;
  const CostRevision({
    required this.id,
    required this.operationId,
    required this.partId,
    required this.priorStatus,
    this.priorCost,
    required this.revisedCost,
    this.priorProfit,
    required this.revisedProfit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['operation_id'] = Variable<String>(operationId);
    map['part_id'] = Variable<String>(partId);
    map['prior_status'] = Variable<String>(priorStatus);
    if (!nullToAbsent || priorCost != null) {
      map['prior_cost'] = Variable<int>(priorCost);
    }
    map['revised_cost'] = Variable<int>(revisedCost);
    if (!nullToAbsent || priorProfit != null) {
      map['prior_profit'] = Variable<int>(priorProfit);
    }
    map['revised_profit'] = Variable<int>(revisedProfit);
    return map;
  }

  CostRevisionsCompanion toCompanion(bool nullToAbsent) {
    return CostRevisionsCompanion(
      id: Value(id),
      operationId: Value(operationId),
      partId: Value(partId),
      priorStatus: Value(priorStatus),
      priorCost: priorCost == null && nullToAbsent
          ? const Value.absent()
          : Value(priorCost),
      revisedCost: Value(revisedCost),
      priorProfit: priorProfit == null && nullToAbsent
          ? const Value.absent()
          : Value(priorProfit),
      revisedProfit: Value(revisedProfit),
    );
  }

  factory CostRevision.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CostRevision(
      id: serializer.fromJson<String>(json['id']),
      operationId: serializer.fromJson<String>(json['operation_id']),
      partId: serializer.fromJson<String>(json['part_id']),
      priorStatus: serializer.fromJson<String>(json['prior_status']),
      priorCost: serializer.fromJson<int?>(json['prior_cost']),
      revisedCost: serializer.fromJson<int>(json['revised_cost']),
      priorProfit: serializer.fromJson<int?>(json['prior_profit']),
      revisedProfit: serializer.fromJson<int>(json['revised_profit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'operation_id': serializer.toJson<String>(operationId),
      'part_id': serializer.toJson<String>(partId),
      'prior_status': serializer.toJson<String>(priorStatus),
      'prior_cost': serializer.toJson<int?>(priorCost),
      'revised_cost': serializer.toJson<int>(revisedCost),
      'prior_profit': serializer.toJson<int?>(priorProfit),
      'revised_profit': serializer.toJson<int>(revisedProfit),
    };
  }

  CostRevision copyWith({
    String? id,
    String? operationId,
    String? partId,
    String? priorStatus,
    Value<int?> priorCost = const Value.absent(),
    int? revisedCost,
    Value<int?> priorProfit = const Value.absent(),
    int? revisedProfit,
  }) => CostRevision(
    id: id ?? this.id,
    operationId: operationId ?? this.operationId,
    partId: partId ?? this.partId,
    priorStatus: priorStatus ?? this.priorStatus,
    priorCost: priorCost.present ? priorCost.value : this.priorCost,
    revisedCost: revisedCost ?? this.revisedCost,
    priorProfit: priorProfit.present ? priorProfit.value : this.priorProfit,
    revisedProfit: revisedProfit ?? this.revisedProfit,
  );
  CostRevision copyWithCompanion(CostRevisionsCompanion data) {
    return CostRevision(
      id: data.id.present ? data.id.value : this.id,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      partId: data.partId.present ? data.partId.value : this.partId,
      priorStatus: data.priorStatus.present
          ? data.priorStatus.value
          : this.priorStatus,
      priorCost: data.priorCost.present ? data.priorCost.value : this.priorCost,
      revisedCost: data.revisedCost.present
          ? data.revisedCost.value
          : this.revisedCost,
      priorProfit: data.priorProfit.present
          ? data.priorProfit.value
          : this.priorProfit,
      revisedProfit: data.revisedProfit.present
          ? data.revisedProfit.value
          : this.revisedProfit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CostRevision(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('partId: $partId, ')
          ..write('priorStatus: $priorStatus, ')
          ..write('priorCost: $priorCost, ')
          ..write('revisedCost: $revisedCost, ')
          ..write('priorProfit: $priorProfit, ')
          ..write('revisedProfit: $revisedProfit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    operationId,
    partId,
    priorStatus,
    priorCost,
    revisedCost,
    priorProfit,
    revisedProfit,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CostRevision &&
          other.id == this.id &&
          other.operationId == this.operationId &&
          other.partId == this.partId &&
          other.priorStatus == this.priorStatus &&
          other.priorCost == this.priorCost &&
          other.revisedCost == this.revisedCost &&
          other.priorProfit == this.priorProfit &&
          other.revisedProfit == this.revisedProfit);
}

class CostRevisionsCompanion extends UpdateCompanion<CostRevision> {
  final Value<String> id;
  final Value<String> operationId;
  final Value<String> partId;
  final Value<String> priorStatus;
  final Value<int?> priorCost;
  final Value<int> revisedCost;
  final Value<int?> priorProfit;
  final Value<int> revisedProfit;
  final Value<int> rowid;
  const CostRevisionsCompanion({
    this.id = const Value.absent(),
    this.operationId = const Value.absent(),
    this.partId = const Value.absent(),
    this.priorStatus = const Value.absent(),
    this.priorCost = const Value.absent(),
    this.revisedCost = const Value.absent(),
    this.priorProfit = const Value.absent(),
    this.revisedProfit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CostRevisionsCompanion.insert({
    required String id,
    required String operationId,
    required String partId,
    required String priorStatus,
    this.priorCost = const Value.absent(),
    required int revisedCost,
    this.priorProfit = const Value.absent(),
    required int revisedProfit,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       operationId = Value(operationId),
       partId = Value(partId),
       priorStatus = Value(priorStatus),
       revisedCost = Value(revisedCost),
       revisedProfit = Value(revisedProfit);
  static Insertable<CostRevision> custom({
    Expression<String>? id,
    Expression<String>? operationId,
    Expression<String>? partId,
    Expression<String>? priorStatus,
    Expression<int>? priorCost,
    Expression<int>? revisedCost,
    Expression<int>? priorProfit,
    Expression<int>? revisedProfit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operationId != null) 'operation_id': operationId,
      if (partId != null) 'part_id': partId,
      if (priorStatus != null) 'prior_status': priorStatus,
      if (priorCost != null) 'prior_cost': priorCost,
      if (revisedCost != null) 'revised_cost': revisedCost,
      if (priorProfit != null) 'prior_profit': priorProfit,
      if (revisedProfit != null) 'revised_profit': revisedProfit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CostRevisionsCompanion copyWith({
    Value<String>? id,
    Value<String>? operationId,
    Value<String>? partId,
    Value<String>? priorStatus,
    Value<int?>? priorCost,
    Value<int>? revisedCost,
    Value<int?>? priorProfit,
    Value<int>? revisedProfit,
    Value<int>? rowid,
  }) {
    return CostRevisionsCompanion(
      id: id ?? this.id,
      operationId: operationId ?? this.operationId,
      partId: partId ?? this.partId,
      priorStatus: priorStatus ?? this.priorStatus,
      priorCost: priorCost ?? this.priorCost,
      revisedCost: revisedCost ?? this.revisedCost,
      priorProfit: priorProfit ?? this.priorProfit,
      revisedProfit: revisedProfit ?? this.revisedProfit,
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
    if (partId.present) {
      map['part_id'] = Variable<String>(partId.value);
    }
    if (priorStatus.present) {
      map['prior_status'] = Variable<String>(priorStatus.value);
    }
    if (priorCost.present) {
      map['prior_cost'] = Variable<int>(priorCost.value);
    }
    if (revisedCost.present) {
      map['revised_cost'] = Variable<int>(revisedCost.value);
    }
    if (priorProfit.present) {
      map['prior_profit'] = Variable<int>(priorProfit.value);
    }
    if (revisedProfit.present) {
      map['revised_profit'] = Variable<int>(revisedProfit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CostRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('partId: $partId, ')
          ..write('priorStatus: $priorStatus, ')
          ..write('priorCost: $priorCost, ')
          ..write('revisedCost: $revisedCost, ')
          ..write('priorProfit: $priorProfit, ')
          ..write('revisedProfit: $revisedProfit, ')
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
  late final Customers customers = Customers(this);
  late final Sales sales = Sales(this);
  late final SaleLines saleLines = SaleLines(this);
  late final Index soldUnit = Index(
    'sold_unit',
    'CREATE INDEX sold_unit ON sale_lines (unit_id)',
  );
  late final CostParts costParts = CostParts(this);
  late final Payments payments = Payments(this);
  late final Purchases purchases = Purchases(this);
  late final PurchaseLines purchaseLines = PurchaseLines(this);
  late final Index purchasedUnit = Index(
    'purchased_unit',
    'CREATE INDEX purchased_unit ON purchase_lines (unit_id)',
  );
  late final PriceChanges priceChanges = PriceChanges(this);
  late final Index unitPriceChanges = Index(
    'unit_price_changes',
    'CREATE INDEX unit_price_changes ON price_changes (unit_id, operation_id)',
  );
  late final StockMoves stockMoves = StockMoves(this);
  late final Index stockHistory = Index(
    'stock_history',
    'CREATE INDEX stock_history ON stock_moves (product_id, operation_id)',
  );
  late final DebtEntries debtEntries = DebtEntries(this);
  late final Index customerDebt = Index(
    'customer_debt',
    'CREATE INDEX customer_debt ON debt_entries (customer_id, operation_id)',
  );
  late final Expenses expenses = Expenses(this);
  late final OwnerMoves ownerMoves = OwnerMoves(this);
  late final DayCounts dayCounts = DayCounts(this);
  late final Returns returns = Returns(this);
  late final ReturnLines returnLines = ReturnLines(this);
  late final AppSettings appSettings = AppSettings(this);
  late final Refunds refunds = Refunds(this);
  late final Settlements settlements = Settlements(this);
  late final CostRevisions costRevisions = CostRevisions(this);
  Selectable<CatalogRowsResult> catalogRows() {
    return customSelect(
      'SELECT u.id, u.product_id, p.name, u.price, p.tracked, u.label, u.pieces_per_unit, p.category, p.favorite, p.image_key, p.low_stock_threshold, u.barcode, p.archived_at, (SELECT SUM(m.pieces_delta) FROM stock_moves AS m WHERE m.product_id = p.id) AS available FROM units AS u JOIN products AS p ON u.product_id = p.id ORDER BY p.favorite DESC, p.name, u.pieces_per_unit ASC',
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
        archivedAt: row.readNullable<int>('archived_at'),
        available: row.readNullable<int>('available'),
      ),
    );
  }

  Selectable<ProductStockLedgerResult> productStockLedger() {
    return customSelect(
      'SELECT m.product_id, m.pieces_delta, m.value_delta FROM stock_moves AS m JOIN operations AS o ON o.id = m.operation_id ORDER BY o.seq ASC, m."rowid" ASC',
      variables: [],
      readsFrom: {this.stockMoves, this.operations},
    ).map(
      (QueryRow row) => ProductStockLedgerResult(
        productId: row.read<String>('product_id'),
        piecesDelta: row.read<int>('pieces_delta'),
        valueDelta: row.readNullable<int>('value_delta'),
      ),
    );
  }

  Selectable<LatestPurchaseLinesResult> latestPurchaseLines() {
    return customSelect(
      'SELECT pl.product_id, pl.cost_total, pl.quantity * pl.factor AS pieces FROM purchase_lines AS pl JOIN operations AS o ON o.id = pl.purchase_id ORDER BY o.seq ASC, pl.position ASC',
      variables: [],
      readsFrom: {this.purchaseLines, this.operations},
    ).map(
      (QueryRow row) => LatestPurchaseLinesResult(
        productId: row.read<String>('product_id'),
        costTotal: row.read<int>('cost_total'),
        pieces: row.read<int>('pieces'),
      ),
    );
  }

  Selectable<int> dailyCashPurchases(String businessDate) {
    return customSelect(
      'SELECT COALESCE(SUM(CASE WHEN p.method = \'cash\' THEN p.total ELSE 0 END), 0) AS cash_purchases FROM operations AS o JOIN purchases AS p ON p.id = o.id WHERE o.kind = \'purchase\' AND o.business_date = ?1',
      variables: [Variable<String>(businessDate)],
      readsFrom: {this.purchases, this.operations},
    ).map((QueryRow row) => row.read<int>('cash_purchases'));
  }

  Selectable<int> dailyInventoryLosses(String businessDate) {
    return customSelect(
      'SELECT COALESCE(SUM(CASE WHEN m.value_delta IS NOT NULL AND m.value_delta < 0 THEN -m.value_delta ELSE 0 END), 0) AS loss_total FROM operations AS o JOIN stock_moves AS m ON m.operation_id = o.id WHERE o.kind = \'stock_adjustment\' AND m.adjustment_kind IN (\'expired\', \'damaged\', \'missing\') AND o.business_date = ?1',
      variables: [Variable<String>(businessDate)],
      readsFrom: {this.stockMoves, this.operations},
    ).map((QueryRow row) => row.read<int>('loss_total'));
  }

  Selectable<StockAdjustmentHistoryResult> stockAdjustmentHistory() {
    return customSelect(
      'SELECT o.id, o.seq, o.recorded_at, o.business_date, o.reason_code, o.notes, m.product_id, p.name AS product_name, m.pieces_delta, m.value_delta FROM operations AS o JOIN stock_moves AS m ON m.operation_id = o.id JOIN products AS p ON p.id = m.product_id WHERE o.kind = \'stock_adjustment\' ORDER BY o.seq DESC',
      variables: [],
      readsFrom: {this.operations, this.stockMoves, this.products},
    ).map(
      (QueryRow row) => StockAdjustmentHistoryResult(
        id: row.read<String>('id'),
        seq: row.read<int>('seq'),
        recordedAt: row.read<int>('recorded_at'),
        businessDate: row.read<String>('business_date'),
        reasonCode: row.readNullable<String>('reason_code'),
        notes: row.readNullable<String>('notes'),
        productId: row.read<String>('product_id'),
        productName: row.read<String>('product_name'),
        piecesDelta: row.read<int>('pieces_delta'),
        valueDelta: row.readNullable<int>('value_delta'),
      ),
    );
  }

  Selectable<CustomerRowsResult> customerRows() {
    return customSelect(
      'SELECT c.id, c.nickname, c.mobile, c.address, c.notes, c.credit_limit, c.archived_at, COALESCE((SELECT SUM(d.amount_delta) FROM debt_entries AS d WHERE d.customer_id = c.id), 0) AS balance FROM customers AS c ORDER BY lower(c.nickname) ASC',
      variables: [],
      readsFrom: {this.customers, this.debtEntries},
    ).map(
      (QueryRow row) => CustomerRowsResult(
        id: row.read<String>('id'),
        nickname: row.read<String>('nickname'),
        mobile: row.readNullable<String>('mobile'),
        address: row.readNullable<String>('address'),
        notes: row.readNullable<String>('notes'),
        creditLimit: row.readNullable<int>('credit_limit'),
        archivedAt: row.readNullable<int>('archived_at'),
        balance: row.read<int>('balance'),
      ),
    );
  }

  Selectable<CustomerActivityResult> customerActivity(String customerId) {
    return customSelect(
      'SELECT o.id, o.seq, o.recorded_at, o.business_date, o.reason_code, o.notes, d.customer_id, d.kind, d.amount_delta, d.limit_override, p.method AS payment_method, p.received AS payment_received, p.change_given AS payment_change, (SELECT rev.id FROM operations AS rev WHERE rev.reverses_id = o.id LIMIT 1) AS reversed_by_id FROM operations AS o JOIN debt_entries AS d ON d.operation_id = o.id LEFT JOIN payments AS p ON p.id = o.id WHERE d.customer_id = ?1 ORDER BY o.seq DESC',
      variables: [Variable<String>(customerId)],
      readsFrom: {this.operations, this.debtEntries, this.payments},
    ).map(
      (QueryRow row) => CustomerActivityResult(
        id: row.read<String>('id'),
        seq: row.read<int>('seq'),
        recordedAt: row.read<int>('recorded_at'),
        businessDate: row.read<String>('business_date'),
        reasonCode: row.readNullable<String>('reason_code'),
        notes: row.readNullable<String>('notes'),
        customerId: row.read<String>('customer_id'),
        kind: row.read<String>('kind'),
        amountDelta: row.read<int>('amount_delta'),
        limitOverride: row.read<int>('limit_override'),
        paymentMethod: row.readNullable<String>('payment_method'),
        paymentReceived: row.readNullable<int>('payment_received'),
        paymentChange: row.readNullable<int>('payment_change'),
        reversedById: row.readNullable<String>('reversed_by_id'),
      ),
    );
  }

  Selectable<int> totalOutstandingUtang() {
    return customSelect(
      'SELECT COALESCE(SUM(amount_delta), 0) AS total_utang FROM debt_entries',
      variables: [],
      readsFrom: {this.debtEntries},
    ).map((QueryRow row) => row.read<int>('total_utang'));
  }

  Selectable<int> dailyCashRepayments(String businessDate) {
    return customSelect(
      'SELECT COALESCE(SUM(CASE WHEN o.kind = \'repayment\' AND p.method = \'cash\' THEN p.applied ELSE 0 END), 0) - COALESCE(SUM(CASE WHEN o.kind = \'repayment_reversal\' AND orig_p.method = \'cash\' THEN orig_p.applied ELSE 0 END), 0) AS net_cash_repayments FROM operations AS o LEFT JOIN payments AS p ON p.id = o.id LEFT JOIN payments AS orig_p ON orig_p.id = o.reverses_id WHERE o.kind IN (\'repayment\', \'repayment_reversal\') AND o.business_date = ?1',
      variables: [Variable<String>(businessDate)],
      readsFrom: {this.operations, this.payments},
    ).map((QueryRow row) => row.read<int>('net_cash_repayments'));
  }

  Selectable<DailyExpensesSummaryResult> dailyExpensesSummary(
    String businessDate,
  ) {
    return customSelect(
      'SELECT COALESCE(SUM(e.amount), 0) AS total_expenses, COALESCE(SUM(CASE WHEN e.method = \'cash\' THEN e.amount ELSE 0 END), 0) AS cash_expenses FROM operations AS o JOIN expenses AS e ON e.id = o.id WHERE o.kind = \'expense\' AND o.business_date = ?1 AND NOT EXISTS (SELECT 1 AS _c0 FROM operations AS ec WHERE ec.kind = \'expense_correction\' AND ec.reverses_id = o.id)',
      variables: [Variable<String>(businessDate)],
      readsFrom: {this.expenses, this.operations},
    ).map(
      (QueryRow row) => DailyExpensesSummaryResult(
        totalExpenses: row.read<int>('total_expenses'),
        cashExpenses: row.read<int>('cash_expenses'),
      ),
    );
  }

  Selectable<ExpenseHistoryResult> expenseHistory() {
    return customSelect(
      'SELECT o.id, o.seq, o.recorded_at, o.business_date, e.category, e.method, e.amount, e.notes FROM operations AS o JOIN expenses AS e ON e.id = o.id WHERE o.kind = \'expense\' AND NOT EXISTS (SELECT 1 AS _c0 FROM operations AS ec WHERE ec.kind = \'expense_correction\' AND ec.reverses_id = o.id) ORDER BY o.seq DESC',
      variables: [],
      readsFrom: {this.operations, this.expenses},
    ).map(
      (QueryRow row) => ExpenseHistoryResult(
        id: row.read<String>('id'),
        seq: row.read<int>('seq'),
        recordedAt: row.read<int>('recorded_at'),
        businessDate: row.read<String>('business_date'),
        category: row.read<String>('category'),
        method: row.read<String>('method'),
        amount: row.read<int>('amount'),
        notes: row.readNullable<String>('notes'),
      ),
    );
  }

  Selectable<DailyOwnerMovesSummaryResult> dailyOwnerMovesSummary(
    String businessDate,
  ) {
    return customSelect(
      'SELECT COALESCE(SUM(CASE WHEN m.kind = \'capital_in\' THEN m.amount ELSE 0 END), 0) AS capital_in, COALESCE(SUM(CASE WHEN m.kind = \'cash_withdrawal\' THEN m.amount ELSE 0 END), 0) AS cash_withdrawal, COALESCE(SUM(CASE WHEN m.kind = \'personal_consumption\' AND m.amount IS NOT NULL THEN m.amount ELSE 0 END), 0) AS withdrawal_in_kind FROM operations AS o JOIN owner_moves AS m ON m.id = o.id WHERE o.kind = \'owner_move\' AND o.business_date = ?1',
      variables: [Variable<String>(businessDate)],
      readsFrom: {this.ownerMoves, this.operations},
    ).map(
      (QueryRow row) => DailyOwnerMovesSummaryResult(
        capitalIn: row.read<int>('capital_in'),
        cashWithdrawal: row.read<int>('cash_withdrawal'),
        withdrawalInKind: row.read<int>('withdrawal_in_kind'),
      ),
    );
  }

  Selectable<OwnerMoveHistoryResult> ownerMoveHistory() {
    return customSelect(
      'SELECT o.id, o.seq, o.recorded_at, o.business_date, m.kind, m.amount, m.notes, sm.product_id, p.name AS product_name, sm.pieces_delta FROM operations AS o JOIN owner_moves AS m ON m.id = o.id LEFT JOIN stock_moves AS sm ON sm.id = m.stock_move_id LEFT JOIN products AS p ON p.id = sm.product_id WHERE o.kind = \'owner_move\' ORDER BY o.seq DESC',
      variables: [],
      readsFrom: {
        this.operations,
        this.ownerMoves,
        this.stockMoves,
        this.products,
      },
    ).map(
      (QueryRow row) => OwnerMoveHistoryResult(
        id: row.read<String>('id'),
        seq: row.read<int>('seq'),
        recordedAt: row.read<int>('recorded_at'),
        businessDate: row.read<String>('business_date'),
        kind: row.read<String>('kind'),
        amount: row.readNullable<int>('amount'),
        notes: row.readNullable<String>('notes'),
        productId: row.readNullable<String>('product_id'),
        productName: row.readNullable<String>('product_name'),
        piecesDelta: row.readNullable<int>('pieces_delta'),
      ),
    );
  }

  Selectable<DayCount> dayCountForDate(String businessDate) {
    return customSelect(
      'SELECT business_date, opening_cash, closing_cash, operation_id FROM day_counts WHERE business_date = ?1',
      variables: [Variable<String>(businessDate)],
      readsFrom: {this.dayCounts},
    ).asyncMap(this.dayCounts.mapFromRow);
  }

  Selectable<LatestReceiptResult> latestReceipt() {
    return customSelect(
      'SELECT o.id, o.seq, s.total, COALESCE(p.received, 0) AS received, COALESCE(p.change_given, 0) AS change_given FROM operations AS o JOIN sales AS s ON s.id = o.id LEFT JOIN payments AS p ON p.id = o.id ORDER BY o.seq DESC LIMIT 1',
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
      'SELECT COUNT(s.id) AS sale_count, COALESCE(SUM(s.total), 0) AS sales_total, COALESCE(SUM(CASE WHEN p.method = \'cash\' THEN p.applied ELSE 0 END), 0) AS cash_applied, COALESCE(SUM(CASE WHEN p.method = \'gcash\' THEN p.applied ELSE 0 END), 0) AS gcash_total, COALESCE(SUM(CASE WHEN p.method = \'maya\' THEN p.applied ELSE 0 END), 0) AS maya_total FROM operations AS o JOIN sales AS s ON s.id = o.id LEFT JOIN payments AS p ON p.id = o.id WHERE o.kind = \'sale\' AND o.business_date = ?1 AND NOT EXISTS (SELECT 1 AS _c0 FROM operations AS v WHERE v.kind = \'sale_void\' AND v.reverses_id = o.id)',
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
      'SELECT COALESCE(SUM(CASE WHEN EXISTS (SELECT 1 AS _c0 FROM cost_revisions AS cr WHERE cr.part_id = c.id) THEN (SELECT cr.revised_profit FROM cost_revisions AS cr JOIN operations AS ro ON ro.id = cr.operation_id WHERE cr.part_id = c.id ORDER BY ro.seq DESC LIMIT 1) WHEN c.status = \'known\' THEN c.revenue - c.cost_total ELSE 0 END), 0) AS known_profit, COALESCE(SUM(CASE WHEN EXISTS (SELECT 1 AS _c1 FROM cost_revisions AS cr WHERE cr.part_id = c.id) THEN 0 WHEN c.status != \'known\' THEN c.revenue ELSE 0 END), 0) AS unknown_cost_sales FROM operations AS o JOIN sale_lines AS l ON l.sale_id = o.id JOIN cost_parts AS c ON c.line_id = l.id WHERE o.kind = \'sale\' AND o.business_date = ?1 AND NOT EXISTS (SELECT 1 AS _c2 FROM operations AS v WHERE v.kind = \'sale_void\' AND v.reverses_id = o.id)',
      variables: [Variable<String>(businessDate)],
      readsFrom: {
        this.costRevisions,
        this.costParts,
        this.operations,
        this.saleLines,
      },
    ).map(
      (QueryRow row) => DailyCostSummaryResult(
        knownProfit: row.read<int>('known_profit'),
        unknownCostSales: row.read<int>('unknown_cost_sales'),
      ),
    );
  }

  Selectable<DailyReturnsSummaryResult> dailyReturnsSummary(
    String businessDate,
  ) {
    return customSelect(
      'SELECT COALESCE(SUM(r.total), 0) AS returns_total, COALESCE(SUM(r.cash_refunded), 0) AS cash_refunded FROM operations AS o JOIN returns AS r ON r.id = o.id WHERE o.kind = \'sale_return\' AND o.business_date = ?1',
      variables: [Variable<String>(businessDate)],
      readsFrom: {this.returns, this.operations},
    ).map(
      (QueryRow row) => DailyReturnsSummaryResult(
        returnsTotal: row.read<int>('returns_total'),
        cashRefunded: row.read<int>('cash_refunded'),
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
    customers,
    sales,
    saleLines,
    soldUnit,
    costParts,
    payments,
    purchases,
    purchaseLines,
    purchasedUnit,
    priceChanges,
    unitPriceChanges,
    stockMoves,
    stockHistory,
    debtEntries,
    customerDebt,
    expenses,
    ownerMoves,
    dayCounts,
    returns,
    returnLines,
    appSettings,
    refunds,
    settlements,
    costRevisions,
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
  Value<String?> reasonCode,
  Value<String?> notes,
  Value<String?> reversesId,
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
  Value<String?> reasonCode,
  Value<String?> notes,
  Value<String?> reversesId,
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

  static Operations _reversesIdTable(_$StoreDatabase db) =>
      db.operations.createAlias('operations__reverses_id__operations__id');

  $OperationsProcessedTableManager? get reversesId {
    final $_column = $_itemColumn<String>('reverses_id');
    if ($_column == null) return null;
    final manager = $OperationsTableManager(
      $_db,
      $_db.operations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reversesIdTable($_db));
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

  static MultiTypedResultKey<Payments, List<Payment>> _paymentsRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: 'operations__id__payments__id',
  );

  $PaymentsProcessedTableManager get paymentsRefs {
    final manager = $PaymentsTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.id.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Purchases, List<Purchase>> _purchasesRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.purchases,
    aliasName: 'operations__id__purchases__id',
  );

  $PurchasesProcessedTableManager get purchasesRefs {
    final manager = $PurchasesTableManager(
      $_db,
      $_db.purchases,
    ).filter((f) => f.id.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_purchasesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<PriceChanges, List<PriceChange>>
  _priceChangesRefsTable(_$StoreDatabase db) => MultiTypedResultKey.fromTable(
    db.priceChanges,
    aliasName: 'operations__id__price_changes__operation_id',
  );

  $PriceChangesProcessedTableManager get priceChangesRefs {
    final manager = $PriceChangesTableManager(
      $_db,
      $_db.priceChanges,
    ).filter((f) => f.operationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_priceChangesRefsTable($_db));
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

  static MultiTypedResultKey<DebtEntries, List<DebtEntry>>
  _debtEntriesRefsTable(_$StoreDatabase db) => MultiTypedResultKey.fromTable(
    db.debtEntries,
    aliasName: 'operations__id__debt_entries__operation_id',
  );

  $DebtEntriesProcessedTableManager get debtEntriesRefs {
    final manager = $DebtEntriesTableManager(
      $_db,
      $_db.debtEntries,
    ).filter((f) => f.operationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_debtEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Expenses, List<Expense>> _expensesRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'operations__id__expenses__id',
  );

  $ExpensesProcessedTableManager get expensesRefs {
    final manager = $ExpensesTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.id.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<OwnerMoves, List<OwnerMove>> _ownerMovesRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.ownerMoves,
    aliasName: 'operations__id__owner_moves__id',
  );

  $OwnerMovesProcessedTableManager get ownerMovesRefs {
    final manager = $OwnerMovesTableManager(
      $_db,
      $_db.ownerMoves,
    ).filter((f) => f.id.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ownerMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<DayCounts, List<DayCount>> _dayCountsRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.dayCounts,
    aliasName: 'operations__id__day_counts__operation_id',
  );

  $DayCountsProcessedTableManager get dayCountsRefs {
    final manager = $DayCountsTableManager(
      $_db,
      $_db.dayCounts,
    ).filter((f) => f.operationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dayCountsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Returns, List<Return>> _returnsRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.returns,
    aliasName: 'operations__id__returns__id',
  );

  $ReturnsProcessedTableManager get returnsRefs {
    final manager = $ReturnsTableManager(
      $_db,
      $_db.returns,
    ).filter((f) => f.id.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_returnsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Refunds, List<Refund>> _refundsRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.refunds,
    aliasName: 'operations__id__refunds__id',
  );

  $RefundsProcessedTableManager get refundsRefs {
    final manager = $RefundsTableManager(
      $_db,
      $_db.refunds,
    ).filter((f) => f.id.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_refundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Settlements, List<Settlement>>
  _settlementsRefsTable(_$StoreDatabase db) => MultiTypedResultKey.fromTable(
    db.settlements,
    aliasName: 'operations__id__settlements__id',
  );

  $SettlementsProcessedTableManager get settlementsRefs {
    final manager = $SettlementsTableManager(
      $_db,
      $_db.settlements,
    ).filter((f) => f.id.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_settlementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<CostRevisions, List<CostRevision>>
  _costRevisionsRefsTable(_$StoreDatabase db) => MultiTypedResultKey.fromTable(
    db.costRevisions,
    aliasName: 'operations__id__cost_revisions__operation_id',
  );

  $CostRevisionsProcessedTableManager get costRevisionsRefs {
    final manager = $CostRevisionsTableManager(
      $_db,
      $_db.costRevisions,
    ).filter((f) => f.operationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_costRevisionsRefsTable($_db));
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

  ColumnFilters<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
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

  $OperationsFilterComposer get reversesId {
    final $OperationsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reversesId,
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

  Expression<bool> paymentsRefs(
    Expression<bool> Function($PaymentsFilterComposer f) f,
  ) {
    final $PaymentsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PaymentsFilterComposer(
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

  Expression<bool> purchasesRefs(
    Expression<bool> Function($PurchasesFilterComposer f) f,
  ) {
    final $PurchasesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PurchasesFilterComposer(
            $db: $db,
            $table: $db.purchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> priceChangesRefs(
    Expression<bool> Function($PriceChangesFilterComposer f) f,
  ) {
    final $PriceChangesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceChanges,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PriceChangesFilterComposer(
            $db: $db,
            $table: $db.priceChanges,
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

  Expression<bool> debtEntriesRefs(
    Expression<bool> Function($DebtEntriesFilterComposer f) f,
  ) {
    final $DebtEntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.debtEntries,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DebtEntriesFilterComposer(
            $db: $db,
            $table: $db.debtEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expensesRefs(
    Expression<bool> Function($ExpensesFilterComposer f) f,
  ) {
    final $ExpensesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ExpensesFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ownerMovesRefs(
    Expression<bool> Function($OwnerMovesFilterComposer f) f,
  ) {
    final $OwnerMovesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ownerMoves,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OwnerMovesFilterComposer(
            $db: $db,
            $table: $db.ownerMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dayCountsRefs(
    Expression<bool> Function($DayCountsFilterComposer f) f,
  ) {
    final $DayCountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayCounts,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DayCountsFilterComposer(
            $db: $db,
            $table: $db.dayCounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> returnsRefs(
    Expression<bool> Function($ReturnsFilterComposer f) f,
  ) {
    final $ReturnsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.returns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ReturnsFilterComposer(
            $db: $db,
            $table: $db.returns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> refundsRefs(
    Expression<bool> Function($RefundsFilterComposer f) f,
  ) {
    final $RefundsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RefundsFilterComposer(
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

  Expression<bool> settlementsRefs(
    Expression<bool> Function($SettlementsFilterComposer f) f,
  ) {
    final $SettlementsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.settlements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SettlementsFilterComposer(
            $db: $db,
            $table: $db.settlements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> costRevisionsRefs(
    Expression<bool> Function($CostRevisionsFilterComposer f) f,
  ) {
    final $CostRevisionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.costRevisions,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostRevisionsFilterComposer(
            $db: $db,
            $table: $db.costRevisions,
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

  ColumnOrderings<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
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

  $OperationsOrderingComposer get reversesId {
    final $OperationsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reversesId,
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

  GeneratedColumn<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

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

  $OperationsAnnotationComposer get reversesId {
    final $OperationsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reversesId,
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

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($PaymentsAnnotationComposer a) f,
  ) {
    final $PaymentsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PaymentsAnnotationComposer(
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

  Expression<T> purchasesRefs<T extends Object>(
    Expression<T> Function($PurchasesAnnotationComposer a) f,
  ) {
    final $PurchasesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PurchasesAnnotationComposer(
            $db: $db,
            $table: $db.purchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> priceChangesRefs<T extends Object>(
    Expression<T> Function($PriceChangesAnnotationComposer a) f,
  ) {
    final $PriceChangesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceChanges,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PriceChangesAnnotationComposer(
            $db: $db,
            $table: $db.priceChanges,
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

  Expression<T> debtEntriesRefs<T extends Object>(
    Expression<T> Function($DebtEntriesAnnotationComposer a) f,
  ) {
    final $DebtEntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.debtEntries,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DebtEntriesAnnotationComposer(
            $db: $db,
            $table: $db.debtEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> expensesRefs<T extends Object>(
    Expression<T> Function($ExpensesAnnotationComposer a) f,
  ) {
    final $ExpensesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ExpensesAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ownerMovesRefs<T extends Object>(
    Expression<T> Function($OwnerMovesAnnotationComposer a) f,
  ) {
    final $OwnerMovesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ownerMoves,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OwnerMovesAnnotationComposer(
            $db: $db,
            $table: $db.ownerMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dayCountsRefs<T extends Object>(
    Expression<T> Function($DayCountsAnnotationComposer a) f,
  ) {
    final $DayCountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayCounts,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DayCountsAnnotationComposer(
            $db: $db,
            $table: $db.dayCounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> returnsRefs<T extends Object>(
    Expression<T> Function($ReturnsAnnotationComposer a) f,
  ) {
    final $ReturnsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.returns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ReturnsAnnotationComposer(
            $db: $db,
            $table: $db.returns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> refundsRefs<T extends Object>(
    Expression<T> Function($RefundsAnnotationComposer a) f,
  ) {
    final $RefundsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RefundsAnnotationComposer(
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

  Expression<T> settlementsRefs<T extends Object>(
    Expression<T> Function($SettlementsAnnotationComposer a) f,
  ) {
    final $SettlementsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.settlements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SettlementsAnnotationComposer(
            $db: $db,
            $table: $db.settlements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> costRevisionsRefs<T extends Object>(
    Expression<T> Function($CostRevisionsAnnotationComposer a) f,
  ) {
    final $CostRevisionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.costRevisions,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostRevisionsAnnotationComposer(
            $db: $db,
            $table: $db.costRevisions,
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
            bool reversesId,
            bool salesRefs,
            bool paymentsRefs,
            bool purchasesRefs,
            bool priceChangesRefs,
            bool stockMovesRefs,
            bool debtEntriesRefs,
            bool expensesRefs,
            bool ownerMovesRefs,
            bool dayCountsRefs,
            bool returnsRefs,
            bool refundsRefs,
            bool settlementsRefs,
            bool costRevisionsRefs,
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
                Value<String?> reasonCode = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> reversesId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OperationsCompanion(
                id: id,
                storeId: storeId,
                seq: seq,
                kind: kind,
                recordedAt: recordedAt,
                businessDate: businessDate,
                requestDigest: requestDigest,
                reasonCode: reasonCode,
                notes: notes,
                reversesId: reversesId,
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
                Value<String?> reasonCode = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> reversesId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OperationsCompanion.insert(
                id: id,
                storeId: storeId,
                seq: seq,
                kind: kind,
                recordedAt: recordedAt,
                businessDate: businessDate,
                requestDigest: requestDigest,
                reasonCode: reasonCode,
                notes: notes,
                reversesId: reversesId,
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
              ({
                storeId = false,
                reversesId = false,
                salesRefs = false,
                paymentsRefs = false,
                purchasesRefs = false,
                priceChangesRefs = false,
                stockMovesRefs = false,
                debtEntriesRefs = false,
                expensesRefs = false,
                ownerMovesRefs = false,
                dayCountsRefs = false,
                returnsRefs = false,
                refundsRefs = false,
                settlementsRefs = false,
                costRevisionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (salesRefs) db.sales,
                    if (paymentsRefs) db.payments,
                    if (purchasesRefs) db.purchases,
                    if (priceChangesRefs) db.priceChanges,
                    if (stockMovesRefs) db.stockMoves,
                    if (debtEntriesRefs) db.debtEntries,
                    if (expensesRefs) db.expenses,
                    if (ownerMovesRefs) db.ownerMoves,
                    if (dayCountsRefs) db.dayCounts,
                    if (returnsRefs) db.returns,
                    if (refundsRefs) db.refunds,
                    if (settlementsRefs) db.settlements,
                    if (costRevisionsRefs) db.costRevisions,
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
                        if (reversesId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.reversesId,
                            referencedTable: $OperationsReferences
                                ._reversesIdTable(db),
                            referencedColumn: $OperationsReferences
                                ._reversesIdTable(db)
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
                      if (paymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          Payment,
                          Payments
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._paymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OperationsReferences(db, table, p0).paymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'id',
                          typedResults: items,
                        ),
                      if (purchasesRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          Purchase,
                          Purchases
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._purchasesRefsTable(db),
                          managerFromTypedResult: (p0) => $OperationsReferences(
                            db,
                            table,
                            p0,
                          ).purchasesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'id',
                          typedResults: items,
                        ),
                      if (priceChangesRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          PriceChange,
                          PriceChanges
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._priceChangesRefsTable(db),
                          managerFromTypedResult: (p0) => $OperationsReferences(
                            db,
                            table,
                            p0,
                          ).priceChangesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'operation_id',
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
                      if (debtEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          DebtEntry,
                          DebtEntries
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._debtEntriesRefsTable(db),
                          managerFromTypedResult: (p0) => $OperationsReferences(
                            db,
                            table,
                            p0,
                          ).debtEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'operation_id',
                          typedResults: items,
                        ),
                      if (expensesRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          Expense,
                          Expenses
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._expensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OperationsReferences(db, table, p0).expensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'id',
                          typedResults: items,
                        ),
                      if (ownerMovesRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          OwnerMove,
                          OwnerMoves
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._ownerMovesRefsTable(db),
                          managerFromTypedResult: (p0) => $OperationsReferences(
                            db,
                            table,
                            p0,
                          ).ownerMovesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'id',
                          typedResults: items,
                        ),
                      if (dayCountsRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          DayCount,
                          DayCounts
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._dayCountsRefsTable(db),
                          managerFromTypedResult: (p0) => $OperationsReferences(
                            db,
                            table,
                            p0,
                          ).dayCountsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'operation_id',
                          typedResults: items,
                        ),
                      if (returnsRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          Return,
                          Returns
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._returnsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OperationsReferences(db, table, p0).returnsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'id',
                          typedResults: items,
                        ),
                      if (refundsRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          Refund,
                          Refunds
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._refundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OperationsReferences(db, table, p0).refundsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'id',
                          typedResults: items,
                        ),
                      if (settlementsRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          Settlement,
                          Settlements
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._settlementsRefsTable(db),
                          managerFromTypedResult: (p0) => $OperationsReferences(
                            db,
                            table,
                            p0,
                          ).settlementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'id',
                          typedResults: items,
                        ),
                      if (costRevisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Operation,
                          Operations,
                          CostRevision,
                          CostRevisions
                        >(
                          currentTable: table,
                          referencedTable: $OperationsReferences
                              ._costRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) => $OperationsReferences(
                            db,
                            table,
                            p0,
                          ).costRevisionsRefs,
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
        bool reversesId,
        bool salesRefs,
        bool paymentsRefs,
        bool purchasesRefs,
        bool priceChangesRefs,
        bool stockMovesRefs,
        bool debtEntriesRefs,
        bool expensesRefs,
        bool ownerMovesRefs,
        bool dayCountsRefs,
        bool returnsRefs,
        bool refundsRefs,
        bool settlementsRefs,
        bool costRevisionsRefs,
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
  Value<int?> archivedAt,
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
  Value<int?> archivedAt,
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

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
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

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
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

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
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
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                name: name,
                tracked: tracked,
                category: category,
                favorite: favorite,
                imageKey: imageKey,
                lowStockThreshold: lowStockThreshold,
                archivedAt: archivedAt,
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
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                name: name,
                tracked: tracked,
                category: category,
                favorite: favorite,
                imageKey: imageKey,
                lowStockThreshold: lowStockThreshold,
                archivedAt: archivedAt,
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

  static MultiTypedResultKey<PriceChanges, List<PriceChange>>
  _priceChangesRefsTable(_$StoreDatabase db) => MultiTypedResultKey.fromTable(
    db.priceChanges,
    aliasName: 'units__id__price_changes__unit_id',
  );

  $PriceChangesProcessedTableManager get priceChangesRefs {
    final manager = $PriceChangesTableManager(
      $_db,
      $_db.priceChanges,
    ).filter((f) => f.unitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_priceChangesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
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

  Expression<bool> priceChangesRefs(
    Expression<bool> Function($PriceChangesFilterComposer f) f,
  ) {
    final $PriceChangesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceChanges,
      getReferencedColumn: (t) => t.unitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PriceChangesFilterComposer(
            $db: $db,
            $table: $db.priceChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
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

  Expression<T> priceChangesRefs<T extends Object>(
    Expression<T> Function($PriceChangesAnnotationComposer a) f,
  ) {
    final $PriceChangesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceChanges,
      getReferencedColumn: (t) => t.unitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PriceChangesAnnotationComposer(
            $db: $db,
            $table: $db.priceChanges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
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
          PrefetchHooks Function({bool productId, bool priceChangesRefs})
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
          prefetchHooksCallback:
              ({productId = false, priceChangesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (priceChangesRefs) db.priceChanges,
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
                        if (productId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.productId,
                            referencedTable: $UnitsReferences._productIdTable(
                              db,
                            ),
                            referencedColumn: $UnitsReferences
                                ._productIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (priceChangesRefs)
                        await $_getPrefetchedDataByColumns<
                          Unit,
                          Units,
                          PriceChange,
                          PriceChanges
                        >(
                          currentTable: table,
                          referencedTable: $UnitsReferences
                              ._priceChangesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $UnitsReferences(db, table, p0).priceChangesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'unit_id',
                          typedResults: items,
                        ),
                    ];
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
      PrefetchHooks Function({bool productId, bool priceChangesRefs})
    >;
typedef $CustomersCreateCompanionBuilder = CustomersCompanion Function({
  required String id,
  required String nickname,
  Value<String?> mobile,
  Value<String?> address,
  Value<String?> notes,
  Value<int?> creditLimit,
  Value<int?> archivedAt,
  Value<int> rowid,
});
typedef $CustomersUpdateCompanionBuilder = CustomersCompanion Function({
  Value<String> id,
  Value<String> nickname,
  Value<String?> mobile,
  Value<String?> address,
  Value<String?> notes,
  Value<int?> creditLimit,
  Value<int?> archivedAt,
  Value<int> rowid,
});

final class $CustomersReferences
    extends BaseReferences<_$StoreDatabase, Customers, Customer> {
  $CustomersReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Sales, List<Sale>> _salesRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sales,
    aliasName: 'customers__id__sales__customer_id',
  );

  $SalesProcessedTableManager get salesRefs {
    final manager = $SalesTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_salesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<DebtEntries, List<DebtEntry>>
  _debtEntriesRefsTable(_$StoreDatabase db) => MultiTypedResultKey.fromTable(
    db.debtEntries,
    aliasName: 'customers__id__debt_entries__customer_id',
  );

  $DebtEntriesProcessedTableManager get debtEntriesRefs {
    final manager = $DebtEntriesTableManager(
      $_db,
      $_db.debtEntries,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_debtEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Refunds, List<Refund>> _refundsRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.refunds,
    aliasName: 'customers__id__refunds__customer_id',
  );

  $RefundsProcessedTableManager get refundsRefs {
    final manager = $RefundsTableManager(
      $_db,
      $_db.refunds,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_refundsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $CustomersFilterComposer extends Composer<_$StoreDatabase, Customers> {
  $CustomersFilterComposer({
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

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mobile => $composableBuilder(
    column: $table.mobile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> salesRefs(
    Expression<bool> Function($SalesFilterComposer f) f,
  ) {
    final $SalesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.customerId,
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

  Expression<bool> debtEntriesRefs(
    Expression<bool> Function($DebtEntriesFilterComposer f) f,
  ) {
    final $DebtEntriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.debtEntries,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DebtEntriesFilterComposer(
            $db: $db,
            $table: $db.debtEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> refundsRefs(
    Expression<bool> Function($RefundsFilterComposer f) f,
  ) {
    final $RefundsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RefundsFilterComposer(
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

class $CustomersOrderingComposer extends Composer<_$StoreDatabase, Customers> {
  $CustomersOrderingComposer({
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

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mobile => $composableBuilder(
    column: $table.mobile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CustomersAnnotationComposer
    extends Composer<_$StoreDatabase, Customers> {
  $CustomersAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get mobile =>
      $composableBuilder(column: $table.mobile, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  Expression<T> salesRefs<T extends Object>(
    Expression<T> Function($SalesAnnotationComposer a) f,
  ) {
    final $SalesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.customerId,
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

  Expression<T> debtEntriesRefs<T extends Object>(
    Expression<T> Function($DebtEntriesAnnotationComposer a) f,
  ) {
    final $DebtEntriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.debtEntries,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DebtEntriesAnnotationComposer(
            $db: $db,
            $table: $db.debtEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> refundsRefs<T extends Object>(
    Expression<T> Function($RefundsAnnotationComposer a) f,
  ) {
    final $RefundsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.refunds,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RefundsAnnotationComposer(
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

class $CustomersTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          Customers,
          Customer,
          $CustomersFilterComposer,
          $CustomersOrderingComposer,
          $CustomersAnnotationComposer,
          $CustomersCreateCompanionBuilder,
          $CustomersUpdateCompanionBuilder,
          (Customer, $CustomersReferences),
          Customer,
          PrefetchHooks Function({
            bool salesRefs,
            bool debtEntriesRefs,
            bool refundsRefs,
          })
        > {
  $CustomersTableManager(_$StoreDatabase db, Customers table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CustomersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CustomersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CustomersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<String?> mobile = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> creditLimit = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                nickname: nickname,
                mobile: mobile,
                address: address,
                notes: notes,
                creditLimit: creditLimit,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nickname,
                Value<String?> mobile = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> creditLimit = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion.insert(
                id: id,
                nickname: nickname,
                mobile: mobile,
                address: address,
                notes: notes,
                creditLimit: creditLimit,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Customers, Customer>(table),
                  $CustomersReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                salesRefs = false,
                debtEntriesRefs = false,
                refundsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (salesRefs) db.sales,
                    if (debtEntriesRefs) db.debtEntries,
                    if (refundsRefs) db.refunds,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (salesRefs)
                        await $_getPrefetchedDataByColumns<
                          Customer,
                          Customers,
                          Sale,
                          Sales
                        >(
                          currentTable: table,
                          referencedTable: $CustomersReferences._salesRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $CustomersReferences(db, table, p0).salesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'customer_id',
                          typedResults: items,
                        ),
                      if (debtEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Customer,
                          Customers,
                          DebtEntry,
                          DebtEntries
                        >(
                          currentTable: table,
                          referencedTable: $CustomersReferences
                              ._debtEntriesRefsTable(db),
                          managerFromTypedResult: (p0) => $CustomersReferences(
                            db,
                            table,
                            p0,
                          ).debtEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'customer_id',
                          typedResults: items,
                        ),
                      if (refundsRefs)
                        await $_getPrefetchedDataByColumns<
                          Customer,
                          Customers,
                          Refund,
                          Refunds
                        >(
                          currentTable: table,
                          referencedTable: $CustomersReferences
                              ._refundsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CustomersReferences(db, table, p0).refundsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'customer_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $CustomersProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      Customers,
      Customer,
      $CustomersFilterComposer,
      $CustomersOrderingComposer,
      $CustomersAnnotationComposer,
      $CustomersCreateCompanionBuilder,
      $CustomersUpdateCompanionBuilder,
      (Customer, $CustomersReferences),
      Customer,
      PrefetchHooks Function({
        bool salesRefs,
        bool debtEntriesRefs,
        bool refundsRefs,
      })
    >;
typedef $SalesCreateCompanionBuilder = SalesCompanion Function({
  required String id,
  required int total,
  Value<String?> customerId,
  Value<int> rowid,
});
typedef $SalesUpdateCompanionBuilder = SalesCompanion Function({
  Value<String> id,
  Value<int> total,
  Value<String?> customerId,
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

  static Customers _customerIdTable(_$StoreDatabase db) =>
      db.customers.createAlias('sales__customer_id__customers__id');

  $CustomersProcessedTableManager? get customerId {
    final $_column = $_itemColumn<String>('customer_id');
    if ($_column == null) return null;
    final manager = $CustomersTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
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

  $CustomersFilterComposer get customerId {
    final $CustomersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CustomersFilterComposer(
            $db: $db,
            $table: $db.customers,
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

  $CustomersOrderingComposer get customerId {
    final $CustomersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CustomersOrderingComposer(
            $db: $db,
            $table: $db.customers,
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

  $CustomersAnnotationComposer get customerId {
    final $CustomersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CustomersAnnotationComposer(
            $db: $db,
            $table: $db.customers,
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
          PrefetchHooks Function({bool id, bool customerId})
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
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalesCompanion(
                id: id,
                total: total,
                customerId: customerId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int total,
                Value<String?> customerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalesCompanion.insert(
                id: id,
                total: total,
                customerId: customerId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Sales, Sale>(table),
                  $SalesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({id = false, customerId = false}) {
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
                    if (customerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.customerId,
                        referencedTable: $SalesReferences._customerIdTable(db),
                        referencedColumn: $SalesReferences
                            ._customerIdTable(db)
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
      PrefetchHooks Function({bool id, bool customerId})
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

  static MultiTypedResultKey<ReturnLines, List<ReturnLine>>
  _returnLinesRefsTable(_$StoreDatabase db) => MultiTypedResultKey.fromTable(
    db.returnLines,
    aliasName: 'sale_lines__id__return_lines__sale_line_id',
  );

  $ReturnLinesProcessedTableManager get returnLinesRefs {
    final manager = $ReturnLinesTableManager(
      $_db,
      $_db.returnLines,
    ).filter((f) => f.saleLineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_returnLinesRefsTable($_db));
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

  Expression<bool> returnLinesRefs(
    Expression<bool> Function($ReturnLinesFilterComposer f) f,
  ) {
    final $ReturnLinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.returnLines,
      getReferencedColumn: (t) => t.saleLineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ReturnLinesFilterComposer(
            $db: $db,
            $table: $db.returnLines,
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

  Expression<T> returnLinesRefs<T extends Object>(
    Expression<T> Function($ReturnLinesAnnotationComposer a) f,
  ) {
    final $ReturnLinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.returnLines,
      getReferencedColumn: (t) => t.saleLineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ReturnLinesAnnotationComposer(
            $db: $db,
            $table: $db.returnLines,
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
          PrefetchHooks Function({bool costPartsRefs, bool returnLinesRefs})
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
          prefetchHooksCallback:
              ({costPartsRefs = false, returnLinesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (costPartsRefs) db.costParts,
                    if (returnLinesRefs) db.returnLines,
                  ],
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
                          referencedTable: $SaleLinesReferences
                              ._costPartsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $SaleLinesReferences(db, table, p0).costPartsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'line_id',
                          typedResults: items,
                        ),
                      if (returnLinesRefs)
                        await $_getPrefetchedDataByColumns<
                          SaleLine,
                          SaleLines,
                          ReturnLine,
                          ReturnLines
                        >(
                          currentTable: table,
                          referencedTable: $SaleLinesReferences
                              ._returnLinesRefsTable(db),
                          managerFromTypedResult: (p0) => $SaleLinesReferences(
                            db,
                            table,
                            p0,
                          ).returnLinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sale_line_id',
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
      PrefetchHooks Function({bool costPartsRefs, bool returnLinesRefs})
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

  static MultiTypedResultKey<CostRevisions, List<CostRevision>>
  _costRevisionsRefsTable(_$StoreDatabase db) => MultiTypedResultKey.fromTable(
    db.costRevisions,
    aliasName: 'cost_parts__id__cost_revisions__part_id',
  );

  $CostRevisionsProcessedTableManager get costRevisionsRefs {
    final manager = $CostRevisionsTableManager(
      $_db,
      $_db.costRevisions,
    ).filter((f) => f.partId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_costRevisionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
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

  Expression<bool> costRevisionsRefs(
    Expression<bool> Function($CostRevisionsFilterComposer f) f,
  ) {
    final $CostRevisionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.costRevisions,
      getReferencedColumn: (t) => t.partId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostRevisionsFilterComposer(
            $db: $db,
            $table: $db.costRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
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

  Expression<T> costRevisionsRefs<T extends Object>(
    Expression<T> Function($CostRevisionsAnnotationComposer a) f,
  ) {
    final $CostRevisionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.costRevisions,
      getReferencedColumn: (t) => t.partId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostRevisionsAnnotationComposer(
            $db: $db,
            $table: $db.costRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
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
          PrefetchHooks Function({bool lineId, bool costRevisionsRefs})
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
          prefetchHooksCallback: ({lineId = false, costRevisionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (costRevisionsRefs) db.costRevisions,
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
                return [
                  if (costRevisionsRefs)
                    await $_getPrefetchedDataByColumns<
                      CostPart,
                      CostParts,
                      CostRevision,
                      CostRevisions
                    >(
                      currentTable: table,
                      referencedTable: $CostPartsReferences
                          ._costRevisionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $CostPartsReferences(db, table, p0).costRevisionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'part_id',
                      typedResults: items,
                    ),
                ];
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
      PrefetchHooks Function({bool lineId, bool costRevisionsRefs})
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

final class $PaymentsReferences
    extends BaseReferences<_$StoreDatabase, Payments, Payment> {
  $PaymentsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _idTable(_$StoreDatabase db) =>
      db.operations.createAlias('payments__id__operations__id');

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

class $PaymentsFilterComposer extends Composer<_$StoreDatabase, Payments> {
  $PaymentsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

class $PaymentsOrderingComposer extends Composer<_$StoreDatabase, Payments> {
  $PaymentsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

class $PaymentsAnnotationComposer extends Composer<_$StoreDatabase, Payments> {
  $PaymentsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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
          (Payment, $PaymentsReferences),
          Payment,
          PrefetchHooks Function({bool id})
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
                  $PaymentsReferences(db, table, e),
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
                        referencedTable: $PaymentsReferences._idTable(db),
                        referencedColumn: $PaymentsReferences._idTable(db).id,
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
      (Payment, $PaymentsReferences),
      Payment,
      PrefetchHooks Function({bool id})
    >;
typedef $PurchasesCreateCompanionBuilder = PurchasesCompanion Function({
  required String id,
  Value<String?> supplier,
  required String method,
  required int total,
  Value<int> rowid,
});
typedef $PurchasesUpdateCompanionBuilder = PurchasesCompanion Function({
  Value<String> id,
  Value<String?> supplier,
  Value<String> method,
  Value<int> total,
  Value<int> rowid,
});

final class $PurchasesReferences
    extends BaseReferences<_$StoreDatabase, Purchases, Purchase> {
  $PurchasesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _idTable(_$StoreDatabase db) =>
      db.operations.createAlias('purchases__id__operations__id');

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

class $PurchasesFilterComposer extends Composer<_$StoreDatabase, Purchases> {
  $PurchasesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get supplier => $composableBuilder(
    column: $table.supplier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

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

class $PurchasesOrderingComposer extends Composer<_$StoreDatabase, Purchases> {
  $PurchasesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get supplier => $composableBuilder(
    column: $table.supplier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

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

class $PurchasesAnnotationComposer
    extends Composer<_$StoreDatabase, Purchases> {
  $PurchasesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get supplier =>
      $composableBuilder(column: $table.supplier, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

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

class $PurchasesTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          Purchases,
          Purchase,
          $PurchasesFilterComposer,
          $PurchasesOrderingComposer,
          $PurchasesAnnotationComposer,
          $PurchasesCreateCompanionBuilder,
          $PurchasesUpdateCompanionBuilder,
          (Purchase, $PurchasesReferences),
          Purchase,
          PrefetchHooks Function({bool id})
        > {
  $PurchasesTableManager(_$StoreDatabase db, Purchases table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PurchasesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PurchasesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PurchasesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> supplier = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchasesCompanion(
                id: id,
                supplier: supplier,
                method: method,
                total: total,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> supplier = const Value.absent(),
                required String method,
                required int total,
                Value<int> rowid = const Value.absent(),
              }) => PurchasesCompanion.insert(
                id: id,
                supplier: supplier,
                method: method,
                total: total,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Purchases, Purchase>(table),
                  $PurchasesReferences(db, table, e),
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
                        referencedTable: $PurchasesReferences._idTable(db),
                        referencedColumn: $PurchasesReferences._idTable(db).id,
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

typedef $PurchasesProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      Purchases,
      Purchase,
      $PurchasesFilterComposer,
      $PurchasesOrderingComposer,
      $PurchasesAnnotationComposer,
      $PurchasesCreateCompanionBuilder,
      $PurchasesUpdateCompanionBuilder,
      (Purchase, $PurchasesReferences),
      Purchase,
      PrefetchHooks Function({bool id})
    >;
typedef $PurchaseLinesCreateCompanionBuilder = PurchaseLinesCompanion Function({
  required String id,
  required String purchaseId,
  required int position,
  required String unitId,
  required String productId,
  required String unitLabel,
  required int factor,
  required int quantity,
  required int costTotal,
  Value<int> rowid,
});
typedef $PurchaseLinesUpdateCompanionBuilder = PurchaseLinesCompanion Function({
  Value<String> id,
  Value<String> purchaseId,
  Value<int> position,
  Value<String> unitId,
  Value<String> productId,
  Value<String> unitLabel,
  Value<int> factor,
  Value<int> quantity,
  Value<int> costTotal,
  Value<int> rowid,
});

class $PurchaseLinesFilterComposer
    extends Composer<_$StoreDatabase, PurchaseLines> {
  $PurchaseLinesFilterComposer({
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

  ColumnFilters<int> get costTotal => $composableBuilder(
    column: $table.costTotal,
    builder: (column) => ColumnFilters(column),
  );
}

class $PurchaseLinesOrderingComposer
    extends Composer<_$StoreDatabase, PurchaseLines> {
  $PurchaseLinesOrderingComposer({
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

  ColumnOrderings<int> get costTotal => $composableBuilder(
    column: $table.costTotal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PurchaseLinesAnnotationComposer
    extends Composer<_$StoreDatabase, PurchaseLines> {
  $PurchaseLinesAnnotationComposer({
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

  GeneratedColumn<String> get unitLabel =>
      $composableBuilder(column: $table.unitLabel, builder: (column) => column);

  GeneratedColumn<int> get factor =>
      $composableBuilder(column: $table.factor, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get costTotal =>
      $composableBuilder(column: $table.costTotal, builder: (column) => column);
}

class $PurchaseLinesTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          PurchaseLines,
          PurchaseLine,
          $PurchaseLinesFilterComposer,
          $PurchaseLinesOrderingComposer,
          $PurchaseLinesAnnotationComposer,
          $PurchaseLinesCreateCompanionBuilder,
          $PurchaseLinesUpdateCompanionBuilder,
          (
            PurchaseLine,
            BaseReferences<_$StoreDatabase, PurchaseLines, PurchaseLine>,
          ),
          PurchaseLine,
          PrefetchHooks Function()
        > {
  $PurchaseLinesTableManager(_$StoreDatabase db, PurchaseLines table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PurchaseLinesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PurchaseLinesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PurchaseLinesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> purchaseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> unitLabel = const Value.absent(),
                Value<int> factor = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<int> costTotal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchaseLinesCompanion(
                id: id,
                purchaseId: purchaseId,
                position: position,
                unitId: unitId,
                productId: productId,
                unitLabel: unitLabel,
                factor: factor,
                quantity: quantity,
                costTotal: costTotal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String purchaseId,
                required int position,
                required String unitId,
                required String productId,
                required String unitLabel,
                required int factor,
                required int quantity,
                required int costTotal,
                Value<int> rowid = const Value.absent(),
              }) => PurchaseLinesCompanion.insert(
                id: id,
                purchaseId: purchaseId,
                position: position,
                unitId: unitId,
                productId: productId,
                unitLabel: unitLabel,
                factor: factor,
                quantity: quantity,
                costTotal: costTotal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PurchaseLines, PurchaseLine>(table),
                  BaseReferences<_$StoreDatabase, PurchaseLines, PurchaseLine>(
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

typedef $PurchaseLinesProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      PurchaseLines,
      PurchaseLine,
      $PurchaseLinesFilterComposer,
      $PurchaseLinesOrderingComposer,
      $PurchaseLinesAnnotationComposer,
      $PurchaseLinesCreateCompanionBuilder,
      $PurchaseLinesUpdateCompanionBuilder,
      (
        PurchaseLine,
        BaseReferences<_$StoreDatabase, PurchaseLines, PurchaseLine>,
      ),
      PurchaseLine,
      PrefetchHooks Function()
    >;
typedef $PriceChangesCreateCompanionBuilder = PriceChangesCompanion Function({
  required String id,
  required String operationId,
  required String unitId,
  required int oldPrice,
  required int newPrice,
  Value<int> rowid,
});
typedef $PriceChangesUpdateCompanionBuilder = PriceChangesCompanion Function({
  Value<String> id,
  Value<String> operationId,
  Value<String> unitId,
  Value<int> oldPrice,
  Value<int> newPrice,
  Value<int> rowid,
});

final class $PriceChangesReferences
    extends BaseReferences<_$StoreDatabase, PriceChanges, PriceChange> {
  $PriceChangesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _operationIdTable(_$StoreDatabase db) =>
      db.operations.createAlias('price_changes__operation_id__operations__id');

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

  static Units _unitIdTable(_$StoreDatabase db) =>
      db.units.createAlias('price_changes__unit_id__units__id');

  $UnitsProcessedTableManager get unitId {
    final $_column = $_itemColumn<String>('unit_id')!;

    final manager = $UnitsTableManager(
      $_db,
      $_db.units,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_unitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PriceChangesFilterComposer
    extends Composer<_$StoreDatabase, PriceChanges> {
  $PriceChangesFilterComposer({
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

  ColumnFilters<int> get oldPrice => $composableBuilder(
    column: $table.oldPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newPrice => $composableBuilder(
    column: $table.newPrice,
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

  $UnitsFilterComposer get unitId {
    final $UnitsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.unitId,
      referencedTable: $db.units,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }
}

class $PriceChangesOrderingComposer
    extends Composer<_$StoreDatabase, PriceChanges> {
  $PriceChangesOrderingComposer({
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

  ColumnOrderings<int> get oldPrice => $composableBuilder(
    column: $table.oldPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newPrice => $composableBuilder(
    column: $table.newPrice,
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

  $UnitsOrderingComposer get unitId {
    final $UnitsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.unitId,
      referencedTable: $db.units,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UnitsOrderingComposer(
            $db: $db,
            $table: $db.units,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PriceChangesAnnotationComposer
    extends Composer<_$StoreDatabase, PriceChanges> {
  $PriceChangesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get oldPrice =>
      $composableBuilder(column: $table.oldPrice, builder: (column) => column);

  GeneratedColumn<int> get newPrice =>
      $composableBuilder(column: $table.newPrice, builder: (column) => column);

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

  $UnitsAnnotationComposer get unitId {
    final $UnitsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.unitId,
      referencedTable: $db.units,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }
}

class $PriceChangesTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          PriceChanges,
          PriceChange,
          $PriceChangesFilterComposer,
          $PriceChangesOrderingComposer,
          $PriceChangesAnnotationComposer,
          $PriceChangesCreateCompanionBuilder,
          $PriceChangesUpdateCompanionBuilder,
          (PriceChange, $PriceChangesReferences),
          PriceChange,
          PrefetchHooks Function({bool operationId, bool unitId})
        > {
  $PriceChangesTableManager(_$StoreDatabase db, PriceChanges table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PriceChangesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PriceChangesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PriceChangesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<int> oldPrice = const Value.absent(),
                Value<int> newPrice = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PriceChangesCompanion(
                id: id,
                operationId: operationId,
                unitId: unitId,
                oldPrice: oldPrice,
                newPrice: newPrice,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String operationId,
                required String unitId,
                required int oldPrice,
                required int newPrice,
                Value<int> rowid = const Value.absent(),
              }) => PriceChangesCompanion.insert(
                id: id,
                operationId: operationId,
                unitId: unitId,
                oldPrice: oldPrice,
                newPrice: newPrice,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PriceChanges, PriceChange>(table),
                  $PriceChangesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({operationId = false, unitId = false}) {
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
                        referencedTable: $PriceChangesReferences
                            ._operationIdTable(db),
                        referencedColumn: $PriceChangesReferences
                            ._operationIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (unitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.unitId,
                        referencedTable: $PriceChangesReferences._unitIdTable(
                          db,
                        ),
                        referencedColumn: $PriceChangesReferences
                            ._unitIdTable(db)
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

typedef $PriceChangesProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      PriceChanges,
      PriceChange,
      $PriceChangesFilterComposer,
      $PriceChangesOrderingComposer,
      $PriceChangesAnnotationComposer,
      $PriceChangesCreateCompanionBuilder,
      $PriceChangesUpdateCompanionBuilder,
      (PriceChange, $PriceChangesReferences),
      PriceChange,
      PrefetchHooks Function({bool operationId, bool unitId})
    >;
typedef $StockMovesCreateCompanionBuilder = StockMovesCompanion Function({
  required String id,
  required String operationId,
  required String productId,
  Value<String?> saleLineId,
  Value<String?> purchaseLineId,
  required int piecesDelta,
  Value<int?> valueDelta,
  Value<int> shortageOverride,
  Value<String?> adjustmentKind,
  Value<int> rowid,
});
typedef $StockMovesUpdateCompanionBuilder = StockMovesCompanion Function({
  Value<String> id,
  Value<String> operationId,
  Value<String> productId,
  Value<String?> saleLineId,
  Value<String?> purchaseLineId,
  Value<int> piecesDelta,
  Value<int?> valueDelta,
  Value<int> shortageOverride,
  Value<String?> adjustmentKind,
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

  static MultiTypedResultKey<OwnerMoves, List<OwnerMove>> _ownerMovesRefsTable(
    _$StoreDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.ownerMoves,
    aliasName: 'stock_moves__id__owner_moves__stock_move_id',
  );

  $OwnerMovesProcessedTableManager get ownerMovesRefs {
    final manager = $OwnerMovesTableManager(
      $_db,
      $_db.ownerMoves,
    ).filter((f) => f.stockMoveId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ownerMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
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

  ColumnFilters<String> get purchaseLineId => $composableBuilder(
    column: $table.purchaseLineId,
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

  ColumnFilters<int> get shortageOverride => $composableBuilder(
    column: $table.shortageOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adjustmentKind => $composableBuilder(
    column: $table.adjustmentKind,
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

  Expression<bool> ownerMovesRefs(
    Expression<bool> Function($OwnerMovesFilterComposer f) f,
  ) {
    final $OwnerMovesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ownerMoves,
      getReferencedColumn: (t) => t.stockMoveId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OwnerMovesFilterComposer(
            $db: $db,
            $table: $db.ownerMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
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

  ColumnOrderings<String> get purchaseLineId => $composableBuilder(
    column: $table.purchaseLineId,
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

  ColumnOrderings<int> get shortageOverride => $composableBuilder(
    column: $table.shortageOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adjustmentKind => $composableBuilder(
    column: $table.adjustmentKind,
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

  GeneratedColumn<String> get purchaseLineId => $composableBuilder(
    column: $table.purchaseLineId,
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

  GeneratedColumn<int> get shortageOverride => $composableBuilder(
    column: $table.shortageOverride,
    builder: (column) => column,
  );

  GeneratedColumn<String> get adjustmentKind => $composableBuilder(
    column: $table.adjustmentKind,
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

  Expression<T> ownerMovesRefs<T extends Object>(
    Expression<T> Function($OwnerMovesAnnotationComposer a) f,
  ) {
    final $OwnerMovesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ownerMoves,
      getReferencedColumn: (t) => t.stockMoveId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OwnerMovesAnnotationComposer(
            $db: $db,
            $table: $db.ownerMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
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
          PrefetchHooks Function({
            bool operationId,
            bool productId,
            bool ownerMovesRefs,
          })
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
                Value<String?> purchaseLineId = const Value.absent(),
                Value<int> piecesDelta = const Value.absent(),
                Value<int?> valueDelta = const Value.absent(),
                Value<int> shortageOverride = const Value.absent(),
                Value<String?> adjustmentKind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovesCompanion(
                id: id,
                operationId: operationId,
                productId: productId,
                saleLineId: saleLineId,
                purchaseLineId: purchaseLineId,
                piecesDelta: piecesDelta,
                valueDelta: valueDelta,
                shortageOverride: shortageOverride,
                adjustmentKind: adjustmentKind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String operationId,
                required String productId,
                Value<String?> saleLineId = const Value.absent(),
                Value<String?> purchaseLineId = const Value.absent(),
                required int piecesDelta,
                Value<int?> valueDelta = const Value.absent(),
                Value<int> shortageOverride = const Value.absent(),
                Value<String?> adjustmentKind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovesCompanion.insert(
                id: id,
                operationId: operationId,
                productId: productId,
                saleLineId: saleLineId,
                purchaseLineId: purchaseLineId,
                piecesDelta: piecesDelta,
                valueDelta: valueDelta,
                shortageOverride: shortageOverride,
                adjustmentKind: adjustmentKind,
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
          prefetchHooksCallback:
              ({
                operationId = false,
                productId = false,
                ownerMovesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (ownerMovesRefs) db.ownerMoves],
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
                            referencedTable: $StockMovesReferences
                                ._productIdTable(db),
                            referencedColumn: $StockMovesReferences
                                ._productIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (ownerMovesRefs)
                        await $_getPrefetchedDataByColumns<
                          StockMove,
                          StockMoves,
                          OwnerMove,
                          OwnerMoves
                        >(
                          currentTable: table,
                          referencedTable: $StockMovesReferences
                              ._ownerMovesRefsTable(db),
                          managerFromTypedResult: (p0) => $StockMovesReferences(
                            db,
                            table,
                            p0,
                          ).ownerMovesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'stock_move_id',
                          typedResults: items,
                        ),
                    ];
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
      PrefetchHooks Function({
        bool operationId,
        bool productId,
        bool ownerMovesRefs,
      })
    >;
typedef $DebtEntriesCreateCompanionBuilder = DebtEntriesCompanion Function({
  required String id,
  required String operationId,
  required String customerId,
  required String kind,
  required int amountDelta,
  Value<int> limitOverride,
  Value<int> rowid,
});
typedef $DebtEntriesUpdateCompanionBuilder = DebtEntriesCompanion Function({
  Value<String> id,
  Value<String> operationId,
  Value<String> customerId,
  Value<String> kind,
  Value<int> amountDelta,
  Value<int> limitOverride,
  Value<int> rowid,
});

final class $DebtEntriesReferences
    extends BaseReferences<_$StoreDatabase, DebtEntries, DebtEntry> {
  $DebtEntriesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _operationIdTable(_$StoreDatabase db) =>
      db.operations.createAlias('debt_entries__operation_id__operations__id');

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

  static Customers _customerIdTable(_$StoreDatabase db) =>
      db.customers.createAlias('debt_entries__customer_id__customers__id');

  $CustomersProcessedTableManager get customerId {
    final $_column = $_itemColumn<String>('customer_id')!;

    final manager = $CustomersTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $DebtEntriesFilterComposer
    extends Composer<_$StoreDatabase, DebtEntries> {
  $DebtEntriesFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountDelta => $composableBuilder(
    column: $table.amountDelta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limitOverride => $composableBuilder(
    column: $table.limitOverride,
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

  $CustomersFilterComposer get customerId {
    final $CustomersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CustomersFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DebtEntriesOrderingComposer
    extends Composer<_$StoreDatabase, DebtEntries> {
  $DebtEntriesOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountDelta => $composableBuilder(
    column: $table.amountDelta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limitOverride => $composableBuilder(
    column: $table.limitOverride,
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

  $CustomersOrderingComposer get customerId {
    final $CustomersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CustomersOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DebtEntriesAnnotationComposer
    extends Composer<_$StoreDatabase, DebtEntries> {
  $DebtEntriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amountDelta => $composableBuilder(
    column: $table.amountDelta,
    builder: (column) => column,
  );

  GeneratedColumn<int> get limitOverride => $composableBuilder(
    column: $table.limitOverride,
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

  $CustomersAnnotationComposer get customerId {
    final $CustomersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CustomersAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DebtEntriesTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          DebtEntries,
          DebtEntry,
          $DebtEntriesFilterComposer,
          $DebtEntriesOrderingComposer,
          $DebtEntriesAnnotationComposer,
          $DebtEntriesCreateCompanionBuilder,
          $DebtEntriesUpdateCompanionBuilder,
          (DebtEntry, $DebtEntriesReferences),
          DebtEntry,
          PrefetchHooks Function({bool operationId, bool customerId})
        > {
  $DebtEntriesTableManager(_$StoreDatabase db, DebtEntries table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DebtEntriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DebtEntriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DebtEntriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amountDelta = const Value.absent(),
                Value<int> limitOverride = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DebtEntriesCompanion(
                id: id,
                operationId: operationId,
                customerId: customerId,
                kind: kind,
                amountDelta: amountDelta,
                limitOverride: limitOverride,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String operationId,
                required String customerId,
                required String kind,
                required int amountDelta,
                Value<int> limitOverride = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DebtEntriesCompanion.insert(
                id: id,
                operationId: operationId,
                customerId: customerId,
                kind: kind,
                amountDelta: amountDelta,
                limitOverride: limitOverride,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DebtEntries, DebtEntry>(table),
                  $DebtEntriesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({operationId = false, customerId = false}) {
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
                        referencedTable: $DebtEntriesReferences
                            ._operationIdTable(db),
                        referencedColumn: $DebtEntriesReferences
                            ._operationIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (customerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.customerId,
                        referencedTable: $DebtEntriesReferences
                            ._customerIdTable(db),
                        referencedColumn: $DebtEntriesReferences
                            ._customerIdTable(db)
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

typedef $DebtEntriesProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      DebtEntries,
      DebtEntry,
      $DebtEntriesFilterComposer,
      $DebtEntriesOrderingComposer,
      $DebtEntriesAnnotationComposer,
      $DebtEntriesCreateCompanionBuilder,
      $DebtEntriesUpdateCompanionBuilder,
      (DebtEntry, $DebtEntriesReferences),
      DebtEntry,
      PrefetchHooks Function({bool operationId, bool customerId})
    >;
typedef $ExpensesCreateCompanionBuilder = ExpensesCompanion Function({
  required String id,
  required String category,
  required String method,
  required int amount,
  Value<String?> notes,
  Value<int> rowid,
});
typedef $ExpensesUpdateCompanionBuilder = ExpensesCompanion Function({
  Value<String> id,
  Value<String> category,
  Value<String> method,
  Value<int> amount,
  Value<String?> notes,
  Value<int> rowid,
});

final class $ExpensesReferences
    extends BaseReferences<_$StoreDatabase, Expenses, Expense> {
  $ExpensesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _idTable(_$StoreDatabase db) =>
      db.operations.createAlias('expenses__id__operations__id');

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

class $ExpensesFilterComposer extends Composer<_$StoreDatabase, Expenses> {
  $ExpensesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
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

class $ExpensesOrderingComposer extends Composer<_$StoreDatabase, Expenses> {
  $ExpensesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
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

class $ExpensesAnnotationComposer extends Composer<_$StoreDatabase, Expenses> {
  $ExpensesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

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

class $ExpensesTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          Expenses,
          Expense,
          $ExpensesFilterComposer,
          $ExpensesOrderingComposer,
          $ExpensesAnnotationComposer,
          $ExpensesCreateCompanionBuilder,
          $ExpensesUpdateCompanionBuilder,
          (Expense, $ExpensesReferences),
          Expense,
          PrefetchHooks Function({bool id})
        > {
  $ExpensesTableManager(_$StoreDatabase db, Expenses table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ExpensesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ExpensesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ExpensesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                category: category,
                method: method,
                amount: amount,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String category,
                required String method,
                required int amount,
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion.insert(
                id: id,
                category: category,
                method: method,
                amount: amount,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Expenses, Expense>(table),
                  $ExpensesReferences(db, table, e),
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
                        referencedTable: $ExpensesReferences._idTable(db),
                        referencedColumn: $ExpensesReferences._idTable(db).id,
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

typedef $ExpensesProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      Expenses,
      Expense,
      $ExpensesFilterComposer,
      $ExpensesOrderingComposer,
      $ExpensesAnnotationComposer,
      $ExpensesCreateCompanionBuilder,
      $ExpensesUpdateCompanionBuilder,
      (Expense, $ExpensesReferences),
      Expense,
      PrefetchHooks Function({bool id})
    >;
typedef $OwnerMovesCreateCompanionBuilder = OwnerMovesCompanion Function({
  required String id,
  required String kind,
  Value<int?> amount,
  Value<String?> stockMoveId,
  Value<String?> notes,
  Value<int> rowid,
});
typedef $OwnerMovesUpdateCompanionBuilder = OwnerMovesCompanion Function({
  Value<String> id,
  Value<String> kind,
  Value<int?> amount,
  Value<String?> stockMoveId,
  Value<String?> notes,
  Value<int> rowid,
});

final class $OwnerMovesReferences
    extends BaseReferences<_$StoreDatabase, OwnerMoves, OwnerMove> {
  $OwnerMovesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _idTable(_$StoreDatabase db) =>
      db.operations.createAlias('owner_moves__id__operations__id');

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

  static StockMoves _stockMoveIdTable(_$StoreDatabase db) =>
      db.stockMoves.createAlias('owner_moves__stock_move_id__stock_moves__id');

  $StockMovesProcessedTableManager? get stockMoveId {
    final $_column = $_itemColumn<String>('stock_move_id');
    if ($_column == null) return null;
    final manager = $StockMovesTableManager(
      $_db,
      $_db.stockMoves,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_stockMoveIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $OwnerMovesFilterComposer extends Composer<_$StoreDatabase, OwnerMoves> {
  $OwnerMovesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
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

  $StockMovesFilterComposer get stockMoveId {
    final $StockMovesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stockMoveId,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }
}

class $OwnerMovesOrderingComposer
    extends Composer<_$StoreDatabase, OwnerMoves> {
  $OwnerMovesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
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

  $StockMovesOrderingComposer get stockMoveId {
    final $StockMovesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stockMoveId,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StockMovesOrderingComposer(
            $db: $db,
            $table: $db.stockMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OwnerMovesAnnotationComposer
    extends Composer<_$StoreDatabase, OwnerMoves> {
  $OwnerMovesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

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

  $StockMovesAnnotationComposer get stockMoveId {
    final $StockMovesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stockMoveId,
      referencedTable: $db.stockMoves,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }
}

class $OwnerMovesTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          OwnerMoves,
          OwnerMove,
          $OwnerMovesFilterComposer,
          $OwnerMovesOrderingComposer,
          $OwnerMovesAnnotationComposer,
          $OwnerMovesCreateCompanionBuilder,
          $OwnerMovesUpdateCompanionBuilder,
          (OwnerMove, $OwnerMovesReferences),
          OwnerMove,
          PrefetchHooks Function({bool id, bool stockMoveId})
        > {
  $OwnerMovesTableManager(_$StoreDatabase db, OwnerMoves table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OwnerMovesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OwnerMovesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OwnerMovesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<String?> stockMoveId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OwnerMovesCompanion(
                id: id,
                kind: kind,
                amount: amount,
                stockMoveId: stockMoveId,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                Value<int?> amount = const Value.absent(),
                Value<String?> stockMoveId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OwnerMovesCompanion.insert(
                id: id,
                kind: kind,
                amount: amount,
                stockMoveId: stockMoveId,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<OwnerMoves, OwnerMove>(table),
                  $OwnerMovesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({id = false, stockMoveId = false}) {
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
                        referencedTable: $OwnerMovesReferences._idTable(db),
                        referencedColumn: $OwnerMovesReferences._idTable(db).id,
                      ) as T;
                    }
                    if (stockMoveId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.stockMoveId,
                        referencedTable: $OwnerMovesReferences
                            ._stockMoveIdTable(db),
                        referencedColumn: $OwnerMovesReferences
                            ._stockMoveIdTable(db)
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

typedef $OwnerMovesProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      OwnerMoves,
      OwnerMove,
      $OwnerMovesFilterComposer,
      $OwnerMovesOrderingComposer,
      $OwnerMovesAnnotationComposer,
      $OwnerMovesCreateCompanionBuilder,
      $OwnerMovesUpdateCompanionBuilder,
      (OwnerMove, $OwnerMovesReferences),
      OwnerMove,
      PrefetchHooks Function({bool id, bool stockMoveId})
    >;
typedef $DayCountsCreateCompanionBuilder = DayCountsCompanion Function({
  required String businessDate,
  Value<int?> openingCash,
  Value<int?> closingCash,
  required String operationId,
  Value<int> rowid,
});
typedef $DayCountsUpdateCompanionBuilder = DayCountsCompanion Function({
  Value<String> businessDate,
  Value<int?> openingCash,
  Value<int?> closingCash,
  Value<String> operationId,
  Value<int> rowid,
});

final class $DayCountsReferences
    extends BaseReferences<_$StoreDatabase, DayCounts, DayCount> {
  $DayCountsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _operationIdTable(_$StoreDatabase db) =>
      db.operations.createAlias('day_counts__operation_id__operations__id');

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
}

class $DayCountsFilterComposer extends Composer<_$StoreDatabase, DayCounts> {
  $DayCountsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openingCash => $composableBuilder(
    column: $table.openingCash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get closingCash => $composableBuilder(
    column: $table.closingCash,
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
}

class $DayCountsOrderingComposer extends Composer<_$StoreDatabase, DayCounts> {
  $DayCountsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingCash => $composableBuilder(
    column: $table.openingCash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closingCash => $composableBuilder(
    column: $table.closingCash,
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
}

class $DayCountsAnnotationComposer
    extends Composer<_$StoreDatabase, DayCounts> {
  $DayCountsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get openingCash => $composableBuilder(
    column: $table.openingCash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get closingCash => $composableBuilder(
    column: $table.closingCash,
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
}

class $DayCountsTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          DayCounts,
          DayCount,
          $DayCountsFilterComposer,
          $DayCountsOrderingComposer,
          $DayCountsAnnotationComposer,
          $DayCountsCreateCompanionBuilder,
          $DayCountsUpdateCompanionBuilder,
          (DayCount, $DayCountsReferences),
          DayCount,
          PrefetchHooks Function({bool operationId})
        > {
  $DayCountsTableManager(_$StoreDatabase db, DayCounts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DayCountsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DayCountsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DayCountsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> businessDate = const Value.absent(),
                Value<int?> openingCash = const Value.absent(),
                Value<int?> closingCash = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayCountsCompanion(
                businessDate: businessDate,
                openingCash: openingCash,
                closingCash: closingCash,
                operationId: operationId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String businessDate,
                Value<int?> openingCash = const Value.absent(),
                Value<int?> closingCash = const Value.absent(),
                required String operationId,
                Value<int> rowid = const Value.absent(),
              }) => DayCountsCompanion.insert(
                businessDate: businessDate,
                openingCash: openingCash,
                closingCash: closingCash,
                operationId: operationId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DayCounts, DayCount>(table),
                  $DayCountsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({operationId = false}) {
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
                        referencedTable: $DayCountsReferences._operationIdTable(
                          db,
                        ),
                        referencedColumn: $DayCountsReferences
                            ._operationIdTable(db)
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

typedef $DayCountsProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      DayCounts,
      DayCount,
      $DayCountsFilterComposer,
      $DayCountsOrderingComposer,
      $DayCountsAnnotationComposer,
      $DayCountsCreateCompanionBuilder,
      $DayCountsUpdateCompanionBuilder,
      (DayCount, $DayCountsReferences),
      DayCount,
      PrefetchHooks Function({bool operationId})
    >;
typedef $ReturnsCreateCompanionBuilder = ReturnsCompanion Function({
  required String id,
  required String saleId,
  required int total,
  Value<int> debtApplied,
  Value<int> refundDue,
  Value<int> cashRefunded,
  Value<int> rowid,
});
typedef $ReturnsUpdateCompanionBuilder = ReturnsCompanion Function({
  Value<String> id,
  Value<String> saleId,
  Value<int> total,
  Value<int> debtApplied,
  Value<int> refundDue,
  Value<int> cashRefunded,
  Value<int> rowid,
});

final class $ReturnsReferences
    extends BaseReferences<_$StoreDatabase, Returns, Return> {
  $ReturnsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _idTable(_$StoreDatabase db) =>
      db.operations.createAlias('returns__id__operations__id');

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

class $ReturnsFilterComposer extends Composer<_$StoreDatabase, Returns> {
  $ReturnsFilterComposer({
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

  ColumnFilters<int> get debtApplied => $composableBuilder(
    column: $table.debtApplied,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refundDue => $composableBuilder(
    column: $table.refundDue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashRefunded => $composableBuilder(
    column: $table.cashRefunded,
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

class $ReturnsOrderingComposer extends Composer<_$StoreDatabase, Returns> {
  $ReturnsOrderingComposer({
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

  ColumnOrderings<int> get debtApplied => $composableBuilder(
    column: $table.debtApplied,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refundDue => $composableBuilder(
    column: $table.refundDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashRefunded => $composableBuilder(
    column: $table.cashRefunded,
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

class $ReturnsAnnotationComposer extends Composer<_$StoreDatabase, Returns> {
  $ReturnsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<int> get debtApplied => $composableBuilder(
    column: $table.debtApplied,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refundDue =>
      $composableBuilder(column: $table.refundDue, builder: (column) => column);

  GeneratedColumn<int> get cashRefunded => $composableBuilder(
    column: $table.cashRefunded,
    builder: (column) => column,
  );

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

class $ReturnsTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          Returns,
          Return,
          $ReturnsFilterComposer,
          $ReturnsOrderingComposer,
          $ReturnsAnnotationComposer,
          $ReturnsCreateCompanionBuilder,
          $ReturnsUpdateCompanionBuilder,
          (Return, $ReturnsReferences),
          Return,
          PrefetchHooks Function({bool id})
        > {
  $ReturnsTableManager(_$StoreDatabase db, Returns table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ReturnsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ReturnsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ReturnsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> saleId = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> debtApplied = const Value.absent(),
                Value<int> refundDue = const Value.absent(),
                Value<int> cashRefunded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReturnsCompanion(
                id: id,
                saleId: saleId,
                total: total,
                debtApplied: debtApplied,
                refundDue: refundDue,
                cashRefunded: cashRefunded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String saleId,
                required int total,
                Value<int> debtApplied = const Value.absent(),
                Value<int> refundDue = const Value.absent(),
                Value<int> cashRefunded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReturnsCompanion.insert(
                id: id,
                saleId: saleId,
                total: total,
                debtApplied: debtApplied,
                refundDue: refundDue,
                cashRefunded: cashRefunded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Returns, Return>(table),
                  $ReturnsReferences(db, table, e),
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
                        referencedTable: $ReturnsReferences._idTable(db),
                        referencedColumn: $ReturnsReferences._idTable(db).id,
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

typedef $ReturnsProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      Returns,
      Return,
      $ReturnsFilterComposer,
      $ReturnsOrderingComposer,
      $ReturnsAnnotationComposer,
      $ReturnsCreateCompanionBuilder,
      $ReturnsUpdateCompanionBuilder,
      (Return, $ReturnsReferences),
      Return,
      PrefetchHooks Function({bool id})
    >;
typedef $ReturnLinesCreateCompanionBuilder = ReturnLinesCompanion Function({
  required String id,
  required String returnId,
  required String saleLineId,
  required int quantity,
  required String reason,
  required int resalable,
  required int amount,
  Value<int> rowid,
});
typedef $ReturnLinesUpdateCompanionBuilder = ReturnLinesCompanion Function({
  Value<String> id,
  Value<String> returnId,
  Value<String> saleLineId,
  Value<int> quantity,
  Value<String> reason,
  Value<int> resalable,
  Value<int> amount,
  Value<int> rowid,
});

final class $ReturnLinesReferences
    extends BaseReferences<_$StoreDatabase, ReturnLines, ReturnLine> {
  $ReturnLinesReferences(super.$_db, super.$_table, super.$_typedResult);

  static SaleLines _saleLineIdTable(_$StoreDatabase db) =>
      db.saleLines.createAlias('return_lines__sale_line_id__sale_lines__id');

  $SaleLinesProcessedTableManager get saleLineId {
    final $_column = $_itemColumn<String>('sale_line_id')!;

    final manager = $SaleLinesTableManager(
      $_db,
      $_db.saleLines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_saleLineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $ReturnLinesFilterComposer
    extends Composer<_$StoreDatabase, ReturnLines> {
  $ReturnLinesFilterComposer({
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

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resalable => $composableBuilder(
    column: $table.resalable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $SaleLinesFilterComposer get saleLineId {
    final $SaleLinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleLineId,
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

class $ReturnLinesOrderingComposer
    extends Composer<_$StoreDatabase, ReturnLines> {
  $ReturnLinesOrderingComposer({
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

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resalable => $composableBuilder(
    column: $table.resalable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $SaleLinesOrderingComposer get saleLineId {
    final $SaleLinesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleLineId,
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

class $ReturnLinesAnnotationComposer
    extends Composer<_$StoreDatabase, ReturnLines> {
  $ReturnLinesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get resalable =>
      $composableBuilder(column: $table.resalable, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $SaleLinesAnnotationComposer get saleLineId {
    final $SaleLinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleLineId,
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

class $ReturnLinesTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          ReturnLines,
          ReturnLine,
          $ReturnLinesFilterComposer,
          $ReturnLinesOrderingComposer,
          $ReturnLinesAnnotationComposer,
          $ReturnLinesCreateCompanionBuilder,
          $ReturnLinesUpdateCompanionBuilder,
          (ReturnLine, $ReturnLinesReferences),
          ReturnLine,
          PrefetchHooks Function({bool saleLineId})
        > {
  $ReturnLinesTableManager(_$StoreDatabase db, ReturnLines table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ReturnLinesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ReturnLinesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ReturnLinesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> returnId = const Value.absent(),
                Value<String> saleLineId = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<int> resalable = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReturnLinesCompanion(
                id: id,
                returnId: returnId,
                saleLineId: saleLineId,
                quantity: quantity,
                reason: reason,
                resalable: resalable,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String returnId,
                required String saleLineId,
                required int quantity,
                required String reason,
                required int resalable,
                required int amount,
                Value<int> rowid = const Value.absent(),
              }) => ReturnLinesCompanion.insert(
                id: id,
                returnId: returnId,
                saleLineId: saleLineId,
                quantity: quantity,
                reason: reason,
                resalable: resalable,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ReturnLines, ReturnLine>(table),
                  $ReturnLinesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({saleLineId = false}) {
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
                    if (saleLineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.saleLineId,
                        referencedTable: $ReturnLinesReferences
                            ._saleLineIdTable(db),
                        referencedColumn: $ReturnLinesReferences
                            ._saleLineIdTable(db)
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

typedef $ReturnLinesProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      ReturnLines,
      ReturnLine,
      $ReturnLinesFilterComposer,
      $ReturnLinesOrderingComposer,
      $ReturnLinesAnnotationComposer,
      $ReturnLinesCreateCompanionBuilder,
      $ReturnLinesUpdateCompanionBuilder,
      (ReturnLine, $ReturnLinesReferences),
      ReturnLine,
      PrefetchHooks Function({bool saleLineId})
    >;
typedef $AppSettingsCreateCompanionBuilder = AppSettingsCompanion Function({
  required String settingKey,
  required String settingValue,
  Value<int> rowid,
});
typedef $AppSettingsUpdateCompanionBuilder = AppSettingsCompanion Function({
  Value<String> settingKey,
  Value<String> settingValue,
  Value<int> rowid,
});

class $AppSettingsFilterComposer
    extends Composer<_$StoreDatabase, AppSettings> {
  $AppSettingsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $AppSettingsOrderingComposer
    extends Composer<_$StoreDatabase, AppSettings> {
  $AppSettingsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AppSettingsAnnotationComposer
    extends Composer<_$StoreDatabase, AppSettings> {
  $AppSettingsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => column,
  );
}

class $AppSettingsTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          AppSettings,
          AppSetting,
          $AppSettingsFilterComposer,
          $AppSettingsOrderingComposer,
          $AppSettingsAnnotationComposer,
          $AppSettingsCreateCompanionBuilder,
          $AppSettingsUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$StoreDatabase, AppSettings, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $AppSettingsTableManager(_$StoreDatabase db, AppSettings table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AppSettingsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AppSettingsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AppSettingsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> settingKey = const Value.absent(),
                Value<String> settingValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                settingKey: settingKey,
                settingValue: settingValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String settingKey,
                required String settingValue,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                settingKey: settingKey,
                settingValue: settingValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AppSettings, AppSetting>(table),
                  BaseReferences<_$StoreDatabase, AppSettings, AppSetting>(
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

typedef $AppSettingsProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      AppSettings,
      AppSetting,
      $AppSettingsFilterComposer,
      $AppSettingsOrderingComposer,
      $AppSettingsAnnotationComposer,
      $AppSettingsCreateCompanionBuilder,
      $AppSettingsUpdateCompanionBuilder,
      (AppSetting, BaseReferences<_$StoreDatabase, AppSettings, AppSetting>),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $RefundsCreateCompanionBuilder = RefundsCompanion Function({
  required String id,
  required String customerId,
  required String method,
  required int amountDue,
  Value<int> rowid,
});
typedef $RefundsUpdateCompanionBuilder = RefundsCompanion Function({
  Value<String> id,
  Value<String> customerId,
  Value<String> method,
  Value<int> amountDue,
  Value<int> rowid,
});

final class $RefundsReferences
    extends BaseReferences<_$StoreDatabase, Refunds, Refund> {
  $RefundsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _idTable(_$StoreDatabase db) =>
      db.operations.createAlias('refunds__id__operations__id');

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

  static Customers _customerIdTable(_$StoreDatabase db) =>
      db.customers.createAlias('refunds__customer_id__customers__id');

  $CustomersProcessedTableManager get customerId {
    final $_column = $_itemColumn<String>('customer_id')!;

    final manager = $CustomersTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $RefundsFilterComposer extends Composer<_$StoreDatabase, Refunds> {
  $RefundsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountDue => $composableBuilder(
    column: $table.amountDue,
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

  $CustomersFilterComposer get customerId {
    final $CustomersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CustomersFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RefundsOrderingComposer extends Composer<_$StoreDatabase, Refunds> {
  $RefundsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountDue => $composableBuilder(
    column: $table.amountDue,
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

  $CustomersOrderingComposer get customerId {
    final $CustomersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CustomersOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RefundsAnnotationComposer extends Composer<_$StoreDatabase, Refunds> {
  $RefundsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<int> get amountDue =>
      $composableBuilder(column: $table.amountDue, builder: (column) => column);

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

  $CustomersAnnotationComposer get customerId {
    final $CustomersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CustomersAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RefundsTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          Refunds,
          Refund,
          $RefundsFilterComposer,
          $RefundsOrderingComposer,
          $RefundsAnnotationComposer,
          $RefundsCreateCompanionBuilder,
          $RefundsUpdateCompanionBuilder,
          (Refund, $RefundsReferences),
          Refund,
          PrefetchHooks Function({bool id, bool customerId})
        > {
  $RefundsTableManager(_$StoreDatabase db, Refunds table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $RefundsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $RefundsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $RefundsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<int> amountDue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RefundsCompanion(
                id: id,
                customerId: customerId,
                method: method,
                amountDue: amountDue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String customerId,
                required String method,
                required int amountDue,
                Value<int> rowid = const Value.absent(),
              }) => RefundsCompanion.insert(
                id: id,
                customerId: customerId,
                method: method,
                amountDue: amountDue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Refunds, Refund>(table),
                  $RefundsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({id = false, customerId = false}) {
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
                        referencedTable: $RefundsReferences._idTable(db),
                        referencedColumn: $RefundsReferences._idTable(db).id,
                      ) as T;
                    }
                    if (customerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.customerId,
                        referencedTable: $RefundsReferences._customerIdTable(
                          db,
                        ),
                        referencedColumn: $RefundsReferences
                            ._customerIdTable(db)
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

typedef $RefundsProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      Refunds,
      Refund,
      $RefundsFilterComposer,
      $RefundsOrderingComposer,
      $RefundsAnnotationComposer,
      $RefundsCreateCompanionBuilder,
      $RefundsUpdateCompanionBuilder,
      (Refund, $RefundsReferences),
      Refund,
      PrefetchHooks Function({bool id, bool customerId})
    >;
typedef $SettlementsCreateCompanionBuilder = SettlementsCompanion Function({
  required String id,
  required String refundId,
  required String method,
  required int amount,
  Value<String?> reference,
  Value<int> rowid,
});
typedef $SettlementsUpdateCompanionBuilder = SettlementsCompanion Function({
  Value<String> id,
  Value<String> refundId,
  Value<String> method,
  Value<int> amount,
  Value<String?> reference,
  Value<int> rowid,
});

final class $SettlementsReferences
    extends BaseReferences<_$StoreDatabase, Settlements, Settlement> {
  $SettlementsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _idTable(_$StoreDatabase db) =>
      db.operations.createAlias('settlements__id__operations__id');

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

class $SettlementsFilterComposer
    extends Composer<_$StoreDatabase, Settlements> {
  $SettlementsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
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

class $SettlementsOrderingComposer
    extends Composer<_$StoreDatabase, Settlements> {
  $SettlementsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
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

class $SettlementsAnnotationComposer
    extends Composer<_$StoreDatabase, Settlements> {
  $SettlementsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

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

class $SettlementsTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          Settlements,
          Settlement,
          $SettlementsFilterComposer,
          $SettlementsOrderingComposer,
          $SettlementsAnnotationComposer,
          $SettlementsCreateCompanionBuilder,
          $SettlementsUpdateCompanionBuilder,
          (Settlement, $SettlementsReferences),
          Settlement,
          PrefetchHooks Function({bool id})
        > {
  $SettlementsTableManager(_$StoreDatabase db, Settlements table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SettlementsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SettlementsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SettlementsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> refundId = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettlementsCompanion(
                id: id,
                refundId: refundId,
                method: method,
                amount: amount,
                reference: reference,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String refundId,
                required String method,
                required int amount,
                Value<String?> reference = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettlementsCompanion.insert(
                id: id,
                refundId: refundId,
                method: method,
                amount: amount,
                reference: reference,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Settlements, Settlement>(table),
                  $SettlementsReferences(db, table, e),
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
                        referencedTable: $SettlementsReferences._idTable(db),
                        referencedColumn: $SettlementsReferences
                            ._idTable(db)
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

typedef $SettlementsProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      Settlements,
      Settlement,
      $SettlementsFilterComposer,
      $SettlementsOrderingComposer,
      $SettlementsAnnotationComposer,
      $SettlementsCreateCompanionBuilder,
      $SettlementsUpdateCompanionBuilder,
      (Settlement, $SettlementsReferences),
      Settlement,
      PrefetchHooks Function({bool id})
    >;
typedef $CostRevisionsCreateCompanionBuilder = CostRevisionsCompanion Function({
  required String id,
  required String operationId,
  required String partId,
  required String priorStatus,
  Value<int?> priorCost,
  required int revisedCost,
  Value<int?> priorProfit,
  required int revisedProfit,
  Value<int> rowid,
});
typedef $CostRevisionsUpdateCompanionBuilder = CostRevisionsCompanion Function({
  Value<String> id,
  Value<String> operationId,
  Value<String> partId,
  Value<String> priorStatus,
  Value<int?> priorCost,
  Value<int> revisedCost,
  Value<int?> priorProfit,
  Value<int> revisedProfit,
  Value<int> rowid,
});

final class $CostRevisionsReferences
    extends BaseReferences<_$StoreDatabase, CostRevisions, CostRevision> {
  $CostRevisionsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Operations _operationIdTable(_$StoreDatabase db) =>
      db.operations.createAlias('cost_revisions__operation_id__operations__id');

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

  static CostParts _partIdTable(_$StoreDatabase db) =>
      db.costParts.createAlias('cost_revisions__part_id__cost_parts__id');

  $CostPartsProcessedTableManager get partId {
    final $_column = $_itemColumn<String>('part_id')!;

    final manager = $CostPartsTableManager(
      $_db,
      $_db.costParts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_partIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CostRevisionsFilterComposer
    extends Composer<_$StoreDatabase, CostRevisions> {
  $CostRevisionsFilterComposer({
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

  ColumnFilters<String> get priorStatus => $composableBuilder(
    column: $table.priorStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priorCost => $composableBuilder(
    column: $table.priorCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revisedCost => $composableBuilder(
    column: $table.revisedCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priorProfit => $composableBuilder(
    column: $table.priorProfit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revisedProfit => $composableBuilder(
    column: $table.revisedProfit,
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

  $CostPartsFilterComposer get partId {
    final $CostPartsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partId,
      referencedTable: $db.costParts,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }
}

class $CostRevisionsOrderingComposer
    extends Composer<_$StoreDatabase, CostRevisions> {
  $CostRevisionsOrderingComposer({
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

  ColumnOrderings<String> get priorStatus => $composableBuilder(
    column: $table.priorStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priorCost => $composableBuilder(
    column: $table.priorCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revisedCost => $composableBuilder(
    column: $table.revisedCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priorProfit => $composableBuilder(
    column: $table.priorProfit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revisedProfit => $composableBuilder(
    column: $table.revisedProfit,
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

  $CostPartsOrderingComposer get partId {
    final $CostPartsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partId,
      referencedTable: $db.costParts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CostPartsOrderingComposer(
            $db: $db,
            $table: $db.costParts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CostRevisionsAnnotationComposer
    extends Composer<_$StoreDatabase, CostRevisions> {
  $CostRevisionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get priorStatus => $composableBuilder(
    column: $table.priorStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priorCost =>
      $composableBuilder(column: $table.priorCost, builder: (column) => column);

  GeneratedColumn<int> get revisedCost => $composableBuilder(
    column: $table.revisedCost,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priorProfit => $composableBuilder(
    column: $table.priorProfit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revisedProfit => $composableBuilder(
    column: $table.revisedProfit,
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

  $CostPartsAnnotationComposer get partId {
    final $CostPartsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partId,
      referencedTable: $db.costParts,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }
}

class $CostRevisionsTableManager
    extends
        RootTableManager<
          _$StoreDatabase,
          CostRevisions,
          CostRevision,
          $CostRevisionsFilterComposer,
          $CostRevisionsOrderingComposer,
          $CostRevisionsAnnotationComposer,
          $CostRevisionsCreateCompanionBuilder,
          $CostRevisionsUpdateCompanionBuilder,
          (CostRevision, $CostRevisionsReferences),
          CostRevision,
          PrefetchHooks Function({bool operationId, bool partId})
        > {
  $CostRevisionsTableManager(_$StoreDatabase db, CostRevisions table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CostRevisionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CostRevisionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CostRevisionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<String> partId = const Value.absent(),
                Value<String> priorStatus = const Value.absent(),
                Value<int?> priorCost = const Value.absent(),
                Value<int> revisedCost = const Value.absent(),
                Value<int?> priorProfit = const Value.absent(),
                Value<int> revisedProfit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CostRevisionsCompanion(
                id: id,
                operationId: operationId,
                partId: partId,
                priorStatus: priorStatus,
                priorCost: priorCost,
                revisedCost: revisedCost,
                priorProfit: priorProfit,
                revisedProfit: revisedProfit,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String operationId,
                required String partId,
                required String priorStatus,
                Value<int?> priorCost = const Value.absent(),
                required int revisedCost,
                Value<int?> priorProfit = const Value.absent(),
                required int revisedProfit,
                Value<int> rowid = const Value.absent(),
              }) => CostRevisionsCompanion.insert(
                id: id,
                operationId: operationId,
                partId: partId,
                priorStatus: priorStatus,
                priorCost: priorCost,
                revisedCost: revisedCost,
                priorProfit: priorProfit,
                revisedProfit: revisedProfit,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CostRevisions, CostRevision>(table),
                  $CostRevisionsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({operationId = false, partId = false}) {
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
                        referencedTable: $CostRevisionsReferences
                            ._operationIdTable(db),
                        referencedColumn: $CostRevisionsReferences
                            ._operationIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (partId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.partId,
                        referencedTable: $CostRevisionsReferences._partIdTable(
                          db,
                        ),
                        referencedColumn: $CostRevisionsReferences
                            ._partIdTable(db)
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

typedef $CostRevisionsProcessedTableManager =
    ProcessedTableManager<
      _$StoreDatabase,
      CostRevisions,
      CostRevision,
      $CostRevisionsFilterComposer,
      $CostRevisionsOrderingComposer,
      $CostRevisionsAnnotationComposer,
      $CostRevisionsCreateCompanionBuilder,
      $CostRevisionsUpdateCompanionBuilder,
      (CostRevision, $CostRevisionsReferences),
      CostRevision,
      PrefetchHooks Function({bool operationId, bool partId})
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
  $CustomersTableManager get customers =>
      $CustomersTableManager(_db, _db.customers);
  $SalesTableManager get sales => $SalesTableManager(_db, _db.sales);
  $SaleLinesTableManager get saleLines =>
      $SaleLinesTableManager(_db, _db.saleLines);
  $CostPartsTableManager get costParts =>
      $CostPartsTableManager(_db, _db.costParts);
  $PaymentsTableManager get payments =>
      $PaymentsTableManager(_db, _db.payments);
  $PurchasesTableManager get purchases =>
      $PurchasesTableManager(_db, _db.purchases);
  $PurchaseLinesTableManager get purchaseLines =>
      $PurchaseLinesTableManager(_db, _db.purchaseLines);
  $PriceChangesTableManager get priceChanges =>
      $PriceChangesTableManager(_db, _db.priceChanges);
  $StockMovesTableManager get stockMoves =>
      $StockMovesTableManager(_db, _db.stockMoves);
  $DebtEntriesTableManager get debtEntries =>
      $DebtEntriesTableManager(_db, _db.debtEntries);
  $ExpensesTableManager get expenses =>
      $ExpensesTableManager(_db, _db.expenses);
  $OwnerMovesTableManager get ownerMoves =>
      $OwnerMovesTableManager(_db, _db.ownerMoves);
  $DayCountsTableManager get dayCounts =>
      $DayCountsTableManager(_db, _db.dayCounts);
  $ReturnsTableManager get returns => $ReturnsTableManager(_db, _db.returns);
  $ReturnLinesTableManager get returnLines =>
      $ReturnLinesTableManager(_db, _db.returnLines);
  $AppSettingsTableManager get appSettings =>
      $AppSettingsTableManager(_db, _db.appSettings);
  $RefundsTableManager get refunds => $RefundsTableManager(_db, _db.refunds);
  $SettlementsTableManager get settlements =>
      $SettlementsTableManager(_db, _db.settlements);
  $CostRevisionsTableManager get costRevisions =>
      $CostRevisionsTableManager(_db, _db.costRevisions);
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
  final int? archivedAt;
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
    this.archivedAt,
    this.available,
  });
}

class ProductStockLedgerResult {
  final String productId;
  final int piecesDelta;
  final int? valueDelta;
  ProductStockLedgerResult({
    required this.productId,
    required this.piecesDelta,
    this.valueDelta,
  });
}

class LatestPurchaseLinesResult {
  final String productId;
  final int costTotal;
  final int pieces;
  LatestPurchaseLinesResult({
    required this.productId,
    required this.costTotal,
    required this.pieces,
  });
}

class StockAdjustmentHistoryResult {
  final String id;
  final int seq;
  final int recordedAt;
  final String businessDate;
  final String? reasonCode;
  final String? notes;
  final String productId;
  final String productName;
  final int piecesDelta;
  final int? valueDelta;
  StockAdjustmentHistoryResult({
    required this.id,
    required this.seq,
    required this.recordedAt,
    required this.businessDate,
    this.reasonCode,
    this.notes,
    required this.productId,
    required this.productName,
    required this.piecesDelta,
    this.valueDelta,
  });
}

class CustomerRowsResult {
  final String id;
  final String nickname;
  final String? mobile;
  final String? address;
  final String? notes;
  final int? creditLimit;
  final int? archivedAt;
  final int balance;
  CustomerRowsResult({
    required this.id,
    required this.nickname,
    this.mobile,
    this.address,
    this.notes,
    this.creditLimit,
    this.archivedAt,
    required this.balance,
  });
}

class CustomerActivityResult {
  final String id;
  final int seq;
  final int recordedAt;
  final String businessDate;
  final String? reasonCode;
  final String? notes;
  final String customerId;
  final String kind;
  final int amountDelta;
  final int limitOverride;
  final String? paymentMethod;
  final int? paymentReceived;
  final int? paymentChange;
  final String? reversedById;
  CustomerActivityResult({
    required this.id,
    required this.seq,
    required this.recordedAt,
    required this.businessDate,
    this.reasonCode,
    this.notes,
    required this.customerId,
    required this.kind,
    required this.amountDelta,
    required this.limitOverride,
    this.paymentMethod,
    this.paymentReceived,
    this.paymentChange,
    this.reversedById,
  });
}

class DailyExpensesSummaryResult {
  final int totalExpenses;
  final int cashExpenses;
  DailyExpensesSummaryResult({
    required this.totalExpenses,
    required this.cashExpenses,
  });
}

class ExpenseHistoryResult {
  final String id;
  final int seq;
  final int recordedAt;
  final String businessDate;
  final String category;
  final String method;
  final int amount;
  final String? notes;
  ExpenseHistoryResult({
    required this.id,
    required this.seq,
    required this.recordedAt,
    required this.businessDate,
    required this.category,
    required this.method,
    required this.amount,
    this.notes,
  });
}

class DailyOwnerMovesSummaryResult {
  final int capitalIn;
  final int cashWithdrawal;
  final int withdrawalInKind;
  DailyOwnerMovesSummaryResult({
    required this.capitalIn,
    required this.cashWithdrawal,
    required this.withdrawalInKind,
  });
}

class OwnerMoveHistoryResult {
  final String id;
  final int seq;
  final int recordedAt;
  final String businessDate;
  final String kind;
  final int? amount;
  final String? notes;
  final String? productId;
  final String? productName;
  final int? piecesDelta;
  OwnerMoveHistoryResult({
    required this.id,
    required this.seq,
    required this.recordedAt,
    required this.businessDate,
    required this.kind,
    this.amount,
    this.notes,
    this.productId,
    this.productName,
    this.piecesDelta,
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

class DailyReturnsSummaryResult {
  final int returnsTotal;
  final int cashRefunded;
  DailyReturnsSummaryResult({
    required this.returnsTotal,
    required this.cashRefunded,
  });
}
