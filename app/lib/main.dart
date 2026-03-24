import 'package:mollar_network/mollar_network.dart';
import 'package:mollar_tpv/src/bootstrap.dart';

/// Default entry point — uses dev environment.
///
/// For other environments, use:
///   flutter run -t lib/main_dev.dart
///   flutter run -t lib/main_stage.dart
///   flutter run -t lib/main_pre.dart
///   flutter run -t lib/main_pro.dart
Future<void> main() => bootstrap(AppEnvironment.dev);
