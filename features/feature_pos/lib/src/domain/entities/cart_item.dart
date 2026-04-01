import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

part 'cart_item.freezed.dart';

/// A single item (or item group with complements) in the POS cart.
///
/// Three modes:
/// 1. **Catalog product**: [product] is set, ad-hoc fields are null.
/// 2. **Ad-hoc item**: [product] is null, [adHocName]/[adHocPrice]/[adHocIvaType] are set.
/// 3. **With complements**: [complements] is non-empty.
@freezed
abstract class CartItem with _$CartItem {
  const factory CartItem({
    required int quantity,

    /// The catalog product. Null for ad-hoc items.
    Product? product,

    /// Name for ad-hoc items (when product is null).
    String? adHocName,

    /// Price for ad-hoc items (when product is null).
    Money? adHocPrice,

    /// IVA type for ad-hoc items (when product is null).
    IvaType? adHocIvaType,

    /// Optional price override for catalog products.
    Money? priceOverride,

    /// Selected complements for this item. Empty = no extras.
    @Default([]) List<Complement> complements,
  }) = _CartItem;

  const CartItem._();

  /// Display name — product name or ad-hoc name.
  String get displayName => product?.name.value ?? adHocName ?? '';

  /// Effective unit price of the base item (before complements).
  Money get unitPrice =>
      priceOverride ?? product?.pvp ?? adHocPrice ?? Money.zero;

  /// IVA type — from product or ad-hoc.
  IvaType get ivaType => product?.ivaType ?? adHocIvaType ?? IvaType.general;

  /// Sum of complement prices per unit.
  /// Note: Complement.price is still double, so convert here.
  Money get complementsUnitPrice => complements.fold<Money>(
        Money.zero,
        (sum, c) => sum + Money.fromTrusted(c.price),
      );

  /// Total price per unit including complements.
  Money get unitPriceWithComplements => unitPrice + complementsUnitPrice;

  /// Line total (tax-inclusive) — (base + complements) * quantity.
  Money get lineTotal =>
      Money.fromTrusted(unitPriceWithComplements.value * quantity);

  /// Tax amount for the entire group (base + complements).
  Money get taxAmount => Money.fromTrusted(
        lineTotal.value - (lineTotal.value / (1 + ivaType.rate / 100)),
      );

  /// Whether this is an ad-hoc (free-form) item.
  bool get isAdHoc => product == null;

  /// Whether this item has a price override.
  bool get hasPriceOverride => priceOverride != null;

  /// Unique key for cart deduplication.
  /// Catalog products without complements use productId.
  /// Ad-hoc items and items with complements are never deduplicated.
  String? get deduplicationKey =>
      product != null && complements.isEmpty ? product!.id : null;
}
