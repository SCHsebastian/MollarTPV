import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';

part 'product.freezed.dart';

/// Domain entity representing a sellable product in the catalog.
///
/// [pvp] is the tax-inclusive price (Precio de Venta al Público).
/// [ticketName] is the abbreviated name printed on receipts.
@freezed
abstract class Product with _$Product {
  const factory Product({
    required String id,
    required String name,
    required String ticketName,
    required double pvp,
    required IvaType ivaType,
    String? categoryId,
    String? imagePath,
    String? barcode,
  }) = _Product;
}
