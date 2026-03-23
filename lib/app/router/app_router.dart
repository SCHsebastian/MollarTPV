import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/app/router/onboarding_guard.dart';
import 'package:mollar_tpv/features/feature_catalog/routes/catalog_routes.dart';
import 'package:mollar_tpv/features/feature_invoice/routes/invoice_routes.dart';
import 'package:mollar_tpv/features/feature_pos/routes/pos_routes.dart';
import 'package:mollar_tpv/features/feature_settings/routes/settings_routes.dart';

abstract final class AppRouter {
  static late final GoRouter router;

  /// Initializes the router with the [OnboardingGuard].
  ///
  /// Must be called after [initDependencies] and [guard.check()].
  static void init(OnboardingGuard guard) {
    router = GoRouter(
      initialLocation: PosRoutes.basePath,
      refreshListenable: guard,
      redirect: (context, state) {
        final onSettings =
            state.matchedLocation == SettingsRoutes.basePath;

        if (!guard.isConfigured && !onSettings) {
          return SettingsRoutes.basePath;
        }
        return null;
      },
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
}
