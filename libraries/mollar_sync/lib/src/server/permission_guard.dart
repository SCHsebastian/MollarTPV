import 'package:mollar_device_domain/mollar_device_domain.dart';

class PermissionGuard {
  const PermissionGuard();

  static const _invoiceTables = {
    'invoices',
    'invoice_line_items',
    'invoice_tax_breakdowns',
    'invoice_counters',
    'invoice_hashes',
    'invoice_payments',
  };
  static const _managerTables = {
    'products',
    'categories',
    'complements',
    'clients',
  };

  bool canWrite(DeviceRole role, String tableName) {
    if (_invoiceTables.contains(tableName)) return true;
    return switch (role) {
      DeviceRole.owner => true,
      DeviceRole.manager => _managerTables.contains(tableName),
      DeviceRole.terminal => false,
    };
  }

  Map<String, List<Map<String, dynamic>>> filterDelta(
    DeviceRole role,
    Map<String, List<Map<String, dynamic>>> tables,
  ) {
    return {
      for (final entry in tables.entries)
        if (canWrite(role, entry.key)) entry.key: entry.value,
    };
  }
}
