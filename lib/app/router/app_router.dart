import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/features/feature_catalog/routes/catalog_routes.dart';
import 'package:mollar_tpv/features/feature_invoice/routes/invoice_routes.dart';

/// Centralized router configuration for the application.
///
/// Collects route definitions from all features and assembles them
/// into a single [GoRouter]. Features expose routes as static lists —
/// no feature widget is imported here, only route metadata.
abstract final class AppRouter {
  static GoRouter get router => GoRouter(
        initialLocation: InvoiceRoutes.basePath,
        routes: [
          // Each feature contributes its own route subtree.
          ...InvoiceRoutes.routes,

          // --- Feature: Catalog ---
          ...CatalogRoutes.routes,
        ],
      );
}
