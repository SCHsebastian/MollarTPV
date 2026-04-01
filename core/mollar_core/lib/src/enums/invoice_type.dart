// core/mollar_core/lib/src/enums/invoice_type.dart

/// Spanish invoice types per Verifactu regulation.
///
/// - [f1]: Factura completa — requires client data (NIF + name).
/// - [f2]: Factura simplificada (ticket) — anonymous, max 3,000€.
/// - [f3]: Factura emitida como sustitutiva — replacement invoice.
/// - [r1]: Factura rectificativa — corrects an F1 invoice.
/// - [r5]: Factura rectificativa simplificada — corrects an F2 invoice.
enum InvoiceType { f1, f2, f3, r1, r5 }
