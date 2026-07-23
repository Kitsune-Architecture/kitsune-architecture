// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PingTableTable extends PingTable
    with TableInfo<$PingTableTable, PingTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PingTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, message];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ping_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<PingTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PingTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PingTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
    );
  }

  @override
  $PingTableTable createAlias(String alias) {
    return $PingTableTable(attachedDatabase, alias);
  }
}

class PingTableData extends DataClass implements Insertable<PingTableData> {
  final int id;
  final String message;
  const PingTableData({required this.id, required this.message});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['message'] = Variable<String>(message);
    return map;
  }

  PingTableCompanion toCompanion(bool nullToAbsent) {
    return PingTableCompanion(id: Value(id), message: Value(message));
  }

  factory PingTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PingTableData(
      id: serializer.fromJson<int>(json['id']),
      message: serializer.fromJson<String>(json['message']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'message': serializer.toJson<String>(message),
    };
  }

  PingTableData copyWith({int? id, String? message}) =>
      PingTableData(id: id ?? this.id, message: message ?? this.message);
  PingTableData copyWithCompanion(PingTableCompanion data) {
    return PingTableData(
      id: data.id.present ? data.id.value : this.id,
      message: data.message.present ? data.message.value : this.message,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PingTableData(')
          ..write('id: $id, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, message);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PingTableData &&
          other.id == this.id &&
          other.message == this.message);
}

class PingTableCompanion extends UpdateCompanion<PingTableData> {
  final Value<int> id;
  final Value<String> message;
  const PingTableCompanion({
    this.id = const Value.absent(),
    this.message = const Value.absent(),
  });
  PingTableCompanion.insert({
    this.id = const Value.absent(),
    required String message,
  }) : message = Value(message);
  static Insertable<PingTableData> custom({
    Expression<int>? id,
    Expression<String>? message,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (message != null) 'message': message,
    });
  }

  PingTableCompanion copyWith({Value<int>? id, Value<String>? message}) {
    return PingTableCompanion(
      id: id ?? this.id,
      message: message ?? this.message,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PingTableCompanion(')
          ..write('id: $id, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PingTableTable pingTable = $PingTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [pingTable];
}

typedef $$PingTableTableCreateCompanionBuilder =
    PingTableCompanion Function({Value<int> id, required String message});
typedef $$PingTableTableUpdateCompanionBuilder =
    PingTableCompanion Function({Value<int> id, Value<String> message});

class $$PingTableTableFilterComposer
    extends Composer<_$AppDatabase, $PingTableTable> {
  $$PingTableTableFilterComposer({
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

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PingTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PingTableTable> {
  $$PingTableTableOrderingComposer({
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

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PingTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PingTableTable> {
  $$PingTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);
}

class $$PingTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PingTableTable,
          PingTableData,
          $$PingTableTableFilterComposer,
          $$PingTableTableOrderingComposer,
          $$PingTableTableAnnotationComposer,
          $$PingTableTableCreateCompanionBuilder,
          $$PingTableTableUpdateCompanionBuilder,
          (
            PingTableData,
            BaseReferences<_$AppDatabase, $PingTableTable, PingTableData>,
          ),
          PingTableData,
          PrefetchHooks Function()
        > {
  $$PingTableTableTableManager(_$AppDatabase db, $PingTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PingTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PingTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PingTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> message = const Value.absent(),
              }) => PingTableCompanion(id: id, message: message),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String message,
              }) => PingTableCompanion.insert(id: id, message: message),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PingTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PingTableTable,
      PingTableData,
      $$PingTableTableFilterComposer,
      $$PingTableTableOrderingComposer,
      $$PingTableTableAnnotationComposer,
      $$PingTableTableCreateCompanionBuilder,
      $$PingTableTableUpdateCompanionBuilder,
      (
        PingTableData,
        BaseReferences<_$AppDatabase, $PingTableTable, PingTableData>,
      ),
      PingTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PingTableTableTableManager get pingTable =>
      $$PingTableTableTableManager(_db, _db.pingTable);
}
