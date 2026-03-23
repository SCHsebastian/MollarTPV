import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/app/router/onboarding_guard.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/bloc/business_settings_bloc.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/bloc/business_settings_event.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/bloc/business_settings_state.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/pages/business_settings_page.dart';

abstract final class SettingsRoutes {
  static const String basePath = '/settings';
  static const String settingsName = 'settings';

  static List<RouteBase> get routes => [
        GoRoute(
          path: basePath,
          name: settingsName,
          builder: (context, state) {
            return BlocProvider(
              create: (_) =>
                  GetIt.instance<BusinessSettingsBloc>()
                    ..add(
                      const BusinessSettingsLoadRequested(),
                    ),
              child: BlocListener<BusinessSettingsBloc,
                  BusinessSettingsState>(
                listenWhen: (previous, current) =>
                    current is BusinessSettingsSaved,
                listener: (context, state) {
                  GetIt.instance<OnboardingGuard>()
                      .markConfigured();
                },
                child: const BusinessSettingsPage(),
              ),
            );
          },
        ),
      ];
}
