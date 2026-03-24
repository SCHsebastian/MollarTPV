import 'package:mollar_network/src/environment.dart';

/// Centralized URL configuration per environment.
///
/// All external URLs used by the app are defined here.
/// To add a new URL, add a field + entry in each environment's map.
class EnvironmentConfig {
  const EnvironmentConfig._({
    required this.environment,
    required this.aeatQrBaseUrl,
    required this.aeatSubmissionUrl,
    required this.enableLogging,
  });

  /// Creates the config for the given [environment].
  factory EnvironmentConfig.fromEnvironment(AppEnvironment environment) {
    return _configs[environment]!;
  }

  /// Current environment.
  final AppEnvironment environment;

  /// AEAT QR verification base URL.
  final String aeatQrBaseUrl;

  /// AEAT invoice submission endpoint (SOAP/REST — used in SP7+).
  final String aeatSubmissionUrl;

  /// Whether to enable network request logging.
  final bool enableLogging;

  /// Convenience: is this a production build?
  bool get isProduction => environment == AppEnvironment.pro;

  static const _configs = {
    AppEnvironment.dev: EnvironmentConfig._(
      environment: AppEnvironment.dev,
      aeatQrBaseUrl: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR',
      aeatSubmissionUrl: 'http://localhost:8080/api/verifactu',
      enableLogging: true,
    ),
    AppEnvironment.stage: EnvironmentConfig._(
      environment: AppEnvironment.stage,
      aeatQrBaseUrl: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR',
      aeatSubmissionUrl:
          'https://prewww2.aeat.es/wlpl/TIKE-CONT/SusistemaVNT',
      enableLogging: true,
    ),
    AppEnvironment.pre: EnvironmentConfig._(
      environment: AppEnvironment.pre,
      aeatQrBaseUrl: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR',
      aeatSubmissionUrl:
          'https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroVNT',
      enableLogging: true,
    ),
    AppEnvironment.pro: EnvironmentConfig._(
      environment: AppEnvironment.pro,
      aeatQrBaseUrl: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR',
      aeatSubmissionUrl:
          'https://prewww2.aeat.es/wlpl/TIKE-CONT/SuministroVNT',
      enableLogging: false,
    ),
  };
}
