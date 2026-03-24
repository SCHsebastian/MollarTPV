/// Spanish IVA (VAT) tax types as defined by law.
///
/// These rates are fixed by Spanish tax legislation.
/// Stored in the database as the enum `.name` string.
enum IvaType {
  general(21),
  reducido(10),
  superreducido(4),
  exento(0);

  const IvaType(this.rate);

  /// The tax rate as a percentage (e.g., 21.0 for 21%).
  final double rate;
}
