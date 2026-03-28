import 'package:mollar_core/mollar_core.dart';

class ProductUpdated extends DomainEvent {
  ProductUpdated({
    required this.productId,
    required this.productName,
  }) : super(aggregateId: productId, aggregateType: 'Product');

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
