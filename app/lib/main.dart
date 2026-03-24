import 'package:flutter/material.dart';
import 'package:mollar_tpv/src/app.dart';
import 'package:mollar_tpv/src/di/injection.dart';
import 'package:mollar_tpv/src/preferences/app_preferences.dart';
import 'package:mollar_tpv/src/router/app_router.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();

  final prefs = AppPreferences(
    prefs: await SharedPreferences.getInstance(),
  );

  // Check if business config exists before building the router.
  final guard = sl<OnboardingGuard>();
  await guard.check();
  AppRouter.init(guard);

  runApp(App(preferences: prefs));
}
