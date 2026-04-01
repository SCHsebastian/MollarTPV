import 'package:equatable/equatable.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

enum CategoryStatus { initial, loading, success, failure }

enum CatalogAction { created, updated, deleted }

class CategoryState extends Equatable {
  const CategoryState({
    this.status = CategoryStatus.initial,
    this.categories = const [],
    this.failure,
    this.lastAction,
  });

  final CategoryStatus status;
  final List<Category> categories;
  final Failure? failure;
  final CatalogAction? lastAction;

  bool get isLoading => status == CategoryStatus.loading;
  bool get hasFailure => status == CategoryStatus.failure && failure != null;

  CategoryState copyWith({
    CategoryStatus? status,
    List<Category>? categories,
    Failure? Function()? failure,
    CatalogAction? Function()? lastAction,
  }) {
    return CategoryState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      failure: failure != null ? failure() : this.failure,
      lastAction: lastAction != null ? lastAction() : this.lastAction,
    );
  }

  @override
  List<Object?> get props => [status, categories, failure, lastAction];
}
