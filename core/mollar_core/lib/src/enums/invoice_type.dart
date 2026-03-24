// core/mollar_core/lib/src/enums/invoice_type.dart

/// Spanish invoice types per Verifactu regulation.
///
/// - [f1]: Factura completa — requires client data (NIF + name).
/// - [f2]: Factura simplificada (ticket) — anonymous, max 3,000€.
enum InvoiceType { f1, f2 }
