import 'package:feature_settings/src/presentation/bloc/business_settings_bloc.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_event.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_state.dart';
import 'package:feature_settings/src/presentation/bloc/device_management_bloc.dart';
import 'package:feature_settings/src/presentation/bloc/device_management_event.dart';
import 'package:feature_settings/src/presentation/bloc/device_management_state.dart';
import 'package:feature_settings/src/presentation/pages/business_settings_page.dart';
import 'package:feature_settings/src/presentation/pages/device_management_page.dart';
import 'package:feature_settings/src/presentation/pages/pairing_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_sync/mollar_sync.dart';

abstract final class SettingsRoutes {
  static const String basePath = '/settings';
  static const String settingsName = 'settings';

  static const String businessPath = 'business';
  static const String businessName = 'settings-business';

  static const String pairingPath = 'pairing';
  static const String pairingName = 'settings-pairing';


  static const String devicesPath = 'devices';
  static const String devicesName = 'settings-devices';

  /// Builds the settings route tree.
  ///
  /// [hubBuilder] provides the hub page widget; it receives a [BuildContext]
  /// so app-level providers (e.g. AppPreferences) can be read there.
  /// [onBusinessSaved] is called once after a successful business config save
  /// (used by the app to update the onboarding guard).
  /// [onPaired] is called when a client device successfully pairs with the hub.
  static List<RouteBase> routes({
    required WidgetBuilder hubBuilder,
    required VoidCallback onBusinessSaved,
    required void Function(DeviceInfo deviceInfo) onPaired,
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
              path: pairingPath,
              name: pairingName,
              pageBuilder: (context, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: PairingPage(onPaired: onPaired),
              ),
            ),
            GoRoute(
              path: devicesPath,
              name: devicesName,
              pageBuilder: (context, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: BlocProvider(
                  create: (_) => GetIt.instance<DeviceManagementBloc>()
                    ..add(const DevicesLoadRequested()),
                  child: BlocBuilder<DeviceManagementBloc,
                      DeviceManagementState>(
                    builder: (context, s) => DeviceManagementPage(
                      devices: s.devices,
                      pairingCode: s.pairingCode,
                      onRoleChanged: (id, role) => context
                          .read<DeviceManagementBloc>()
                          .add(DeviceRoleChanged(deviceId: id, role: role)),
                      onRevoke: (id) => context
                          .read<DeviceManagementBloc>()
                          .add(DeviceRevoked(deviceId: id)),
                      onRefreshPairingCode: () => context
                          .read<DeviceManagementBloc>()
                          .add(const PairingCodeRefreshRequested()),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ];
}
