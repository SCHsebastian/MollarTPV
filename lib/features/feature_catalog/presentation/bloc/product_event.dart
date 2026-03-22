import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';

part 'product_event.freezed.dart';

@freezed
sealed class ProductEvent with _$ProductEvent {
  const factory ProductEvent.loadRequested({String? categoryId}) =
      ProductsLoadRequested;

  const factory ProductEvent.refreshRequested() = ProductsRefreshRequested;

  const factory ProductEvent.createRequested({
    required String name,
    required double pvp,
    required IvaType ivaType,
    String? ticketName,
    String? categoryId,
    String? imagePath,
    String? barcode,
  }) = ProductCreateRequested;

  const factory ProductEvent.updateRequested({
    required Product product,
  }) = ProductUpdateRequested;

  const factory ProductEvent.deleteRequested({
    required String productId,
  }) = ProductDeleteRequested;
}
