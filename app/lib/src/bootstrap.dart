import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_design_system/mollar_design_system.dart';
import 'package:mollar_network/mollar_network.dart';
import 'package:mollar_tpv/src/app.dart';
import 'package:mollar_tpv/src/di/injection.dart';
import 'package:mollar_tpv/src/logger/logging_bloc_observer.dart';
import 'package:mollar_tpv/src/preferences/app_preferences.dart';
import 'package:mollar_tpv/src/router/app_router.dart';
import 'package:mollar_tpv/src/router/device_enrollment_guard.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared bootstrap for all environment entry points.
///
/// Each `main_*.dart` calls this with the appropriate [AppEnvironment].
Future<void> bootstrap(AppEnvironment environment) async {
  WidgetsFlutterBinding.ensureInitialized();

  AppTypography.configureOfflineFonts();

  // Initialize logger — ConsoleLogger for debug builds, silent for release.
  if (kDebugMode) {
    AppLogger.init(ConsoleLogger());
    Bloc.observer = LoggingBlocObserver();
  }
  AppLogger.instance.info(
    'Starting Mollar TPV (${environment.name})',
    tag: 'Bootstrap',
  );

  final config = EnvironmentConfig.fromEnvironment(environment);
  await initDependencies(config: config);

  // Replay any events that were persisted but not dispatched before a crash.
  await sl<EventBus>().replayUndispatched();

  final prefs = AppPreferences(
    prefs: await SharedPreferences.getInstance(),
  );

  final deviceEnrollmentGuard = sl<DeviceEnrollmentGuard>();
  final onboardingGuard = sl<OnboardingGuard>();
  await Future.wait([
    deviceEnrollmentGuard.check(),
    onboardingGuard.check(),
  ]);
  AppRouter.init(
    onboardingGuard,
    deviceEnrollmentGuard,
    config: sl<EnvironmentConfig>(),
  );

  runApp(App(preferences: prefs));
}
