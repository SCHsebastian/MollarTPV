// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_database.dart';

// ignore_for_file: type=lint
class $ClientsTable extends Clients
    with TableInfo<$ClientsTable, ClientRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nifMeta = const VerificationMeta('nif');
  @override
  late final GeneratedColumn<String> nif = GeneratedColumn<String>(
    'nif',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _streetMeta = const VerificationMeta('street');
  @override
  late final GeneratedColumn<String> street = GeneratedColumn<String>(
    'street',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _postalCodeMeta = const VerificationMeta(
    'postalCode',
  );
  @override
  late final GeneratedColumn<String> postalCode = GeneratedColumn<String>(
    'postal_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _provinceMeta = const VerificationMeta(
    'province',
  );
  @override
  late final GeneratedColumn<String> province = GeneratedColumn<String>(
    'province',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deviceOriginMeta = const VerificationMeta(
    'deviceOrigin',
  );
  @override
  late final GeneratedColumn<String> deviceOrigin = GeneratedColumn<String>(
    'device_origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('D01'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nif,
    name,
    email,
    phone,
    street,
    postalCode,
    city,
    province,
    updatedAt,
    deviceOrigin,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clients';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClientRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nif')) {
      context.handle(
        _nifMeta,
        nif.isAcceptableOrUnknown(data['nif']!, _nifMeta),
      );
    } else if (isInserting) {
      context.missing(_nifMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('street')) {
      context.handle(
        _streetMeta,
        street.isAcceptableOrUnknown(data['street']!, _streetMeta),
      );
    }
    if (data.containsKey('postal_code')) {
      context.handle(
        _postalCodeMeta,
        postalCode.isAcceptableOrUnknown(data['postal_code']!, _postalCodeMeta),
      );
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    if (data.containsKey('province')) {
      context.handle(
        _provinceMeta,
        province.isAcceptableOrUnknown(data['province']!, _provinceMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('device_origin')) {
      context.handle(
        _deviceOriginMeta,
        deviceOrigin.isAcceptableOrUnknown(
          data['device_origin']!,
          _deviceOriginMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClientRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClientRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nif: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nif'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      street: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}street'],
      ),
      postalCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}postal_code'],
      ),
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
      province: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}province'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deviceOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_origin'],
      )!,
    );
  }

  @override
  $ClientsTable createAlias(String alias) {
    return $ClientsTable(attachedDatabase, alias);
  }
}

class ClientRecord extends DataClass implements Insertable<ClientRecord> {
  final String id;
  final String nif;
  final String name;
  final String? email;
  final String? phone;
  final String? street;
  final String? postalCode;
  final String? city;
  final String? province;
  final DateTime updatedAt;
  final String deviceOrigin;
  const ClientRecord({
    required this.id,
    required this.nif,
    required this.name,
    this.email,
    this.phone,
    this.street,
    this.postalCode,
    this.city,
    this.province,
    required this.updatedAt,
    required this.deviceOrigin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nif'] = Variable<String>(nif);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || street != null) {
      map['street'] = Variable<String>(street);
    }
    if (!nullToAbsent || postalCode != null) {
      map['postal_code'] = Variable<String>(postalCode);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || province != null) {
      map['province'] = Variable<String>(province);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['device_origin'] = Variable<String>(deviceOrigin);
    return map;
  }

  ClientsCompanion toCompanion(bool nullToAbsent) {
    return ClientsCompanion(
      id: Value(id),
      nif: Value(nif),
      name: Value(name),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      street: street == null && nullToAbsent
          ? const Value.absent()
          : Value(street),
      postalCode: postalCode == null && nullToAbsent
          ? const Value.absent()
          : Value(postalCode),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      province: province == null && nullToAbsent
          ? const Value.absent()
          : Value(province),
      updatedAt: Value(updatedAt),
      deviceOrigin: Value(deviceOrigin),
    );
  }

  factory ClientRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClientRecord(
      id: serializer.fromJson<String>(json['id']),
      nif: serializer.fromJson<String>(json['nif']),
      name: serializer.fromJson<String>(json['name']),
      email: serializer.fromJson<String?>(json['email']),
      phone: serializer.fromJson<String?>(json['phone']),
      street: serializer.fromJson<String?>(json['street']),
      postalCode: serializer.fromJson<String?>(json['postalCode']),
      city: serializer.fromJson<String?>(json['city']),
      province: serializer.fromJson<String?>(json['province']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deviceOrigin: serializer.fromJson<String>(json['deviceOrigin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nif': serializer.toJson<String>(nif),
      'name': serializer.toJson<String>(name),
      'email': serializer.toJson<String?>(email),
      'phone': serializer.toJson<String?>(phone),
      'street': serializer.toJson<String?>(street),
      'postalCode': serializer.toJson<String?>(postalCode),
      'city': serializer.toJson<String?>(city),
      'province': serializer.toJson<String?>(province),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deviceOrigin': serializer.toJson<String>(deviceOrigin),
    };
  }

  ClientRecord copyWith({
    String? id,
    String? nif,
    String? name,
    Value<String?> email = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> street = const Value.absent(),
    Value<String?> postalCode = const Value.absent(),
    Value<String?> city = const Value.absent(),
    Value<String?> province = const Value.absent(),
    DateTime? updatedAt,
    String? deviceOrigin,
  }) => ClientRecord(
    id: id ?? this.id,
    nif: nif ?? this.nif,
    name: name ?? this.name,
    email: email.present ? email.value : this.email,
    phone: phone.present ? phone.value : this.phone,
    street: street.present ? street.value : this.street,
    postalCode: postalCode.present ? postalCode.value : this.postalCode,
    city: city.present ? city.value : this.city,
    province: province.present ? province.value : this.province,
    updatedAt: updatedAt ?? this.updatedAt,
    deviceOrigin: deviceOrigin ?? this.deviceOrigin,
  );
  ClientRecord copyWithCompanion(ClientsCompanion data) {
    return ClientRecord(
      id: data.id.present ? data.id.value : this.id,
      nif: data.nif.present ? data.nif.value : this.nif,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      phone: data.phone.present ? data.phone.value : this.phone,
      street: data.street.present ? data.street.value : this.street,
      postalCode: data.postalCode.present
          ? data.postalCode.value
          : this.postalCode,
      city: data.city.present ? data.city.value : this.city,
      province: data.province.present ? data.province.value : this.province,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deviceOrigin: data.deviceOrigin.present
          ? data.deviceOrigin.value
          : this.deviceOrigin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClientRecord(')
          ..write('id: $id, ')
          ..write('nif: $nif, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('street: $street, ')
          ..write('postalCode: $postalCode, ')
          ..write('city: $city, ')
          ..write('province: $province, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deviceOrigin: $deviceOrigin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nif,
    name,
    email,
    phone,
    street,
    postalCode,
    city,
    province,
    updatedAt,
    deviceOrigin,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClientRecord &&
          other.id == this.id &&
          other.nif == this.nif &&
          other.name == this.name &&
          other.email == this.email &&
          other.phone == this.phone &&
          other.street == this.street &&
          other.postalCode == this.postalCode &&
          other.city == this.city &&
          other.province == this.province &&
          other.updatedAt == this.updatedAt &&
          other.deviceOrigin == this.deviceOrigin);
}

class ClientsCompanion extends UpdateCompanion<ClientRecord> {
  final Value<String> id;
  final Value<String> nif;
  final Value<String> name;
  final Value<String?> email;
  final Value<String?> phone;
  final Value<String?> street;
  final Value<String?> postalCode;
  final Value<String?> city;
  final Value<String?> province;
  final Value<DateTime> updatedAt;
  final Value<String> deviceOrigin;
  final Value<int> rowid;
  const ClientsCompanion({
    this.id = const Value.absent(),
    this.nif = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.street = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.city = const Value.absent(),
    this.province = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deviceOrigin = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClientsCompanion.insert({
    required String id,
    required String nif,
    required String name,
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.street = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.city = const Value.absent(),
    this.province = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deviceOrigin = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nif = Value(nif),
       name = Value(name);
  static Insertable<ClientRecord> custom({
    Expression<String>? id,
    Expression<String>? nif,
    Expression<String>? name,
    Expression<String>? email,
    Expression<String>? phone,
    Expression<String>? street,
    Expression<String>? postalCode,
    Expression<String>? city,
    Expression<String>? province,
    Expression<DateTime>? updatedAt,
    Expression<String>? deviceOrigin,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nif != null) 'nif': nif,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (street != null) 'street': street,
      if (postalCode != null) 'postal_code': postalCode,
      if (city != null) 'city': city,
      if (province != null) 'province': province,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deviceOrigin != null) 'device_origin': deviceOrigin,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClientsCompanion copyWith({
    Value<String>? id,
    Value<String>? nif,
    Value<String>? name,
    Value<String?>? email,
    Value<String?>? phone,
    Value<String?>? street,
    Value<String?>? postalCode,
    Value<String?>? city,
    Value<String?>? province,
    Value<DateTime>? updatedAt,
    Value<String>? deviceOrigin,
    Value<int>? rowid,
  }) {
    return ClientsCompanion(
      id: id ?? this.id,
      nif: nif ?? this.nif,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      street: street ?? this.street,
      postalCode: postalCode ?? this.postalCode,
      city: city ?? this.city,
      province: province ?? this.province,
      updatedAt: updatedAt ?? this.updatedAt,
      deviceOrigin: deviceOrigin ?? this.deviceOrigin,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nif.present) {
      map['nif'] = Variable<String>(nif.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (street.present) {
      map['street'] = Variable<String>(street.value);
    }
    if (postalCode.present) {
      map['postal_code'] = Variable<String>(postalCode.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (province.present) {
      map['province'] = Variable<String>(province.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deviceOrigin.present) {
      map['device_origin'] = Variable<String>(deviceOrigin.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientsCompanion(')
          ..write('id: $id, ')
          ..write('nif: $nif, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('street: $street, ')
          ..write('postalCode: $postalCode, ')
          ..write('city: $city, ')
          ..write('province: $province, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deviceOrigin: $deviceOrigin, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ClientDatabase extends GeneratedDatabase {
  _$ClientDatabase(QueryExecutor e) : super(e);
  $ClientDatabaseManager get managers => $ClientDatabaseManager(this);
  late final $ClientsTable clients = $ClientsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [clients];
}

typedef $$ClientsTableCreateCompanionBuilder =
    ClientsCompanion Function({
      required String id,
      required String nif,
      required String name,
      Value<String?> email,
      Value<String?> phone,
      Value<String?> street,
      Value<String?> postalCode,
      Value<String?> city,
      Value<String?> province,
      Value<DateTime> updatedAt,
      Value<String> deviceOrigin,
      Value<int> rowid,
    });
typedef $$ClientsTableUpdateCompanionBuilder =
    ClientsCompanion Function({
      Value<String> id,
      Value<String> nif,
      Value<String> name,
      Value<String?> email,
      Value<String?> phone,
      Value<String?> street,
      Value<String?> postalCode,
      Value<String?> city,
      Value<String?> province,
      Value<DateTime> updatedAt,
      Value<String> deviceOrigin,
      Value<int> rowid,
    });

class $$ClientsTableFilterComposer
    extends Composer<_$ClientDatabase, $ClientsTable> {
  $$ClientsTableFilterComposer({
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

  ColumnFilters<String> get nif => $composableBuilder(
    column: $table.nif,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get street => $composableBuilder(
    column: $table.street,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postalCode => $composableBuilder(
    column: $table.postalCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get province => $composableBuilder(
    column: $table.province,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceOrigin => $composableBuilder(
    column: $table.deviceOrigin,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClientsTableOrderingComposer
    extends Composer<_$ClientDatabase, $ClientsTable> {
  $$ClientsTableOrderingComposer({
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

  ColumnOrderings<String> get nif => $composableBuilder(
    column: $table.nif,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get street => $composableBuilder(
    column: $table.street,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postalCode => $composableBuilder(
    column: $table.postalCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get province => $composableBuilder(
    column: $table.province,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceOrigin => $composableBuilder(
    column: $table.deviceOrigin,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClientsTableAnnotationComposer
    extends Composer<_$ClientDatabase, $ClientsTable> {
  $$ClientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nif =>
      $composableBuilder(column: $table.nif, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get street =>
      $composableBuilder(column: $table.street, builder: (column) => column);

  GeneratedColumn<String> get postalCode => $composableBuilder(
    column: $table.postalCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get province =>
      $composableBuilder(column: $table.province, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceOrigin => $composableBuilder(
    column: $table.deviceOrigin,
    builder: (column) => column,
  );
}

class $$ClientsTableTableManager
    extends
        RootTableManager<
          _$ClientDatabase,
          $ClientsTable,
          ClientRecord,
          $$ClientsTableFilterComposer,
          $$ClientsTableOrderingComposer,
          $$ClientsTableAnnotationComposer,
          $$ClientsTableCreateCompanionBuilder,
          $$ClientsTableUpdateCompanionBuilder,
          (
            ClientRecord,
            BaseReferences<_$ClientDatabase, $ClientsTable, ClientRecord>,
          ),
          ClientRecord,
          PrefetchHooks Function()
        > {
  $$ClientsTableTableManager(_$ClientDatabase db, $ClientsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nif = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> street = const Value.absent(),
                Value<String?> postalCode = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> province = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> deviceOrigin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClientsCompanion(
                id: id,
                nif: nif,
                name: name,
                email: email,
                phone: phone,
                street: street,
                postalCode: postalCode,
                city: city,
                province: province,
                updatedAt: updatedAt,
                deviceOrigin: deviceOrigin,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nif,
                required String name,
                Value<String?> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> street = const Value.absent(),
                Value<String?> postalCode = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> province = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> deviceOrigin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClientsCompanion.insert(
                id: id,
                nif: nif,
                name: name,
                email: email,
                phone: phone,
                street: street,
                postalCode: postalCode,
                city: city,
                province: province,
                updatedAt: updatedAt,
                deviceOrigin: deviceOrigin,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClientsTableProcessedTableManager =
    ProcessedTableManager<
      _$ClientDatabase,
      $ClientsTable,
      ClientRecord,
      $$ClientsTableFilterComposer,
      $$ClientsTableOrderingComposer,
      $$ClientsTableAnnotationComposer,
      $$ClientsTableCreateCompanionBuilder,
      $$ClientsTableUpdateCompanionBuilder,
      (
        ClientRecord,
        BaseReferences<_$ClientDatabase, $ClientsTable, ClientRecord>,
      ),
      ClientRecord,
      PrefetchHooks Function()
    >;

class $ClientDatabaseManager {
  final _$ClientDatabase _db;
  $ClientDatabaseManager(this._db);
  $$ClientsTableTableManager get clients =>
      $$ClientsTableTableManager(_db, _db.clients);
}
