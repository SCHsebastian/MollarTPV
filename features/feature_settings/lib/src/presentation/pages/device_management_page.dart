import 'package:flutter/material.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Owner-only screen listing registered devices with role management.
class DeviceManagementPage extends StatelessWidget {
  const DeviceManagementPage({
    required this.devices,
    required this.pairingCode,
    required this.onRoleChanged,
    required this.onRevoke,
    required this.onRefreshPairingCode,
    super.key,
  });

  final List<Device> devices;
  final String? pairingCode;
  final void Function(String deviceId, DeviceRole role) onRoleChanged;
  final void Function(String deviceId) onRevoke;
  final VoidCallback onRefreshPairingCode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.devicesTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (pairingCode != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      context.l10n.devicesPairingCode,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      pairingCode!,
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 8,
                          ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: onRefreshPairingCode,
                      child: Text(context.l10n.devicesGenerateCode),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          ...devices.map(
            (device) => Card(
              child: ListTile(
                leading: Icon(_platformIcon(device.platform)),
                title: Text(device.deviceName.value),
                subtitle: Text(
                  '${device.deviceId.value} · ${device.role.name} · '
                  '${context.l10n.devicesSeenLabel(
                    _formatLastSeen(context, device.lastSeenAt),
                  )}',
                ),
                trailing: device.role == DeviceRole.owner
                    ? null
                    : PopupMenuButton<String>(
                        onSelected: (action) {
                          if (action == 'revoke') {
                            onRevoke(device.deviceId.value);
                          } else {
                            onRoleChanged(
                              device.deviceId.value,
                              DeviceRole.values.byName(action),
                            );
                          }
                        },
                        itemBuilder: (ctx) => [
                          PopupMenuItem(
                            value: 'manager',
                            child: Text(ctx.l10n.devicesRoleManager),
                          ),
                          PopupMenuItem(
                            value: 'terminal',
                            child: Text(ctx.l10n.devicesRoleTerminal),
                          ),
                          PopupMenuItem(
                            value: 'revoke',
                            child: Text(
                              ctx.l10n.devicesRevoke,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _platformIcon(String platform) {
    return switch (platform) {
      'ios' => Icons.phone_iphone,
      'android' => Icons.phone_android,
      'macos' => Icons.laptop_mac,
      'windows' => Icons.laptop_windows,
      _ => Icons.devices,
    };
  }

  String _formatLastSeen(BuildContext context, DateTime lastSeen) {
    final l10n = context.l10n;
    final diff = DateTime.now().difference(lastSeen);
    if (diff.inMinutes < 1) return l10n.devicesLastSeenNow;
    if (diff.inHours < 1) {
      return l10n.devicesLastSeenMinutes(diff.inMinutes.toString());
    }
    if (diff.inDays < 1) {
      return l10n.devicesLastSeenHours(diff.inHours.toString());
    }
    return l10n.devicesLastSeenDays(diff.inDays.toString());
  }
}
