// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'athar_database.dart';

// ignore_for_file: type=lint
class $TasbeehSessionsTable extends TasbeehSessions
    with TableInfo<$TasbeehSessionsTable, TasbeehSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasbeehSessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dhikrTextMeta = const VerificationMeta(
    'dhikrText',
  );
  @override
  late final GeneratedColumn<String> dhikrText = GeneratedColumn<String>(
    'dhikr_text',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dhikrRefMeta = const VerificationMeta(
    'dhikrRef',
  );
  @override
  late final GeneratedColumn<String> dhikrRef = GeneratedColumn<String>(
    'dhikr_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dhikrText,
    dhikrRef,
    target,
    count,
    startedAt,
    updatedAt,
    endedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasbeeh_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TasbeehSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dhikr_text')) {
      context.handle(
        _dhikrTextMeta,
        dhikrText.isAcceptableOrUnknown(data['dhikr_text']!, _dhikrTextMeta),
      );
    }
    if (data.containsKey('dhikr_ref')) {
      context.handle(
        _dhikrRefMeta,
        dhikrRef.isAcceptableOrUnknown(data['dhikr_ref']!, _dhikrRefMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TasbeehSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TasbeehSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dhikrText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dhikr_text'],
      ),
      dhikrRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dhikr_ref'],
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      ),
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
    );
  }

  @override
  $TasbeehSessionsTable createAlias(String alias) {
    return $TasbeehSessionsTable(attachedDatabase, alias);
  }
}

class TasbeehSession extends DataClass implements Insertable<TasbeehSession> {
  final int id;

  /// ذكر مخصص من إدخال المستخدم (حتى 200 حرف).
  final String? dhikrText;

  /// مرجع ذكر معتمد من محتوى التطبيق (غير مستخدم حتى المرحلة 6).
  final String? dhikrRef;

  /// الهدف (1..99999) أو null لبلا هدف.
  final int? target;
  final int count;
  final DateTime startedAt;
  final DateTime updatedAt;
  final DateTime? endedAt;
  const TasbeehSession({
    required this.id,
    this.dhikrText,
    this.dhikrRef,
    this.target,
    required this.count,
    required this.startedAt,
    required this.updatedAt,
    this.endedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || dhikrText != null) {
      map['dhikr_text'] = Variable<String>(dhikrText);
    }
    if (!nullToAbsent || dhikrRef != null) {
      map['dhikr_ref'] = Variable<String>(dhikrRef);
    }
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<int>(target);
    }
    map['count'] = Variable<int>(count);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    return map;
  }

  TasbeehSessionsCompanion toCompanion(bool nullToAbsent) {
    return TasbeehSessionsCompanion(
      id: Value(id),
      dhikrText: dhikrText == null && nullToAbsent
          ? const Value.absent()
          : Value(dhikrText),
      dhikrRef: dhikrRef == null && nullToAbsent
          ? const Value.absent()
          : Value(dhikrRef),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
      count: Value(count),
      startedAt: Value(startedAt),
      updatedAt: Value(updatedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
    );
  }

  factory TasbeehSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TasbeehSession(
      id: serializer.fromJson<int>(json['id']),
      dhikrText: serializer.fromJson<String?>(json['dhikrText']),
      dhikrRef: serializer.fromJson<String?>(json['dhikrRef']),
      target: serializer.fromJson<int?>(json['target']),
      count: serializer.fromJson<int>(json['count']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dhikrText': serializer.toJson<String?>(dhikrText),
      'dhikrRef': serializer.toJson<String?>(dhikrRef),
      'target': serializer.toJson<int?>(target),
      'count': serializer.toJson<int>(count),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
    };
  }

  TasbeehSession copyWith({
    int? id,
    Value<String?> dhikrText = const Value.absent(),
    Value<String?> dhikrRef = const Value.absent(),
    Value<int?> target = const Value.absent(),
    int? count,
    DateTime? startedAt,
    DateTime? updatedAt,
    Value<DateTime?> endedAt = const Value.absent(),
  }) => TasbeehSession(
    id: id ?? this.id,
    dhikrText: dhikrText.present ? dhikrText.value : this.dhikrText,
    dhikrRef: dhikrRef.present ? dhikrRef.value : this.dhikrRef,
    target: target.present ? target.value : this.target,
    count: count ?? this.count,
    startedAt: startedAt ?? this.startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
  );
  TasbeehSession copyWithCompanion(TasbeehSessionsCompanion data) {
    return TasbeehSession(
      id: data.id.present ? data.id.value : this.id,
      dhikrText: data.dhikrText.present ? data.dhikrText.value : this.dhikrText,
      dhikrRef: data.dhikrRef.present ? data.dhikrRef.value : this.dhikrRef,
      target: data.target.present ? data.target.value : this.target,
      count: data.count.present ? data.count.value : this.count,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TasbeehSession(')
          ..write('id: $id, ')
          ..write('dhikrText: $dhikrText, ')
          ..write('dhikrRef: $dhikrRef, ')
          ..write('target: $target, ')
          ..write('count: $count, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dhikrText,
    dhikrRef,
    target,
    count,
    startedAt,
    updatedAt,
    endedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TasbeehSession &&
          other.id == this.id &&
          other.dhikrText == this.dhikrText &&
          other.dhikrRef == this.dhikrRef &&
          other.target == this.target &&
          other.count == this.count &&
          other.startedAt == this.startedAt &&
          other.updatedAt == this.updatedAt &&
          other.endedAt == this.endedAt);
}

class TasbeehSessionsCompanion extends UpdateCompanion<TasbeehSession> {
  final Value<int> id;
  final Value<String?> dhikrText;
  final Value<String?> dhikrRef;
  final Value<int?> target;
  final Value<int> count;
  final Value<DateTime> startedAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> endedAt;
  const TasbeehSessionsCompanion({
    this.id = const Value.absent(),
    this.dhikrText = const Value.absent(),
    this.dhikrRef = const Value.absent(),
    this.target = const Value.absent(),
    this.count = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
  });
  TasbeehSessionsCompanion.insert({
    this.id = const Value.absent(),
    this.dhikrText = const Value.absent(),
    this.dhikrRef = const Value.absent(),
    this.target = const Value.absent(),
    this.count = const Value.absent(),
    required DateTime startedAt,
    required DateTime updatedAt,
    this.endedAt = const Value.absent(),
  }) : startedAt = Value(startedAt),
       updatedAt = Value(updatedAt);
  static Insertable<TasbeehSession> custom({
    Expression<int>? id,
    Expression<String>? dhikrText,
    Expression<String>? dhikrRef,
    Expression<int>? target,
    Expression<int>? count,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? endedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dhikrText != null) 'dhikr_text': dhikrText,
      if (dhikrRef != null) 'dhikr_ref': dhikrRef,
      if (target != null) 'target': target,
      if (count != null) 'count': count,
      if (startedAt != null) 'started_at': startedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (endedAt != null) 'ended_at': endedAt,
    });
  }

  TasbeehSessionsCompanion copyWith({
    Value<int>? id,
    Value<String?>? dhikrText,
    Value<String?>? dhikrRef,
    Value<int?>? target,
    Value<int>? count,
    Value<DateTime>? startedAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? endedAt,
  }) {
    return TasbeehSessionsCompanion(
      id: id ?? this.id,
      dhikrText: dhikrText ?? this.dhikrText,
      dhikrRef: dhikrRef ?? this.dhikrRef,
      target: target ?? this.target,
      count: count ?? this.count,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      endedAt: endedAt ?? this.endedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dhikrText.present) {
      map['dhikr_text'] = Variable<String>(dhikrText.value);
    }
    if (dhikrRef.present) {
      map['dhikr_ref'] = Variable<String>(dhikrRef.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasbeehSessionsCompanion(')
          ..write('id: $id, ')
          ..write('dhikrText: $dhikrText, ')
          ..write('dhikrRef: $dhikrRef, ')
          ..write('target: $target, ')
          ..write('count: $count, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }
}

class $TasbeehDayCountsTable extends TasbeehDayCounts
    with TableInfo<$TasbeehDayCountsTable, TasbeehDayCount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasbeehDayCountsTable(this.attachedDatabase, [this._alias]);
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
      'REFERENCES tasbeeh_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [sessionId, day, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasbeeh_day_counts';
  @override
  VerificationContext validateIntegrity(
    Insertable<TasbeehDayCount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, day};
  @override
  TasbeehDayCount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TasbeehDayCount(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $TasbeehDayCountsTable createAlias(String alias) {
    return $TasbeehDayCountsTable(attachedDatabase, alias);
  }
}

class TasbeehDayCount extends DataClass implements Insertable<TasbeehDayCount> {
  final int sessionId;

  /// 'YYYY-MM-DD'.
  final String day;
  final int count;
  const TasbeehDayCount({
    required this.sessionId,
    required this.day,
    required this.count,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<int>(sessionId);
    map['day'] = Variable<String>(day);
    map['count'] = Variable<int>(count);
    return map;
  }

  TasbeehDayCountsCompanion toCompanion(bool nullToAbsent) {
    return TasbeehDayCountsCompanion(
      sessionId: Value(sessionId),
      day: Value(day),
      count: Value(count),
    );
  }

  factory TasbeehDayCount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TasbeehDayCount(
      sessionId: serializer.fromJson<int>(json['sessionId']),
      day: serializer.fromJson<String>(json['day']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<int>(sessionId),
      'day': serializer.toJson<String>(day),
      'count': serializer.toJson<int>(count),
    };
  }

  TasbeehDayCount copyWith({int? sessionId, String? day, int? count}) =>
      TasbeehDayCount(
        sessionId: sessionId ?? this.sessionId,
        day: day ?? this.day,
        count: count ?? this.count,
      );
  TasbeehDayCount copyWithCompanion(TasbeehDayCountsCompanion data) {
    return TasbeehDayCount(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      day: data.day.present ? data.day.value : this.day,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TasbeehDayCount(')
          ..write('sessionId: $sessionId, ')
          ..write('day: $day, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionId, day, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TasbeehDayCount &&
          other.sessionId == this.sessionId &&
          other.day == this.day &&
          other.count == this.count);
}

class TasbeehDayCountsCompanion extends UpdateCompanion<TasbeehDayCount> {
  final Value<int> sessionId;
  final Value<String> day;
  final Value<int> count;
  final Value<int> rowid;
  const TasbeehDayCountsCompanion({
    this.sessionId = const Value.absent(),
    this.day = const Value.absent(),
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasbeehDayCountsCompanion.insert({
    required int sessionId,
    required String day,
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       day = Value(day);
  static Insertable<TasbeehDayCount> custom({
    Expression<int>? sessionId,
    Expression<String>? day,
    Expression<int>? count,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (day != null) 'day': day,
      if (count != null) 'count': count,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasbeehDayCountsCompanion copyWith({
    Value<int>? sessionId,
    Value<String>? day,
    Value<int>? count,
    Value<int>? rowid,
  }) {
    return TasbeehDayCountsCompanion(
      sessionId: sessionId ?? this.sessionId,
      day: day ?? this.day,
      count: count ?? this.count,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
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
    return (StringBuffer('TasbeehDayCountsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('day: $day, ')
          ..write('count: $count, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserSettingsTable extends UserSettings
    with TableInfo<$UserSettingsTable, UserSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSetting> instance, {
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
  UserSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSetting(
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
  $UserSettingsTable createAlias(String alias) {
    return $UserSettingsTable(attachedDatabase, alias);
  }
}

class UserSetting extends DataClass implements Insertable<UserSetting> {
  final String key;
  final String value;
  const UserSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  UserSettingsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory UserSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSetting(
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

  UserSetting copyWith({String? key, String? value}) =>
      UserSetting(key: key ?? this.key, value: value ?? this.value);
  UserSetting copyWithCompanion(UserSettingsCompanion data) {
    return UserSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSetting(')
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
      (other is UserSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class UserSettingsCompanion extends UpdateCompanion<UserSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const UserSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<UserSetting> custom({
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

  UserSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return UserSettingsCompanion(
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
    return (StringBuffer('UserSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AtharDatabase extends GeneratedDatabase {
  _$AtharDatabase(QueryExecutor e) : super(e);
  $AtharDatabaseManager get managers => $AtharDatabaseManager(this);
  late final $TasbeehSessionsTable tasbeehSessions = $TasbeehSessionsTable(
    this,
  );
  late final $TasbeehDayCountsTable tasbeehDayCounts = $TasbeehDayCountsTable(
    this,
  );
  late final $UserSettingsTable userSettings = $UserSettingsTable(this);
  late final Index tasbeehSessionsSingleActive = Index(
    'tasbeeh_sessions_single_active',
    'CREATE UNIQUE INDEX tasbeeh_sessions_single_active ON tasbeeh_sessions ((1)) WHERE ended_at IS NULL',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tasbeehSessions,
    tasbeehDayCounts,
    userSettings,
    tasbeehSessionsSingleActive,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tasbeeh_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tasbeeh_day_counts', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TasbeehSessionsTableCreateCompanionBuilder =
    TasbeehSessionsCompanion Function({
      Value<int> id,
      Value<String?> dhikrText,
      Value<String?> dhikrRef,
      Value<int?> target,
      Value<int> count,
      required DateTime startedAt,
      required DateTime updatedAt,
      Value<DateTime?> endedAt,
    });
typedef $$TasbeehSessionsTableUpdateCompanionBuilder =
    TasbeehSessionsCompanion Function({
      Value<int> id,
      Value<String?> dhikrText,
      Value<String?> dhikrRef,
      Value<int?> target,
      Value<int> count,
      Value<DateTime> startedAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> endedAt,
    });

final class $$TasbeehSessionsTableReferences
    extends
        BaseReferences<_$AtharDatabase, $TasbeehSessionsTable, TasbeehSession> {
  $$TasbeehSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$TasbeehDayCountsTable, List<TasbeehDayCount>>
  _tasbeehDayCountsRefsTable(_$AtharDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.tasbeehDayCounts,
        aliasName: 'tasbeeh_sessions__id__tasbeeh_day_counts__session_id',
      );

  $$TasbeehDayCountsTableProcessedTableManager get tasbeehDayCountsRefs {
    final manager = $$TasbeehDayCountsTableTableManager(
      $_db,
      $_db.tasbeehDayCounts,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _tasbeehDayCountsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TasbeehSessionsTableFilterComposer
    extends Composer<_$AtharDatabase, $TasbeehSessionsTable> {
  $$TasbeehSessionsTableFilterComposer({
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

  ColumnFilters<String> get dhikrText => $composableBuilder(
    column: $table.dhikrText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dhikrRef => $composableBuilder(
    column: $table.dhikrRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tasbeehDayCountsRefs(
    Expression<bool> Function($$TasbeehDayCountsTableFilterComposer f) f,
  ) {
    final $$TasbeehDayCountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasbeehDayCounts,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasbeehDayCountsTableFilterComposer(
            $db: $db,
            $table: $db.tasbeehDayCounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TasbeehSessionsTableOrderingComposer
    extends Composer<_$AtharDatabase, $TasbeehSessionsTable> {
  $$TasbeehSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get dhikrText => $composableBuilder(
    column: $table.dhikrText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dhikrRef => $composableBuilder(
    column: $table.dhikrRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasbeehSessionsTableAnnotationComposer
    extends Composer<_$AtharDatabase, $TasbeehSessionsTable> {
  $$TasbeehSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dhikrText =>
      $composableBuilder(column: $table.dhikrText, builder: (column) => column);

  GeneratedColumn<String> get dhikrRef =>
      $composableBuilder(column: $table.dhikrRef, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  Expression<T> tasbeehDayCountsRefs<T extends Object>(
    Expression<T> Function($$TasbeehDayCountsTableAnnotationComposer a) f,
  ) {
    final $$TasbeehDayCountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasbeehDayCounts,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasbeehDayCountsTableAnnotationComposer(
            $db: $db,
            $table: $db.tasbeehDayCounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TasbeehSessionsTableTableManager
    extends
        RootTableManager<
          _$AtharDatabase,
          $TasbeehSessionsTable,
          TasbeehSession,
          $$TasbeehSessionsTableFilterComposer,
          $$TasbeehSessionsTableOrderingComposer,
          $$TasbeehSessionsTableAnnotationComposer,
          $$TasbeehSessionsTableCreateCompanionBuilder,
          $$TasbeehSessionsTableUpdateCompanionBuilder,
          (TasbeehSession, $$TasbeehSessionsTableReferences),
          TasbeehSession,
          PrefetchHooks Function({bool tasbeehDayCountsRefs})
        > {
  $$TasbeehSessionsTableTableManager(
    _$AtharDatabase db,
    $TasbeehSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasbeehSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasbeehSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasbeehSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> dhikrText = const Value.absent(),
                Value<String?> dhikrRef = const Value.absent(),
                Value<int?> target = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
              }) => TasbeehSessionsCompanion(
                id: id,
                dhikrText: dhikrText,
                dhikrRef: dhikrRef,
                target: target,
                count: count,
                startedAt: startedAt,
                updatedAt: updatedAt,
                endedAt: endedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> dhikrText = const Value.absent(),
                Value<String?> dhikrRef = const Value.absent(),
                Value<int?> target = const Value.absent(),
                Value<int> count = const Value.absent(),
                required DateTime startedAt,
                required DateTime updatedAt,
                Value<DateTime?> endedAt = const Value.absent(),
              }) => TasbeehSessionsCompanion.insert(
                id: id,
                dhikrText: dhikrText,
                dhikrRef: dhikrRef,
                target: target,
                count: count,
                startedAt: startedAt,
                updatedAt: updatedAt,
                endedAt: endedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasbeehSessionsTable, TasbeehSession>(table),
                  $$TasbeehSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tasbeehDayCountsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (tasbeehDayCountsRefs) db.tasbeehDayCounts,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tasbeehDayCountsRefs)
                    await $_getPrefetchedDataByColumns<
                      TasbeehSession,
                      $TasbeehSessionsTable,
                      TasbeehDayCount,
                      $TasbeehDayCountsTable
                    >(
                      currentTable: table,
                      referencedTable: $$TasbeehSessionsTableReferences
                          ._tasbeehDayCountsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TasbeehSessionsTableReferences(
                            db,
                            table,
                            p0,
                          ).tasbeehDayCountsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'session_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TasbeehSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AtharDatabase,
      $TasbeehSessionsTable,
      TasbeehSession,
      $$TasbeehSessionsTableFilterComposer,
      $$TasbeehSessionsTableOrderingComposer,
      $$TasbeehSessionsTableAnnotationComposer,
      $$TasbeehSessionsTableCreateCompanionBuilder,
      $$TasbeehSessionsTableUpdateCompanionBuilder,
      (TasbeehSession, $$TasbeehSessionsTableReferences),
      TasbeehSession,
      PrefetchHooks Function({bool tasbeehDayCountsRefs})
    >;
typedef $$TasbeehDayCountsTableCreateCompanionBuilder =
    TasbeehDayCountsCompanion Function({
      required int sessionId,
      required String day,
      Value<int> count,
      Value<int> rowid,
    });
typedef $$TasbeehDayCountsTableUpdateCompanionBuilder =
    TasbeehDayCountsCompanion Function({
      Value<int> sessionId,
      Value<String> day,
      Value<int> count,
      Value<int> rowid,
    });

final class $$TasbeehDayCountsTableReferences
    extends
        BaseReferences<
          _$AtharDatabase,
          $TasbeehDayCountsTable,
          TasbeehDayCount
        > {
  $$TasbeehDayCountsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TasbeehSessionsTable _sessionIdTable(_$AtharDatabase db) => db
      .tasbeehSessions
      .createAlias('tasbeeh_day_counts__session_id__tasbeeh_sessions__id');

  $$TasbeehSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$TasbeehSessionsTableTableManager(
      $_db,
      $_db.tasbeehSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TasbeehDayCountsTableFilterComposer
    extends Composer<_$AtharDatabase, $TasbeehDayCountsTable> {
  $$TasbeehDayCountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  $$TasbeehSessionsTableFilterComposer get sessionId {
    final $$TasbeehSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.tasbeehSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasbeehSessionsTableFilterComposer(
            $db: $db,
            $table: $db.tasbeehSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TasbeehDayCountsTableOrderingComposer
    extends Composer<_$AtharDatabase, $TasbeehDayCountsTable> {
  $$TasbeehDayCountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  $$TasbeehSessionsTableOrderingComposer get sessionId {
    final $$TasbeehSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.tasbeehSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasbeehSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.tasbeehSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TasbeehDayCountsTableAnnotationComposer
    extends Composer<_$AtharDatabase, $TasbeehDayCountsTable> {
  $$TasbeehDayCountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  $$TasbeehSessionsTableAnnotationComposer get sessionId {
    final $$TasbeehSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.tasbeehSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasbeehSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.tasbeehSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TasbeehDayCountsTableTableManager
    extends
        RootTableManager<
          _$AtharDatabase,
          $TasbeehDayCountsTable,
          TasbeehDayCount,
          $$TasbeehDayCountsTableFilterComposer,
          $$TasbeehDayCountsTableOrderingComposer,
          $$TasbeehDayCountsTableAnnotationComposer,
          $$TasbeehDayCountsTableCreateCompanionBuilder,
          $$TasbeehDayCountsTableUpdateCompanionBuilder,
          (TasbeehDayCount, $$TasbeehDayCountsTableReferences),
          TasbeehDayCount,
          PrefetchHooks Function({bool sessionId})
        > {
  $$TasbeehDayCountsTableTableManager(
    _$AtharDatabase db,
    $TasbeehDayCountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasbeehDayCountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasbeehDayCountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasbeehDayCountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> sessionId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasbeehDayCountsCompanion(
                sessionId: sessionId,
                day: day,
                count: count,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int sessionId,
                required String day,
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasbeehDayCountsCompanion.insert(
                sessionId: sessionId,
                day: day,
                count: count,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasbeehDayCountsTable, TasbeehDayCount>(table),
                  $$TasbeehDayCountsTableReferences(db, table, e),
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
                        referencedTable: $$TasbeehDayCountsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$TasbeehDayCountsTableReferences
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

typedef $$TasbeehDayCountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AtharDatabase,
      $TasbeehDayCountsTable,
      TasbeehDayCount,
      $$TasbeehDayCountsTableFilterComposer,
      $$TasbeehDayCountsTableOrderingComposer,
      $$TasbeehDayCountsTableAnnotationComposer,
      $$TasbeehDayCountsTableCreateCompanionBuilder,
      $$TasbeehDayCountsTableUpdateCompanionBuilder,
      (TasbeehDayCount, $$TasbeehDayCountsTableReferences),
      TasbeehDayCount,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$UserSettingsTableCreateCompanionBuilder =
    UserSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$UserSettingsTableUpdateCompanionBuilder =
    UserSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$UserSettingsTableFilterComposer
    extends Composer<_$AtharDatabase, $UserSettingsTable> {
  $$UserSettingsTableFilterComposer({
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

class $$UserSettingsTableOrderingComposer
    extends Composer<_$AtharDatabase, $UserSettingsTable> {
  $$UserSettingsTableOrderingComposer({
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

class $$UserSettingsTableAnnotationComposer
    extends Composer<_$AtharDatabase, $UserSettingsTable> {
  $$UserSettingsTableAnnotationComposer({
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

class $$UserSettingsTableTableManager
    extends
        RootTableManager<
          _$AtharDatabase,
          $UserSettingsTable,
          UserSetting,
          $$UserSettingsTableFilterComposer,
          $$UserSettingsTableOrderingComposer,
          $$UserSettingsTableAnnotationComposer,
          $$UserSettingsTableCreateCompanionBuilder,
          $$UserSettingsTableUpdateCompanionBuilder,
          (
            UserSetting,
            BaseReferences<_$AtharDatabase, $UserSettingsTable, UserSetting>,
          ),
          UserSetting,
          PrefetchHooks Function()
        > {
  $$UserSettingsTableTableManager(_$AtharDatabase db, $UserSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => UserSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => UserSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserSettingsTable, UserSetting>(table),
                  BaseReferences<
                    _$AtharDatabase,
                    $UserSettingsTable,
                    UserSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AtharDatabase,
      $UserSettingsTable,
      UserSetting,
      $$UserSettingsTableFilterComposer,
      $$UserSettingsTableOrderingComposer,
      $$UserSettingsTableAnnotationComposer,
      $$UserSettingsTableCreateCompanionBuilder,
      $$UserSettingsTableUpdateCompanionBuilder,
      (
        UserSetting,
        BaseReferences<_$AtharDatabase, $UserSettingsTable, UserSetting>,
      ),
      UserSetting,
      PrefetchHooks Function()
    >;

class $AtharDatabaseManager {
  final _$AtharDatabase _db;
  $AtharDatabaseManager(this._db);
  $$TasbeehSessionsTableTableManager get tasbeehSessions =>
      $$TasbeehSessionsTableTableManager(_db, _db.tasbeehSessions);
  $$TasbeehDayCountsTableTableManager get tasbeehDayCounts =>
      $$TasbeehDayCountsTableTableManager(_db, _db.tasbeehDayCounts);
  $$UserSettingsTableTableManager get userSettings =>
      $$UserSettingsTableTableManager(_db, _db.userSettings);
}
