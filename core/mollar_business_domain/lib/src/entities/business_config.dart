import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'business_config.freezed.dart';

@freezed
abstract class BusinessConfig with _$BusinessConfig {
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
}
