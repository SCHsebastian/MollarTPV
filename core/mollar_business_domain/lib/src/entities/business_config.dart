import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'business_config.freezed.dart';

/// Configuración del negocio — singleton aggregate root containing the
/// business identity, address, and invoice series configuration.
///
/// Required for Veri*factu compliance: the emitter NIF, installation number,
/// and software identity are included in every invoice hash.
@freezed
abstract class BusinessConfig with _$BusinessConfig {
  const BusinessConfig._();

  const factory BusinessConfig({
    /// NIF/CIF del negocio emisor.
    required SpanishTaxId nif,

    /// Nombre o razón social del negocio.
    required String nombreRazon,

    /// Nombre comercial (opcional, para mostrar en facturas).
    String? nombreComercial,

    /// Dirección fiscal: calle y número.
    required String street,

    /// Código postal.
    required String postalCode,

    /// Municipio.
    required String city,

    /// Provincia (código INE de 2 dígitos).
    required Province province,

    /// Código de país ISO 3166-1 alpha-2.
    @Default('ES') String countryCode,

    /// Serie para numeración de facturas (e.g., "A", "AF2").
    required InvoiceSeries invoiceSeriesPrefix,

    /// Número de instalación del sistema de facturación.
    required String installationNumber,

    /// Identificador del software de facturación.
    required String softwareId,

    /// Versión del software de facturación.
    required String softwareVersion,

    /// Nombre del software de facturación.
    @Default('Mollar TPV') String softwareName,

    /// Identificador de red (opcional, para sistemas conectados).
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
  /// Example: "Calle Mayor 1, 46001 Valencia (Valencia)"
  String get fullAddress =>
      '$street, $postalCode $city (${province.name})';
}
