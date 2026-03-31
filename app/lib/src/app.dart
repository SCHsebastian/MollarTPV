import 'package:flutter/material.dart';
import 'package:mollar_design_system/mollar_design_system.dart';
import 'package:mollar_l10n/mollar_l10n.dart';
import 'package:mollar_tpv/src/di/injection.dart';
import 'package:mollar_tpv/src/preferences/app_preferences.dart';
import 'package:mollar_tpv/src/router/app_router.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';
import 'package:mollar_tpv/src/scaffold/app_scaffold.dart';
import 'package:provider/provider.dart';

/// Root application widget.
///
/// Configures theming and routing. All feature-level BLoC providers
/// are scoped at the route level (see each feature's route definitions),
/// NOT globally, to keep the widget tree lean.
class App extends StatelessWidget {
  const App({required this.preferences, super.key});

  final AppPreferences preferences;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<OnboardingGuard>.value(
          value: sl<OnboardingGuard>(),
        ),
        ChangeNotifierProvider<AppPreferences>.value(
          value: preferences,
        ),
      ],
      child: ListenableBuilder(
        listenable: preferences,
        builder: (context, _) {
          final screenWidth = MediaQuery.of(context).size.width;
          return MaterialApp.router(
            onGenerateTitle: (context) => context.l10n.applicationTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(screenWidth: screenWidth),
            darkTheme: AppTheme.dark(screenWidth: screenWidth),
            themeMode: preferences.themeMode,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: preferences.locale,
            routerConfig: AppRouter.router,
            builder: (context, child) {
              // AppScaffold sits above the Navigator, so widgets like
              // MollarSideRail have no Overlay ancestor for Tooltips.
              // Wrapping in Overlay provides one.
              return Overlay(
                initialEntries: [
                  OverlayEntry(
                    builder: (_) => AppScaffold(
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
