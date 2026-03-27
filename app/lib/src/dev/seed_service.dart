import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

import 'package:mollar_tpv/src/dev/seed_data.dart';

class SeedService {
  const SeedService({
    required BusinessConfigRepository businessConfigRepository,
    required CategoryRepository categoryRepository,
    required ProductRepository productRepository,
    required ComplementRepository complementRepository,
    required ClientRepository clientRepository,
  })  : _businessConfigRepo = businessConfigRepository,
        _categoryRepo = categoryRepository,
        _productRepo = productRepository,
        _complementRepo = complementRepository,
        _clientRepo = clientRepository;

  final BusinessConfigRepository _businessConfigRepo;
  final CategoryRepository _categoryRepo;
  final ProductRepository _productRepo;
  final ComplementRepository _complementRepo;
  final ClientRepository _clientRepo;

  /// Seeds the database with [data].
  ///
  /// Inserts in order: BusinessConfig → Categories → Products → Clients.
  /// Returns [Left] on the first failure encountered.
  Future<Either<Failure, Unit>> seed(SeedData data) async {
    // 1. BusinessConfig (required, upsert)
    final configResult = await _businessConfigRepo.saveConfig(
      data.businessConfig,
    );
    switch (configResult) {
      case Left(value: final failure):
        return Left(failure);
      case Right():
        break;
    }

    // 2. Categories
    for (final category in data.categories) {
      final result = await _categoryRepo.createCategory(category);
      switch (result) {
        case Left(value: final failure):
          return Left(failure);
        case Right():
          break;
      }
    }

    // 3. Products
    for (final product in data.products) {
      final result = await _productRepo.createProduct(product);
      switch (result) {
        case Left(value: final failure):
          return Left(failure);
        case Right():
          break;
      }
    }

    // 4. Complements
    for (final complement in data.complements) {
      final result = await _complementRepo.createComplement(complement);
      switch (result) {
        case Left(value: final failure):
          return Left(failure);
        case Right():
          break;
      }
    }

    // 5. Clients
    for (final client in data.clients) {
      final result = await _clientRepo.createClient(client);
      switch (result) {
        case Left(value: final failure):
          return Left(failure);
        case Right():
          break;
      }
    }

    return const Right(unit);
  }
}
