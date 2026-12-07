// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, TransactionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountRpMeta = const VerificationMeta(
    'amountRp',
  );
  @override
  late final GeneratedColumn<int> amountRp = GeneratedColumn<int>(
    'amount_rp',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('typed'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amountRp,
    note,
    category,
    createdAt,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('amount_rp')) {
      context.handle(
        _amountRpMeta,
        amountRp.isAcceptableOrUnknown(data['amount_rp']!, _amountRpMeta),
      );
    } else if (isInserting) {
      context.missing(_amountRpMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      amountRp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_rp'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class TransactionRow extends DataClass implements Insertable<TransactionRow> {
  final String id;
  final int amountRp;
  final String note;
  final String category;
  final DateTime createdAt;
  final String source;
  const TransactionRow({
    required this.id,
    required this.amountRp,
    required this.note,
    required this.category,
    required this.createdAt,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['amount_rp'] = Variable<int>(amountRp);
    map['note'] = Variable<String>(note);
    map['category'] = Variable<String>(category);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['source'] = Variable<String>(source);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      amountRp: Value(amountRp),
      note: Value(note),
      category: Value(category),
      createdAt: Value(createdAt),
      source: Value(source),
    );
  }

  factory TransactionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionRow(
      id: serializer.fromJson<String>(json['id']),
      amountRp: serializer.fromJson<int>(json['amountRp']),
      note: serializer.fromJson<String>(json['note']),
      category: serializer.fromJson<String>(json['category']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'amountRp': serializer.toJson<int>(amountRp),
      'note': serializer.toJson<String>(note),
      'category': serializer.toJson<String>(category),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'source': serializer.toJson<String>(source),
    };
  }

  TransactionRow copyWith({
    String? id,
    int? amountRp,
    String? note,
    String? category,
    DateTime? createdAt,
    String? source,
  }) => TransactionRow(
    id: id ?? this.id,
    amountRp: amountRp ?? this.amountRp,
    note: note ?? this.note,
    category: category ?? this.category,
    createdAt: createdAt ?? this.createdAt,
    source: source ?? this.source,
  );
  TransactionRow copyWithCompanion(TransactionsCompanion data) {
    return TransactionRow(
      id: data.id.present ? data.id.value : this.id,
      amountRp: data.amountRp.present ? data.amountRp.value : this.amountRp,
      note: data.note.present ? data.note.value : this.note,
      category: data.category.present ? data.category.value : this.category,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRow(')
          ..write('id: $id, ')
          ..write('amountRp: $amountRp, ')
          ..write('note: $note, ')
          ..write('category: $category, ')
          ..write('createdAt: $createdAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, amountRp, note, category, createdAt, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionRow &&
          other.id == this.id &&
          other.amountRp == this.amountRp &&
          other.note == this.note &&
          other.category == this.category &&
          other.createdAt == this.createdAt &&
          other.source == this.source);
}

class TransactionsCompanion extends UpdateCompanion<TransactionRow> {
  final Value<String> id;
  final Value<int> amountRp;
  final Value<String> note;
  final Value<String> category;
  final Value<DateTime> createdAt;
  final Value<String> source;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.amountRp = const Value.absent(),
    this.note = const Value.absent(),
    this.category = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required int amountRp,
    required String note,
    required String category,
    required DateTime createdAt,
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       amountRp = Value(amountRp),
       note = Value(note),
       category = Value(category),
       createdAt = Value(createdAt);
  static Insertable<TransactionRow> custom({
    Expression<String>? id,
    Expression<int>? amountRp,
    Expression<String>? note,
    Expression<String>? category,
    Expression<DateTime>? createdAt,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amountRp != null) 'amount_rp': amountRp,
      if (note != null) 'note': note,
      if (category != null) 'category': category,
      if (createdAt != null) 'created_at': createdAt,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<int>? amountRp,
    Value<String>? note,
    Value<String>? category,
    Value<DateTime>? createdAt,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      amountRp: amountRp ?? this.amountRp,
      note: note ?? this.note,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (amountRp.present) {
      map['amount_rp'] = Variable<int>(amountRp.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('amountRp: $amountRp, ')
          ..write('note: $note, ')
          ..write('category: $category, ')
          ..write('createdAt: $createdAt, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _monthlyAllowanceRpMeta =
      const VerificationMeta('monthlyAllowanceRp');
  @override
  late final GeneratedColumn<int> monthlyAllowanceRp = GeneratedColumn<int>(
    'monthly_allowance_rp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleStartDayMeta = const VerificationMeta(
    'cycleStartDay',
  );
  @override
  late final GeneratedColumn<int> cycleStartDay = GeneratedColumn<int>(
    'cycle_start_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, monthlyAllowanceRp, cycleStartDay];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('monthly_allowance_rp')) {
      context.handle(
        _monthlyAllowanceRpMeta,
        monthlyAllowanceRp.isAcceptableOrUnknown(
          data['monthly_allowance_rp']!,
          _monthlyAllowanceRpMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyAllowanceRpMeta);
    }
    if (data.containsKey('cycle_start_day')) {
      context.handle(
        _cycleStartDayMeta,
        cycleStartDay.isAcceptableOrUnknown(
          data['cycle_start_day']!,
          _cycleStartDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cycleStartDayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthlyAllowanceRp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_allowance_rp'],
      )!,
      cycleStartDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_start_day'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final int monthlyAllowanceRp;
  final int cycleStartDay;
  const AppSettingsRow({
    required this.id,
    required this.monthlyAllowanceRp,
    required this.cycleStartDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['monthly_allowance_rp'] = Variable<int>(monthlyAllowanceRp);
    map['cycle_start_day'] = Variable<int>(cycleStartDay);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      id: Value(id),
      monthlyAllowanceRp: Value(monthlyAllowanceRp),
      cycleStartDay: Value(cycleStartDay),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      monthlyAllowanceRp: serializer.fromJson<int>(json['monthlyAllowanceRp']),
      cycleStartDay: serializer.fromJson<int>(json['cycleStartDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthlyAllowanceRp': serializer.toJson<int>(monthlyAllowanceRp),
      'cycleStartDay': serializer.toJson<int>(cycleStartDay),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    int? monthlyAllowanceRp,
    int? cycleStartDay,
  }) => AppSettingsRow(
    id: id ?? this.id,
    monthlyAllowanceRp: monthlyAllowanceRp ?? this.monthlyAllowanceRp,
    cycleStartDay: cycleStartDay ?? this.cycleStartDay,
  );
  AppSettingsRow copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      monthlyAllowanceRp: data.monthlyAllowanceRp.present
          ? data.monthlyAllowanceRp.value
          : this.monthlyAllowanceRp,
      cycleStartDay: data.cycleStartDay.present
          ? data.cycleStartDay.value
          : this.cycleStartDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('monthlyAllowanceRp: $monthlyAllowanceRp, ')
          ..write('cycleStartDay: $cycleStartDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, monthlyAllowanceRp, cycleStartDay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.monthlyAllowanceRp == this.monthlyAllowanceRp &&
          other.cycleStartDay == this.cycleStartDay);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<int> monthlyAllowanceRp;
  final Value<int> cycleStartDay;
  const AppSettingsTableCompanion({
    this.id = const Value.absent(),
    this.monthlyAllowanceRp = const Value.absent(),
    this.cycleStartDay = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    required int monthlyAllowanceRp,
    required int cycleStartDay,
  }) : monthlyAllowanceRp = Value(monthlyAllowanceRp),
       cycleStartDay = Value(cycleStartDay);
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<int>? monthlyAllowanceRp,
    Expression<int>? cycleStartDay,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthlyAllowanceRp != null)
        'monthly_allowance_rp': monthlyAllowanceRp,
      if (cycleStartDay != null) 'cycle_start_day': cycleStartDay,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? monthlyAllowanceRp,
    Value<int>? cycleStartDay,
  }) {
    return AppSettingsTableCompanion(
      id: id ?? this.id,
      monthlyAllowanceRp: monthlyAllowanceRp ?? this.monthlyAllowanceRp,
      cycleStartDay: cycleStartDay ?? this.cycleStartDay,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthlyAllowanceRp.present) {
      map['monthly_allowance_rp'] = Variable<int>(monthlyAllowanceRp.value);
    }
    if (cycleStartDay.present) {
      map['cycle_start_day'] = Variable<int>(cycleStartDay.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('monthlyAllowanceRp: $monthlyAllowanceRp, ')
          ..write('cycleStartDay: $cycleStartDay')
          ..write(')'))
        .toString();
  }
}

class $TokenCountsTable extends TokenCounts
    with TableInfo<$TokenCountsTable, TokenCount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TokenCountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [token, category, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'token_counts';
  @override
  VerificationContext validateIntegrity(
    Insertable<TokenCount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {token, category};
  @override
  TokenCount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TokenCount(
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $TokenCountsTable createAlias(String alias) {
    return $TokenCountsTable(attachedDatabase, alias);
  }
}

class TokenCount extends DataClass implements Insertable<TokenCount> {
  final String token;
  final String category;
  final int count;
  const TokenCount({
    required this.token,
    required this.category,
    required this.count,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['token'] = Variable<String>(token);
    map['category'] = Variable<String>(category);
    map['count'] = Variable<int>(count);
    return map;
  }

  TokenCountsCompanion toCompanion(bool nullToAbsent) {
    return TokenCountsCompanion(
      token: Value(token),
      category: Value(category),
      count: Value(count),
    );
  }

  factory TokenCount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TokenCount(
      token: serializer.fromJson<String>(json['token']),
      category: serializer.fromJson<String>(json['category']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'token': serializer.toJson<String>(token),
      'category': serializer.toJson<String>(category),
      'count': serializer.toJson<int>(count),
    };
  }

  TokenCount copyWith({String? token, String? category, int? count}) =>
      TokenCount(
        token: token ?? this.token,
        category: category ?? this.category,
        count: count ?? this.count,
      );
  TokenCount copyWithCompanion(TokenCountsCompanion data) {
    return TokenCount(
      token: data.token.present ? data.token.value : this.token,
      category: data.category.present ? data.category.value : this.category,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TokenCount(')
          ..write('token: $token, ')
          ..write('category: $category, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(token, category, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TokenCount &&
          other.token == this.token &&
          other.category == this.category &&
          other.count == this.count);
}

class TokenCountsCompanion extends UpdateCompanion<TokenCount> {
  final Value<String> token;
  final Value<String> category;
  final Value<int> count;
  final Value<int> rowid;
  const TokenCountsCompanion({
    this.token = const Value.absent(),
    this.category = const Value.absent(),
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TokenCountsCompanion.insert({
    required String token,
    required String category,
    required int count,
    this.rowid = const Value.absent(),
  }) : token = Value(token),
       category = Value(category),
       count = Value(count);
  static Insertable<TokenCount> custom({
    Expression<String>? token,
    Expression<String>? category,
    Expression<int>? count,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (token != null) 'token': token,
      if (category != null) 'category': category,
      if (count != null) 'count': count,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TokenCountsCompanion copyWith({
    Value<String>? token,
    Value<String>? category,
    Value<int>? count,
    Value<int>? rowid,
  }) {
    return TokenCountsCompanion(
      token: token ?? this.token,
      category: category ?? this.category,
      count: count ?? this.count,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TokenCountsCompanion(')
          ..write('token: $token, ')
          ..write('category: $category, ')
          ..write('count: $count, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoryCountsTable extends CategoryCounts
    with TableInfo<$CategoryCountsTable, CategoryCount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryCountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _docsMeta = const VerificationMeta('docs');
  @override
  late final GeneratedColumn<int> docs = GeneratedColumn<int>(
    'docs',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [category, docs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_counts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryCount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('docs')) {
      context.handle(
        _docsMeta,
        docs.isAcceptableOrUnknown(data['docs']!, _docsMeta),
      );
    } else if (isInserting) {
      context.missing(_docsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {category};
  @override
  CategoryCount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryCount(
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      docs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}docs'],
      )!,
    );
  }

  @override
  $CategoryCountsTable createAlias(String alias) {
    return $CategoryCountsTable(attachedDatabase, alias);
  }
}

class CategoryCount extends DataClass implements Insertable<CategoryCount> {
  final String category;
  final int docs;
  const CategoryCount({required this.category, required this.docs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category'] = Variable<String>(category);
    map['docs'] = Variable<int>(docs);
    return map;
  }

  CategoryCountsCompanion toCompanion(bool nullToAbsent) {
    return CategoryCountsCompanion(
      category: Value(category),
      docs: Value(docs),
    );
  }

  factory CategoryCount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryCount(
      category: serializer.fromJson<String>(json['category']),
      docs: serializer.fromJson<int>(json['docs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'category': serializer.toJson<String>(category),
      'docs': serializer.toJson<int>(docs),
    };
  }

  CategoryCount copyWith({String? category, int? docs}) => CategoryCount(
    category: category ?? this.category,
    docs: docs ?? this.docs,
  );
  CategoryCount copyWithCompanion(CategoryCountsCompanion data) {
    return CategoryCount(
      category: data.category.present ? data.category.value : this.category,
      docs: data.docs.present ? data.docs.value : this.docs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryCount(')
          ..write('category: $category, ')
          ..write('docs: $docs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(category, docs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryCount &&
          other.category == this.category &&
          other.docs == this.docs);
}

class CategoryCountsCompanion extends UpdateCompanion<CategoryCount> {
  final Value<String> category;
  final Value<int> docs;
  final Value<int> rowid;
  const CategoryCountsCompanion({
    this.category = const Value.absent(),
    this.docs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryCountsCompanion.insert({
    required String category,
    required int docs,
    this.rowid = const Value.absent(),
  }) : category = Value(category),
       docs = Value(docs);
  static Insertable<CategoryCount> custom({
    Expression<String>? category,
    Expression<int>? docs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (category != null) 'category': category,
      if (docs != null) 'docs': docs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryCountsCompanion copyWith({
    Value<String>? category,
    Value<int>? docs,
    Value<int>? rowid,
  }) {
    return CategoryCountsCompanion(
      category: category ?? this.category,
      docs: docs ?? this.docs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (docs.present) {
      map['docs'] = Variable<int>(docs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryCountsCompanion(')
          ..write('category: $category, ')
          ..write('docs: $docs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final $TokenCountsTable tokenCounts = $TokenCountsTable(this);
  late final $CategoryCountsTable categoryCounts = $CategoryCountsTable(this);
  late final TransactionDao transactionDao = TransactionDao(
    this as AppDatabase,
  );
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    transactions,
    appSettingsTable,
    tokenCounts,
    categoryCounts,
  ];
}

typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String id,
      required int amountRp,
      required String note,
      required String category,
      required DateTime createdAt,
      Value<String> source,
      Value<int> rowid,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> id,
      Value<int> amountRp,
      Value<String> note,
      Value<String> category,
      Value<DateTime> createdAt,
      Value<String> source,
      Value<int> rowid,
    });

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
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

  ColumnFilters<int> get amountRp => $composableBuilder(
    column: $table.amountRp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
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

  ColumnOrderings<int> get amountRp => $composableBuilder(
    column: $table.amountRp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amountRp =>
      $composableBuilder(column: $table.amountRp, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          TransactionRow,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (
            TransactionRow,
            BaseReferences<_$AppDatabase, $TransactionsTable, TransactionRow>,
          ),
          TransactionRow,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> amountRp = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                amountRp: amountRp,
                note: note,
                category: category,
                createdAt: createdAt,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int amountRp,
                required String note,
                required String category,
                required DateTime createdAt,
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                amountRp: amountRp,
                note: note,
                category: category,
                createdAt: createdAt,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTable, TransactionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TransactionsTable,
                    TransactionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      TransactionRow,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (
        TransactionRow,
        BaseReferences<_$AppDatabase, $TransactionsTable, TransactionRow>,
      ),
      TransactionRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      required int monthlyAllowanceRp,
      required int cycleStartDay,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<int> monthlyAllowanceRp,
      Value<int> cycleStartDay,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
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

  ColumnFilters<int> get monthlyAllowanceRp => $composableBuilder(
    column: $table.monthlyAllowanceRp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cycleStartDay => $composableBuilder(
    column: $table.cycleStartDay,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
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

  ColumnOrderings<int> get monthlyAllowanceRp => $composableBuilder(
    column: $table.monthlyAllowanceRp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycleStartDay => $composableBuilder(
    column: $table.cycleStartDay,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get monthlyAllowanceRp => $composableBuilder(
    column: $table.monthlyAllowanceRp,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cycleStartDay => $composableBuilder(
    column: $table.cycleStartDay,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsRow,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsTableTable,
              AppSettingsRow
            >,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthlyAllowanceRp = const Value.absent(),
                Value<int> cycleStartDay = const Value.absent(),
              }) => AppSettingsTableCompanion(
                id: id,
                monthlyAllowanceRp: monthlyAllowanceRp,
                cycleStartDay: cycleStartDay,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int monthlyAllowanceRp,
                required int cycleStartDay,
              }) => AppSettingsTableCompanion.insert(
                id: id,
                monthlyAllowanceRp: monthlyAllowanceRp,
                cycleStartDay: cycleStartDay,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTableTable,
                    AppSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettingsRow,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$TokenCountsTableCreateCompanionBuilder =
    TokenCountsCompanion Function({
      required String token,
      required String category,
      required int count,
      Value<int> rowid,
    });
typedef $$TokenCountsTableUpdateCompanionBuilder =
    TokenCountsCompanion Function({
      Value<String> token,
      Value<String> category,
      Value<int> count,
      Value<int> rowid,
    });

class $$TokenCountsTableFilterComposer
    extends Composer<_$AppDatabase, $TokenCountsTable> {
  $$TokenCountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TokenCountsTableOrderingComposer
    extends Composer<_$AppDatabase, $TokenCountsTable> {
  $$TokenCountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TokenCountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TokenCountsTable> {
  $$TokenCountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);
}

class $$TokenCountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TokenCountsTable,
          TokenCount,
          $$TokenCountsTableFilterComposer,
          $$TokenCountsTableOrderingComposer,
          $$TokenCountsTableAnnotationComposer,
          $$TokenCountsTableCreateCompanionBuilder,
          $$TokenCountsTableUpdateCompanionBuilder,
          (
            TokenCount,
            BaseReferences<_$AppDatabase, $TokenCountsTable, TokenCount>,
          ),
          TokenCount,
          PrefetchHooks Function()
        > {
  $$TokenCountsTableTableManager(_$AppDatabase db, $TokenCountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TokenCountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TokenCountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TokenCountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> token = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TokenCountsCompanion(
                token: token,
                category: category,
                count: count,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String token,
                required String category,
                required int count,
                Value<int> rowid = const Value.absent(),
              }) => TokenCountsCompanion.insert(
                token: token,
                category: category,
                count: count,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TokenCountsTable, TokenCount>(table),
                  BaseReferences<_$AppDatabase, $TokenCountsTable, TokenCount>(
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

typedef $$TokenCountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TokenCountsTable,
      TokenCount,
      $$TokenCountsTableFilterComposer,
      $$TokenCountsTableOrderingComposer,
      $$TokenCountsTableAnnotationComposer,
      $$TokenCountsTableCreateCompanionBuilder,
      $$TokenCountsTableUpdateCompanionBuilder,
      (
        TokenCount,
        BaseReferences<_$AppDatabase, $TokenCountsTable, TokenCount>,
      ),
      TokenCount,
      PrefetchHooks Function()
    >;
typedef $$CategoryCountsTableCreateCompanionBuilder =
    CategoryCountsCompanion Function({
      required String category,
      required int docs,
      Value<int> rowid,
    });
typedef $$CategoryCountsTableUpdateCompanionBuilder =
    CategoryCountsCompanion Function({
      Value<String> category,
      Value<int> docs,
      Value<int> rowid,
    });

class $$CategoryCountsTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryCountsTable> {
  $$CategoryCountsTableFilterComposer({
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

  ColumnFilters<int> get docs => $composableBuilder(
    column: $table.docs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoryCountsTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryCountsTable> {
  $$CategoryCountsTableOrderingComposer({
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

  ColumnOrderings<int> get docs => $composableBuilder(
    column: $table.docs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoryCountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryCountsTable> {
  $$CategoryCountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get docs =>
      $composableBuilder(column: $table.docs, builder: (column) => column);
}

class $$CategoryCountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryCountsTable,
          CategoryCount,
          $$CategoryCountsTableFilterComposer,
          $$CategoryCountsTableOrderingComposer,
          $$CategoryCountsTableAnnotationComposer,
          $$CategoryCountsTableCreateCompanionBuilder,
          $$CategoryCountsTableUpdateCompanionBuilder,
          (
            CategoryCount,
            BaseReferences<_$AppDatabase, $CategoryCountsTable, CategoryCount>,
          ),
          CategoryCount,
          PrefetchHooks Function()
        > {
  $$CategoryCountsTableTableManager(
    _$AppDatabase db,
    $CategoryCountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryCountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryCountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryCountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> category = const Value.absent(),
                Value<int> docs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryCountsCompanion(
                category: category,
                docs: docs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String category,
                required int docs,
                Value<int> rowid = const Value.absent(),
              }) => CategoryCountsCompanion.insert(
                category: category,
                docs: docs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoryCountsTable, CategoryCount>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CategoryCountsTable,
                    CategoryCount
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoryCountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryCountsTable,
      CategoryCount,
      $$CategoryCountsTableFilterComposer,
      $$CategoryCountsTableOrderingComposer,
      $$CategoryCountsTableAnnotationComposer,
      $$CategoryCountsTableCreateCompanionBuilder,
      $$CategoryCountsTableUpdateCompanionBuilder,
      (
        CategoryCount,
        BaseReferences<_$AppDatabase, $CategoryCountsTable, CategoryCount>,
      ),
      CategoryCount,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
  $$TokenCountsTableTableManager get tokenCounts =>
      $$TokenCountsTableTableManager(_db, _db.tokenCounts);
  $$CategoryCountsTableTableManager get categoryCounts =>
      $$CategoryCountsTableTableManager(_db, _db.categoryCounts);
}

mixin _$TransactionDaoMixin on DatabaseAccessor<AppDatabase> {
  $TransactionsTable get transactions => attachedDatabase.transactions;
  TransactionDaoManager get managers => TransactionDaoManager(this);
}

class TransactionDaoManager {
  final _$TransactionDaoMixin _db;
  TransactionDaoManager(this._db);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db.attachedDatabase, _db.transactions);
}

mixin _$SettingsDaoMixin on DatabaseAccessor<AppDatabase> {
  $AppSettingsTableTable get appSettingsTable =>
      attachedDatabase.appSettingsTable;
  SettingsDaoManager get managers => SettingsDaoManager(this);
}

class SettingsDaoManager {
  final _$SettingsDaoMixin _db;
  SettingsDaoManager(this._db);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(
        _db.attachedDatabase,
        _db.appSettingsTable,
      );
}
