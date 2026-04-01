import 'package:mollar_core/mollar_core.dart';

class ProductCreated extends DomainEvent {
  ProductCreated({
    required this.productId,
    required this.productName,
    required this.pvp,
  }) : super(aggregateId: productId, aggregateType: 'Product');

  ProductCreated.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.productId,
    required this.productName,
    required this.pvp,
  }) : super.reconstruct();

  final String productId;
  final String productName;
  final double pvp;

  @override
  String get eventType => 'ProductCreated';

  @override
  Map<String, dynamic> toPayload() => {
        'productId': productId,
        'productName': productName,
        'pvp': pvp,
      };
}
