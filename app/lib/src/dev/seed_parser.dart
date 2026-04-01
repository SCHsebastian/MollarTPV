import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

import 'package:mollar_tpv/src/dev/seed_data.dart';

abstract final class SeedParser {
  /// Parses a JSON string into [SeedData].
  ///
  /// Returns [Left] with a [Failure] if the JSON is invalid,
  /// required fields are missing, or NIF/IVA validation fails.
  static Either<Failure, SeedData> parse(String jsonString) {
    try {
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      final templateName = map['templateName'] as String? ?? 'Unnamed';

      // --- BusinessConfig (required) ---
      final bcMap = map['businessConfig'] as Map<String, dynamic>?;
      if (bcMap == null) {
        return const Left(
          CacheFailure('Missing required field: businessConfig'),
        );
      }

      final nifResult = SpanishTaxId.parse(bcMap['nif'] as String? ?? '');
      final SpanishTaxId nif;
      switch (nifResult) {
        case Left(value: final failure):
          return Left(CacheFailure('Invalid business NIF: ${failure.message}'));
        case Right(value: final value):
          nif = value;
      }

      final businessConfig = BusinessConfig(
        nif: nif,
        nombreRazon: bcMap['nombreRazon'] as String,
        nombreComercial: bcMap['nombreComercial'] as String?,
        street: bcMap['street'] as String,
        postalCode: bcMap['postalCode'] as String,
        city: bcMap['city'] as String,
        province: Province.fromName(bcMap['province'] as String)
            ?? Province.fromCode(bcMap['province'] as String)
            ?? (throw FormatException(
              'Unknown province: ${bcMap['province']}',
            )),
        countryCode: bcMap['countryCode'] as String? ?? 'ES',
        invoiceSeriesPrefix: InvoiceSeries.fromTrusted(
          bcMap['invoiceSeriesPrefix'] as String,
        ),
        installationNumber: bcMap['installationNumber'] as String,
        softwareId: bcMap['softwareId'] as String,
        softwareVersion: bcMap['softwareVersion'] as String,
        softwareName: bcMap['softwareName'] as String? ?? 'Mollar TPV',
      );

      // --- Categories (optional) ---
      final categories = <Category>[];
      final catList = map['categories'] as List<dynamic>? ?? [];
      for (final catMap in catList.cast<Map<String, dynamic>>()) {
        categories.add(
          Category(
            id: catMap['id'] as String,
            name: CategoryName.fromTrusted(catMap['name'] as String),
            color: catMap['color'] as int,
          ),
        );
      }

      // --- Products (optional) ---
      final products = <Product>[];
      final prodList = map['products'] as List<dynamic>? ?? [];
      for (final prodMap in prodList.cast<Map<String, dynamic>>()) {
        final ivaName = prodMap['ivaType'] as String;
        final ivaType = IvaType.values.where((e) => e.name == ivaName);
        if (ivaType.isEmpty) {
          return Left(
            CacheFailure(
              'Invalid ivaType "$ivaName" in product ${prodMap['id']}',
            ),
          );
        }
        products.add(
          Product(
            id: prodMap['id'] as String,
            name: ProductName.fromTrusted(prodMap['name'] as String),
            ticketName: prodMap['ticketName'] as String,
            pvp: Money.fromTrusted((prodMap['pvp'] as num).toDouble()),
            ivaType: ivaType.first,
            categoryId: prodMap['categoryId'] as String?,
          ),
        );
      }

      // --- Complements (optional) ---
      final complements = <Complement>[];
      final compList = map['complements'] as List<dynamic>? ?? [];
      for (var i = 0; i < compList.length; i++) {
        final compMap = compList[i] as Map<String, dynamic>;
        complements.add(
          Complement(
            id: compMap['id'] as String,
            name: ComplementName.fromTrusted(compMap['name'] as String),
            ticketName: compMap['ticketName'] as String,
            price: Money.fromTrusted((compMap['price'] as num).toDouble()),
            categoryId: compMap['categoryId'] as String,
            sortOrder: compMap['sortOrder'] as int? ?? i,
          ),
        );
      }

      // --- Clients (optional) ---
      final clients = <Client>[];
      final clientList = map['clients'] as List<dynamic>? ?? [];
      for (final cliMap in clientList.cast<Map<String, dynamic>>()) {
        final cliNifResult =
            SpanishTaxId.parse(cliMap['nif'] as String? ?? '');
        final SpanishTaxId cliNif;
        switch (cliNifResult) {
          case Left(value: final failure):
            return Left(
              CacheFailure(
                'Invalid client NIF for ${cliMap['name']}: ${failure.message}',
              ),
            );
          case Right(value: final value):
            cliNif = value;
        }

        final cliName = cliMap['name'] as String?;
        if (cliName == null || cliName.trim().isEmpty) {
          return Left(
            CacheFailure(
              'Missing client name for NIF ${cliMap['nif']}',
            ),
          );
        }

        final cliEmail = cliMap['email'] as String?;
        final cliPhone = cliMap['phone'] as String?;

        clients.add(
          Client(
            id: cliMap['id'] as String,
            nif: cliNif,
            name: ClientName.fromTrusted(cliName),
            email: cliEmail != null ? Email.fromTrusted(cliEmail) : null,
            phone:
                cliPhone != null ? PhoneNumber.fromTrusted(cliPhone) : null,
            street: cliMap['street'] as String?,
            postalCode: cliMap['postalCode'] as String?,
            city: cliMap['city'] as String?,
            province: cliMap['province'] != null
                ? Province.fromName(cliMap['province'] as String)
                    ?? Province.fromCode(cliMap['province'] as String)
                : null,
          ),
        );
      }

      return Right(
        SeedData(
          templateName: templateName,
          businessConfig: businessConfig,
          categories: categories,
          products: products,
          complements: complements,
          clients: clients,
        ),
      );
    } on FormatException {
      return const Left(CacheFailure('Invalid JSON format'));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to parse seed data: $e'));
    } on Object catch (e) {
      return Left(CacheFailure('JSON type error: $e'));
    }
  }
}
