import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_client_domain/src/value_objects/client_name.dart';
import 'package:mollar_client_domain/src/value_objects/email.dart';
import 'package:mollar_client_domain/src/value_objects/phone_number.dart';
import 'package:mollar_core/mollar_core.dart';

part 'client.freezed.dart';

@freezed
abstract class Client with _$Client {
  const factory Client({
    required String id,
    required SpanishTaxId nif,
    required ClientName name,
    Email? email,
    PhoneNumber? phone,
    String? street,
    String? postalCode,
    String? city,
    Province? province,
  }) = _Client;
}
