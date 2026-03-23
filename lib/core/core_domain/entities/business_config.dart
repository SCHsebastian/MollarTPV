import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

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
    required String province,
    @Default('ES') String countryCode,
    required String invoiceSeriesPrefix,
    required String installationNumber,
    required String softwareId,
    required String softwareVersion,
    @Default('Mollar TPV') String softwareName,
  }) = _BusinessConfig;
}
