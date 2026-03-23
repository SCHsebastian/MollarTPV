import 'package:flutter/foundation.dart';
import 'package:mollar_tpv/core/core_domain/repositories/business_config_repository.dart';

/// Guards navigation until a [BusinessConfig] has been saved.
///
/// Works with GoRouter's `redirect` + `refreshListenable` so that:
/// 1. On cold start, all non-settings routes redirect to `/settings`.
/// 2. After the user saves their config, [markConfigured] is called,
///    which notifies GoRouter to re-evaluate and let the user through.
class OnboardingGuard extends ChangeNotifier {
  OnboardingGuard({
    required BusinessConfigRepository repository,
  }) : _repository = repository;

  final BusinessConfigRepository _repository;

  bool _isConfigured = false;
  bool _checked = false;

  /// Whether the business config has been saved at least once.
  bool get isConfigured => _isConfigured;

  /// Whether the initial check has completed.
  bool get hasChecked => _checked;

  /// Checks the database for an existing config.
  /// Called once at app startup before [runApp].
  Future<void> check() async {
    final result = await _repository.getConfig();
    _isConfigured = result.fold(
      (_) => false,
      (config) => config != null,
    );
    _checked = true;
    notifyListeners();
  }

  /// Call after the user successfully saves their business config.
  void markConfigured() {
    _isConfigured = true;
    notifyListeners();
  }
}
