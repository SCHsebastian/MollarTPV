import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/src/server/permission_guard.dart';

void main() {
  late PermissionGuard guard;

  setUp(() {
    guard = const PermissionGuard();
  });

  group('PermissionGuard', () {
    test('owner can write to all syncable tables', () {
      expect(guard.canWrite(DeviceRole.owner, 'products'), true);
      expect(guard.canWrite(DeviceRole.owner, 'categories'), true);
      expect(guard.canWrite(DeviceRole.owner, 'clients'), true);
      expect(guard.canWrite(DeviceRole.owner, 'business_configs'), true);
      expect(guard.canWrite(DeviceRole.owner, 'invoices'), true);
    });

    test('manager can write to catalog and clients', () {
      expect(guard.canWrite(DeviceRole.manager, 'products'), true);
      expect(guard.canWrite(DeviceRole.manager, 'categories'), true);
      expect(guard.canWrite(DeviceRole.manager, 'complements'), true);
      expect(guard.canWrite(DeviceRole.manager, 'clients'), true);
    });

    test('manager cannot write to business config', () {
      expect(
        guard.canWrite(DeviceRole.manager, 'business_configs'),
        false,
      );
    });

    test('terminal cannot write to shared tables', () {
      expect(guard.canWrite(DeviceRole.terminal, 'products'), false);
      expect(guard.canWrite(DeviceRole.terminal, 'categories'), false);
      expect(guard.canWrite(DeviceRole.terminal, 'complements'), false);
      expect(guard.canWrite(DeviceRole.terminal, 'clients'), false);
      expect(
        guard.canWrite(DeviceRole.terminal, 'business_configs'),
        false,
      );
    });

    test('all roles can write invoice tables', () {
      for (final role in DeviceRole.values) {
        expect(guard.canWrite(role, 'invoices'), true);
        expect(guard.canWrite(role, 'invoice_line_items'), true);
        expect(guard.canWrite(role, 'invoice_tax_breakdowns'), true);
        expect(guard.canWrite(role, 'invoice_counters'), true);
        expect(guard.canWrite(role, 'invoice_hashes'), true);
        expect(guard.canWrite(role, 'invoice_payments'), true);
      }
    });

    test('filterDelta removes unauthorized tables', () {
      final tables = {
        'products': [
          {'id': 'p1', 'name': 'test'},
        ],
        'invoices': [
          {'id': 'i1', 'total': 10.0},
        ],
        'business_configs': [
          {'id': 'c1', 'nif': '12345678A'},
        ],
      };
      final filtered = guard.filterDelta(DeviceRole.terminal, tables);
      expect(filtered.containsKey('products'), false);
      expect(filtered.containsKey('invoices'), true);
      expect(filtered.containsKey('business_configs'), false);
    });
  });
}
