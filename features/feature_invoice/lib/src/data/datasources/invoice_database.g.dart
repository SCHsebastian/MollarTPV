// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_database.dart';

// ignore_for_file: type=lint
class $InvoicesTable extends Invoices
    with TableInfo<$InvoicesTable, InvoiceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seriesPrefixMeta = const VerificationMeta(
    'seriesPrefix',
  );
  @override
  late final GeneratedColumn<String> seriesPrefix = GeneratedColumn<String>(
    'series_prefix',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequentialNumberMeta = const VerificationMeta(
    'sequentialNumber',
  );
  @override
  late final GeneratedColumn<int> sequentialNumber = GeneratedColumn<int>(
    'sequential_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _invoiceTypeMeta = const VerificationMeta(
    'invoiceType',
  );
  @override
  late final GeneratedColumn<String> invoiceType = GeneratedColumn<String>(
    'invoice_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalTaxMeta = const VerificationMeta(
    'totalTax',
  );
  @override
  late final GeneratedColumn<double> totalTax = GeneratedColumn<double>(
    'total_tax',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _issuedAtMeta = const VerificationMeta(
    'issuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> issuedAt = GeneratedColumn<DateTime>(
    'issued_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _generatedAtMeta = const VerificationMeta(
    'generatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> generatedAt = GeneratedColumn<DateTime>(
    'generated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rectifiedInvoiceIdMeta =
      const VerificationMeta('rectifiedInvoiceId');
  @override
  late final GeneratedColumn<String> rectifiedInvoiceId =
      GeneratedColumn<String>(
        'rectified_invoice_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _correctionMethodMeta = const VerificationMeta(
    'correctionMethod',
  );
  @override
  late final GeneratedColumn<String> correctionMethod = GeneratedColumn<String>(
    'correction_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    seriesPrefix,
    sequentialNumber,
    invoiceType,
    clientId,
    totalAmount,
    totalTax,
    issuedAt,
    generatedAt,
    rectifiedInvoiceId,
    correctionMethod,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoices';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvoiceRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('series_prefix')) {
      context.handle(
        _seriesPrefixMeta,
        seriesPrefix.isAcceptableOrUnknown(
          data['series_prefix']!,
          _seriesPrefixMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seriesPrefixMeta);
    }
    if (data.containsKey('sequential_number')) {
      context.handle(
        _sequentialNumberMeta,
        sequentialNumber.isAcceptableOrUnknown(
          data['sequential_number']!,
          _sequentialNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sequentialNumberMeta);
    }
    if (data.containsKey('invoice_type')) {
      context.handle(
        _invoiceTypeMeta,
        invoiceType.isAcceptableOrUnknown(
          data['invoice_type']!,
          _invoiceTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_invoiceTypeMeta);
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('total_tax')) {
      context.handle(
        _totalTaxMeta,
        totalTax.isAcceptableOrUnknown(data['total_tax']!, _totalTaxMeta),
      );
    } else if (isInserting) {
      context.missing(_totalTaxMeta);
    }
    if (data.containsKey('issued_at')) {
      context.handle(
        _issuedAtMeta,
        issuedAt.isAcceptableOrUnknown(data['issued_at']!, _issuedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_issuedAtMeta);
    }
    if (data.containsKey('generated_at')) {
      context.handle(
        _generatedAtMeta,
        generatedAt.isAcceptableOrUnknown(
          data['generated_at']!,
          _generatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_generatedAtMeta);
    }
    if (data.containsKey('rectified_invoice_id')) {
      context.handle(
        _rectifiedInvoiceIdMeta,
        rectifiedInvoiceId.isAcceptableOrUnknown(
          data['rectified_invoice_id']!,
          _rectifiedInvoiceIdMeta,
        ),
      );
    }
    if (data.containsKey('correction_method')) {
      context.handle(
        _correctionMethodMeta,
        correctionMethod.isAcceptableOrUnknown(
          data['correction_method']!,
          _correctionMethodMeta,
        ),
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
  InvoiceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvoiceRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      seriesPrefix: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_prefix'],
      )!,
      sequentialNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequential_number'],
      )!,
      invoiceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_type'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      ),
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_amount'],
      )!,
      totalTax: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_tax'],
      )!,
      issuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}issued_at'],
      )!,
      generatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}generated_at'],
      )!,
      rectifiedInvoiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rectified_invoice_id'],
      ),
      correctionMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correction_method'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $InvoicesTable createAlias(String alias) {
    return $InvoicesTable(attachedDatabase, alias);
  }
}

class InvoiceRecord extends DataClass implements Insertable<InvoiceRecord> {
  final String id;
  final String seriesPrefix;
  final int sequentialNumber;
  final String invoiceType;
  final String? clientId;
  final double totalAmount;
  final double totalTax;
  final DateTime issuedAt;
  final DateTime generatedAt;
  final String? rectifiedInvoiceId;
  final String? correctionMethod;
  final String status;
  const InvoiceRecord({
    required this.id,
    required this.seriesPrefix,
    required this.sequentialNumber,
    required this.invoiceType,
    this.clientId,
    required this.totalAmount,
    required this.totalTax,
    required this.issuedAt,
    required this.generatedAt,
    this.rectifiedInvoiceId,
    this.correctionMethod,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['series_prefix'] = Variable<String>(seriesPrefix);
    map['sequential_number'] = Variable<int>(sequentialNumber);
    map['invoice_type'] = Variable<String>(invoiceType);
    if (!nullToAbsent || clientId != null) {
      map['client_id'] = Variable<String>(clientId);
    }
    map['total_amount'] = Variable<double>(totalAmount);
    map['total_tax'] = Variable<double>(totalTax);
    map['issued_at'] = Variable<DateTime>(issuedAt);
    map['generated_at'] = Variable<DateTime>(generatedAt);
    if (!nullToAbsent || rectifiedInvoiceId != null) {
      map['rectified_invoice_id'] = Variable<String>(rectifiedInvoiceId);
    }
    if (!nullToAbsent || correctionMethod != null) {
      map['correction_method'] = Variable<String>(correctionMethod);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  InvoicesCompanion toCompanion(bool nullToAbsent) {
    return InvoicesCompanion(
      id: Value(id),
      seriesPrefix: Value(seriesPrefix),
      sequentialNumber: Value(sequentialNumber),
      invoiceType: Value(invoiceType),
      clientId: clientId == null && nullToAbsent
          ? const Value.absent()
          : Value(clientId),
      totalAmount: Value(totalAmount),
      totalTax: Value(totalTax),
      issuedAt: Value(issuedAt),
      generatedAt: Value(generatedAt),
      rectifiedInvoiceId: rectifiedInvoiceId == null && nullToAbsent
          ? const Value.absent()
          : Value(rectifiedInvoiceId),
      correctionMethod: correctionMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(correctionMethod),
      status: Value(status),
    );
  }

  factory InvoiceRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvoiceRecord(
      id: serializer.fromJson<String>(json['id']),
      seriesPrefix: serializer.fromJson<String>(json['seriesPrefix']),
      sequentialNumber: serializer.fromJson<int>(json['sequentialNumber']),
      invoiceType: serializer.fromJson<String>(json['invoiceType']),
      clientId: serializer.fromJson<String?>(json['clientId']),
      totalAmount: serializer.fromJson<double>(json['totalAmount']),
      totalTax: serializer.fromJson<double>(json['totalTax']),
      issuedAt: serializer.fromJson<DateTime>(json['issuedAt']),
      generatedAt: serializer.fromJson<DateTime>(json['generatedAt']),
      rectifiedInvoiceId: serializer.fromJson<String?>(
        json['rectifiedInvoiceId'],
      ),
      correctionMethod: serializer.fromJson<String?>(json['correctionMethod']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'seriesPrefix': serializer.toJson<String>(seriesPrefix),
      'sequentialNumber': serializer.toJson<int>(sequentialNumber),
      'invoiceType': serializer.toJson<String>(invoiceType),
      'clientId': serializer.toJson<String?>(clientId),
      'totalAmount': serializer.toJson<double>(totalAmount),
      'totalTax': serializer.toJson<double>(totalTax),
      'issuedAt': serializer.toJson<DateTime>(issuedAt),
      'generatedAt': serializer.toJson<DateTime>(generatedAt),
      'rectifiedInvoiceId': serializer.toJson<String?>(rectifiedInvoiceId),
      'correctionMethod': serializer.toJson<String?>(correctionMethod),
      'status': serializer.toJson<String>(status),
    };
  }

  InvoiceRecord copyWith({
    String? id,
    String? seriesPrefix,
    int? sequentialNumber,
    String? invoiceType,
    Value<String?> clientId = const Value.absent(),
    double? totalAmount,
    double? totalTax,
    DateTime? issuedAt,
    DateTime? generatedAt,
    Value<String?> rectifiedInvoiceId = const Value.absent(),
    Value<String?> correctionMethod = const Value.absent(),
    String? status,
  }) => InvoiceRecord(
    id: id ?? this.id,
    seriesPrefix: seriesPrefix ?? this.seriesPrefix,
    sequentialNumber: sequentialNumber ?? this.sequentialNumber,
    invoiceType: invoiceType ?? this.invoiceType,
    clientId: clientId.present ? clientId.value : this.clientId,
    totalAmount: totalAmount ?? this.totalAmount,
    totalTax: totalTax ?? this.totalTax,
    issuedAt: issuedAt ?? this.issuedAt,
    generatedAt: generatedAt ?? this.generatedAt,
    rectifiedInvoiceId: rectifiedInvoiceId.present
        ? rectifiedInvoiceId.value
        : this.rectifiedInvoiceId,
    correctionMethod: correctionMethod.present
        ? correctionMethod.value
        : this.correctionMethod,
    status: status ?? this.status,
  );
  InvoiceRecord copyWithCompanion(InvoicesCompanion data) {
    return InvoiceRecord(
      id: data.id.present ? data.id.value : this.id,
      seriesPrefix: data.seriesPrefix.present
          ? data.seriesPrefix.value
          : this.seriesPrefix,
      sequentialNumber: data.sequentialNumber.present
          ? data.sequentialNumber.value
          : this.sequentialNumber,
      invoiceType: data.invoiceType.present
          ? data.invoiceType.value
          : this.invoiceType,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
      totalTax: data.totalTax.present ? data.totalTax.value : this.totalTax,
      issuedAt: data.issuedAt.present ? data.issuedAt.value : this.issuedAt,
      generatedAt: data.generatedAt.present
          ? data.generatedAt.value
          : this.generatedAt,
      rectifiedInvoiceId: data.rectifiedInvoiceId.present
          ? data.rectifiedInvoiceId.value
          : this.rectifiedInvoiceId,
      correctionMethod: data.correctionMethod.present
          ? data.correctionMethod.value
          : this.correctionMethod,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceRecord(')
          ..write('id: $id, ')
          ..write('seriesPrefix: $seriesPrefix, ')
          ..write('sequentialNumber: $sequentialNumber, ')
          ..write('invoiceType: $invoiceType, ')
          ..write('clientId: $clientId, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('totalTax: $totalTax, ')
          ..write('issuedAt: $issuedAt, ')
          ..write('generatedAt: $generatedAt, ')
          ..write('rectifiedInvoiceId: $rectifiedInvoiceId, ')
          ..write('correctionMethod: $correctionMethod, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    seriesPrefix,
    sequentialNumber,
    invoiceType,
    clientId,
    totalAmount,
    totalTax,
    issuedAt,
    generatedAt,
    rectifiedInvoiceId,
    correctionMethod,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvoiceRecord &&
          other.id == this.id &&
          other.seriesPrefix == this.seriesPrefix &&
          other.sequentialNumber == this.sequentialNumber &&
          other.invoiceType == this.invoiceType &&
          other.clientId == this.clientId &&
          other.totalAmount == this.totalAmount &&
          other.totalTax == this.totalTax &&
          other.issuedAt == this.issuedAt &&
          other.generatedAt == this.generatedAt &&
          other.rectifiedInvoiceId == this.rectifiedInvoiceId &&
          other.correctionMethod == this.correctionMethod &&
          other.status == this.status);
}

class InvoicesCompanion extends UpdateCompanion<InvoiceRecord> {
  final Value<String> id;
  final Value<String> seriesPrefix;
  final Value<int> sequentialNumber;
  final Value<String> invoiceType;
  final Value<String?> clientId;
  final Value<double> totalAmount;
  final Value<double> totalTax;
  final Value<DateTime> issuedAt;
  final Value<DateTime> generatedAt;
  final Value<String?> rectifiedInvoiceId;
  final Value<String?> correctionMethod;
  final Value<String> status;
  final Value<int> rowid;
  const InvoicesCompanion({
    this.id = const Value.absent(),
    this.seriesPrefix = const Value.absent(),
    this.sequentialNumber = const Value.absent(),
    this.invoiceType = const Value.absent(),
    this.clientId = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.totalTax = const Value.absent(),
    this.issuedAt = const Value.absent(),
    this.generatedAt = const Value.absent(),
    this.rectifiedInvoiceId = const Value.absent(),
    this.correctionMethod = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvoicesCompanion.insert({
    required String id,
    required String seriesPrefix,
    required int sequentialNumber,
    required String invoiceType,
    this.clientId = const Value.absent(),
    required double totalAmount,
    required double totalTax,
    required DateTime issuedAt,
    required DateTime generatedAt,
    this.rectifiedInvoiceId = const Value.absent(),
    this.correctionMethod = const Value.absent(),
    required String status,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       seriesPrefix = Value(seriesPrefix),
       sequentialNumber = Value(sequentialNumber),
       invoiceType = Value(invoiceType),
       totalAmount = Value(totalAmount),
       totalTax = Value(totalTax),
       issuedAt = Value(issuedAt),
       generatedAt = Value(generatedAt),
       status = Value(status);
  static Insertable<InvoiceRecord> custom({
    Expression<String>? id,
    Expression<String>? seriesPrefix,
    Expression<int>? sequentialNumber,
    Expression<String>? invoiceType,
    Expression<String>? clientId,
    Expression<double>? totalAmount,
    Expression<double>? totalTax,
    Expression<DateTime>? issuedAt,
    Expression<DateTime>? generatedAt,
    Expression<String>? rectifiedInvoiceId,
    Expression<String>? correctionMethod,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (seriesPrefix != null) 'series_prefix': seriesPrefix,
      if (sequentialNumber != null) 'sequential_number': sequentialNumber,
      if (invoiceType != null) 'invoice_type': invoiceType,
      if (clientId != null) 'client_id': clientId,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (totalTax != null) 'total_tax': totalTax,
      if (issuedAt != null) 'issued_at': issuedAt,
      if (generatedAt != null) 'generated_at': generatedAt,
      if (rectifiedInvoiceId != null)
        'rectified_invoice_id': rectifiedInvoiceId,
      if (correctionMethod != null) 'correction_method': correctionMethod,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvoicesCompanion copyWith({
    Value<String>? id,
    Value<String>? seriesPrefix,
    Value<int>? sequentialNumber,
    Value<String>? invoiceType,
    Value<String?>? clientId,
    Value<double>? totalAmount,
    Value<double>? totalTax,
    Value<DateTime>? issuedAt,
    Value<DateTime>? generatedAt,
    Value<String?>? rectifiedInvoiceId,
    Value<String?>? correctionMethod,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return InvoicesCompanion(
      id: id ?? this.id,
      seriesPrefix: seriesPrefix ?? this.seriesPrefix,
      sequentialNumber: sequentialNumber ?? this.sequentialNumber,
      invoiceType: invoiceType ?? this.invoiceType,
      clientId: clientId ?? this.clientId,
      totalAmount: totalAmount ?? this.totalAmount,
      totalTax: totalTax ?? this.totalTax,
      issuedAt: issuedAt ?? this.issuedAt,
      generatedAt: generatedAt ?? this.generatedAt,
      rectifiedInvoiceId: rectifiedInvoiceId ?? this.rectifiedInvoiceId,
      correctionMethod: correctionMethod ?? this.correctionMethod,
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
    if (seriesPrefix.present) {
      map['series_prefix'] = Variable<String>(seriesPrefix.value);
    }
    if (sequentialNumber.present) {
      map['sequential_number'] = Variable<int>(sequentialNumber.value);
    }
    if (invoiceType.present) {
      map['invoice_type'] = Variable<String>(invoiceType.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    if (totalTax.present) {
      map['total_tax'] = Variable<double>(totalTax.value);
    }
    if (issuedAt.present) {
      map['issued_at'] = Variable<DateTime>(issuedAt.value);
    }
    if (generatedAt.present) {
      map['generated_at'] = Variable<DateTime>(generatedAt.value);
    }
    if (rectifiedInvoiceId.present) {
      map['rectified_invoice_id'] = Variable<String>(rectifiedInvoiceId.value);
    }
    if (correctionMethod.present) {
      map['correction_method'] = Variable<String>(correctionMethod.value);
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
    return (StringBuffer('InvoicesCompanion(')
          ..write('id: $id, ')
          ..write('seriesPrefix: $seriesPrefix, ')
          ..write('sequentialNumber: $sequentialNumber, ')
          ..write('invoiceType: $invoiceType, ')
          ..write('clientId: $clientId, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('totalTax: $totalTax, ')
          ..write('issuedAt: $issuedAt, ')
          ..write('generatedAt: $generatedAt, ')
          ..write('rectifiedInvoiceId: $rectifiedInvoiceId, ')
          ..write('correctionMethod: $correctionMethod, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvoiceLineItemsTable extends InvoiceLineItems
    with TableInfo<$InvoiceLineItemsTable, LineItemRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoiceLineItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _invoiceIdMeta = const VerificationMeta(
    'invoiceId',
  );
  @override
  late final GeneratedColumn<String> invoiceId = GeneratedColumn<String>(
    'invoice_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES invoices (id)',
    ),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitPriceMeta = const VerificationMeta(
    'unitPrice',
  );
  @override
  late final GeneratedColumn<double> unitPrice = GeneratedColumn<double>(
    'unit_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ivaTypeMeta = const VerificationMeta(
    'ivaType',
  );
  @override
  late final GeneratedColumn<String> ivaType = GeneratedColumn<String>(
    'iva_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    invoiceId,
    description,
    quantity,
    unitPrice,
    ivaType,
    productId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoice_line_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<LineItemRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('invoice_id')) {
      context.handle(
        _invoiceIdMeta,
        invoiceId.isAcceptableOrUnknown(data['invoice_id']!, _invoiceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_invoiceIdMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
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
    if (data.containsKey('iva_type')) {
      context.handle(
        _ivaTypeMeta,
        ivaType.isAcceptableOrUnknown(data['iva_type']!, _ivaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_ivaTypeMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LineItemRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LineItemRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      invoiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      unitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_price'],
      )!,
      ivaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iva_type'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
    );
  }

  @override
  $InvoiceLineItemsTable createAlias(String alias) {
    return $InvoiceLineItemsTable(attachedDatabase, alias);
  }
}

class LineItemRecord extends DataClass implements Insertable<LineItemRecord> {
  final int id;
  final String invoiceId;
  final String description;
  final int quantity;
  final double unitPrice;
  final String ivaType;
  final String? productId;
  const LineItemRecord({
    required this.id,
    required this.invoiceId,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.ivaType,
    this.productId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['invoice_id'] = Variable<String>(invoiceId);
    map['description'] = Variable<String>(description);
    map['quantity'] = Variable<int>(quantity);
    map['unit_price'] = Variable<double>(unitPrice);
    map['iva_type'] = Variable<String>(ivaType);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    return map;
  }

  InvoiceLineItemsCompanion toCompanion(bool nullToAbsent) {
    return InvoiceLineItemsCompanion(
      id: Value(id),
      invoiceId: Value(invoiceId),
      description: Value(description),
      quantity: Value(quantity),
      unitPrice: Value(unitPrice),
      ivaType: Value(ivaType),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
    );
  }

  factory LineItemRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LineItemRecord(
      id: serializer.fromJson<int>(json['id']),
      invoiceId: serializer.fromJson<String>(json['invoiceId']),
      description: serializer.fromJson<String>(json['description']),
      quantity: serializer.fromJson<int>(json['quantity']),
      unitPrice: serializer.fromJson<double>(json['unitPrice']),
      ivaType: serializer.fromJson<String>(json['ivaType']),
      productId: serializer.fromJson<String?>(json['productId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'invoiceId': serializer.toJson<String>(invoiceId),
      'description': serializer.toJson<String>(description),
      'quantity': serializer.toJson<int>(quantity),
      'unitPrice': serializer.toJson<double>(unitPrice),
      'ivaType': serializer.toJson<String>(ivaType),
      'productId': serializer.toJson<String?>(productId),
    };
  }

  LineItemRecord copyWith({
    int? id,
    String? invoiceId,
    String? description,
    int? quantity,
    double? unitPrice,
    String? ivaType,
    Value<String?> productId = const Value.absent(),
  }) => LineItemRecord(
    id: id ?? this.id,
    invoiceId: invoiceId ?? this.invoiceId,
    description: description ?? this.description,
    quantity: quantity ?? this.quantity,
    unitPrice: unitPrice ?? this.unitPrice,
    ivaType: ivaType ?? this.ivaType,
    productId: productId.present ? productId.value : this.productId,
  );
  LineItemRecord copyWithCompanion(InvoiceLineItemsCompanion data) {
    return LineItemRecord(
      id: data.id.present ? data.id.value : this.id,
      invoiceId: data.invoiceId.present ? data.invoiceId.value : this.invoiceId,
      description: data.description.present
          ? data.description.value
          : this.description,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      ivaType: data.ivaType.present ? data.ivaType.value : this.ivaType,
      productId: data.productId.present ? data.productId.value : this.productId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LineItemRecord(')
          ..write('id: $id, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('description: $description, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('ivaType: $ivaType, ')
          ..write('productId: $productId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    invoiceId,
    description,
    quantity,
    unitPrice,
    ivaType,
    productId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LineItemRecord &&
          other.id == this.id &&
          other.invoiceId == this.invoiceId &&
          other.description == this.description &&
          other.quantity == this.quantity &&
          other.unitPrice == this.unitPrice &&
          other.ivaType == this.ivaType &&
          other.productId == this.productId);
}

class InvoiceLineItemsCompanion extends UpdateCompanion<LineItemRecord> {
  final Value<int> id;
  final Value<String> invoiceId;
  final Value<String> description;
  final Value<int> quantity;
  final Value<double> unitPrice;
  final Value<String> ivaType;
  final Value<String?> productId;
  const InvoiceLineItemsCompanion({
    this.id = const Value.absent(),
    this.invoiceId = const Value.absent(),
    this.description = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.ivaType = const Value.absent(),
    this.productId = const Value.absent(),
  });
  InvoiceLineItemsCompanion.insert({
    this.id = const Value.absent(),
    required String invoiceId,
    required String description,
    required int quantity,
    required double unitPrice,
    required String ivaType,
    this.productId = const Value.absent(),
  }) : invoiceId = Value(invoiceId),
       description = Value(description),
       quantity = Value(quantity),
       unitPrice = Value(unitPrice),
       ivaType = Value(ivaType);
  static Insertable<LineItemRecord> custom({
    Expression<int>? id,
    Expression<String>? invoiceId,
    Expression<String>? description,
    Expression<int>? quantity,
    Expression<double>? unitPrice,
    Expression<String>? ivaType,
    Expression<String>? productId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (invoiceId != null) 'invoice_id': invoiceId,
      if (description != null) 'description': description,
      if (quantity != null) 'quantity': quantity,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (ivaType != null) 'iva_type': ivaType,
      if (productId != null) 'product_id': productId,
    });
  }

  InvoiceLineItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? invoiceId,
    Value<String>? description,
    Value<int>? quantity,
    Value<double>? unitPrice,
    Value<String>? ivaType,
    Value<String?>? productId,
  }) {
    return InvoiceLineItemsCompanion(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      ivaType: ivaType ?? this.ivaType,
      productId: productId ?? this.productId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (invoiceId.present) {
      map['invoice_id'] = Variable<String>(invoiceId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<double>(unitPrice.value);
    }
    if (ivaType.present) {
      map['iva_type'] = Variable<String>(ivaType.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceLineItemsCompanion(')
          ..write('id: $id, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('description: $description, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('ivaType: $ivaType, ')
          ..write('productId: $productId')
          ..write(')'))
        .toString();
  }
}

class $InvoiceTaxBreakdownsTable extends InvoiceTaxBreakdowns
    with TableInfo<$InvoiceTaxBreakdownsTable, TaxBreakdownRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoiceTaxBreakdownsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _invoiceIdMeta = const VerificationMeta(
    'invoiceId',
  );
  @override
  late final GeneratedColumn<String> invoiceId = GeneratedColumn<String>(
    'invoice_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES invoices (id)',
    ),
  );
  static const VerificationMeta _ivaTypeMeta = const VerificationMeta(
    'ivaType',
  );
  @override
  late final GeneratedColumn<String> ivaType = GeneratedColumn<String>(
    'iva_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoImpositivoMeta = const VerificationMeta(
    'tipoImpositivo',
  );
  @override
  late final GeneratedColumn<double> tipoImpositivo = GeneratedColumn<double>(
    'tipo_impositivo',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseImponibleMeta = const VerificationMeta(
    'baseImponible',
  );
  @override
  late final GeneratedColumn<double> baseImponible = GeneratedColumn<double>(
    'base_imponible',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cuotaIvaMeta = const VerificationMeta(
    'cuotaIva',
  );
  @override
  late final GeneratedColumn<double> cuotaIva = GeneratedColumn<double>(
    'cuota_iva',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    invoiceId,
    ivaType,
    tipoImpositivo,
    baseImponible,
    cuotaIva,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoice_tax_breakdowns';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaxBreakdownRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('invoice_id')) {
      context.handle(
        _invoiceIdMeta,
        invoiceId.isAcceptableOrUnknown(data['invoice_id']!, _invoiceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_invoiceIdMeta);
    }
    if (data.containsKey('iva_type')) {
      context.handle(
        _ivaTypeMeta,
        ivaType.isAcceptableOrUnknown(data['iva_type']!, _ivaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_ivaTypeMeta);
    }
    if (data.containsKey('tipo_impositivo')) {
      context.handle(
        _tipoImpositivoMeta,
        tipoImpositivo.isAcceptableOrUnknown(
          data['tipo_impositivo']!,
          _tipoImpositivoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tipoImpositivoMeta);
    }
    if (data.containsKey('base_imponible')) {
      context.handle(
        _baseImponibleMeta,
        baseImponible.isAcceptableOrUnknown(
          data['base_imponible']!,
          _baseImponibleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_baseImponibleMeta);
    }
    if (data.containsKey('cuota_iva')) {
      context.handle(
        _cuotaIvaMeta,
        cuotaIva.isAcceptableOrUnknown(data['cuota_iva']!, _cuotaIvaMeta),
      );
    } else if (isInserting) {
      context.missing(_cuotaIvaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaxBreakdownRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxBreakdownRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      invoiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_id'],
      )!,
      ivaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iva_type'],
      )!,
      tipoImpositivo: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tipo_impositivo'],
      )!,
      baseImponible: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}base_imponible'],
      )!,
      cuotaIva: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cuota_iva'],
      )!,
    );
  }

  @override
  $InvoiceTaxBreakdownsTable createAlias(String alias) {
    return $InvoiceTaxBreakdownsTable(attachedDatabase, alias);
  }
}

class TaxBreakdownRecord extends DataClass
    implements Insertable<TaxBreakdownRecord> {
  final int id;
  final String invoiceId;
  final String ivaType;
  final double tipoImpositivo;
  final double baseImponible;
  final double cuotaIva;
  const TaxBreakdownRecord({
    required this.id,
    required this.invoiceId,
    required this.ivaType,
    required this.tipoImpositivo,
    required this.baseImponible,
    required this.cuotaIva,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['invoice_id'] = Variable<String>(invoiceId);
    map['iva_type'] = Variable<String>(ivaType);
    map['tipo_impositivo'] = Variable<double>(tipoImpositivo);
    map['base_imponible'] = Variable<double>(baseImponible);
    map['cuota_iva'] = Variable<double>(cuotaIva);
    return map;
  }

  InvoiceTaxBreakdownsCompanion toCompanion(bool nullToAbsent) {
    return InvoiceTaxBreakdownsCompanion(
      id: Value(id),
      invoiceId: Value(invoiceId),
      ivaType: Value(ivaType),
      tipoImpositivo: Value(tipoImpositivo),
      baseImponible: Value(baseImponible),
      cuotaIva: Value(cuotaIva),
    );
  }

  factory TaxBreakdownRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxBreakdownRecord(
      id: serializer.fromJson<int>(json['id']),
      invoiceId: serializer.fromJson<String>(json['invoiceId']),
      ivaType: serializer.fromJson<String>(json['ivaType']),
      tipoImpositivo: serializer.fromJson<double>(json['tipoImpositivo']),
      baseImponible: serializer.fromJson<double>(json['baseImponible']),
      cuotaIva: serializer.fromJson<double>(json['cuotaIva']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'invoiceId': serializer.toJson<String>(invoiceId),
      'ivaType': serializer.toJson<String>(ivaType),
      'tipoImpositivo': serializer.toJson<double>(tipoImpositivo),
      'baseImponible': serializer.toJson<double>(baseImponible),
      'cuotaIva': serializer.toJson<double>(cuotaIva),
    };
  }

  TaxBreakdownRecord copyWith({
    int? id,
    String? invoiceId,
    String? ivaType,
    double? tipoImpositivo,
    double? baseImponible,
    double? cuotaIva,
  }) => TaxBreakdownRecord(
    id: id ?? this.id,
    invoiceId: invoiceId ?? this.invoiceId,
    ivaType: ivaType ?? this.ivaType,
    tipoImpositivo: tipoImpositivo ?? this.tipoImpositivo,
    baseImponible: baseImponible ?? this.baseImponible,
    cuotaIva: cuotaIva ?? this.cuotaIva,
  );
  TaxBreakdownRecord copyWithCompanion(InvoiceTaxBreakdownsCompanion data) {
    return TaxBreakdownRecord(
      id: data.id.present ? data.id.value : this.id,
      invoiceId: data.invoiceId.present ? data.invoiceId.value : this.invoiceId,
      ivaType: data.ivaType.present ? data.ivaType.value : this.ivaType,
      tipoImpositivo: data.tipoImpositivo.present
          ? data.tipoImpositivo.value
          : this.tipoImpositivo,
      baseImponible: data.baseImponible.present
          ? data.baseImponible.value
          : this.baseImponible,
      cuotaIva: data.cuotaIva.present ? data.cuotaIva.value : this.cuotaIva,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaxBreakdownRecord(')
          ..write('id: $id, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('ivaType: $ivaType, ')
          ..write('tipoImpositivo: $tipoImpositivo, ')
          ..write('baseImponible: $baseImponible, ')
          ..write('cuotaIva: $cuotaIva')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    invoiceId,
    ivaType,
    tipoImpositivo,
    baseImponible,
    cuotaIva,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaxBreakdownRecord &&
          other.id == this.id &&
          other.invoiceId == this.invoiceId &&
          other.ivaType == this.ivaType &&
          other.tipoImpositivo == this.tipoImpositivo &&
          other.baseImponible == this.baseImponible &&
          other.cuotaIva == this.cuotaIva);
}

class InvoiceTaxBreakdownsCompanion
    extends UpdateCompanion<TaxBreakdownRecord> {
  final Value<int> id;
  final Value<String> invoiceId;
  final Value<String> ivaType;
  final Value<double> tipoImpositivo;
  final Value<double> baseImponible;
  final Value<double> cuotaIva;
  const InvoiceTaxBreakdownsCompanion({
    this.id = const Value.absent(),
    this.invoiceId = const Value.absent(),
    this.ivaType = const Value.absent(),
    this.tipoImpositivo = const Value.absent(),
    this.baseImponible = const Value.absent(),
    this.cuotaIva = const Value.absent(),
  });
  InvoiceTaxBreakdownsCompanion.insert({
    this.id = const Value.absent(),
    required String invoiceId,
    required String ivaType,
    required double tipoImpositivo,
    required double baseImponible,
    required double cuotaIva,
  }) : invoiceId = Value(invoiceId),
       ivaType = Value(ivaType),
       tipoImpositivo = Value(tipoImpositivo),
       baseImponible = Value(baseImponible),
       cuotaIva = Value(cuotaIva);
  static Insertable<TaxBreakdownRecord> custom({
    Expression<int>? id,
    Expression<String>? invoiceId,
    Expression<String>? ivaType,
    Expression<double>? tipoImpositivo,
    Expression<double>? baseImponible,
    Expression<double>? cuotaIva,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (invoiceId != null) 'invoice_id': invoiceId,
      if (ivaType != null) 'iva_type': ivaType,
      if (tipoImpositivo != null) 'tipo_impositivo': tipoImpositivo,
      if (baseImponible != null) 'base_imponible': baseImponible,
      if (cuotaIva != null) 'cuota_iva': cuotaIva,
    });
  }

  InvoiceTaxBreakdownsCompanion copyWith({
    Value<int>? id,
    Value<String>? invoiceId,
    Value<String>? ivaType,
    Value<double>? tipoImpositivo,
    Value<double>? baseImponible,
    Value<double>? cuotaIva,
  }) {
    return InvoiceTaxBreakdownsCompanion(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      ivaType: ivaType ?? this.ivaType,
      tipoImpositivo: tipoImpositivo ?? this.tipoImpositivo,
      baseImponible: baseImponible ?? this.baseImponible,
      cuotaIva: cuotaIva ?? this.cuotaIva,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (invoiceId.present) {
      map['invoice_id'] = Variable<String>(invoiceId.value);
    }
    if (ivaType.present) {
      map['iva_type'] = Variable<String>(ivaType.value);
    }
    if (tipoImpositivo.present) {
      map['tipo_impositivo'] = Variable<double>(tipoImpositivo.value);
    }
    if (baseImponible.present) {
      map['base_imponible'] = Variable<double>(baseImponible.value);
    }
    if (cuotaIva.present) {
      map['cuota_iva'] = Variable<double>(cuotaIva.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceTaxBreakdownsCompanion(')
          ..write('id: $id, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('ivaType: $ivaType, ')
          ..write('tipoImpositivo: $tipoImpositivo, ')
          ..write('baseImponible: $baseImponible, ')
          ..write('cuotaIva: $cuotaIva')
          ..write(')'))
        .toString();
  }
}

class $InvoiceCountersTable extends InvoiceCounters
    with TableInfo<$InvoiceCountersTable, InvoiceCounterRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoiceCountersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seriesPrefixMeta = const VerificationMeta(
    'seriesPrefix',
  );
  @override
  late final GeneratedColumn<String> seriesPrefix = GeneratedColumn<String>(
    'series_prefix',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNumberMeta = const VerificationMeta(
    'lastNumber',
  );
  @override
  late final GeneratedColumn<int> lastNumber = GeneratedColumn<int>(
    'last_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [seriesPrefix, lastNumber];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoice_counters';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvoiceCounterRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('series_prefix')) {
      context.handle(
        _seriesPrefixMeta,
        seriesPrefix.isAcceptableOrUnknown(
          data['series_prefix']!,
          _seriesPrefixMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seriesPrefixMeta);
    }
    if (data.containsKey('last_number')) {
      context.handle(
        _lastNumberMeta,
        lastNumber.isAcceptableOrUnknown(data['last_number']!, _lastNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_lastNumberMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seriesPrefix};
  @override
  InvoiceCounterRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvoiceCounterRecord(
      seriesPrefix: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_prefix'],
      )!,
      lastNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_number'],
      )!,
    );
  }

  @override
  $InvoiceCountersTable createAlias(String alias) {
    return $InvoiceCountersTable(attachedDatabase, alias);
  }
}

class InvoiceCounterRecord extends DataClass
    implements Insertable<InvoiceCounterRecord> {
  final String seriesPrefix;
  final int lastNumber;
  const InvoiceCounterRecord({
    required this.seriesPrefix,
    required this.lastNumber,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['series_prefix'] = Variable<String>(seriesPrefix);
    map['last_number'] = Variable<int>(lastNumber);
    return map;
  }

  InvoiceCountersCompanion toCompanion(bool nullToAbsent) {
    return InvoiceCountersCompanion(
      seriesPrefix: Value(seriesPrefix),
      lastNumber: Value(lastNumber),
    );
  }

  factory InvoiceCounterRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvoiceCounterRecord(
      seriesPrefix: serializer.fromJson<String>(json['seriesPrefix']),
      lastNumber: serializer.fromJson<int>(json['lastNumber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seriesPrefix': serializer.toJson<String>(seriesPrefix),
      'lastNumber': serializer.toJson<int>(lastNumber),
    };
  }

  InvoiceCounterRecord copyWith({String? seriesPrefix, int? lastNumber}) =>
      InvoiceCounterRecord(
        seriesPrefix: seriesPrefix ?? this.seriesPrefix,
        lastNumber: lastNumber ?? this.lastNumber,
      );
  InvoiceCounterRecord copyWithCompanion(InvoiceCountersCompanion data) {
    return InvoiceCounterRecord(
      seriesPrefix: data.seriesPrefix.present
          ? data.seriesPrefix.value
          : this.seriesPrefix,
      lastNumber: data.lastNumber.present
          ? data.lastNumber.value
          : this.lastNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceCounterRecord(')
          ..write('seriesPrefix: $seriesPrefix, ')
          ..write('lastNumber: $lastNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seriesPrefix, lastNumber);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvoiceCounterRecord &&
          other.seriesPrefix == this.seriesPrefix &&
          other.lastNumber == this.lastNumber);
}

class InvoiceCountersCompanion extends UpdateCompanion<InvoiceCounterRecord> {
  final Value<String> seriesPrefix;
  final Value<int> lastNumber;
  final Value<int> rowid;
  const InvoiceCountersCompanion({
    this.seriesPrefix = const Value.absent(),
    this.lastNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvoiceCountersCompanion.insert({
    required String seriesPrefix,
    required int lastNumber,
    this.rowid = const Value.absent(),
  }) : seriesPrefix = Value(seriesPrefix),
       lastNumber = Value(lastNumber);
  static Insertable<InvoiceCounterRecord> custom({
    Expression<String>? seriesPrefix,
    Expression<int>? lastNumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (seriesPrefix != null) 'series_prefix': seriesPrefix,
      if (lastNumber != null) 'last_number': lastNumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvoiceCountersCompanion copyWith({
    Value<String>? seriesPrefix,
    Value<int>? lastNumber,
    Value<int>? rowid,
  }) {
    return InvoiceCountersCompanion(
      seriesPrefix: seriesPrefix ?? this.seriesPrefix,
      lastNumber: lastNumber ?? this.lastNumber,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seriesPrefix.present) {
      map['series_prefix'] = Variable<String>(seriesPrefix.value);
    }
    if (lastNumber.present) {
      map['last_number'] = Variable<int>(lastNumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceCountersCompanion(')
          ..write('seriesPrefix: $seriesPrefix, ')
          ..write('lastNumber: $lastNumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvoiceHashesTable extends InvoiceHashes
    with TableInfo<$InvoiceHashesTable, InvoiceHashRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoiceHashesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _invoiceIdMeta = const VerificationMeta(
    'invoiceId',
  );
  @override
  late final GeneratedColumn<String> invoiceId = GeneratedColumn<String>(
    'invoice_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES invoices (id)',
    ),
  );
  static const VerificationMeta _seriesPrefixMeta = const VerificationMeta(
    'seriesPrefix',
  );
  @override
  late final GeneratedColumn<String> seriesPrefix = GeneratedColumn<String>(
    'series_prefix',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequenceNumberMeta = const VerificationMeta(
    'sequenceNumber',
  );
  @override
  late final GeneratedColumn<int> sequenceNumber = GeneratedColumn<int>(
    'sequence_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _generatedAtIsoMeta = const VerificationMeta(
    'generatedAtIso',
  );
  @override
  late final GeneratedColumn<String> generatedAtIso = GeneratedColumn<String>(
    'generated_at_iso',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousHashMeta = const VerificationMeta(
    'previousHash',
  );
  @override
  late final GeneratedColumn<String> previousHash = GeneratedColumn<String>(
    'previous_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentHashMeta = const VerificationMeta(
    'currentHash',
  );
  @override
  late final GeneratedColumn<String> currentHash = GeneratedColumn<String>(
    'current_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _computedAtMeta = const VerificationMeta(
    'computedAt',
  );
  @override
  late final GeneratedColumn<DateTime> computedAt = GeneratedColumn<DateTime>(
    'computed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordTypeMeta = const VerificationMeta(
    'recordType',
  );
  @override
  late final GeneratedColumn<String> recordType = GeneratedColumn<String>(
    'record_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('alta'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    invoiceId,
    seriesPrefix,
    sequenceNumber,
    nif,
    generatedAtIso,
    previousHash,
    currentHash,
    computedAt,
    recordType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoice_hashes';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvoiceHashRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('invoice_id')) {
      context.handle(
        _invoiceIdMeta,
        invoiceId.isAcceptableOrUnknown(data['invoice_id']!, _invoiceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_invoiceIdMeta);
    }
    if (data.containsKey('series_prefix')) {
      context.handle(
        _seriesPrefixMeta,
        seriesPrefix.isAcceptableOrUnknown(
          data['series_prefix']!,
          _seriesPrefixMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seriesPrefixMeta);
    }
    if (data.containsKey('sequence_number')) {
      context.handle(
        _sequenceNumberMeta,
        sequenceNumber.isAcceptableOrUnknown(
          data['sequence_number']!,
          _sequenceNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sequenceNumberMeta);
    }
    if (data.containsKey('nif')) {
      context.handle(
        _nifMeta,
        nif.isAcceptableOrUnknown(data['nif']!, _nifMeta),
      );
    } else if (isInserting) {
      context.missing(_nifMeta);
    }
    if (data.containsKey('generated_at_iso')) {
      context.handle(
        _generatedAtIsoMeta,
        generatedAtIso.isAcceptableOrUnknown(
          data['generated_at_iso']!,
          _generatedAtIsoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_generatedAtIsoMeta);
    }
    if (data.containsKey('previous_hash')) {
      context.handle(
        _previousHashMeta,
        previousHash.isAcceptableOrUnknown(
          data['previous_hash']!,
          _previousHashMeta,
        ),
      );
    }
    if (data.containsKey('current_hash')) {
      context.handle(
        _currentHashMeta,
        currentHash.isAcceptableOrUnknown(
          data['current_hash']!,
          _currentHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentHashMeta);
    }
    if (data.containsKey('computed_at')) {
      context.handle(
        _computedAtMeta,
        computedAt.isAcceptableOrUnknown(data['computed_at']!, _computedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_computedAtMeta);
    }
    if (data.containsKey('record_type')) {
      context.handle(
        _recordTypeMeta,
        recordType.isAcceptableOrUnknown(data['record_type']!, _recordTypeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seriesPrefix, sequenceNumber};
  @override
  InvoiceHashRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvoiceHashRecord(
      invoiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_id'],
      )!,
      seriesPrefix: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_prefix'],
      )!,
      sequenceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence_number'],
      )!,
      nif: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nif'],
      )!,
      generatedAtIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}generated_at_iso'],
      )!,
      previousHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_hash'],
      ),
      currentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_hash'],
      )!,
      computedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}computed_at'],
      )!,
      recordType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_type'],
      )!,
    );
  }

  @override
  $InvoiceHashesTable createAlias(String alias) {
    return $InvoiceHashesTable(attachedDatabase, alias);
  }
}

class InvoiceHashRecord extends DataClass
    implements Insertable<InvoiceHashRecord> {
  final String invoiceId;
  final String seriesPrefix;
  final int sequenceNumber;
  final String nif;
  final String generatedAtIso;
  final String? previousHash;
  final String currentHash;
  final DateTime computedAt;
  final String recordType;
  const InvoiceHashRecord({
    required this.invoiceId,
    required this.seriesPrefix,
    required this.sequenceNumber,
    required this.nif,
    required this.generatedAtIso,
    this.previousHash,
    required this.currentHash,
    required this.computedAt,
    required this.recordType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['invoice_id'] = Variable<String>(invoiceId);
    map['series_prefix'] = Variable<String>(seriesPrefix);
    map['sequence_number'] = Variable<int>(sequenceNumber);
    map['nif'] = Variable<String>(nif);
    map['generated_at_iso'] = Variable<String>(generatedAtIso);
    if (!nullToAbsent || previousHash != null) {
      map['previous_hash'] = Variable<String>(previousHash);
    }
    map['current_hash'] = Variable<String>(currentHash);
    map['computed_at'] = Variable<DateTime>(computedAt);
    map['record_type'] = Variable<String>(recordType);
    return map;
  }

  InvoiceHashesCompanion toCompanion(bool nullToAbsent) {
    return InvoiceHashesCompanion(
      invoiceId: Value(invoiceId),
      seriesPrefix: Value(seriesPrefix),
      sequenceNumber: Value(sequenceNumber),
      nif: Value(nif),
      generatedAtIso: Value(generatedAtIso),
      previousHash: previousHash == null && nullToAbsent
          ? const Value.absent()
          : Value(previousHash),
      currentHash: Value(currentHash),
      computedAt: Value(computedAt),
      recordType: Value(recordType),
    );
  }

  factory InvoiceHashRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvoiceHashRecord(
      invoiceId: serializer.fromJson<String>(json['invoiceId']),
      seriesPrefix: serializer.fromJson<String>(json['seriesPrefix']),
      sequenceNumber: serializer.fromJson<int>(json['sequenceNumber']),
      nif: serializer.fromJson<String>(json['nif']),
      generatedAtIso: serializer.fromJson<String>(json['generatedAtIso']),
      previousHash: serializer.fromJson<String?>(json['previousHash']),
      currentHash: serializer.fromJson<String>(json['currentHash']),
      computedAt: serializer.fromJson<DateTime>(json['computedAt']),
      recordType: serializer.fromJson<String>(json['recordType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'invoiceId': serializer.toJson<String>(invoiceId),
      'seriesPrefix': serializer.toJson<String>(seriesPrefix),
      'sequenceNumber': serializer.toJson<int>(sequenceNumber),
      'nif': serializer.toJson<String>(nif),
      'generatedAtIso': serializer.toJson<String>(generatedAtIso),
      'previousHash': serializer.toJson<String?>(previousHash),
      'currentHash': serializer.toJson<String>(currentHash),
      'computedAt': serializer.toJson<DateTime>(computedAt),
      'recordType': serializer.toJson<String>(recordType),
    };
  }

  InvoiceHashRecord copyWith({
    String? invoiceId,
    String? seriesPrefix,
    int? sequenceNumber,
    String? nif,
    String? generatedAtIso,
    Value<String?> previousHash = const Value.absent(),
    String? currentHash,
    DateTime? computedAt,
    String? recordType,
  }) => InvoiceHashRecord(
    invoiceId: invoiceId ?? this.invoiceId,
    seriesPrefix: seriesPrefix ?? this.seriesPrefix,
    sequenceNumber: sequenceNumber ?? this.sequenceNumber,
    nif: nif ?? this.nif,
    generatedAtIso: generatedAtIso ?? this.generatedAtIso,
    previousHash: previousHash.present ? previousHash.value : this.previousHash,
    currentHash: currentHash ?? this.currentHash,
    computedAt: computedAt ?? this.computedAt,
    recordType: recordType ?? this.recordType,
  );
  InvoiceHashRecord copyWithCompanion(InvoiceHashesCompanion data) {
    return InvoiceHashRecord(
      invoiceId: data.invoiceId.present ? data.invoiceId.value : this.invoiceId,
      seriesPrefix: data.seriesPrefix.present
          ? data.seriesPrefix.value
          : this.seriesPrefix,
      sequenceNumber: data.sequenceNumber.present
          ? data.sequenceNumber.value
          : this.sequenceNumber,
      nif: data.nif.present ? data.nif.value : this.nif,
      generatedAtIso: data.generatedAtIso.present
          ? data.generatedAtIso.value
          : this.generatedAtIso,
      previousHash: data.previousHash.present
          ? data.previousHash.value
          : this.previousHash,
      currentHash: data.currentHash.present
          ? data.currentHash.value
          : this.currentHash,
      computedAt: data.computedAt.present
          ? data.computedAt.value
          : this.computedAt,
      recordType: data.recordType.present
          ? data.recordType.value
          : this.recordType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceHashRecord(')
          ..write('invoiceId: $invoiceId, ')
          ..write('seriesPrefix: $seriesPrefix, ')
          ..write('sequenceNumber: $sequenceNumber, ')
          ..write('nif: $nif, ')
          ..write('generatedAtIso: $generatedAtIso, ')
          ..write('previousHash: $previousHash, ')
          ..write('currentHash: $currentHash, ')
          ..write('computedAt: $computedAt, ')
          ..write('recordType: $recordType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    invoiceId,
    seriesPrefix,
    sequenceNumber,
    nif,
    generatedAtIso,
    previousHash,
    currentHash,
    computedAt,
    recordType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvoiceHashRecord &&
          other.invoiceId == this.invoiceId &&
          other.seriesPrefix == this.seriesPrefix &&
          other.sequenceNumber == this.sequenceNumber &&
          other.nif == this.nif &&
          other.generatedAtIso == this.generatedAtIso &&
          other.previousHash == this.previousHash &&
          other.currentHash == this.currentHash &&
          other.computedAt == this.computedAt &&
          other.recordType == this.recordType);
}

class InvoiceHashesCompanion extends UpdateCompanion<InvoiceHashRecord> {
  final Value<String> invoiceId;
  final Value<String> seriesPrefix;
  final Value<int> sequenceNumber;
  final Value<String> nif;
  final Value<String> generatedAtIso;
  final Value<String?> previousHash;
  final Value<String> currentHash;
  final Value<DateTime> computedAt;
  final Value<String> recordType;
  final Value<int> rowid;
  const InvoiceHashesCompanion({
    this.invoiceId = const Value.absent(),
    this.seriesPrefix = const Value.absent(),
    this.sequenceNumber = const Value.absent(),
    this.nif = const Value.absent(),
    this.generatedAtIso = const Value.absent(),
    this.previousHash = const Value.absent(),
    this.currentHash = const Value.absent(),
    this.computedAt = const Value.absent(),
    this.recordType = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvoiceHashesCompanion.insert({
    required String invoiceId,
    required String seriesPrefix,
    required int sequenceNumber,
    required String nif,
    required String generatedAtIso,
    this.previousHash = const Value.absent(),
    required String currentHash,
    required DateTime computedAt,
    this.recordType = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : invoiceId = Value(invoiceId),
       seriesPrefix = Value(seriesPrefix),
       sequenceNumber = Value(sequenceNumber),
       nif = Value(nif),
       generatedAtIso = Value(generatedAtIso),
       currentHash = Value(currentHash),
       computedAt = Value(computedAt);
  static Insertable<InvoiceHashRecord> custom({
    Expression<String>? invoiceId,
    Expression<String>? seriesPrefix,
    Expression<int>? sequenceNumber,
    Expression<String>? nif,
    Expression<String>? generatedAtIso,
    Expression<String>? previousHash,
    Expression<String>? currentHash,
    Expression<DateTime>? computedAt,
    Expression<String>? recordType,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (invoiceId != null) 'invoice_id': invoiceId,
      if (seriesPrefix != null) 'series_prefix': seriesPrefix,
      if (sequenceNumber != null) 'sequence_number': sequenceNumber,
      if (nif != null) 'nif': nif,
      if (generatedAtIso != null) 'generated_at_iso': generatedAtIso,
      if (previousHash != null) 'previous_hash': previousHash,
      if (currentHash != null) 'current_hash': currentHash,
      if (computedAt != null) 'computed_at': computedAt,
      if (recordType != null) 'record_type': recordType,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvoiceHashesCompanion copyWith({
    Value<String>? invoiceId,
    Value<String>? seriesPrefix,
    Value<int>? sequenceNumber,
    Value<String>? nif,
    Value<String>? generatedAtIso,
    Value<String?>? previousHash,
    Value<String>? currentHash,
    Value<DateTime>? computedAt,
    Value<String>? recordType,
    Value<int>? rowid,
  }) {
    return InvoiceHashesCompanion(
      invoiceId: invoiceId ?? this.invoiceId,
      seriesPrefix: seriesPrefix ?? this.seriesPrefix,
      sequenceNumber: sequenceNumber ?? this.sequenceNumber,
      nif: nif ?? this.nif,
      generatedAtIso: generatedAtIso ?? this.generatedAtIso,
      previousHash: previousHash ?? this.previousHash,
      currentHash: currentHash ?? this.currentHash,
      computedAt: computedAt ?? this.computedAt,
      recordType: recordType ?? this.recordType,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (invoiceId.present) {
      map['invoice_id'] = Variable<String>(invoiceId.value);
    }
    if (seriesPrefix.present) {
      map['series_prefix'] = Variable<String>(seriesPrefix.value);
    }
    if (sequenceNumber.present) {
      map['sequence_number'] = Variable<int>(sequenceNumber.value);
    }
    if (nif.present) {
      map['nif'] = Variable<String>(nif.value);
    }
    if (generatedAtIso.present) {
      map['generated_at_iso'] = Variable<String>(generatedAtIso.value);
    }
    if (previousHash.present) {
      map['previous_hash'] = Variable<String>(previousHash.value);
    }
    if (currentHash.present) {
      map['current_hash'] = Variable<String>(currentHash.value);
    }
    if (computedAt.present) {
      map['computed_at'] = Variable<DateTime>(computedAt.value);
    }
    if (recordType.present) {
      map['record_type'] = Variable<String>(recordType.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceHashesCompanion(')
          ..write('invoiceId: $invoiceId, ')
          ..write('seriesPrefix: $seriesPrefix, ')
          ..write('sequenceNumber: $sequenceNumber, ')
          ..write('nif: $nif, ')
          ..write('generatedAtIso: $generatedAtIso, ')
          ..write('previousHash: $previousHash, ')
          ..write('currentHash: $currentHash, ')
          ..write('computedAt: $computedAt, ')
          ..write('recordType: $recordType, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvoicePaymentsTable extends InvoicePayments
    with TableInfo<$InvoicePaymentsTable, PaymentRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoicePaymentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _invoiceIdMeta = const VerificationMeta(
    'invoiceId',
  );
  @override
  late final GeneratedColumn<String> invoiceId = GeneratedColumn<String>(
    'invoice_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES invoices (id)',
    ),
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, invoiceId, method, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoice_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('invoice_id')) {
      context.handle(
        _invoiceIdMeta,
        invoiceId.isAcceptableOrUnknown(data['invoice_id']!, _invoiceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_invoiceIdMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      invoiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_id'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $InvoicePaymentsTable createAlias(String alias) {
    return $InvoicePaymentsTable(attachedDatabase, alias);
  }
}

class PaymentRecord extends DataClass implements Insertable<PaymentRecord> {
  final int id;
  final String invoiceId;
  final String method;
  final double amount;
  const PaymentRecord({
    required this.id,
    required this.invoiceId,
    required this.method,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['invoice_id'] = Variable<String>(invoiceId);
    map['method'] = Variable<String>(method);
    map['amount'] = Variable<double>(amount);
    return map;
  }

  InvoicePaymentsCompanion toCompanion(bool nullToAbsent) {
    return InvoicePaymentsCompanion(
      id: Value(id),
      invoiceId: Value(invoiceId),
      method: Value(method),
      amount: Value(amount),
    );
  }

  factory PaymentRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentRecord(
      id: serializer.fromJson<int>(json['id']),
      invoiceId: serializer.fromJson<String>(json['invoiceId']),
      method: serializer.fromJson<String>(json['method']),
      amount: serializer.fromJson<double>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'invoiceId': serializer.toJson<String>(invoiceId),
      'method': serializer.toJson<String>(method),
      'amount': serializer.toJson<double>(amount),
    };
  }

  PaymentRecord copyWith({
    int? id,
    String? invoiceId,
    String? method,
    double? amount,
  }) => PaymentRecord(
    id: id ?? this.id,
    invoiceId: invoiceId ?? this.invoiceId,
    method: method ?? this.method,
    amount: amount ?? this.amount,
  );
  PaymentRecord copyWithCompanion(InvoicePaymentsCompanion data) {
    return PaymentRecord(
      id: data.id.present ? data.id.value : this.id,
      invoiceId: data.invoiceId.present ? data.invoiceId.value : this.invoiceId,
      method: data.method.present ? data.method.value : this.method,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentRecord(')
          ..write('id: $id, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('method: $method, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, invoiceId, method, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentRecord &&
          other.id == this.id &&
          other.invoiceId == this.invoiceId &&
          other.method == this.method &&
          other.amount == this.amount);
}

class InvoicePaymentsCompanion extends UpdateCompanion<PaymentRecord> {
  final Value<int> id;
  final Value<String> invoiceId;
  final Value<String> method;
  final Value<double> amount;
  const InvoicePaymentsCompanion({
    this.id = const Value.absent(),
    this.invoiceId = const Value.absent(),
    this.method = const Value.absent(),
    this.amount = const Value.absent(),
  });
  InvoicePaymentsCompanion.insert({
    this.id = const Value.absent(),
    required String invoiceId,
    required String method,
    required double amount,
  }) : invoiceId = Value(invoiceId),
       method = Value(method),
       amount = Value(amount);
  static Insertable<PaymentRecord> custom({
    Expression<int>? id,
    Expression<String>? invoiceId,
    Expression<String>? method,
    Expression<double>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (invoiceId != null) 'invoice_id': invoiceId,
      if (method != null) 'method': method,
      if (amount != null) 'amount': amount,
    });
  }

  InvoicePaymentsCompanion copyWith({
    Value<int>? id,
    Value<String>? invoiceId,
    Value<String>? method,
    Value<double>? amount,
  }) {
    return InvoicePaymentsCompanion(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      method: method ?? this.method,
      amount: amount ?? this.amount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (invoiceId.present) {
      map['invoice_id'] = Variable<String>(invoiceId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoicePaymentsCompanion(')
          ..write('id: $id, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('method: $method, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }
}

abstract class _$InvoiceDatabase extends GeneratedDatabase {
  _$InvoiceDatabase(QueryExecutor e) : super(e);
  late final $InvoicesTable invoices = $InvoicesTable(this);
  late final $InvoiceLineItemsTable invoiceLineItems = $InvoiceLineItemsTable(
    this,
  );
  late final $InvoiceTaxBreakdownsTable invoiceTaxBreakdowns =
      $InvoiceTaxBreakdownsTable(this);
  late final $InvoiceCountersTable invoiceCounters = $InvoiceCountersTable(
    this,
  );
  late final $InvoiceHashesTable invoiceHashes = $InvoiceHashesTable(this);
  late final $InvoicePaymentsTable invoicePayments = $InvoicePaymentsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    invoices,
    invoiceLineItems,
    invoiceTaxBreakdowns,
    invoiceCounters,
    invoiceHashes,
    invoicePayments,
  ];
}
