import 'package:drift/drift.dart';
import 'package:mollar_core/mollar_core.dart';

class SpanishTaxIdConverter extends TypeConverter<SpanishTaxId, String> {
  const SpanishTaxIdConverter();

  @override
  SpanishTaxId fromSql(String fromDb) {
    return SpanishTaxId.parse(fromDb).getOrElse(
      (f) => throw StateError('Invalid tax ID in database: $fromDb'),
    );
  }

  @override
  String toSql(SpanishTaxId value) => value.value;
}
