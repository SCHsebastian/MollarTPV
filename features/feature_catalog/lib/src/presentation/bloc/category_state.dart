import 'package:equatable/equatable.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

enum CategoryStatus { initial, loading, success, failure }

class CategoryState extends Equatable {
  const CategoryState({
    this.status = CategoryStatus.initial,
    this.categories = const [],
    this.failure,
  });

  final CategoryStatus status;
  final List<Category> categories;
  final Failure? failure;

  bool get isLoading => status == CategoryStatus.loading;
  bool get hasFailure => status == CategoryStatus.failure && failure != null;

  CategoryState copyWith({
    CategoryStatus? status,
    List<Category>? categories,
    Failure? Function()? failure,
  }) {
    return CategoryState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [status, categories, failure];
}
