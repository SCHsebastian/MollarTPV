import 'package:mollar_core/mollar_core.dart';

/// Emitted when the business configuration is set up for the first time.
class BusinessConfigured extends DomainEvent {
  BusinessConfigured({
    required this.nif,
    required this.nombreRazon,
  }) : super(aggregateId: 'singleton', aggregateType: 'BusinessConfig');

  BusinessConfigured.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.nif,
    required this.nombreRazon,
  }) : super.reconstruct();

  final String nif;
  final String nombreRazon;

  @override
  String get eventType => 'BusinessConfigured';

  @override
  Map<String, dynamic> toPayload() => {
        'nif': nif,
        'nombreRazon': nombreRazon,
      };
}
