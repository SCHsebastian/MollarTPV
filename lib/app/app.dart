import 'package:flutter/material.dart';
import 'package:mollar_tpv/app/router/app_router.dart';
import 'package:mollar_tpv/app/scaffold/app_scaffold.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

/// Root application widget.
///
/// Configures theming and routing. All feature-level BLoC providers
/// are scoped at the route level (see each feature's route definitions),
/// NOT globally, to keep the widget tree lean.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Mollar TPV',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: AppRouter.router,
      builder: (context, child) {
        return AppScaffold(child: child ?? const SizedBox.shrink());
      },
    );
  }
}
