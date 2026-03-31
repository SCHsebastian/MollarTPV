import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'business_config.freezed.dart';

@freezed
abstract class BusinessConfig with _$BusinessConfig {
  const BusinessConfig._();

  const factory BusinessConfig({
    required SpanishTaxId nif,
    required String nombreRazon,
    String? nombreComercial,
    required String street,
    required String postalCode,
    required String city,
    required Province province,
    @Default('ES') String countryCode,
    required InvoiceSeries invoiceSeriesPrefix,
    required String installationNumber,
    required String softwareId,
    required String softwareVersion,
    @Default('Mollar TPV') String softwareName,
    String? networkId,
  }) = _BusinessConfig;

  // ── Domain Behavior ──

  /// Whether all required business identity fields are populated.
  ///
  /// Used by the onboarding guard to determine if the business has been
  /// fully configured before allowing invoice issuance.
  bool get isComplete =>
      nombreRazon.trim().isNotEmpty &&
      street.trim().isNotEmpty &&
      postalCode.trim().isNotEmpty &&
      city.trim().isNotEmpty &&
      installationNumber.trim().isNotEmpty;

  /// Formatted postal address for display and invoice printing.
  ///
  /// Example: "Calle Mayor 1, 46001 Valencia (Valencia/València)"
  String get fullAddress =>
      '$street, $postalCode $city (${province.name})';
}
