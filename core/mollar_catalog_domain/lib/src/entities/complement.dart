import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_catalog_domain/src/value_objects/complement_name.dart';
import 'package:mollar_core/mollar_core.dart';

part 'complement.freezed.dart';

/// Domain entity representing a complement (add-on/modifier) for a product.
///
/// Complements belong to a [categoryId] and are ordered by [sortOrder].
/// [ticketName] is the abbreviated name printed on receipts.
@freezed
abstract class Complement with _$Complement {
  const factory Complement({
    required String id,
    required ComplementName name,
    required String ticketName,
    required Money price,
    required String categoryId,
    required int sortOrder,
  }) = _Complement;
}
