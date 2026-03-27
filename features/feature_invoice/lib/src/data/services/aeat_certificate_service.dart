import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/services.dart';
import 'package:mollar_core/mollar_core.dart';

/// Configures Dio with a TLS client certificate for AEAT mTLS authentication.
///
/// AEAT's SOAP endpoint requires mutual TLS — the client must present a
/// valid Spanish digital certificate (FNMT, DNIe, etc.) in PKCS#12 format.
///
/// Think of this like OkHttp's `sslSocketFactory` + `X509TrustManager` in
/// Android — it configures the underlying HTTP client's SSL context.
class AeatCertificateService {
  AeatCertificateService({
    required String certAssetPath,
    required String certPassword,
  })  : _certAssetPath = certAssetPath,
        _certPassword = certPassword;

  final String _certAssetPath;
  final String _certPassword;

  /// Configures [dio] to use the client certificate for mTLS.
  ///
  /// Must be called once at startup, before any AEAT submissions.
  Future<void> configureDio(Dio dio) async {
    try {
      final certBytes = await _loadCertificate();
      if (certBytes == null) {
        AppLogger.instance.warning(
          'No AEAT certificate found at $_certAssetPath — '
          'submissions will fail with TLS errors',
          tag: 'AeatCert',
        );
        return;
      }

      // withTrustedRoots: true → includes system CA certs so AEAT's
      // server TLS certificate is trusted alongside our client cert.
      final context = SecurityContext(withTrustedRoots: true)
        ..useCertificateChainBytes(certBytes, password: _certPassword)
        ..usePrivateKeyBytes(certBytes, password: _certPassword);

      final adapter = IOHttpClientAdapter(
        createHttpClient: () => HttpClient(context: context),
      );

      dio.httpClientAdapter = adapter;

      AppLogger.instance.info(
        'AEAT client certificate configured successfully',
        tag: 'AeatCert',
      );
    } on TlsException catch (e) {
      AppLogger.instance.warning(
        'Failed to load AEAT certificate (wrong password?): $e',
        tag: 'AeatCert',
      );
    } on Exception catch (e) {
      AppLogger.instance.warning(
        'Failed to configure AEAT certificate: $e',
        tag: 'AeatCert',
      );
    }
  }

  Future<Uint8List?> _loadCertificate() async {
    try {
      // Try loading from Flutter assets first
      final data = await rootBundle.load(_certAssetPath);
      return data.buffer.asUint8List();
    } on Exception {
      // Asset not found — cert not bundled
      return null;
    }
  }
}
