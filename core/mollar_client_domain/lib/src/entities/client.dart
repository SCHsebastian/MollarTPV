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

    /// Nombre del cliente.
    required ClientName name,

    /// Correo electrónico del cliente.
    Email? email,

    /// Teléfono del cliente.
    PhoneNumber? phone,
    String? street,
    String? postalCode,
    String? city,
    Province? province,
  }) = _Client;

  const Client._();

  // ── Domain Behavior ──

  /// Whether this client has enough data to appear on a legal invoice.
  /// NIF is a required field, so a Client is always invoiceable.
  bool get canReceiveInvoice => true;

  /// Whether the client has a complete postal address.
  bool get hasCompleteAddress =>
      street != null &&
      postalCode != null &&
      city != null &&
      province != null;

  /// Whether the client has at least one contact method (email or phone).
  bool get hasContactInfo => email != null || phone != null;
}
