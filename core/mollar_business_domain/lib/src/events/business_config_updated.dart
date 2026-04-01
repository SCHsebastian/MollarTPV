import 'package:mollar_core/mollar_core.dart';

/// Emitted when the business configuration is updated after initial setup.
class BusinessConfigUpdated extends DomainEvent {
  BusinessConfigUpdated({
    required this.nif,
  }) : super(aggregateId: 'singleton', aggregateType: 'BusinessConfig');

  BusinessConfigUpdated.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.nif,
  }) : super.reconstruct();

  final String nif;

  @override
  String get eventType => 'BusinessConfigUpdated';

  @override
  Map<String, dynamic> toPayload() => {
        'nif': nif,
      };
}
