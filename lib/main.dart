import 'package:flutter/material.dart';
import 'package:mollar_tpv/app/app.dart';
import 'package:mollar_tpv/app/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const App());
}
