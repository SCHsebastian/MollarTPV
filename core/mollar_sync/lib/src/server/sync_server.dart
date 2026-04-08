import 'dart:convert';
import 'dart:io';

import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/src/engine/delta_builder.dart';
import 'package:mollar_sync/src/engine/merge_strategy.dart';
import 'package:mollar_sync/src/server/permission_guard.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

typedef TableReader
    = Future<List<Map<String, dynamic>>> Function(String tableName);
typedef TableWriter = Future<void> Function(
  String tableName,
  List<Map<String, dynamic>> rows,
);
typedef RoleLookup = Future<DeviceRole?> Function(String deviceId);

class SyncServer {
  SyncServer({
    required TableReader tableReader,
    required TableWriter tableWriter,
    required RoleLookup roleLookup,
    this.port = 8642,
  })  : _tableReader = tableReader,
        _tableWriter = tableWriter,
        _roleLookup = roleLookup;

  final TableReader _tableReader;
  final TableWriter _tableWriter;
  final RoleLookup _roleLookup;
  final int port;

  final _deltaBuilder = const DeltaBuilder();
  final _mergeStrategy = const MergeStrategy();
  final _permissionGuard = const PermissionGuard();

  HttpServer? _server;

  static const syncableTables = [
    'categories',
    'products',
    'complements',
    'clients',
    'business_configs',
    'invoices',
    'invoice_line_items',
    'invoice_tax_breakdowns',
    'invoice_counters',
    'invoice_hashes',
    'invoice_payments',
  ];

  Future<void> start() async {
    final router = Router()
      ..get('/sync/delta', _handleDelta)
      ..post('/sync/push', _handlePush)
      ..get('/sync/health', _handleHealth);

    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addHandler(router.call);

    _server = await shelf_io.serve(
      handler,
      InternetAddress.anyIPv4,
      port,
    );
    AppLogger.instance.info(
      'Sync server started on port $port',
      tag: 'SyncServer',
    );
  }

  Future<void> stop() async {
    await _server?.close();
    _server = null;
    AppLogger.instance.info('Sync server stopped', tag: 'SyncServer');
  }

  Future<Response> _handleDelta(Request request) async {
    try {
      final sinceParam = request.url.queryParameters['since'];
      if (sinceParam == null) {
        return Response(400, body: '{"error": "missing since parameter"}');
      }
      final since =
          DateTime.fromMillisecondsSinceEpoch(int.parse(sinceParam));
      final allRows = <String, List<Map<String, dynamic>>>{};
      for (final table in syncableTables) {
        allRows[table] = await _tableReader(table);
      }
      final delta = _deltaBuilder.buildDelta(allRows: allRows, since: since);
      return Response.ok(
        jsonEncode(delta.toJson()),
        headers: {'content-type': 'application/json'},
      );
    } on Exception catch (e) {
      return Response.internalServerError(body: '{"error": "$e"}');
    }
  }

  Future<Response> _handlePush(Request request) async {
    try {
      final body = await request.readAsString();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final deviceId = json['deviceId'] as String;
      final tables = (json['tables'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(
          k,
          (v as List<dynamic>).cast<Map<String, dynamic>>(),
        ),
      );

      final role = await _roleLookup(deviceId);
      if (role == null) {
        return Response.forbidden('{"error": "unknown device"}');
      }

      final allowed = _permissionGuard.filterDelta(role, tables);
      var accepted = 0;
      for (final entry in allowed.entries) {
        final localRows = await _tableReader(entry.key);
        final merged = _mergeStrategy.mergeTable(
          localRows: localRows,
          remoteRows: entry.value,
          primaryKey: 'id',
        );
        await _tableWriter(entry.key, merged);
        accepted += entry.value.length;
      }

      final rejected =
          tables.values.fold(0, (s, r) => s + r.length) - accepted;
      return Response.ok(
        jsonEncode({'accepted': accepted, 'rejected': rejected}),
        headers: {'content-type': 'application/json'},
      );
    } on Exception catch (e) {
      return Response.internalServerError(body: '{"error": "$e"}');
    }
  }

  Future<Response> _handleHealth(Request request) async {
    return Response.ok(
      jsonEncode({
        'status': 'ok',
        'timestamp': DateTime.now().toIso8601String(),
      }),
      headers: {'content-type': 'application/json'},
    );
  }
}
