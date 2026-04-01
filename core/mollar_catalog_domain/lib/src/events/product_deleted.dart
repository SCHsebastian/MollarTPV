import 'package:mollar_core/mollar_core.dart';

class ProductDeleted extends DomainEvent {
  ProductDeleted({
    required this.productId,
  }) : super(aggregateId: productId, aggregateType: 'Product');

  ProductDeleted.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.productId,
  }) : super.reconstruct();

  final String productId;

  @override
  String get eventType => 'ProductDeleted';

  @override
  Map<String, dynamic> toPayload() => {
        'productId': productId,
      };
}
