import 'package:mollar_core/mollar_core.dart';

class ProductUpdated extends DomainEvent {
  ProductUpdated({
    required this.productId,
    required this.productName,
  }) : super(aggregateId: productId, aggregateType: 'Product');

  ProductUpdated.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.productId,
    required this.productName,
  }) : super.reconstruct();

  final String productId;
  final String productName;

  @override
  String get eventType => 'ProductUpdated';

  @override
  Map<String, dynamic> toPayload() => {
        'productId': productId,
        'productName': productName,
      };
}
