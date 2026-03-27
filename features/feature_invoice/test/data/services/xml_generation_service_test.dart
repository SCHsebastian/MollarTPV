import 'package:feature_invoice/src/data/services/xml_generation_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

void main() {
  const service = XmlGenerationService();

  // Common namespace URIs used to query elements.
  const nsSum1 =
      'https://www2.agenciatributaria.gob.es/static_files/'
      'common/internet/dep/aplicaciones/es/aeat/tike/cont/'
      'ws/SuministroInformacion.xsd';

  /// Helper to find a descendant element by local name within a
  /// given namespace URI. Returns the first match.
  XmlElement findElement(
    XmlDocument doc,
    String localName, {
    String namespace = nsSum1,
  }) {
    return doc
        .findAllElements(localName, namespace: namespace)
        .first;
  }

  /// Helper to get text content of a named element.
  String textOf(
    XmlDocument doc,
    String localName, {
    String namespace = nsSum1,
  }) {
    return findElement(
      doc,
      localName,
      namespace: namespace,
    ).innerText;
  }

  /// Builds a standard F2 (simplificada) test invoice.
  XmlInvoiceData buildF2Data({
    String? previousHash,
    String? prevInvoiceNif,
    String? prevInvoiceSeriesPrefix,
    DateTime? prevInvoiceIssuedAt,
    List<XmlTaxBreakdown>? taxBreakdowns,
  }) {
    return XmlInvoiceData(
      invoiceId: 'inv-1',
      seriesPrefix: 'A',
      sequentialNumber: 1,
      invoiceType: 'F2',
      issuedAt: DateTime(2027, 1, 15),
      generatedAtIso: '2027-01-15T19:20:30+01:00',
      totalAmount: 25,
      totalTax: 4.34,
      taxBreakdowns: taxBreakdowns ??
          const [
            XmlTaxBreakdown(
              ivaType: 'general',
              tipoImpositivo: 21,
              baseImponible: 20.66,
              cuotaRepercutida: 4.34,
            ),
          ],
      currentHash:
          'abcdef1234567890abcdef1234567890'
          'abcdef1234567890abcdef1234567890',
      previousHash: previousHash,
      nif: '12345678Z',
      businessName: 'Test Business S.L.',
      softwareName: 'Mollar TPV',
      softwareId: 'MOLLAR-001',
      softwareVersion: '1.0.0',
      installationNumber: '001',
      prevInvoiceNif: prevInvoiceNif,
      prevInvoiceSeriesPrefix: prevInvoiceSeriesPrefix,
      prevInvoiceIssuedAt: prevInvoiceIssuedAt,
    );
  }

  /// Builds an F1 (completa) test invoice with client data.
  XmlInvoiceData buildF1Data() {
    return XmlInvoiceData(
      invoiceId: 'inv-10',
      seriesPrefix: 'B',
      sequentialNumber: 10,
      invoiceType: 'F1',
      issuedAt: DateTime(2027, 3, 20),
      generatedAtIso: '2027-03-20T10:00:00+01:00',
      totalAmount: 121,
      totalTax: 21,
      taxBreakdowns: const [
        XmlTaxBreakdown(
          ivaType: 'general',
          tipoImpositivo: 21,
          baseImponible: 100,
          cuotaRepercutida: 21,
        ),
      ],
      currentHash:
          '1111111111111111111111111111111111111111'
          '111111111111111111111111',
      nif: '12345678Z',
      businessName: 'Test Business S.L.',
      softwareName: 'Mollar TPV',
      softwareId: 'MOLLAR-001',
      softwareVersion: '1.0.0',
      installationNumber: '001',
      clientNif: '87654321X',
      clientName: 'Client Company S.A.',
    );
  }

  /// Builds an R1 (rectificativa completa) test invoice.
  XmlInvoiceData buildR1Data() {
    return XmlInvoiceData(
      invoiceId: 'inv-20',
      seriesPrefix: 'B',
      sequentialNumber: 11,
      invoiceType: 'R1',
      issuedAt: DateTime(2027, 3, 25),
      generatedAtIso: '2027-03-25T14:00:00+01:00',
      totalAmount: -121,
      totalTax: -21,
      taxBreakdowns: const [
        XmlTaxBreakdown(
          ivaType: 'general',
          tipoImpositivo: 21,
          baseImponible: -100,
          cuotaRepercutida: -21,
        ),
      ],
      currentHash:
          '2222222222222222222222222222222222222222'
          '222222222222222222222222',
      previousHash:
          '1111111111111111111111111111111111111111'
          '111111111111111111111111',
      nif: '12345678Z',
      businessName: 'Test Business S.L.',
      softwareName: 'Mollar TPV',
      softwareId: 'MOLLAR-001',
      softwareVersion: '1.0.0',
      installationNumber: '001',
      clientNif: '87654321X',
      clientName: 'Client Company S.A.',
      correctionMethod: 'sustitution',
      rectifiedSeriesPrefix: 'B',
      rectifiedSequentialNumber: 10,
      rectifiedIssuedAt: DateTime(2027, 3, 20),
      prevInvoiceNif: '12345678Z',
      prevInvoiceSeriesPrefix: 'B',
      prevInvoiceIssuedAt: DateTime(2027, 3, 20),
    );
  }

  group('generateAlta', () {
    test('generates valid XML for F2 simplificada invoice', () {
      final xml = service.generateAlta(buildF2Data());
      final doc = XmlDocument.parse(xml);

      // SOAP envelope structure
      expect(
        doc.rootElement.localName,
        'Envelope',
      );

      // Cabecera
      expect(textOf(doc, 'NombreRazon'), 'Test Business S.L.');

      // IDFactura
      expect(textOf(doc, 'IDEmisorFactura'), '12345678Z');
      expect(textOf(doc, 'NumSerieFactura'), 'A');
      expect(
        textOf(doc, 'FechaExpedicionFactura'),
        '2027-01-15',
      );

      // Type
      expect(textOf(doc, 'TipoFactura'), 'F2');

      // FacturaSimplificadaArt7273 present for F2
      expect(
        textOf(doc, 'FacturaSimplificadaArt7273'),
        'S',
      );

      // No Destinatarios for F2
      expect(
        doc
            .findAllElements(
              'Destinatarios',
              namespace: nsSum1,
            )
            .isEmpty,
        isTrue,
      );

      // No TipoRectificativa for F2
      expect(
        doc
            .findAllElements(
              'TipoRectificativa',
              namespace: nsSum1,
            )
            .isEmpty,
        isTrue,
      );

      // Desglose
      expect(textOf(doc, 'CalificacionOperacion'), 'S1');
      expect(textOf(doc, 'TipoImpositivo'), '21.00');
      expect(
        textOf(doc, 'BaseImponibleOimporteNoSujeto'),
        '20.66',
      );
      expect(textOf(doc, 'CuotaRepercutida'), '4.34');

      // Totals
      expect(textOf(doc, 'CuotaTotal'), '4.34');
      expect(textOf(doc, 'ImporteTotal'), '25.00');

      // SistemaInformatico
      expect(
        textOf(doc, 'NombreSistemaInformatico'),
        'Mollar TPV',
      );
      expect(textOf(doc, 'IdSistemaInformatico'), 'MOLLAR-001');
      expect(textOf(doc, 'Version'), '1.0.0');
      expect(textOf(doc, 'NumeroInstalacion'), '001');
      expect(
        textOf(doc, 'TipoUsoPosibleSoloVerifactu'),
        'S',
      );
      expect(textOf(doc, 'TipoUsoPosibleMultiOT'), 'N');
      expect(textOf(doc, 'IndicadorMultiplesOT'), 'N');

      // Timestamps and hash
      expect(
        textOf(doc, 'FechaHoraHusoGenRegistro'),
        '2027-01-15T19:20:30+01:00',
      );
      expect(textOf(doc, 'TipoHuella'), '01');
      expect(textOf(doc, 'IDVersion'), '1.0');
    });

    test('generates Destinatarios for F1 invoice with client',
        () {
      final xml = service.generateAlta(buildF1Data());
      final doc = XmlDocument.parse(xml);

      // TipoFactura
      expect(textOf(doc, 'TipoFactura'), 'F1');

      // Destinatarios present
      final destinatarios = doc.findAllElements(
        'Destinatarios',
        namespace: nsSum1,
      );
      expect(destinatarios.length, 1);

      final idDest = doc
          .findAllElements(
            'IDDestinatario',
            namespace: nsSum1,
          )
          .first;
      final nombre = idDest
          .findAllElements(
            'NombreRazon',
            namespace: nsSum1,
          )
          .first
          .innerText;
      final nif = idDest
          .findAllElements('NIF', namespace: nsSum1)
          .first
          .innerText;
      expect(nombre, 'Client Company S.A.');
      expect(nif, '87654321X');

      // No FacturaSimplificadaArt7273 for F1
      expect(
        doc
            .findAllElements(
              'FacturaSimplificadaArt7273',
              namespace: nsSum1,
            )
            .isEmpty,
        isTrue,
      );
    });

    test(
        'generates PrimerRegistro=S for first invoice in series',
        () {
      final data = buildF2Data();
      final xml = service.generateAlta(data);
      final doc = XmlDocument.parse(xml);

      expect(textOf(doc, 'PrimerRegistro'), 'S');
      expect(
        doc
            .findAllElements(
              'RegistroAnterior',
              namespace: nsSum1,
            )
            .isEmpty,
        isTrue,
      );
    });

    test(
        'generates RegistroAnterior with previous hash '
        'when not first invoice', () {
      final data = buildF2Data(
        previousHash:
            'prev0000000000000000000000000000'
            'prev0000000000000000000000000000',
        prevInvoiceNif: '12345678Z',
        prevInvoiceSeriesPrefix: 'A',
        prevInvoiceIssuedAt: DateTime(2027, 1, 14),
      );
      final xml = service.generateAlta(data);
      final doc = XmlDocument.parse(xml);

      // No PrimerRegistro
      expect(
        doc
            .findAllElements(
              'PrimerRegistro',
              namespace: nsSum1,
            )
            .isEmpty,
        isTrue,
      );

      // RegistroAnterior with previous invoice data
      final regAnterior = doc
          .findAllElements(
            'RegistroAnterior',
            namespace: nsSum1,
          )
          .first;

      final prevNif = regAnterior
          .findAllElements(
            'IDEmisorFactura',
            namespace: nsSum1,
          )
          .first
          .innerText;
      expect(prevNif, '12345678Z');

      final prevSeries = regAnterior
          .findAllElements(
            'NumSerieFactura',
            namespace: nsSum1,
          )
          .first
          .innerText;
      expect(prevSeries, 'A');

      final prevDate = regAnterior
          .findAllElements(
            'FechaExpedicionFactura',
            namespace: nsSum1,
          )
          .first
          .innerText;
      expect(prevDate, '2027-01-14');

      final prevHash = regAnterior
          .findAllElements('Huella', namespace: nsSum1)
          .first
          .innerText;
      expect(
        prevHash,
        'prev0000000000000000000000000000'
        'prev0000000000000000000000000000',
      );
    });

    test(
        'generates TipoRectificativa and FacturasRectificadas '
        'for R1 rectificativa', () {
      final xml = service.generateAlta(buildR1Data());
      final doc = XmlDocument.parse(xml);

      // TipoFactura
      expect(textOf(doc, 'TipoFactura'), 'R1');

      // TipoRectificativa = S (sustitution)
      expect(textOf(doc, 'TipoRectificativa'), 'S');

      // FacturasRectificadas present
      final rectificadas = doc
          .findAllElements(
            'IDFacturaRectificada',
            namespace: nsSum1,
          )
          .first;
      final rectNif = rectificadas
          .findAllElements(
            'IDEmisorFactura',
            namespace: nsSum1,
          )
          .first
          .innerText;
      expect(rectNif, '12345678Z');
      final rectSeries = rectificadas
          .findAllElements(
            'NumSerieFactura',
            namespace: nsSum1,
          )
          .first
          .innerText;
      expect(rectSeries, 'B');
      final rectDate = rectificadas
          .findAllElements(
            'FechaExpedicionFactura',
            namespace: nsSum1,
          )
          .first
          .innerText;
      expect(rectDate, '2027-03-20');

      // Destinatarios present for R1
      expect(
        doc
            .findAllElements(
              'Destinatarios',
              namespace: nsSum1,
            )
            .isNotEmpty,
        isTrue,
      );

      // Signed amounts
      expect(textOf(doc, 'CuotaTotal'), '-21.00');
      expect(textOf(doc, 'ImporteTotal'), '-121.00');
    });

    test('generates TipoRectificativa I for diferencias', () {
      final data = XmlInvoiceData(
        invoiceId: 'inv-30',
        seriesPrefix: 'A',
        sequentialNumber: 5,
        invoiceType: 'R5',
        issuedAt: DateTime(2027, 4, 1),
        generatedAtIso: '2027-04-01T10:00:00+01:00',
        totalAmount: -10,
        totalTax: -1.74,
        taxBreakdowns: const [
          XmlTaxBreakdown(
            ivaType: 'general',
            tipoImpositivo: 21,
            baseImponible: -8.26,
            cuotaRepercutida: -1.74,
          ),
        ],
        currentHash:
            '3333333333333333333333333333333333333333'
            '333333333333333333333333',
        nif: '12345678Z',
        businessName: 'Test Business S.L.',
        softwareName: 'Mollar TPV',
        softwareId: 'MOLLAR-001',
        softwareVersion: '1.0.0',
        installationNumber: '001',
        correctionMethod: 'diferencias',
        rectifiedSeriesPrefix: 'A',
        rectifiedSequentialNumber: 2,
        rectifiedIssuedAt: DateTime(2027, 3, 15),
      );
      final xml = service.generateAlta(data);
      final doc = XmlDocument.parse(xml);

      expect(textOf(doc, 'TipoRectificativa'), 'I');

      // R5 is simplificada
      expect(
        textOf(doc, 'FacturaSimplificadaArt7273'),
        'S',
      );

      // R5 should NOT have Destinatarios
      expect(
        doc
            .findAllElements(
              'Destinatarios',
              namespace: nsSum1,
            )
            .isEmpty,
        isTrue,
      );
    });
  });

  group('generateAnulacion', () {
    test('generates valid annulment XML', () {
      final data = buildF2Data(
        previousHash:
            'prev0000000000000000000000000000'
            'prev0000000000000000000000000000',
        prevInvoiceNif: '12345678Z',
        prevInvoiceSeriesPrefix: 'A',
        prevInvoiceIssuedAt: DateTime(2027, 1, 14),
      );
      final xml = service.generateAnulacion(data);
      final doc = XmlDocument.parse(xml);

      // SOAP structure
      expect(doc.rootElement.localName, 'Envelope');

      // Contains RegistroAnulacion, not RegistroAlta
      expect(
        doc
            .findAllElements(
              'RegistroAnulacion',
              namespace: nsSum1,
            )
            .isNotEmpty,
        isTrue,
      );
      expect(
        doc
            .findAllElements(
              'RegistroAlta',
              namespace: nsSum1,
            )
            .isEmpty,
        isTrue,
      );

      // IDFactura present
      expect(textOf(doc, 'IDEmisorFactura'), '12345678Z');
      expect(textOf(doc, 'NumSerieFactura'), 'A');
      expect(
        textOf(doc, 'FechaExpedicionFactura'),
        '2027-01-15',
      );

      // SistemaInformatico present
      expect(
        textOf(doc, 'NombreSistemaInformatico'),
        'Mollar TPV',
      );

      // Encadenamiento with RegistroAnterior
      final regAnterior = doc
          .findAllElements(
            'RegistroAnterior',
            namespace: nsSum1,
          )
          .first;
      expect(regAnterior, isNotNull);

      // Hash
      final huellaElements = doc
          .findAllElements('Huella', namespace: nsSum1)
          .toList();
      // One in RegistroAnterior + one as main Huella
      expect(huellaElements.length, 2);

      expect(textOf(doc, 'TipoHuella'), '01');

      // No Desglose, CuotaTotal, ImporteTotal in anulacion
      expect(
        doc
            .findAllElements('Desglose', namespace: nsSum1)
            .isEmpty,
        isTrue,
      );
      expect(
        doc
            .findAllElements(
              'CuotaTotal',
              namespace: nsSum1,
            )
            .isEmpty,
        isTrue,
      );
    });

    test('generates PrimerRegistro for first annulment', () {
      final data = buildF2Data();
      final xml = service.generateAnulacion(data);
      final doc = XmlDocument.parse(xml);

      expect(textOf(doc, 'PrimerRegistro'), 'S');
    });
  });

  group('formatting', () {
    test('amounts are formatted with 2 decimal places', () {
      final data = XmlInvoiceData(
        invoiceId: 'inv-fmt',
        seriesPrefix: 'A',
        sequentialNumber: 1,
        invoiceType: 'F2',
        issuedAt: DateTime(2027, 6, 1),
        generatedAtIso: '2027-06-01T12:00:00+01:00',
        totalAmount: 100,
        totalTax: 17.36,
        taxBreakdowns: const [
          XmlTaxBreakdown(
            ivaType: 'general',
            tipoImpositivo: 21,
            baseImponible: 82.64,
            cuotaRepercutida: 17.36,
          ),
        ],
        currentHash:
            'aaaa000000000000000000000000000000000000'
            '000000000000000000000000',
        nif: '12345678Z',
        businessName: 'Fmt Test',
        softwareName: 'Mollar TPV',
        softwareId: 'MOLLAR-001',
        softwareVersion: '1.0.0',
        installationNumber: '001',
      );
      final xml = service.generateAlta(data);
      final doc = XmlDocument.parse(xml);

      // Amounts must have exactly 2 decimal places
      expect(textOf(doc, 'CuotaTotal'), '17.36');
      expect(textOf(doc, 'ImporteTotal'), '100.00');
      expect(textOf(doc, 'TipoImpositivo'), '21.00');
      expect(
        textOf(doc, 'BaseImponibleOimporteNoSujeto'),
        '82.64',
      );
      expect(textOf(doc, 'CuotaRepercutida'), '17.36');
    });

    test('dates are formatted as YYYY-MM-DD in XML', () {
      final data = buildF2Data();
      final xml = service.generateAlta(data);
      final doc = XmlDocument.parse(xml);

      // issuedAt is 2027-01-15
      expect(
        textOf(doc, 'FechaExpedicionFactura'),
        '2027-01-15',
      );

      // Verify the date format uses dashes and is YYYY-MM-DD
      final dateText = textOf(doc, 'FechaExpedicionFactura');
      expect(
        dateText,
        matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')),
      );
    });

    test(
        'dates with single-digit month/day are zero-padded',
        () {
      final data = XmlInvoiceData(
        invoiceId: 'inv-pad',
        seriesPrefix: 'A',
        sequentialNumber: 1,
        invoiceType: 'F2',
        issuedAt: DateTime(2027, 2, 5),
        generatedAtIso: '2027-02-05T09:00:00+01:00',
        totalAmount: 10,
        totalTax: 1.74,
        taxBreakdowns: const [
          XmlTaxBreakdown(
            ivaType: 'general',
            tipoImpositivo: 21,
            baseImponible: 8.26,
            cuotaRepercutida: 1.74,
          ),
        ],
        currentHash:
            'bbbb000000000000000000000000000000000000'
            '000000000000000000000000',
        nif: '12345678Z',
        businessName: 'Pad Test',
        softwareName: 'Mollar TPV',
        softwareId: 'MOLLAR-001',
        softwareVersion: '1.0.0',
        installationNumber: '001',
      );
      final xml = service.generateAlta(data);
      final doc = XmlDocument.parse(xml);

      expect(
        textOf(doc, 'FechaExpedicionFactura'),
        '2027-02-05',
      );
    });
  });

  group('exento tax rate', () {
    test(
        'uses OperacionExenta instead of '
        'CalificacionOperacion for exento', () {
      final data = buildF2Data(
        taxBreakdowns: const [
          XmlTaxBreakdown(
            ivaType: 'exento',
            tipoImpositivo: 0,
            baseImponible: 50,
            cuotaRepercutida: 0,
          ),
        ],
      );
      final xml = service.generateAlta(data);
      final doc = XmlDocument.parse(xml);

      // OperacionExenta present
      expect(textOf(doc, 'OperacionExenta'), 'E1');

      // No CalificacionOperacion
      expect(
        doc
            .findAllElements(
              'CalificacionOperacion',
              namespace: nsSum1,
            )
            .isEmpty,
        isTrue,
      );

      // No TipoImpositivo
      expect(
        doc
            .findAllElements(
              'TipoImpositivo',
              namespace: nsSum1,
            )
            .isEmpty,
        isTrue,
      );

      // No CuotaRepercutida
      expect(
        doc
            .findAllElements(
              'CuotaRepercutida',
              namespace: nsSum1,
            )
            .isEmpty,
        isTrue,
      );

      // BaseImponibleOimporteNoSujeto still present
      expect(
        textOf(doc, 'BaseImponibleOimporteNoSujeto'),
        '50.00',
      );
    });

    test(
        'handles mixed exento and non-exento breakdowns',
        () {
      final data = buildF2Data(
        taxBreakdowns: const [
          XmlTaxBreakdown(
            ivaType: 'general',
            tipoImpositivo: 21,
            baseImponible: 80,
            cuotaRepercutida: 16.80,
          ),
          XmlTaxBreakdown(
            ivaType: 'exento',
            tipoImpositivo: 0,
            baseImponible: 20,
            cuotaRepercutida: 0,
          ),
        ],
      );
      final xml = service.generateAlta(data);
      final doc = XmlDocument.parse(xml);

      // Two DetalleDesglose entries
      final desgloses = doc.findAllElements(
        'DetalleDesglose',
        namespace: nsSum1,
      );
      expect(desgloses.length, 2);

      // One has CalificacionOperacion, the other has
      // OperacionExenta
      expect(
        doc
            .findAllElements(
              'CalificacionOperacion',
              namespace: nsSum1,
            )
            .length,
        1,
      );
      expect(
        doc
            .findAllElements(
              'OperacionExenta',
              namespace: nsSum1,
            )
            .length,
        1,
      );
    });
  });

  group('XML structure', () {
    test('XML starts with declaration', () {
      final xml = service.generateAlta(buildF2Data());
      expect(
        xml.startsWith('<?xml version="1.0" encoding="UTF-8"'),
        isTrue,
      );
    });

    test('uses correct SOAP namespace prefixes', () {
      final xml = service.generateAlta(buildF2Data());
      final doc = XmlDocument.parse(xml);

      // Root is soapenv:Envelope
      expect(doc.rootElement.name.prefix, 'soapenv');
      expect(doc.rootElement.localName, 'Envelope');
    });

    test('Cabecera contains ObligadoEmision with NIF', () {
      final xml = service.generateAlta(buildF2Data());
      final doc = XmlDocument.parse(xml);

      final cabecera = doc
          .findAllElements('Cabecera', namespace: nsSum1)
          .first;
      final obligado = cabecera
          .findAllElements(
            'ObligadoEmision',
            namespace: nsSum1,
          )
          .first;
      final nif = obligado
          .findAllElements('NIF', namespace: nsSum1)
          .first
          .innerText;
      expect(nif, '12345678Z');
    });

    test('DescripcionOperacion is present', () {
      final xml = service.generateAlta(buildF2Data());
      final doc = XmlDocument.parse(xml);

      expect(
        textOf(doc, 'DescripcionOperacion'),
        'Prestacion de servicios',
      );
    });

    test('ClaveRegimen is 01', () {
      final xml = service.generateAlta(buildF2Data());
      final doc = XmlDocument.parse(xml);

      expect(textOf(doc, 'ClaveRegimen'), '01');
    });
  });
}
