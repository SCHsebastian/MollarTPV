import 'package:mollar_core/mollar_core.dart';

class CategoryUpdated extends DomainEvent {
  CategoryUpdated({
    required this.categoryId,
    required this.categoryName,
  }) : super(aggregateId: categoryId, aggregateType: 'Category');

  final String categoryId;
  final String categoryName;

  @override
  String get eventType => 'CategoryUpdated';

  @override
  Map<String, dynamic> toPayload() => {
        'categoryId': categoryId,
        'categoryName': categoryName,
      };
}
