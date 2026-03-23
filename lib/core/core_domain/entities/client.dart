import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

part 'client.freezed.dart';

@freezed
abstract class Client with _$Client {
  const factory Client({
    required String id,
    required SpanishTaxId nif,
    required String name,
    String? street,
    String? postalCode,
    String? city,
    String? province,
  }) = _Client;
}
