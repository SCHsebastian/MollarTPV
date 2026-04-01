import 'package:equatable/equatable.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Status of the business settings screen.
enum BusinessSettingsStatus { initial, loading, success, failure }

/// Single data-class state for the business settings BLoC.
///
/// [justSaved] is `true` only immediately after a successful save.
/// The UI consumes it (e.g. snackbar) and subsequent emissions reset it.
class BusinessSettingsState extends Equatable {
  const BusinessSettingsState({
    this.status = BusinessSettingsStatus.initial,
    this.config,
    this.justSaved = false,
    this.error,
  });

  final BusinessSettingsStatus status;
  final BusinessConfig? config;

  /// True after a successful save -- consumed by BlocListener for snackbar.
  final bool justSaved;
  final Failure? error;

  bool get isLoading => status == BusinessSettingsStatus.loading;

  BusinessSettingsState copyWith({
    BusinessSettingsStatus? status,
    BusinessConfig? config,
    bool? justSaved,
    Failure? Function()? error,
  }) =>
      BusinessSettingsState(
        status: status ?? this.status,
        config: config ?? this.config,
        justSaved: justSaved ?? this.justSaved,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [status, config, justSaved, error];
}
