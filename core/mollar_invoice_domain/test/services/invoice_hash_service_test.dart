import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  late InvoiceHashService service;

  setUp(() {
    service = const InvoiceHashService();
  });

  group('computeAltaHash', () {
    test(
      'computes correct SHA-256 for first invoice in series (no previous hash)',
      () {
        const input = 'IDEmisorFactura=12345678Z'
            '&NumSerieFactura=A'
            '&FechaExpedicionFactura=15-01-2027'
            '&TipoFactura=F2'
            '&CuotaTotal=4.34'
            '&ImporteTotal=25.00'
            '&Huella='
            '&FechaHoraHusoGenRegistro=2027-01-15T19:20:30+01:00';
        final expectedHash = sha256.convert(utf8.encode(input)).toString();

        final result = service.computeAltaHash(
          nif: '12345678Z',
          seriesPrefix: InvoiceSeries.fromTrusted('A'),
          issuedAt: DateTime(2027, 1, 15),
          invoiceType: InvoiceType.f2,
          totalTax: Money.fromTrusted(4.34),
          totalAmount: Money.fromTrusted(25),
          previousHash: '',
          generatedAt: '2027-01-15T19:20:30+01:00',
        );

        expect(result.value, expectedHash);
        expect(result.value.length, 64);
      },
    );

    test('computes correct SHA-256 for chained invoice (with previous hash)',
        () {
      final firstHash = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(4.34),
        totalAmount: Money.fromTrusted(25),
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      final input = 'IDEmisorFactura=12345678Z'
          '&NumSerieFactura=A'
          '&FechaExpedicionFactura=15-01-2027'
          '&TipoFactura=F1'
          '&CuotaTotal=10.50'
          '&ImporteTotal=60.50'
          '&Huella=${firstHash.value}'
          '&FechaHoraHusoGenRegistro=2027-01-15T20:00:00+01:00';
      final expectedHash = sha256.convert(utf8.encode(input)).toString();

      final result = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f1,
        totalTax: Money.fromTrusted(10.50),
        totalAmount: Money.fromTrusted(60.50),
        previousHash: firstHash.value,
        generatedAt: '2027-01-15T20:00:00+01:00',
      );

      expect(result.value, expectedHash);
      expect(result, isNot(firstHash));
    });

    test('formats amounts with exactly 2 decimal places', () {
      const input = 'IDEmisorFactura=12345678Z'
          '&NumSerieFactura=B'
          '&FechaExpedicionFactura=01-02-2027'
          '&TipoFactura=F2'
          '&CuotaTotal=10.50'
          '&ImporteTotal=100.00'
          '&Huella='
          '&FechaHoraHusoGenRegistro=2027-02-01T10:00:00+01:00';
      final expectedHash = sha256.convert(utf8.encode(input)).toString();

      final result = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('B'),
        issuedAt: DateTime(2027, 2),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(10.5),
        totalAmount: Money.fromTrusted(100),
        previousHash: '',
        generatedAt: '2027-02-01T10:00:00+01:00',
      );

      expect(result.value, expectedHash);
    });

    test('formats date as DD-MM-YYYY with zero-padding', () {
      const input = 'IDEmisorFactura=12345678Z'
          '&NumSerieFactura=A'
          '&FechaExpedicionFactura=05-01-2027'
          '&TipoFactura=F2'
          '&CuotaTotal=0.00'
          '&ImporteTotal=0.00'
          '&Huella='
          '&FechaHoraHusoGenRegistro=2027-01-05T08:00:00+01:00';
      final expectedHash = sha256.convert(utf8.encode(input)).toString();

      final result = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 5),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(0),
        totalAmount: Money.fromTrusted(0),
        previousHash: '',
        generatedAt: '2027-01-05T08:00:00+01:00',
      );

      expect(result.value, expectedHash);
    });

    test('hash output is lowercase hex', () {
      final result = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(4.34),
        totalAmount: Money.fromTrusted(25),
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      expect(result.value, matches(RegExp(r'^[0-9a-f]{64}$')));
    });

    test('different NIF produces different hash', () {
      final hash1 = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(4.34),
        totalAmount: Money.fromTrusted(25),
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      final hash2 = service.computeAltaHash(
        nif: '87654321X',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(4.34),
        totalAmount: Money.fromTrusted(25),
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      expect(hash1.value, isNot(hash2.value));
    });

    test('is deterministic — same inputs always produce same output', () {
      final hash1 = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(4.34),
        totalAmount: Money.fromTrusted(25),
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      final hash2 = service.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(4.34),
        totalAmount: Money.fromTrusted(25),
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      expect(hash1, hash2);
    });
  });

  group('computeAnulacionHash', () {
    test('computes correct SHA-256 for annulation record', () {
      const input = 'IDEmisorFacturaAnulada=12345678Z'
          '&NumSerieFacturaAnulada=A'
          '&FechaExpedicionFacturaAnulada=15-01-2027'
          '&Huella='
          '&FechaHoraHusoGenRegistro=2027-01-16T10:00:00+01:00';
      final expectedHash = sha256.convert(utf8.encode(input)).toString();

      final result = service.computeAnulacionHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        previousHash: '',
        generatedAt: '2027-01-16T10:00:00+01:00',
      );

      expect(result.value, expectedHash);
    });

    test('chains annulation to previous hash', () {
      const previousHash =
          'abc123def456abc123def456abc123def456abc123def456abc123def456abcd';

      const input = 'IDEmisorFacturaAnulada=12345678Z'
          '&NumSerieFacturaAnulada=A'
          '&FechaExpedicionFacturaAnulada=15-01-2027'
          '&Huella=$previousHash'
          '&FechaHoraHusoGenRegistro=2027-01-16T10:00:00+01:00';
      final expectedHash = sha256.convert(utf8.encode(input)).toString();

      final result = service.computeAnulacionHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        previousHash: previousHash,
        generatedAt: '2027-01-16T10:00:00+01:00',
      );

      expect(result.value, expectedHash);
    });
  });

  group('buildAltaInput (visible for testing)', () {
    test('builds correct input string', () {
      final result = InvoiceHashService.buildAltaInput(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(4.34),
        totalAmount: Money.fromTrusted(25),
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      expect(
        result,
        'IDEmisorFactura=12345678Z'
        '&NumSerieFactura=A'
        '&FechaExpedicionFactura=15-01-2027'
        '&TipoFactura=F2'
        '&CuotaTotal=4.34'
        '&ImporteTotal=25.00'
        '&Huella='
        '&FechaHoraHusoGenRegistro=2027-01-15T19:20:30+01:00',
      );
    });
  });
}
