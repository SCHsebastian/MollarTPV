import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';
import 'package:mollar_core/src/failures/failure.dart';

/// Validation errors for [Money].
///
/// [negative]: amount < 0.
/// [invalidFormat]: non-numeric string input (used in Phase 2 when
/// `Money.parse(String)` is added for text field input).
enum MoneyValidationError { negative, invalidFormat }

@immutable
final class Money {
  const Money._(this.value);

  final double value;

  static const Money zero = Money._(0.0);

  /// Smart constructor: validates the amount is a finite number.
  ///
  /// Negative amounts are allowed because rectificativa invoices (corrections)
  /// legitimately produce negative totals, tax breakdowns, and line amounts.
  static Either<ValidationFailure, Money> create(double amount) {
    if (amount.isNaN || amount.isInfinite) {
      return const Left(ValidationFailure(MoneyValidationError.invalidFormat));
    }
    return Right(Money._(amount));
  }

  /// Creates a [Money] that must be non-negative (e.g., for product prices).
  static Either<ValidationFailure, Money> createPositive(double amount) {
    if (amount < 0) {
      return const Left(ValidationFailure(MoneyValidationError.negative));
    }
    return create(amount);
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB,
  /// test fixtures). Throws if the value is NaN or infinite.
  static Money fromTrusted(double amount) {
    return create(amount).getOrElse((f) => throw StateError(f.message));
  }

  Money operator +(Money other) => Money._(value + other.value);
  Money operator -(Money other) => Money._(value - other.value);
  bool operator >(Money other) => value > other.value;
  bool operator >=(Money other) => value >= other.value;
  bool operator <(Money other) => value < other.value;
  bool operator <=(Money other) => value <= other.value;

  bool get isPositive => value > 0;
  bool get isNegative => value < 0;
  bool get isZero => value == 0;

  String toFixedString() => value.toStringAsFixed(2);

  @override
  String toString() => '${toFixedString()} EUR';

  @override
  bool operator ==(Object other) => other is Money && value == other.value;

  @override
  int get hashCode => value.hashCode;
}
