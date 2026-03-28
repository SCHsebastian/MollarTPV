import 'package:mollar_core/mollar_core.dart';

class ProductDeleted extends DomainEvent {
  ProductDeleted({
    required this.productId,
  }) : super(aggregateId: productId, aggregateType: 'Product');

  final String productId;

  @override
  String get eventType => 'ProductDeleted';

  @override
  Map<String, dynamic> toPayload() => {
        'productId': productId,
      };
}
