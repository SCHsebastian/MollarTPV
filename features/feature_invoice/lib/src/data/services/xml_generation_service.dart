// XmlBuilder's API requires repeated calls on the same receiver
// inside nest: closures — cascades break readability and nesting.
// ignore_for_file: cascade_invocations

import 'package:xml/xml.dart';

/// All data needed to generate AEAT Verifactu XML for an invoice.
///
/// Decouples XML generation from Drift/BLoC/repository concerns.
/// Built by the caller from Invoice + BusinessConfig + Client + Hash
/// data.
class XmlInvoiceData {
  const XmlInvoiceData({
    required this.invoiceId,
    required this.seriesPrefix,
    required this.sequentialNumber,
    required this.invoiceType,
    required this.issuedAt,
    required this.generatedAtIso,
    required this.totalAmount,
    required this.totalTax,
    required this.taxBreakdowns,
    required this.currentHash,
    required this.nif,
    required this.businessName,
    required this.softwareName,
    required this.softwareId,
    required this.softwareVersion,
    required this.installationNumber,
    this.previousHash,
    this.rectifiedInvoiceId,
    this.correctionMethod,
    this.rectifiedSeriesPrefix,
    this.rectifiedSequentialNumber,
    this.rectifiedIssuedAt,
    this.clientNif,
    this.clientName,
    this.prevInvoiceNif,
    this.prevInvoiceSeriesPrefix,
    this.prevInvoiceIssuedAt,
  });

  // From Invoice entity
  final String invoiceId;
  final String seriesPrefix;
  final int sequentialNumber;
  final String invoiceType; // "F1", "F2", "R1", "R5"
  final DateTime issuedAt;
  final String generatedAtIso; // ISO 8601 with timezone
  final double totalAmount;
  final double totalTax;
  final List<XmlTaxBreakdown> taxBreakdowns;
  final String currentHash;
  final String? previousHash;

  // Rectificativa fields (optional)
  final String? rectifiedInvoiceId;
  // "sustitution" or "diferencias"
  final String? correctionMethod;
  final String? rectifiedSeriesPrefix;
  final int? rectifiedSequentialNumber;
  final DateTime? rectifiedIssuedAt;

  // From BusinessConfig
  final String nif;
  final String businessName;
  final String softwareName;
  final String softwareId;
  final String softwareVersion;
  final String installationNumber;

  // From Client (optional, required for F1/R1)
  final String? clientNif;
  final String? clientName;

  // Previous invoice data (for Encadenamiento, null if first)
  final String? prevInvoiceNif;
  final String? prevInvoiceSeriesPrefix;
  final DateTime? prevInvoiceIssuedAt;
}

/// A single tax breakdown line for the XML Desglose section.
class XmlTaxBreakdown {
  const XmlTaxBreakdown({
    required this.ivaType,
    required this.tipoImpositivo,
    required this.baseImponible,
    required this.cuotaRepercutida,
  });

  /// "general", "reducido", "superreducido", "exento"
  final String ivaType;
  final double tipoImpositivo;
  final double baseImponible;
  final double cuotaRepercutida;
}

/// Generates AEAT Verifactu SIF-GE XML documents from invoice data.
///
/// Produces the SOAP-wrapped XML that gets submitted to AEAT,
/// including both RegistroAlta (invoice registration) and
/// RegistroAnulacion (invoice annulment) variants.
///
/// This is a pure service with no side effects.
class XmlGenerationService {
  const XmlGenerationService();

  static const _nsSoapenv =
      'http://schemas.xmlsoap.org/soap/envelope/';
  static const _nsSum =
      'https://www2.agenciatributaria.gob.es/static_files/'
      'common/internet/dep/aplicaciones/es/aeat/tike/cont/'
      'ws/SuministroLR.xsd';
  static const _nsSum1 =
      'https://www2.agenciatributaria.gob.es/static_files/'
      'common/internet/dep/aplicaciones/es/aeat/tike/cont/'
      'ws/SuministroInformacion.xsd';

  /// Generates the RegistroAlta (invoice registration) XML
  /// for AEAT.
  ///
  /// The output is a complete SOAP envelope ready for submission.
  String generateAlta(XmlInvoiceData data) {
    final builder = XmlBuilder();
    builder.declaration(encoding: 'UTF-8');
    builder.element(
      'Envelope',
      namespace: _nsSoapenv,
      namespaces: {
        _nsSoapenv: 'soapenv',
        _nsSum: 'sum',
        _nsSum1: 'sum1',
      },
      nest: () {
        builder.element(
          'Body',
          namespace: _nsSoapenv,
          nest: () {
            builder.element(
              'RegFactuSistemaFacturacion',
              namespace: _nsSum,
              nest: () {
                _buildCabecera(builder, data);
                builder.element(
                  'RegistroFactura',
                  namespace: _nsSum1,
                  nest: () {
                    builder.element(
                      'RegistroAlta',
                      namespace: _nsSum1,
                      nest: () {
                        _buildRegistroAltaContent(
                          builder,
                          data,
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
    return builder.buildDocument().toXmlString(pretty: true);
  }

  /// Generates the RegistroAnulacion (invoice annulment) XML
  /// for AEAT.
  ///
  /// The output is a complete SOAP envelope ready for submission.
  String generateAnulacion(XmlInvoiceData data) {
    final builder = XmlBuilder();
    builder.declaration(encoding: 'UTF-8');
    builder.element(
      'Envelope',
      namespace: _nsSoapenv,
      namespaces: {
        _nsSoapenv: 'soapenv',
        _nsSum: 'sum',
        _nsSum1: 'sum1',
      },
      nest: () {
        builder.element(
          'Body',
          namespace: _nsSoapenv,
          nest: () {
            builder.element(
              'RegFactuSistemaFacturacion',
              namespace: _nsSum,
              nest: () {
                _buildCabecera(builder, data);
                builder.element(
                  'RegistroFactura',
                  namespace: _nsSum1,
                  nest: () {
                    builder.element(
                      'RegistroAnulacion',
                      namespace: _nsSum1,
                      nest: () {
                        _buildAnulacionContent(
                          builder,
                          data,
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
    return builder.buildDocument().toXmlString(pretty: true);
  }

  void _buildCabecera(
    XmlBuilder builder,
    XmlInvoiceData data,
  ) {
    builder.element(
      'Cabecera',
      namespace: _nsSum1,
      nest: () {
        builder.element(
          'IDVersion',
          namespace: _nsSum1,
          nest: '1.0',
        );
        builder.element(
          'ObligadoEmision',
          namespace: _nsSum1,
          nest: () {
            builder.element(
              'NombreRazon',
              namespace: _nsSum1,
              nest: data.businessName,
            );
            builder.element(
              'NIF',
              namespace: _nsSum1,
              nest: data.nif,
            );
          },
        );
      },
    );
  }

  void _buildRegistroAltaContent(
    XmlBuilder builder,
    XmlInvoiceData data,
  ) {
    // 1. IDVersion
    builder.element(
      'IDVersion',
      namespace: _nsSum1,
      nest: '1.0',
    );

    // 2. IDFactura
    _buildIdFactura(
      builder,
      data.nif,
      data.seriesPrefix,
      data.issuedAt,
    );

    // 3. NombreRazonEmisor
    builder.element(
      'NombreRazonEmisor',
      namespace: _nsSum1,
      nest: data.businessName,
    );

    // 4. TipoFactura
    builder.element(
      'TipoFactura',
      namespace: _nsSum1,
      nest: data.invoiceType,
    );

    // 5. TipoRectificativa (only for R1/R5)
    if (_isRectificativa(data.invoiceType)) {
      final tipoRect = switch (data.correctionMethod) {
        'sustitution' => 'S',
        'diferencias' => 'I',
        _ => 'S',
      };
      builder.element(
        'TipoRectificativa',
        namespace: _nsSum1,
        nest: tipoRect,
      );
    }

    // 6. FacturasRectificadas (only for R1/R5)
    if (_isRectificativa(data.invoiceType)) {
      _buildFacturasRectificadas(builder, data);
    }

    // 7. DescripcionOperacion
    builder.element(
      'DescripcionOperacion',
      namespace: _nsSum1,
      nest: 'Prestacion de servicios',
    );

    // 8. FacturaSimplificadaArt7273 (only for F2/R5)
    if (_isSimplificada(data.invoiceType)) {
      builder.element(
        'FacturaSimplificadaArt7273',
        namespace: _nsSum1,
        nest: 'S',
      );
    }

    // 9. Destinatarios (only for F1/R1)
    if (_isCompleta(data.invoiceType)) {
      _buildDestinatarios(builder, data);
    }

    // 10. Desglose
    _buildDesglose(builder, data);

    // 11. CuotaTotal
    builder.element(
      'CuotaTotal',
      namespace: _nsSum1,
      nest: data.totalTax.toStringAsFixed(2),
    );

    // 12. ImporteTotal
    builder.element(
      'ImporteTotal',
      namespace: _nsSum1,
      nest: data.totalAmount.toStringAsFixed(2),
    );

    // 13. Encadenamiento
    _buildEncadenamiento(builder, data);

    // 14. SistemaInformatico
    _buildSistemaInformatico(builder, data);

    // 15. FechaHoraHusoGenRegistro
    builder.element(
      'FechaHoraHusoGenRegistro',
      namespace: _nsSum1,
      nest: data.generatedAtIso,
    );

    // 16. TipoHuella
    builder.element(
      'TipoHuella',
      namespace: _nsSum1,
      nest: '01',
    );

    // 17. Huella
    builder.element(
      'Huella',
      namespace: _nsSum1,
      nest: data.currentHash,
    );
  }

  void _buildAnulacionContent(
    XmlBuilder builder,
    XmlInvoiceData data,
  ) {
    _buildIdFactura(
      builder,
      data.nif,
      data.seriesPrefix,
      data.issuedAt,
    );

    _buildSistemaInformatico(builder, data);

    builder.element(
      'FechaHoraHusoGenRegistro',
      namespace: _nsSum1,
      nest: data.generatedAtIso,
    );

    _buildEncadenamiento(builder, data);

    builder.element(
      'TipoHuella',
      namespace: _nsSum1,
      nest: '01',
    );

    builder.element(
      'Huella',
      namespace: _nsSum1,
      nest: data.currentHash,
    );
  }

  void _buildIdFactura(
    XmlBuilder builder,
    String nif,
    String seriesPrefix,
    DateTime issuedAt,
  ) {
    builder.element(
      'IDFactura',
      namespace: _nsSum1,
      nest: () {
        builder.element(
          'IDEmisorFactura',
          namespace: _nsSum1,
          nest: nif,
        );
        builder.element(
          'NumSerieFactura',
          namespace: _nsSum1,
          nest: seriesPrefix,
        );
        builder.element(
          'FechaExpedicionFactura',
          namespace: _nsSum1,
          nest: _formatDateXml(issuedAt),
        );
      },
    );
  }

  void _buildFacturasRectificadas(
    XmlBuilder builder,
    XmlInvoiceData data,
  ) {
    builder.element(
      'FacturasRectificadas',
      namespace: _nsSum1,
      nest: () {
        builder.element(
          'IDFacturaRectificada',
          namespace: _nsSum1,
          nest: () {
            builder.element(
              'IDEmisorFactura',
              namespace: _nsSum1,
              nest: data.nif,
            );
            builder.element(
              'NumSerieFactura',
              namespace: _nsSum1,
              nest: data.rectifiedSeriesPrefix ??
                  data.seriesPrefix,
            );
            builder.element(
              'FechaExpedicionFactura',
              namespace: _nsSum1,
              nest: _formatDateXml(
                data.rectifiedIssuedAt ?? data.issuedAt,
              ),
            );
          },
        );
      },
    );
  }

  void _buildDestinatarios(
    XmlBuilder builder,
    XmlInvoiceData data,
  ) {
    builder.element(
      'Destinatarios',
      namespace: _nsSum1,
      nest: () {
        builder.element(
          'IDDestinatario',
          namespace: _nsSum1,
          nest: () {
            builder.element(
              'NombreRazon',
              namespace: _nsSum1,
              nest: data.clientName ?? '',
            );
            builder.element(
              'NIF',
              namespace: _nsSum1,
              nest: data.clientNif ?? '',
            );
          },
        );
      },
    );
  }

  void _buildDesglose(
    XmlBuilder builder,
    XmlInvoiceData data,
  ) {
    builder.element(
      'Desglose',
      namespace: _nsSum1,
      nest: () {
        for (final b in data.taxBreakdowns) {
          builder.element(
            'DetalleDesglose',
            namespace: _nsSum1,
            nest: () {
              builder.element(
                'ClaveRegimen',
                namespace: _nsSum1,
                nest: '01',
              );
              if (b.ivaType == 'exento') {
                _buildDesgloseExento(builder, b);
              } else {
                _buildDesgloseSujeto(builder, b);
              }
            },
          );
        }
      },
    );
  }

  void _buildDesgloseExento(
    XmlBuilder builder,
    XmlTaxBreakdown b,
  ) {
    builder.element(
      'OperacionExenta',
      namespace: _nsSum1,
      nest: 'E1',
    );
    builder.element(
      'BaseImponibleOimporteNoSujeto',
      namespace: _nsSum1,
      nest: b.baseImponible.toStringAsFixed(2),
    );
  }

  void _buildDesgloseSujeto(
    XmlBuilder builder,
    XmlTaxBreakdown b,
  ) {
    builder.element(
      'CalificacionOperacion',
      namespace: _nsSum1,
      nest: 'S1',
    );
    builder.element(
      'TipoImpositivo',
      namespace: _nsSum1,
      nest: b.tipoImpositivo.toStringAsFixed(2),
    );
    builder.element(
      'BaseImponibleOimporteNoSujeto',
      namespace: _nsSum1,
      nest: b.baseImponible.toStringAsFixed(2),
    );
    builder.element(
      'CuotaRepercutida',
      namespace: _nsSum1,
      nest: b.cuotaRepercutida.toStringAsFixed(2),
    );
  }

  void _buildEncadenamiento(
    XmlBuilder builder,
    XmlInvoiceData data,
  ) {
    builder.element(
      'Encadenamiento',
      namespace: _nsSum1,
      nest: () {
        if (data.previousHash == null) {
          builder.element(
            'PrimerRegistro',
            namespace: _nsSum1,
            nest: 'S',
          );
        } else {
          builder.element(
            'RegistroAnterior',
            namespace: _nsSum1,
            nest: () {
              builder.element(
                'IDEmisorFactura',
                namespace: _nsSum1,
                nest: data.prevInvoiceNif ?? data.nif,
              );
              builder.element(
                'NumSerieFactura',
                namespace: _nsSum1,
                nest: data.prevInvoiceSeriesPrefix ??
                    data.seriesPrefix,
              );
              builder.element(
                'FechaExpedicionFactura',
                namespace: _nsSum1,
                nest: _formatDateXml(
                  data.prevInvoiceIssuedAt ??
                      data.issuedAt,
                ),
              );
              builder.element(
                'Huella',
                namespace: _nsSum1,
                nest: data.previousHash,
              );
            },
          );
        }
      },
    );
  }

  void _buildSistemaInformatico(
    XmlBuilder builder,
    XmlInvoiceData data,
  ) {
    builder.element(
      'SistemaInformatico',
      namespace: _nsSum1,
      nest: () {
        builder.element(
          'NombreRazon',
          namespace: _nsSum1,
          nest: data.businessName,
        );
        builder.element(
          'NIF',
          namespace: _nsSum1,
          nest: data.nif,
        );
        builder.element(
          'NombreSistemaInformatico',
          namespace: _nsSum1,
          nest: data.softwareName,
        );
        builder.element(
          'IdSistemaInformatico',
          namespace: _nsSum1,
          nest: data.softwareId,
        );
        builder.element(
          'Version',
          namespace: _nsSum1,
          nest: data.softwareVersion,
        );
        builder.element(
          'NumeroInstalacion',
          namespace: _nsSum1,
          nest: data.installationNumber,
        );
        builder.element(
          'TipoUsoPosibleSoloVerifactu',
          namespace: _nsSum1,
          nest: 'S',
        );
        builder.element(
          'TipoUsoPosibleMultiOT',
          namespace: _nsSum1,
          nest: 'N',
        );
        builder.element(
          'IndicadorMultiplesOT',
          namespace: _nsSum1,
          nest: 'N',
        );
      },
    );
  }

  static String _formatDateXml(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static bool _isRectificativa(String type) =>
      type == 'R1' || type == 'R5';

  static bool _isSimplificada(String type) =>
      type == 'F2' || type == 'R5';

  static bool _isCompleta(String type) =>
      type == 'F1' || type == 'R1';
}
