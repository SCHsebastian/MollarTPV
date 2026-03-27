import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';

class SeedData {
  const SeedData({
    required this.templateName,
    required this.businessConfig,
    this.categories = const [],
    this.products = const [],
    this.complements = const [],
    this.clients = const [],
  });

  final String templateName;
  final BusinessConfig businessConfig;
  final List<Category> categories;
  final List<Product> products;
  final List<Complement> complements;
  final List<Client> clients;
}
