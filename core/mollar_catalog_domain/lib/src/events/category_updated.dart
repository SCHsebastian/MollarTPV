import 'package:mollar_core/mollar_core.dart';

class CategoryUpdated extends DomainEvent {
  CategoryUpdated({
    required this.categoryId,
    required this.categoryName,
  }) : super(aggregateId: categoryId, aggregateType: 'Category');

  CategoryUpdated.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.categoryId,
    required this.categoryName,
  }) : super.reconstruct();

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
