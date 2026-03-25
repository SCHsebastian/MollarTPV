import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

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
    Province? province,
  }) = _Client;
}
