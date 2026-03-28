import 'package:mollar_core/mollar_core.dart';

class CategoryCreated extends DomainEvent {
  CategoryCreated({
    required this.categoryId,
    required this.categoryName,
  }) : super(aggregateId: categoryId, aggregateType: 'Category');

  final String categoryId;
  final String categoryName;

  @override
  String get eventType => 'CategoryCreated';

  @override
  Map<String, dynamic> toPayload() => {
        'categoryId': categoryId,
        'categoryName': categoryName,
      };
}
