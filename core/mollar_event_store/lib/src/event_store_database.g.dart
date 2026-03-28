// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_store_database.dart';

// ignore_for_file: type=lint
class $DomainEventsTable extends DomainEvents
    with TableInfo<$DomainEventsTable, DomainEventRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DomainEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aggregateTypeMeta = const VerificationMeta(
    'aggregateType',
  );
  @override
  late final GeneratedColumn<String> aggregateType = GeneratedColumn<String>(
    'aggregate_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aggregateIdMeta = const VerificationMeta(
    'aggregateId',
  );
  @override
  late final GeneratedColumn<String> aggregateId = GeneratedColumn<String>(
    'aggregate_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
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
  static const VerificationMeta _dispatchedMeta = const VerificationMeta(
    'dispatched',
  );
  @override
  late final GeneratedColumn<bool> dispatched = GeneratedColumn<bool>(
    'dispatched',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dispatched" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    aggregateType,
    aggregateId,
    eventType,
    payload,
    occurredAt,
    dispatched,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'domain_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<DomainEventRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('aggregate_type')) {
      context.handle(
        _aggregateTypeMeta,
        aggregateType.isAcceptableOrUnknown(
          data['aggregate_type']!,
          _aggregateTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_aggregateTypeMeta);
    }
    if (data.containsKey('aggregate_id')) {
      context.handle(
        _aggregateIdMeta,
        aggregateId.isAcceptableOrUnknown(
          data['aggregate_id']!,
          _aggregateIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_aggregateIdMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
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
    if (data.containsKey('dispatched')) {
      context.handle(
        _dispatchedMeta,
        dispatched.isAcceptableOrUnknown(data['dispatched']!, _dispatchedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  DomainEventRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DomainEventRecord(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      aggregateType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aggregate_type'],
      )!,
      aggregateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aggregate_id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      dispatched: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dispatched'],
      )!,
    );
  }

  @override
  $DomainEventsTable createAlias(String alias) {
    return $DomainEventsTable(attachedDatabase, alias);
  }
}

class DomainEventRecord extends DataClass
    implements Insertable<DomainEventRecord> {
  final String eventId;
  final String aggregateType;
  final String aggregateId;
  final String eventType;
  final String payload;
  final DateTime occurredAt;
  final bool dispatched;
  const DomainEventRecord({
    required this.eventId,
    required this.aggregateType,
    required this.aggregateId,
    required this.eventType,
    required this.payload,
    required this.occurredAt,
    required this.dispatched,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['aggregate_type'] = Variable<String>(aggregateType);
    map['aggregate_id'] = Variable<String>(aggregateId);
    map['event_type'] = Variable<String>(eventType);
    map['payload'] = Variable<String>(payload);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['dispatched'] = Variable<bool>(dispatched);
    return map;
  }

  DomainEventsCompanion toCompanion(bool nullToAbsent) {
    return DomainEventsCompanion(
      eventId: Value(eventId),
      aggregateType: Value(aggregateType),
      aggregateId: Value(aggregateId),
      eventType: Value(eventType),
      payload: Value(payload),
      occurredAt: Value(occurredAt),
      dispatched: Value(dispatched),
    );
  }

  factory DomainEventRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DomainEventRecord(
      eventId: serializer.fromJson<String>(json['eventId']),
      aggregateType: serializer.fromJson<String>(json['aggregateType']),
      aggregateId: serializer.fromJson<String>(json['aggregateId']),
      eventType: serializer.fromJson<String>(json['eventType']),
      payload: serializer.fromJson<String>(json['payload']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      dispatched: serializer.fromJson<bool>(json['dispatched']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'aggregateType': serializer.toJson<String>(aggregateType),
      'aggregateId': serializer.toJson<String>(aggregateId),
      'eventType': serializer.toJson<String>(eventType),
      'payload': serializer.toJson<String>(payload),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'dispatched': serializer.toJson<bool>(dispatched),
    };
  }

  DomainEventRecord copyWith({
    String? eventId,
    String? aggregateType,
    String? aggregateId,
    String? eventType,
    String? payload,
    DateTime? occurredAt,
    bool? dispatched,
  }) => DomainEventRecord(
    eventId: eventId ?? this.eventId,
    aggregateType: aggregateType ?? this.aggregateType,
    aggregateId: aggregateId ?? this.aggregateId,
    eventType: eventType ?? this.eventType,
    payload: payload ?? this.payload,
    occurredAt: occurredAt ?? this.occurredAt,
    dispatched: dispatched ?? this.dispatched,
  );
  DomainEventRecord copyWithCompanion(DomainEventsCompanion data) {
    return DomainEventRecord(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      aggregateType: data.aggregateType.present
          ? data.aggregateType.value
          : this.aggregateType,
      aggregateId: data.aggregateId.present
          ? data.aggregateId.value
          : this.aggregateId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      payload: data.payload.present ? data.payload.value : this.payload,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      dispatched: data.dispatched.present
          ? data.dispatched.value
          : this.dispatched,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DomainEventRecord(')
          ..write('eventId: $eventId, ')
          ..write('aggregateType: $aggregateType, ')
          ..write('aggregateId: $aggregateId, ')
          ..write('eventType: $eventType, ')
          ..write('payload: $payload, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('dispatched: $dispatched')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    eventId,
    aggregateType,
    aggregateId,
    eventType,
    payload,
    occurredAt,
    dispatched,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DomainEventRecord &&
          other.eventId == this.eventId &&
          other.aggregateType == this.aggregateType &&
          other.aggregateId == this.aggregateId &&
          other.eventType == this.eventType &&
          other.payload == this.payload &&
          other.occurredAt == this.occurredAt &&
          other.dispatched == this.dispatched);
}

class DomainEventsCompanion extends UpdateCompanion<DomainEventRecord> {
  final Value<String> eventId;
  final Value<String> aggregateType;
  final Value<String> aggregateId;
  final Value<String> eventType;
  final Value<String> payload;
  final Value<DateTime> occurredAt;
  final Value<bool> dispatched;
  final Value<int> rowid;
  const DomainEventsCompanion({
    this.eventId = const Value.absent(),
    this.aggregateType = const Value.absent(),
    this.aggregateId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.payload = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.dispatched = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DomainEventsCompanion.insert({
    required String eventId,
    required String aggregateType,
    required String aggregateId,
    required String eventType,
    required String payload,
    required DateTime occurredAt,
    this.dispatched = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       aggregateType = Value(aggregateType),
       aggregateId = Value(aggregateId),
       eventType = Value(eventType),
       payload = Value(payload),
       occurredAt = Value(occurredAt);
  static Insertable<DomainEventRecord> custom({
    Expression<String>? eventId,
    Expression<String>? aggregateType,
    Expression<String>? aggregateId,
    Expression<String>? eventType,
    Expression<String>? payload,
    Expression<DateTime>? occurredAt,
    Expression<bool>? dispatched,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (aggregateType != null) 'aggregate_type': aggregateType,
      if (aggregateId != null) 'aggregate_id': aggregateId,
      if (eventType != null) 'event_type': eventType,
      if (payload != null) 'payload': payload,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (dispatched != null) 'dispatched': dispatched,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DomainEventsCompanion copyWith({
    Value<String>? eventId,
    Value<String>? aggregateType,
    Value<String>? aggregateId,
    Value<String>? eventType,
    Value<String>? payload,
    Value<DateTime>? occurredAt,
    Value<bool>? dispatched,
    Value<int>? rowid,
  }) {
    return DomainEventsCompanion(
      eventId: eventId ?? this.eventId,
      aggregateType: aggregateType ?? this.aggregateType,
      aggregateId: aggregateId ?? this.aggregateId,
      eventType: eventType ?? this.eventType,
      payload: payload ?? this.payload,
      occurredAt: occurredAt ?? this.occurredAt,
      dispatched: dispatched ?? this.dispatched,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (aggregateType.present) {
      map['aggregate_type'] = Variable<String>(aggregateType.value);
    }
    if (aggregateId.present) {
      map['aggregate_id'] = Variable<String>(aggregateId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (dispatched.present) {
      map['dispatched'] = Variable<bool>(dispatched.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DomainEventsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('aggregateType: $aggregateType, ')
          ..write('aggregateId: $aggregateId, ')
          ..write('eventType: $eventType, ')
          ..write('payload: $payload, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('dispatched: $dispatched, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$EventStoreDatabase extends GeneratedDatabase {
  _$EventStoreDatabase(QueryExecutor e) : super(e);
  $EventStoreDatabaseManager get managers => $EventStoreDatabaseManager(this);
  late final $DomainEventsTable domainEvents = $DomainEventsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [domainEvents];
}

typedef $$DomainEventsTableCreateCompanionBuilder =
    DomainEventsCompanion Function({
      required String eventId,
      required String aggregateType,
      required String aggregateId,
      required String eventType,
      required String payload,
      required DateTime occurredAt,
      Value<bool> dispatched,
      Value<int> rowid,
    });
typedef $$DomainEventsTableUpdateCompanionBuilder =
    DomainEventsCompanion Function({
      Value<String> eventId,
      Value<String> aggregateType,
      Value<String> aggregateId,
      Value<String> eventType,
      Value<String> payload,
      Value<DateTime> occurredAt,
      Value<bool> dispatched,
      Value<int> rowid,
    });

class $$DomainEventsTableFilterComposer
    extends Composer<_$EventStoreDatabase, $DomainEventsTable> {
  $$DomainEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aggregateType => $composableBuilder(
    column: $table.aggregateType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aggregateId => $composableBuilder(
    column: $table.aggregateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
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

  ColumnFilters<bool> get dispatched => $composableBuilder(
    column: $table.dispatched,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DomainEventsTableOrderingComposer
    extends Composer<_$EventStoreDatabase, $DomainEventsTable> {
  $$DomainEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aggregateType => $composableBuilder(
    column: $table.aggregateType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aggregateId => $composableBuilder(
    column: $table.aggregateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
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

  ColumnOrderings<bool> get dispatched => $composableBuilder(
    column: $table.dispatched,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DomainEventsTableAnnotationComposer
    extends Composer<_$EventStoreDatabase, $DomainEventsTable> {
  $$DomainEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get aggregateType => $composableBuilder(
    column: $table.aggregateType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aggregateId => $composableBuilder(
    column: $table.aggregateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get dispatched => $composableBuilder(
    column: $table.dispatched,
    builder: (column) => column,
  );
}

class $$DomainEventsTableTableManager
    extends
        RootTableManager<
          _$EventStoreDatabase,
          $DomainEventsTable,
          DomainEventRecord,
          $$DomainEventsTableFilterComposer,
          $$DomainEventsTableOrderingComposer,
          $$DomainEventsTableAnnotationComposer,
          $$DomainEventsTableCreateCompanionBuilder,
          $$DomainEventsTableUpdateCompanionBuilder,
          (
            DomainEventRecord,
            BaseReferences<
              _$EventStoreDatabase,
              $DomainEventsTable,
              DomainEventRecord
            >,
          ),
          DomainEventRecord,
          PrefetchHooks Function()
        > {
  $$DomainEventsTableTableManager(
    _$EventStoreDatabase db,
    $DomainEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DomainEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DomainEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DomainEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> aggregateType = const Value.absent(),
                Value<String> aggregateId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<bool> dispatched = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DomainEventsCompanion(
                eventId: eventId,
                aggregateType: aggregateType,
                aggregateId: aggregateId,
                eventType: eventType,
                payload: payload,
                occurredAt: occurredAt,
                dispatched: dispatched,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String aggregateType,
                required String aggregateId,
                required String eventType,
                required String payload,
                required DateTime occurredAt,
                Value<bool> dispatched = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DomainEventsCompanion.insert(
                eventId: eventId,
                aggregateType: aggregateType,
                aggregateId: aggregateId,
                eventType: eventType,
                payload: payload,
                occurredAt: occurredAt,
                dispatched: dispatched,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DomainEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$EventStoreDatabase,
      $DomainEventsTable,
      DomainEventRecord,
      $$DomainEventsTableFilterComposer,
      $$DomainEventsTableOrderingComposer,
      $$DomainEventsTableAnnotationComposer,
      $$DomainEventsTableCreateCompanionBuilder,
      $$DomainEventsTableUpdateCompanionBuilder,
      (
        DomainEventRecord,
        BaseReferences<
          _$EventStoreDatabase,
          $DomainEventsTable,
          DomainEventRecord
        >,
      ),
      DomainEventRecord,
      PrefetchHooks Function()
    >;

class $EventStoreDatabaseManager {
  final _$EventStoreDatabase _db;
  $EventStoreDatabaseManager(this._db);
  $$DomainEventsTableTableManager get domainEvents =>
      $$DomainEventsTableTableManager(_db, _db.domainEvents);
}
