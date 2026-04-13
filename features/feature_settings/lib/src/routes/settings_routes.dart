import 'package:feature_settings/src/presentation/bloc/business_settings_bloc.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_event.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_state.dart';
import 'package:feature_settings/src/presentation/pages/business_settings_page.dart';
import 'package:feature_settings/src/presentation/pages/device_management_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

abstract final class SettingsRoutes {
  static const String basePath = '/settings';
  static const String settingsName = 'settings';

  static const String businessPath = 'business';
  static const String businessName = 'settings-business';

  static const String devicesPath = 'devices';
  static const String devicesName = 'settings-devices';

  /// Builds the settings route tree.
  ///
  /// [hubBuilder] provides the hub page widget; it receives a [BuildContext]
  /// so app-level providers (e.g. AppPreferences) can be read there.
  /// [onBusinessSaved] is called once after a successful business config save
  /// (used by the app to update the onboarding guard).
  static List<RouteBase> routes({
    required WidgetBuilder hubBuilder,
    required VoidCallback onBusinessSaved,
  }) =>
      [
        GoRoute(
          path: basePath,
          name: settingsName,
          pageBuilder: (context, state) => NoTransitionPage<void>(
            key: state.pageKey,
            child: hubBuilder(context),
          ),
          routes: [
            GoRoute(
              path: businessPath,
              name: businessName,
              pageBuilder: (context, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: BlocProvider(
                  create: (_) => GetIt.instance<BusinessSettingsBloc>()
                    ..add(const BusinessSettingsLoadRequested()),
                  child: BlocListener<BusinessSettingsBloc,
                      BusinessSettingsState>(
                    listenWhen: (previous, current) => current.justSaved,
                    listener: (context, state) => onBusinessSaved(),
                    child: const BusinessSettingsPage(),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: devicesPath,
              name: devicesName,
              pageBuilder: (context, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: DeviceManagementPage(
                  devices: const [],
                  pairingCode: 'DEMO-01',
                  onRoleChanged: (_, __) {},
                  onRevoke: (_) {},
                  onRefreshPairingCode: () {},
                ),
              ),
            ),
          ],
        ),
      ];
}
