import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/features/feature_catalog/routes/catalog_routes.dart';
import 'package:mollar_tpv/features/feature_invoice/routes/invoice_routes.dart';
import 'package:mollar_tpv/features/feature_pos/routes/pos_routes.dart';
import 'package:mollar_tpv/features/feature_settings/routes/settings_routes.dart';

abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: PosRoutes.basePath,
    routes: [
      // --- Feature: POS (main screen) ---
      ...PosRoutes.routes,

      // --- Feature: Invoice (history only) ---
      ...InvoiceRoutes.routes,

      // --- Feature: Catalog ---
      ...CatalogRoutes.routes,

      // --- Feature: Settings ---
      ...SettingsRoutes.routes,
    ],
  );
}
