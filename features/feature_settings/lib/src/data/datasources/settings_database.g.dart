// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_database.dart';

// ignore_for_file: type=lint
class $BusinessConfigsTable extends BusinessConfigs
    with TableInfo<$BusinessConfigsTable, BusinessConfigRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BusinessConfigsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nombreRazonMeta = const VerificationMeta(
    'nombreRazon',
  );
  @override
  late final GeneratedColumn<String> nombreRazon = GeneratedColumn<String>(
    'nombre_razon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreComercialMeta = const VerificationMeta(
    'nombreComercial',
  );
  @override
  late final GeneratedColumn<String> nombreComercial = GeneratedColumn<String>(
    'nombre_comercial',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _postalCodeMeta = const VerificationMeta(
    'postalCode',
  );
  @override
  late final GeneratedColumn<String> postalCode = GeneratedColumn<String>(
    'postal_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _provinceMeta = const VerificationMeta(
    'province',
  );
  @override
  late final GeneratedColumn<String> province = GeneratedColumn<String>(
    'province',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryCodeMeta = const VerificationMeta(
    'countryCode',
  );
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
    'country_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ES'),
  );
  static const VerificationMeta _invoiceSeriesPrefixMeta =
      const VerificationMeta('invoiceSeriesPrefix');
  @override
  late final GeneratedColumn<String> invoiceSeriesPrefix =
      GeneratedColumn<String>(
        'invoice_series_prefix',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _installationNumberMeta =
      const VerificationMeta('installationNumber');
  @override
  late final GeneratedColumn<String> installationNumber =
      GeneratedColumn<String>(
        'installation_number',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _softwareIdMeta = const VerificationMeta(
    'softwareId',
  );
  @override
  late final GeneratedColumn<String> softwareId = GeneratedColumn<String>(
    'software_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _softwareVersionMeta = const VerificationMeta(
    'softwareVersion',
  );
  @override
  late final GeneratedColumn<String> softwareVersion = GeneratedColumn<String>(
    'software_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _softwareNameMeta = const VerificationMeta(
    'softwareName',
  );
  @override
  late final GeneratedColumn<String> softwareName = GeneratedColumn<String>(
    'software_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Mollar TPV'),
  );
  static const VerificationMeta _networkIdMeta = const VerificationMeta(
    'networkId',
  );
  @override
  late final GeneratedColumn<String> networkId = GeneratedColumn<String>(
    'network_id',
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
    nombreRazon,
    nombreComercial,
    street,
    postalCode,
    city,
    province,
    countryCode,
    invoiceSeriesPrefix,
    installationNumber,
    softwareId,
    softwareVersion,
    softwareName,
    networkId,
    updatedAt,
    deviceOrigin,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'business_configs';
  @override
  VerificationContext validateIntegrity(
    Insertable<BusinessConfigRecord> instance, {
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
    if (data.containsKey('nombre_razon')) {
      context.handle(
        _nombreRazonMeta,
        nombreRazon.isAcceptableOrUnknown(
          data['nombre_razon']!,
          _nombreRazonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nombreRazonMeta);
    }
    if (data.containsKey('nombre_comercial')) {
      context.handle(
        _nombreComercialMeta,
        nombreComercial.isAcceptableOrUnknown(
          data['nombre_comercial']!,
          _nombreComercialMeta,
        ),
      );
    }
    if (data.containsKey('street')) {
      context.handle(
        _streetMeta,
        street.isAcceptableOrUnknown(data['street']!, _streetMeta),
      );
    } else if (isInserting) {
      context.missing(_streetMeta);
    }
    if (data.containsKey('postal_code')) {
      context.handle(
        _postalCodeMeta,
        postalCode.isAcceptableOrUnknown(data['postal_code']!, _postalCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_postalCodeMeta);
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    } else if (isInserting) {
      context.missing(_cityMeta);
    }
    if (data.containsKey('province')) {
      context.handle(
        _provinceMeta,
        province.isAcceptableOrUnknown(data['province']!, _provinceMeta),
      );
    } else if (isInserting) {
      context.missing(_provinceMeta);
    }
    if (data.containsKey('country_code')) {
      context.handle(
        _countryCodeMeta,
        countryCode.isAcceptableOrUnknown(
          data['country_code']!,
          _countryCodeMeta,
        ),
      );
    }
    if (data.containsKey('invoice_series_prefix')) {
      context.handle(
        _invoiceSeriesPrefixMeta,
        invoiceSeriesPrefix.isAcceptableOrUnknown(
          data['invoice_series_prefix']!,
          _invoiceSeriesPrefixMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_invoiceSeriesPrefixMeta);
    }
    if (data.containsKey('installation_number')) {
      context.handle(
        _installationNumberMeta,
        installationNumber.isAcceptableOrUnknown(
          data['installation_number']!,
          _installationNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installationNumberMeta);
    }
    if (data.containsKey('software_id')) {
      context.handle(
        _softwareIdMeta,
        softwareId.isAcceptableOrUnknown(data['software_id']!, _softwareIdMeta),
      );
    } else if (isInserting) {
      context.missing(_softwareIdMeta);
    }
    if (data.containsKey('software_version')) {
      context.handle(
        _softwareVersionMeta,
        softwareVersion.isAcceptableOrUnknown(
          data['software_version']!,
          _softwareVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_softwareVersionMeta);
    }
    if (data.containsKey('software_name')) {
      context.handle(
        _softwareNameMeta,
        softwareName.isAcceptableOrUnknown(
          data['software_name']!,
          _softwareNameMeta,
        ),
      );
    }
    if (data.containsKey('network_id')) {
      context.handle(
        _networkIdMeta,
        networkId.isAcceptableOrUnknown(data['network_id']!, _networkIdMeta),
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
  BusinessConfigRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BusinessConfigRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nif: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nif'],
      )!,
      nombreRazon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre_razon'],
      )!,
      nombreComercial: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre_comercial'],
      ),
      street: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}street'],
      )!,
      postalCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}postal_code'],
      )!,
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      )!,
      province: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}province'],
      )!,
      countryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_code'],
      )!,
      invoiceSeriesPrefix: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_series_prefix'],
      )!,
      installationNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}installation_number'],
      )!,
      softwareId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}software_id'],
      )!,
      softwareVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}software_version'],
      )!,
      softwareName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}software_name'],
      )!,
      networkId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}network_id'],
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
  $BusinessConfigsTable createAlias(String alias) {
    return $BusinessConfigsTable(attachedDatabase, alias);
  }
}

class BusinessConfigRecord extends DataClass
    implements Insertable<BusinessConfigRecord> {
  final String id;
  final String nif;
  final String nombreRazon;
  final String? nombreComercial;
  final String street;
  final String postalCode;
  final String city;
  final String province;
  final String countryCode;
  final String invoiceSeriesPrefix;
  final String installationNumber;
  final String softwareId;
  final String softwareVersion;
  final String softwareName;
  final String? networkId;
  final DateTime updatedAt;
  final String deviceOrigin;
  const BusinessConfigRecord({
    required this.id,
    required this.nif,
    required this.nombreRazon,
    this.nombreComercial,
    required this.street,
    required this.postalCode,
    required this.city,
    required this.province,
    required this.countryCode,
    required this.invoiceSeriesPrefix,
    required this.installationNumber,
    required this.softwareId,
    required this.softwareVersion,
    required this.softwareName,
    this.networkId,
    required this.updatedAt,
    required this.deviceOrigin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nif'] = Variable<String>(nif);
    map['nombre_razon'] = Variable<String>(nombreRazon);
    if (!nullToAbsent || nombreComercial != null) {
      map['nombre_comercial'] = Variable<String>(nombreComercial);
    }
    map['street'] = Variable<String>(street);
    map['postal_code'] = Variable<String>(postalCode);
    map['city'] = Variable<String>(city);
    map['province'] = Variable<String>(province);
    map['country_code'] = Variable<String>(countryCode);
    map['invoice_series_prefix'] = Variable<String>(invoiceSeriesPrefix);
    map['installation_number'] = Variable<String>(installationNumber);
    map['software_id'] = Variable<String>(softwareId);
    map['software_version'] = Variable<String>(softwareVersion);
    map['software_name'] = Variable<String>(softwareName);
    if (!nullToAbsent || networkId != null) {
      map['network_id'] = Variable<String>(networkId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['device_origin'] = Variable<String>(deviceOrigin);
    return map;
  }

  BusinessConfigsCompanion toCompanion(bool nullToAbsent) {
    return BusinessConfigsCompanion(
      id: Value(id),
      nif: Value(nif),
      nombreRazon: Value(nombreRazon),
      nombreComercial: nombreComercial == null && nullToAbsent
          ? const Value.absent()
          : Value(nombreComercial),
      street: Value(street),
      postalCode: Value(postalCode),
      city: Value(city),
      province: Value(province),
      countryCode: Value(countryCode),
      invoiceSeriesPrefix: Value(invoiceSeriesPrefix),
      installationNumber: Value(installationNumber),
      softwareId: Value(softwareId),
      softwareVersion: Value(softwareVersion),
      softwareName: Value(softwareName),
      networkId: networkId == null && nullToAbsent
          ? const Value.absent()
          : Value(networkId),
      updatedAt: Value(updatedAt),
      deviceOrigin: Value(deviceOrigin),
    );
  }

  factory BusinessConfigRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BusinessConfigRecord(
      id: serializer.fromJson<String>(json['id']),
      nif: serializer.fromJson<String>(json['nif']),
      nombreRazon: serializer.fromJson<String>(json['nombreRazon']),
      nombreComercial: serializer.fromJson<String?>(json['nombreComercial']),
      street: serializer.fromJson<String>(json['street']),
      postalCode: serializer.fromJson<String>(json['postalCode']),
      city: serializer.fromJson<String>(json['city']),
      province: serializer.fromJson<String>(json['province']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      invoiceSeriesPrefix: serializer.fromJson<String>(
        json['invoiceSeriesPrefix'],
      ),
      installationNumber: serializer.fromJson<String>(
        json['installationNumber'],
      ),
      softwareId: serializer.fromJson<String>(json['softwareId']),
      softwareVersion: serializer.fromJson<String>(json['softwareVersion']),
      softwareName: serializer.fromJson<String>(json['softwareName']),
      networkId: serializer.fromJson<String?>(json['networkId']),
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
      'nombreRazon': serializer.toJson<String>(nombreRazon),
      'nombreComercial': serializer.toJson<String?>(nombreComercial),
      'street': serializer.toJson<String>(street),
      'postalCode': serializer.toJson<String>(postalCode),
      'city': serializer.toJson<String>(city),
      'province': serializer.toJson<String>(province),
      'countryCode': serializer.toJson<String>(countryCode),
      'invoiceSeriesPrefix': serializer.toJson<String>(invoiceSeriesPrefix),
      'installationNumber': serializer.toJson<String>(installationNumber),
      'softwareId': serializer.toJson<String>(softwareId),
      'softwareVersion': serializer.toJson<String>(softwareVersion),
      'softwareName': serializer.toJson<String>(softwareName),
      'networkId': serializer.toJson<String?>(networkId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deviceOrigin': serializer.toJson<String>(deviceOrigin),
    };
  }

  BusinessConfigRecord copyWith({
    String? id,
    String? nif,
    String? nombreRazon,
    Value<String?> nombreComercial = const Value.absent(),
    String? street,
    String? postalCode,
    String? city,
    String? province,
    String? countryCode,
    String? invoiceSeriesPrefix,
    String? installationNumber,
    String? softwareId,
    String? softwareVersion,
    String? softwareName,
    Value<String?> networkId = const Value.absent(),
    DateTime? updatedAt,
    String? deviceOrigin,
  }) => BusinessConfigRecord(
    id: id ?? this.id,
    nif: nif ?? this.nif,
    nombreRazon: nombreRazon ?? this.nombreRazon,
    nombreComercial: nombreComercial.present
        ? nombreComercial.value
        : this.nombreComercial,
    street: street ?? this.street,
    postalCode: postalCode ?? this.postalCode,
    city: city ?? this.city,
    province: province ?? this.province,
    countryCode: countryCode ?? this.countryCode,
    invoiceSeriesPrefix: invoiceSeriesPrefix ?? this.invoiceSeriesPrefix,
    installationNumber: installationNumber ?? this.installationNumber,
    softwareId: softwareId ?? this.softwareId,
    softwareVersion: softwareVersion ?? this.softwareVersion,
    softwareName: softwareName ?? this.softwareName,
    networkId: networkId.present ? networkId.value : this.networkId,
    updatedAt: updatedAt ?? this.updatedAt,
    deviceOrigin: deviceOrigin ?? this.deviceOrigin,
  );
  BusinessConfigRecord copyWithCompanion(BusinessConfigsCompanion data) {
    return BusinessConfigRecord(
      id: data.id.present ? data.id.value : this.id,
      nif: data.nif.present ? data.nif.value : this.nif,
      nombreRazon: data.nombreRazon.present
          ? data.nombreRazon.value
          : this.nombreRazon,
      nombreComercial: data.nombreComercial.present
          ? data.nombreComercial.value
          : this.nombreComercial,
      street: data.street.present ? data.street.value : this.street,
      postalCode: data.postalCode.present
          ? data.postalCode.value
          : this.postalCode,
      city: data.city.present ? data.city.value : this.city,
      province: data.province.present ? data.province.value : this.province,
      countryCode: data.countryCode.present
          ? data.countryCode.value
          : this.countryCode,
      invoiceSeriesPrefix: data.invoiceSeriesPrefix.present
          ? data.invoiceSeriesPrefix.value
          : this.invoiceSeriesPrefix,
      installationNumber: data.installationNumber.present
          ? data.installationNumber.value
          : this.installationNumber,
      softwareId: data.softwareId.present
          ? data.softwareId.value
          : this.softwareId,
      softwareVersion: data.softwareVersion.present
          ? data.softwareVersion.value
          : this.softwareVersion,
      softwareName: data.softwareName.present
          ? data.softwareName.value
          : this.softwareName,
      networkId: data.networkId.present ? data.networkId.value : this.networkId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deviceOrigin: data.deviceOrigin.present
          ? data.deviceOrigin.value
          : this.deviceOrigin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusinessConfigRecord(')
          ..write('id: $id, ')
          ..write('nif: $nif, ')
          ..write('nombreRazon: $nombreRazon, ')
          ..write('nombreComercial: $nombreComercial, ')
          ..write('street: $street, ')
          ..write('postalCode: $postalCode, ')
          ..write('city: $city, ')
          ..write('province: $province, ')
          ..write('countryCode: $countryCode, ')
          ..write('invoiceSeriesPrefix: $invoiceSeriesPrefix, ')
          ..write('installationNumber: $installationNumber, ')
          ..write('softwareId: $softwareId, ')
          ..write('softwareVersion: $softwareVersion, ')
          ..write('softwareName: $softwareName, ')
          ..write('networkId: $networkId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deviceOrigin: $deviceOrigin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nif,
    nombreRazon,
    nombreComercial,
    street,
    postalCode,
    city,
    province,
    countryCode,
    invoiceSeriesPrefix,
    installationNumber,
    softwareId,
    softwareVersion,
    softwareName,
    networkId,
    updatedAt,
    deviceOrigin,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusinessConfigRecord &&
          other.id == this.id &&
          other.nif == this.nif &&
          other.nombreRazon == this.nombreRazon &&
          other.nombreComercial == this.nombreComercial &&
          other.street == this.street &&
          other.postalCode == this.postalCode &&
          other.city == this.city &&
          other.province == this.province &&
          other.countryCode == this.countryCode &&
          other.invoiceSeriesPrefix == this.invoiceSeriesPrefix &&
          other.installationNumber == this.installationNumber &&
          other.softwareId == this.softwareId &&
          other.softwareVersion == this.softwareVersion &&
          other.softwareName == this.softwareName &&
          other.networkId == this.networkId &&
          other.updatedAt == this.updatedAt &&
          other.deviceOrigin == this.deviceOrigin);
}

class BusinessConfigsCompanion extends UpdateCompanion<BusinessConfigRecord> {
  final Value<String> id;
  final Value<String> nif;
  final Value<String> nombreRazon;
  final Value<String?> nombreComercial;
  final Value<String> street;
  final Value<String> postalCode;
  final Value<String> city;
  final Value<String> province;
  final Value<String> countryCode;
  final Value<String> invoiceSeriesPrefix;
  final Value<String> installationNumber;
  final Value<String> softwareId;
  final Value<String> softwareVersion;
  final Value<String> softwareName;
  final Value<String?> networkId;
  final Value<DateTime> updatedAt;
  final Value<String> deviceOrigin;
  final Value<int> rowid;
  const BusinessConfigsCompanion({
    this.id = const Value.absent(),
    this.nif = const Value.absent(),
    this.nombreRazon = const Value.absent(),
    this.nombreComercial = const Value.absent(),
    this.street = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.city = const Value.absent(),
    this.province = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.invoiceSeriesPrefix = const Value.absent(),
    this.installationNumber = const Value.absent(),
    this.softwareId = const Value.absent(),
    this.softwareVersion = const Value.absent(),
    this.softwareName = const Value.absent(),
    this.networkId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deviceOrigin = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BusinessConfigsCompanion.insert({
    required String id,
    required String nif,
    required String nombreRazon,
    this.nombreComercial = const Value.absent(),
    required String street,
    required String postalCode,
    required String city,
    required String province,
    this.countryCode = const Value.absent(),
    required String invoiceSeriesPrefix,
    required String installationNumber,
    required String softwareId,
    required String softwareVersion,
    this.softwareName = const Value.absent(),
    this.networkId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deviceOrigin = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nif = Value(nif),
       nombreRazon = Value(nombreRazon),
       street = Value(street),
       postalCode = Value(postalCode),
       city = Value(city),
       province = Value(province),
       invoiceSeriesPrefix = Value(invoiceSeriesPrefix),
       installationNumber = Value(installationNumber),
       softwareId = Value(softwareId),
       softwareVersion = Value(softwareVersion);
  static Insertable<BusinessConfigRecord> custom({
    Expression<String>? id,
    Expression<String>? nif,
    Expression<String>? nombreRazon,
    Expression<String>? nombreComercial,
    Expression<String>? street,
    Expression<String>? postalCode,
    Expression<String>? city,
    Expression<String>? province,
    Expression<String>? countryCode,
    Expression<String>? invoiceSeriesPrefix,
    Expression<String>? installationNumber,
    Expression<String>? softwareId,
    Expression<String>? softwareVersion,
    Expression<String>? softwareName,
    Expression<String>? networkId,
    Expression<DateTime>? updatedAt,
    Expression<String>? deviceOrigin,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nif != null) 'nif': nif,
      if (nombreRazon != null) 'nombre_razon': nombreRazon,
      if (nombreComercial != null) 'nombre_comercial': nombreComercial,
      if (street != null) 'street': street,
      if (postalCode != null) 'postal_code': postalCode,
      if (city != null) 'city': city,
      if (province != null) 'province': province,
      if (countryCode != null) 'country_code': countryCode,
      if (invoiceSeriesPrefix != null)
        'invoice_series_prefix': invoiceSeriesPrefix,
      if (installationNumber != null) 'installation_number': installationNumber,
      if (softwareId != null) 'software_id': softwareId,
      if (softwareVersion != null) 'software_version': softwareVersion,
      if (softwareName != null) 'software_name': softwareName,
      if (networkId != null) 'network_id': networkId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deviceOrigin != null) 'device_origin': deviceOrigin,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BusinessConfigsCompanion copyWith({
    Value<String>? id,
    Value<String>? nif,
    Value<String>? nombreRazon,
    Value<String?>? nombreComercial,
    Value<String>? street,
    Value<String>? postalCode,
    Value<String>? city,
    Value<String>? province,
    Value<String>? countryCode,
    Value<String>? invoiceSeriesPrefix,
    Value<String>? installationNumber,
    Value<String>? softwareId,
    Value<String>? softwareVersion,
    Value<String>? softwareName,
    Value<String?>? networkId,
    Value<DateTime>? updatedAt,
    Value<String>? deviceOrigin,
    Value<int>? rowid,
  }) {
    return BusinessConfigsCompanion(
      id: id ?? this.id,
      nif: nif ?? this.nif,
      nombreRazon: nombreRazon ?? this.nombreRazon,
      nombreComercial: nombreComercial ?? this.nombreComercial,
      street: street ?? this.street,
      postalCode: postalCode ?? this.postalCode,
      city: city ?? this.city,
      province: province ?? this.province,
      countryCode: countryCode ?? this.countryCode,
      invoiceSeriesPrefix: invoiceSeriesPrefix ?? this.invoiceSeriesPrefix,
      installationNumber: installationNumber ?? this.installationNumber,
      softwareId: softwareId ?? this.softwareId,
      softwareVersion: softwareVersion ?? this.softwareVersion,
      softwareName: softwareName ?? this.softwareName,
      networkId: networkId ?? this.networkId,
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
    if (nombreRazon.present) {
      map['nombre_razon'] = Variable<String>(nombreRazon.value);
    }
    if (nombreComercial.present) {
      map['nombre_comercial'] = Variable<String>(nombreComercial.value);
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
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (invoiceSeriesPrefix.present) {
      map['invoice_series_prefix'] = Variable<String>(
        invoiceSeriesPrefix.value,
      );
    }
    if (installationNumber.present) {
      map['installation_number'] = Variable<String>(installationNumber.value);
    }
    if (softwareId.present) {
      map['software_id'] = Variable<String>(softwareId.value);
    }
    if (softwareVersion.present) {
      map['software_version'] = Variable<String>(softwareVersion.value);
    }
    if (softwareName.present) {
      map['software_name'] = Variable<String>(softwareName.value);
    }
    if (networkId.present) {
      map['network_id'] = Variable<String>(networkId.value);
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
    return (StringBuffer('BusinessConfigsCompanion(')
          ..write('id: $id, ')
          ..write('nif: $nif, ')
          ..write('nombreRazon: $nombreRazon, ')
          ..write('nombreComercial: $nombreComercial, ')
          ..write('street: $street, ')
          ..write('postalCode: $postalCode, ')
          ..write('city: $city, ')
          ..write('province: $province, ')
          ..write('countryCode: $countryCode, ')
          ..write('invoiceSeriesPrefix: $invoiceSeriesPrefix, ')
          ..write('installationNumber: $installationNumber, ')
          ..write('softwareId: $softwareId, ')
          ..write('softwareVersion: $softwareVersion, ')
          ..write('softwareName: $softwareName, ')
          ..write('networkId: $networkId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deviceOrigin: $deviceOrigin, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DevicesTable extends Devices
    with TableInfo<$DevicesTable, DeviceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceNameMeta = const VerificationMeta(
    'deviceName',
  );
  @override
  late final GeneratedColumn<String> deviceName = GeneratedColumn<String>(
    'device_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _platformMeta = const VerificationMeta(
    'platform',
  );
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
    'platform',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta(
    'appVersion',
  );
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeenAt = GeneratedColumn<DateTime>(
    'last_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registeredAtMeta = const VerificationMeta(
    'registeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> registeredAt = GeneratedColumn<DateTime>(
    'registered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    deviceId,
    deviceName,
    role,
    platform,
    appVersion,
    lastSeenAt,
    registeredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeviceRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('device_name')) {
      context.handle(
        _deviceNameMeta,
        deviceName.isAcceptableOrUnknown(data['device_name']!, _deviceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceNameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(
        _platformMeta,
        platform.isAcceptableOrUnknown(data['platform']!, _platformMeta),
      );
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    if (data.containsKey('registered_at')) {
      context.handle(
        _registeredAtMeta,
        registeredAt.isAcceptableOrUnknown(
          data['registered_at']!,
          _registeredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registeredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId};
  @override
  DeviceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceRecord(
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      deviceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      platform: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform'],
      )!,
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      )!,
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen_at'],
      )!,
      registeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}registered_at'],
      )!,
    );
  }

  @override
  $DevicesTable createAlias(String alias) {
    return $DevicesTable(attachedDatabase, alias);
  }
}

class DeviceRecord extends DataClass implements Insertable<DeviceRecord> {
  final String deviceId;
  final String deviceName;
  final String role;
  final String platform;
  final String appVersion;
  final DateTime lastSeenAt;
  final DateTime registeredAt;
  const DeviceRecord({
    required this.deviceId,
    required this.deviceName,
    required this.role,
    required this.platform,
    required this.appVersion,
    required this.lastSeenAt,
    required this.registeredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_id'] = Variable<String>(deviceId);
    map['device_name'] = Variable<String>(deviceName);
    map['role'] = Variable<String>(role);
    map['platform'] = Variable<String>(platform);
    map['app_version'] = Variable<String>(appVersion);
    map['last_seen_at'] = Variable<DateTime>(lastSeenAt);
    map['registered_at'] = Variable<DateTime>(registeredAt);
    return map;
  }

  DevicesCompanion toCompanion(bool nullToAbsent) {
    return DevicesCompanion(
      deviceId: Value(deviceId),
      deviceName: Value(deviceName),
      role: Value(role),
      platform: Value(platform),
      appVersion: Value(appVersion),
      lastSeenAt: Value(lastSeenAt),
      registeredAt: Value(registeredAt),
    );
  }

  factory DeviceRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceRecord(
      deviceId: serializer.fromJson<String>(json['deviceId']),
      deviceName: serializer.fromJson<String>(json['deviceName']),
      role: serializer.fromJson<String>(json['role']),
      platform: serializer.fromJson<String>(json['platform']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      lastSeenAt: serializer.fromJson<DateTime>(json['lastSeenAt']),
      registeredAt: serializer.fromJson<DateTime>(json['registeredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<String>(deviceId),
      'deviceName': serializer.toJson<String>(deviceName),
      'role': serializer.toJson<String>(role),
      'platform': serializer.toJson<String>(platform),
      'appVersion': serializer.toJson<String>(appVersion),
      'lastSeenAt': serializer.toJson<DateTime>(lastSeenAt),
      'registeredAt': serializer.toJson<DateTime>(registeredAt),
    };
  }

  DeviceRecord copyWith({
    String? deviceId,
    String? deviceName,
    String? role,
    String? platform,
    String? appVersion,
    DateTime? lastSeenAt,
    DateTime? registeredAt,
  }) => DeviceRecord(
    deviceId: deviceId ?? this.deviceId,
    deviceName: deviceName ?? this.deviceName,
    role: role ?? this.role,
    platform: platform ?? this.platform,
    appVersion: appVersion ?? this.appVersion,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    registeredAt: registeredAt ?? this.registeredAt,
  );
  DeviceRecord copyWithCompanion(DevicesCompanion data) {
    return DeviceRecord(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      deviceName: data.deviceName.present
          ? data.deviceName.value
          : this.deviceName,
      role: data.role.present ? data.role.value : this.role,
      platform: data.platform.present ? data.platform.value : this.platform,
      appVersion: data.appVersion.present
          ? data.appVersion.value
          : this.appVersion,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
      registeredAt: data.registeredAt.present
          ? data.registeredAt.value
          : this.registeredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceRecord(')
          ..write('deviceId: $deviceId, ')
          ..write('deviceName: $deviceName, ')
          ..write('role: $role, ')
          ..write('platform: $platform, ')
          ..write('appVersion: $appVersion, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('registeredAt: $registeredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    deviceId,
    deviceName,
    role,
    platform,
    appVersion,
    lastSeenAt,
    registeredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceRecord &&
          other.deviceId == this.deviceId &&
          other.deviceName == this.deviceName &&
          other.role == this.role &&
          other.platform == this.platform &&
          other.appVersion == this.appVersion &&
          other.lastSeenAt == this.lastSeenAt &&
          other.registeredAt == this.registeredAt);
}

class DevicesCompanion extends UpdateCompanion<DeviceRecord> {
  final Value<String> deviceId;
  final Value<String> deviceName;
  final Value<String> role;
  final Value<String> platform;
  final Value<String> appVersion;
  final Value<DateTime> lastSeenAt;
  final Value<DateTime> registeredAt;
  final Value<int> rowid;
  const DevicesCompanion({
    this.deviceId = const Value.absent(),
    this.deviceName = const Value.absent(),
    this.role = const Value.absent(),
    this.platform = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.registeredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DevicesCompanion.insert({
    required String deviceId,
    required String deviceName,
    required String role,
    required String platform,
    required String appVersion,
    required DateTime lastSeenAt,
    required DateTime registeredAt,
    this.rowid = const Value.absent(),
  }) : deviceId = Value(deviceId),
       deviceName = Value(deviceName),
       role = Value(role),
       platform = Value(platform),
       appVersion = Value(appVersion),
       lastSeenAt = Value(lastSeenAt),
       registeredAt = Value(registeredAt);
  static Insertable<DeviceRecord> custom({
    Expression<String>? deviceId,
    Expression<String>? deviceName,
    Expression<String>? role,
    Expression<String>? platform,
    Expression<String>? appVersion,
    Expression<DateTime>? lastSeenAt,
    Expression<DateTime>? registeredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (deviceName != null) 'device_name': deviceName,
      if (role != null) 'role': role,
      if (platform != null) 'platform': platform,
      if (appVersion != null) 'app_version': appVersion,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (registeredAt != null) 'registered_at': registeredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DevicesCompanion copyWith({
    Value<String>? deviceId,
    Value<String>? deviceName,
    Value<String>? role,
    Value<String>? platform,
    Value<String>? appVersion,
    Value<DateTime>? lastSeenAt,
    Value<DateTime>? registeredAt,
    Value<int>? rowid,
  }) {
    return DevicesCompanion(
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      role: role ?? this.role,
      platform: platform ?? this.platform,
      appVersion: appVersion ?? this.appVersion,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      registeredAt: registeredAt ?? this.registeredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (deviceName.present) {
      map['device_name'] = Variable<String>(deviceName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt.value);
    }
    if (registeredAt.present) {
      map['registered_at'] = Variable<DateTime>(registeredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevicesCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('deviceName: $deviceName, ')
          ..write('role: $role, ')
          ..write('platform: $platform, ')
          ..write('appVersion: $appVersion, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('registeredAt: $registeredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$SettingsDatabase extends GeneratedDatabase {
  _$SettingsDatabase(QueryExecutor e) : super(e);
  $SettingsDatabaseManager get managers => $SettingsDatabaseManager(this);
  late final $BusinessConfigsTable businessConfigs = $BusinessConfigsTable(
    this,
  );
  late final $DevicesTable devices = $DevicesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    businessConfigs,
    devices,
  ];
}

typedef $$BusinessConfigsTableCreateCompanionBuilder =
    BusinessConfigsCompanion Function({
      required String id,
      required String nif,
      required String nombreRazon,
      Value<String?> nombreComercial,
      required String street,
      required String postalCode,
      required String city,
      required String province,
      Value<String> countryCode,
      required String invoiceSeriesPrefix,
      required String installationNumber,
      required String softwareId,
      required String softwareVersion,
      Value<String> softwareName,
      Value<String?> networkId,
      Value<DateTime> updatedAt,
      Value<String> deviceOrigin,
      Value<int> rowid,
    });
typedef $$BusinessConfigsTableUpdateCompanionBuilder =
    BusinessConfigsCompanion Function({
      Value<String> id,
      Value<String> nif,
      Value<String> nombreRazon,
      Value<String?> nombreComercial,
      Value<String> street,
      Value<String> postalCode,
      Value<String> city,
      Value<String> province,
      Value<String> countryCode,
      Value<String> invoiceSeriesPrefix,
      Value<String> installationNumber,
      Value<String> softwareId,
      Value<String> softwareVersion,
      Value<String> softwareName,
      Value<String?> networkId,
      Value<DateTime> updatedAt,
      Value<String> deviceOrigin,
      Value<int> rowid,
    });

class $$BusinessConfigsTableFilterComposer
    extends Composer<_$SettingsDatabase, $BusinessConfigsTable> {
  $$BusinessConfigsTableFilterComposer({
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

  ColumnFilters<String> get nombreRazon => $composableBuilder(
    column: $table.nombreRazon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombreComercial => $composableBuilder(
    column: $table.nombreComercial,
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

  ColumnFilters<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invoiceSeriesPrefix => $composableBuilder(
    column: $table.invoiceSeriesPrefix,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get installationNumber => $composableBuilder(
    column: $table.installationNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get softwareId => $composableBuilder(
    column: $table.softwareId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get softwareVersion => $composableBuilder(
    column: $table.softwareVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get softwareName => $composableBuilder(
    column: $table.softwareName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get networkId => $composableBuilder(
    column: $table.networkId,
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

class $$BusinessConfigsTableOrderingComposer
    extends Composer<_$SettingsDatabase, $BusinessConfigsTable> {
  $$BusinessConfigsTableOrderingComposer({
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

  ColumnOrderings<String> get nombreRazon => $composableBuilder(
    column: $table.nombreRazon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombreComercial => $composableBuilder(
    column: $table.nombreComercial,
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

  ColumnOrderings<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invoiceSeriesPrefix => $composableBuilder(
    column: $table.invoiceSeriesPrefix,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get installationNumber => $composableBuilder(
    column: $table.installationNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get softwareId => $composableBuilder(
    column: $table.softwareId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get softwareVersion => $composableBuilder(
    column: $table.softwareVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get softwareName => $composableBuilder(
    column: $table.softwareName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get networkId => $composableBuilder(
    column: $table.networkId,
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

class $$BusinessConfigsTableAnnotationComposer
    extends Composer<_$SettingsDatabase, $BusinessConfigsTable> {
  $$BusinessConfigsTableAnnotationComposer({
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

  GeneratedColumn<String> get nombreRazon => $composableBuilder(
    column: $table.nombreRazon,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nombreComercial => $composableBuilder(
    column: $table.nombreComercial,
    builder: (column) => column,
  );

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

  GeneratedColumn<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get invoiceSeriesPrefix => $composableBuilder(
    column: $table.invoiceSeriesPrefix,
    builder: (column) => column,
  );

  GeneratedColumn<String> get installationNumber => $composableBuilder(
    column: $table.installationNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get softwareId => $composableBuilder(
    column: $table.softwareId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get softwareVersion => $composableBuilder(
    column: $table.softwareVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get softwareName => $composableBuilder(
    column: $table.softwareName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get networkId =>
      $composableBuilder(column: $table.networkId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceOrigin => $composableBuilder(
    column: $table.deviceOrigin,
    builder: (column) => column,
  );
}

class $$BusinessConfigsTableTableManager
    extends
        RootTableManager<
          _$SettingsDatabase,
          $BusinessConfigsTable,
          BusinessConfigRecord,
          $$BusinessConfigsTableFilterComposer,
          $$BusinessConfigsTableOrderingComposer,
          $$BusinessConfigsTableAnnotationComposer,
          $$BusinessConfigsTableCreateCompanionBuilder,
          $$BusinessConfigsTableUpdateCompanionBuilder,
          (
            BusinessConfigRecord,
            BaseReferences<
              _$SettingsDatabase,
              $BusinessConfigsTable,
              BusinessConfigRecord
            >,
          ),
          BusinessConfigRecord,
          PrefetchHooks Function()
        > {
  $$BusinessConfigsTableTableManager(
    _$SettingsDatabase db,
    $BusinessConfigsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BusinessConfigsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BusinessConfigsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BusinessConfigsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nif = const Value.absent(),
                Value<String> nombreRazon = const Value.absent(),
                Value<String?> nombreComercial = const Value.absent(),
                Value<String> street = const Value.absent(),
                Value<String> postalCode = const Value.absent(),
                Value<String> city = const Value.absent(),
                Value<String> province = const Value.absent(),
                Value<String> countryCode = const Value.absent(),
                Value<String> invoiceSeriesPrefix = const Value.absent(),
                Value<String> installationNumber = const Value.absent(),
                Value<String> softwareId = const Value.absent(),
                Value<String> softwareVersion = const Value.absent(),
                Value<String> softwareName = const Value.absent(),
                Value<String?> networkId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> deviceOrigin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BusinessConfigsCompanion(
                id: id,
                nif: nif,
                nombreRazon: nombreRazon,
                nombreComercial: nombreComercial,
                street: street,
                postalCode: postalCode,
                city: city,
                province: province,
                countryCode: countryCode,
                invoiceSeriesPrefix: invoiceSeriesPrefix,
                installationNumber: installationNumber,
                softwareId: softwareId,
                softwareVersion: softwareVersion,
                softwareName: softwareName,
                networkId: networkId,
                updatedAt: updatedAt,
                deviceOrigin: deviceOrigin,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nif,
                required String nombreRazon,
                Value<String?> nombreComercial = const Value.absent(),
                required String street,
                required String postalCode,
                required String city,
                required String province,
                Value<String> countryCode = const Value.absent(),
                required String invoiceSeriesPrefix,
                required String installationNumber,
                required String softwareId,
                required String softwareVersion,
                Value<String> softwareName = const Value.absent(),
                Value<String?> networkId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> deviceOrigin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BusinessConfigsCompanion.insert(
                id: id,
                nif: nif,
                nombreRazon: nombreRazon,
                nombreComercial: nombreComercial,
                street: street,
                postalCode: postalCode,
                city: city,
                province: province,
                countryCode: countryCode,
                invoiceSeriesPrefix: invoiceSeriesPrefix,
                installationNumber: installationNumber,
                softwareId: softwareId,
                softwareVersion: softwareVersion,
                softwareName: softwareName,
                networkId: networkId,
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

typedef $$BusinessConfigsTableProcessedTableManager =
    ProcessedTableManager<
      _$SettingsDatabase,
      $BusinessConfigsTable,
      BusinessConfigRecord,
      $$BusinessConfigsTableFilterComposer,
      $$BusinessConfigsTableOrderingComposer,
      $$BusinessConfigsTableAnnotationComposer,
      $$BusinessConfigsTableCreateCompanionBuilder,
      $$BusinessConfigsTableUpdateCompanionBuilder,
      (
        BusinessConfigRecord,
        BaseReferences<
          _$SettingsDatabase,
          $BusinessConfigsTable,
          BusinessConfigRecord
        >,
      ),
      BusinessConfigRecord,
      PrefetchHooks Function()
    >;
typedef $$DevicesTableCreateCompanionBuilder =
    DevicesCompanion Function({
      required String deviceId,
      required String deviceName,
      required String role,
      required String platform,
      required String appVersion,
      required DateTime lastSeenAt,
      required DateTime registeredAt,
      Value<int> rowid,
    });
typedef $$DevicesTableUpdateCompanionBuilder =
    DevicesCompanion Function({
      Value<String> deviceId,
      Value<String> deviceName,
      Value<String> role,
      Value<String> platform,
      Value<String> appVersion,
      Value<DateTime> lastSeenAt,
      Value<DateTime> registeredAt,
      Value<int> rowid,
    });

class $$DevicesTableFilterComposer
    extends Composer<_$SettingsDatabase, $DevicesTable> {
  $$DevicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DevicesTableOrderingComposer
    extends Composer<_$SettingsDatabase, $DevicesTable> {
  $$DevicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DevicesTableAnnotationComposer
    extends Composer<_$SettingsDatabase, $DevicesTable> {
  $$DevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => column,
  );
}

class $$DevicesTableTableManager
    extends
        RootTableManager<
          _$SettingsDatabase,
          $DevicesTable,
          DeviceRecord,
          $$DevicesTableFilterComposer,
          $$DevicesTableOrderingComposer,
          $$DevicesTableAnnotationComposer,
          $$DevicesTableCreateCompanionBuilder,
          $$DevicesTableUpdateCompanionBuilder,
          (
            DeviceRecord,
            BaseReferences<_$SettingsDatabase, $DevicesTable, DeviceRecord>,
          ),
          DeviceRecord,
          PrefetchHooks Function()
        > {
  $$DevicesTableTableManager(_$SettingsDatabase db, $DevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> deviceId = const Value.absent(),
                Value<String> deviceName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> platform = const Value.absent(),
                Value<String> appVersion = const Value.absent(),
                Value<DateTime> lastSeenAt = const Value.absent(),
                Value<DateTime> registeredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DevicesCompanion(
                deviceId: deviceId,
                deviceName: deviceName,
                role: role,
                platform: platform,
                appVersion: appVersion,
                lastSeenAt: lastSeenAt,
                registeredAt: registeredAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deviceId,
                required String deviceName,
                required String role,
                required String platform,
                required String appVersion,
                required DateTime lastSeenAt,
                required DateTime registeredAt,
                Value<int> rowid = const Value.absent(),
              }) => DevicesCompanion.insert(
                deviceId: deviceId,
                deviceName: deviceName,
                role: role,
                platform: platform,
                appVersion: appVersion,
                lastSeenAt: lastSeenAt,
                registeredAt: registeredAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$SettingsDatabase,
      $DevicesTable,
      DeviceRecord,
      $$DevicesTableFilterComposer,
      $$DevicesTableOrderingComposer,
      $$DevicesTableAnnotationComposer,
      $$DevicesTableCreateCompanionBuilder,
      $$DevicesTableUpdateCompanionBuilder,
      (
        DeviceRecord,
        BaseReferences<_$SettingsDatabase, $DevicesTable, DeviceRecord>,
      ),
      DeviceRecord,
      PrefetchHooks Function()
    >;

class $SettingsDatabaseManager {
  final _$SettingsDatabase _db;
  $SettingsDatabaseManager(this._db);
  $$BusinessConfigsTableTableManager get businessConfigs =>
      $$BusinessConfigsTableTableManager(_db, _db.businessConfigs);
  $$DevicesTableTableManager get devices =>
      $$DevicesTableTableManager(_db, _db.devices);
}
