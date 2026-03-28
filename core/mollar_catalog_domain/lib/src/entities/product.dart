import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

import 'package:mollar_catalog_domain/src/value_objects/product_name.dart';

part 'product.freezed.dart';

/// Domain entity representing a sellable product in the catalog.
///
/// [pvp] is the tax-inclusive price (Precio de Venta al Público).
/// [ticketName] is the abbreviated name printed on receipts.
@freezed
abstract class Product with _$Product {
  const factory Product({
    required String id,

    /// Nombre del producto.
    required ProductName name,
    required String ticketName,

    /// Precio de Venta al Público (PVP), impuestos incluidos.
    required Money pvp,

    /// Tipo de IVA aplicable.
    required IvaType ivaType,
    String? categoryId,
    String? imagePath,
    String? barcode,
  }) = _Product;

  const Product._();

  /// Returns [ticketName] if non-empty, otherwise falls back to
  /// [name.value]. Used on receipts where a shorter label is preferred.
  String get effectiveTicketName =>
      ticketName.trim().isNotEmpty ? ticketName : name.value;

  /// Whether this product belongs to a category.
  bool get hasCategory => categoryId != null;

  /// Whether this product has a barcode assigned.
  bool get hasBarcode => barcode != null && barcode!.isNotEmpty;
}
