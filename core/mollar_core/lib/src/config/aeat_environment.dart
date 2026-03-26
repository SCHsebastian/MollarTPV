/// AEAT environment configuration for Verifactu compliance.
///
/// Controlled via `--dart-define=AEAT_ENV=sandbox|production`.
/// Defaults to sandbox for debug builds.
///
/// Usage:
/// ```dart
/// const env = AeatEnvironment.fromDefine();
/// print(env.qrBaseUrl);   // sandbox or production URL
/// print(env.soapEndpoint); // SOAP submission URL
/// ```
enum AeatEnvironment {
  sandbox(
    qrBaseUrl: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR',
    soapEndpoint:
        'https://prewww1.aeat.es/wlpl/TIKE-CONT/ws/SistemaFacturacion/VerifactuSOAP',
  ),
  production(
    qrBaseUrl:
        'https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQR',
    soapEndpoint:
        'https://www1.agenciatributaria.gob.es/wlpl/TIKE-CONT/ws/SistemaFacturacion/VerifactuSOAP',
  );

  const AeatEnvironment({
    required this.qrBaseUrl,
    required this.soapEndpoint,
  });

  /// AEAT QR verification base URL.
  final String qrBaseUrl;

  /// AEAT SOAP submission endpoint.
  final String soapEndpoint;

  /// Resolves the environment from `--dart-define=AEAT_ENV=...`.
  ///
  /// Defaults to [sandbox] when the define is absent or unrecognised.
  static AeatEnvironment fromDefine() {
    const envValue = String.fromEnvironment('AEAT_ENV');
    return envValue == 'production'
        ? AeatEnvironment.production
        : AeatEnvironment.sandbox;
  }
}
