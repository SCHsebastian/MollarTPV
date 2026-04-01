import 'package:mollar_core/mollar_core.dart';

class CategoryDeleted extends DomainEvent {
  CategoryDeleted({
    required this.categoryId,
  }) : super(aggregateId: categoryId, aggregateType: 'Category');

  CategoryDeleted.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.categoryId,
  }) : super.reconstruct();

  final String categoryId;

  @override
  String get eventType => 'CategoryDeleted';

  @override
  Map<String, dynamic> toPayload() => {
        'categoryId': categoryId,
      };
}
