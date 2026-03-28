import 'package:mollar_core/mollar_core.dart';

class CategoryDeleted extends DomainEvent {
  CategoryDeleted({
    required this.categoryId,
  }) : super(aggregateId: categoryId, aggregateType: 'Category');

  final String categoryId;

  @override
  String get eventType => 'CategoryDeleted';

  @override
  Map<String, dynamic> toPayload() => {
        'categoryId': categoryId,
      };
}
