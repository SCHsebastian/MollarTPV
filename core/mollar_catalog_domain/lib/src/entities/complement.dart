import 'package:freezed_annotation/freezed_annotation.dart';

part 'complement.freezed.dart';

/// Domain entity representing a complement (add-on/modifier) for a product.
///
/// Complements belong to a [categoryId] and are ordered by [sortOrder].
/// [ticketName] is the abbreviated name printed on receipts.
@freezed
abstract class Complement with _$Complement {
  const factory Complement({
    required String id,
    required String name,
    required String ticketName,
    required double price,
    required String categoryId,
    required int sortOrder,
  }) = _Complement;
}
