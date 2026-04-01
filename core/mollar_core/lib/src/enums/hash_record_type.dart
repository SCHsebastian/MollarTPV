// core/mollar_core/lib/src/enums/hash_record_type.dart

/// Type of Verifactu hash chain record.
///
/// - [alta]: Registro de Alta — newly issued invoice.
/// - [anulacion]: Registro de Anulación — voided invoice.
enum HashRecordType {
  alta,
  anulacion;

  /// Converts from database string representation.
  ///
  /// Throws [ArgumentError] if [value] is not a known record type.
  static HashRecordType fromString(String value) => switch (value) {
        'alta' => HashRecordType.alta,
        'anulacion' => HashRecordType.anulacion,
        _ => throw ArgumentError('Unknown hash record type: "$value"'),
      };

  /// Database string representation.
  String toDbString() => name;
}
