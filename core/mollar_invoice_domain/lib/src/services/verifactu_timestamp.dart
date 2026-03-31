/// Pure domain service that formats DateTime values for Verifactu records.
///
/// The `FechaHoraHusoGenRegistro` field in Verifactu requires ISO 8601
/// with explicit timezone offset (e.g., `2027-01-15T19:20:30+01:00`).
///
/// Stateless, no side effects — deterministic for any given input.
class VerifactuTimestamp {
  const VerifactuTimestamp._();

  /// Formats a [DateTime] as ISO 8601 with timezone offset.
  ///
  /// Converts to local time first (Drift stores UTC), then appends
  /// the timezone offset in `±HH:MM` format.
  ///
  /// Example: `2027-01-15T19:20:30+01:00`
  static String format(DateTime dateTime) {
    final local = dateTime.toLocal();
    final offset = local.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.inHours.abs().toString().padLeft(2, '0');
    final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    final iso = local.toIso8601String().split('.').first;
    return '$iso$sign$hours:$minutes';
  }
}
