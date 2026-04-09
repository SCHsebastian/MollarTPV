import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Main settings screen with navigation tiles and app preferences.
///
/// Receives [themeMode], [locale], [onThemeModeChanged], and
/// [onLocaleChanged] from the router so it doesn't need to import app/.
class SettingsHubPage extends StatelessWidget {
  const SettingsHubPage({
    required this.themeMode,
    required this.locale,
    required this.onThemeModeChanged,
    required this.onLocaleChanged,
    required this.supportedLocales,
    super.key,
  });

  final ThemeMode themeMode;
  final Locale locale;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<Locale> onLocaleChanged;
  final List<Locale> supportedLocales;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Business data ---
          Card(
            child: ListTile(
              leading: const Icon(Icons.business),
              title: Text(l10n.settingsBusinessData),
              subtitle: Text(l10n.settingsBusinessDataSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.goNamed('settings-business'),
            ),
          ),
          const SizedBox(height: 16),

          // --- Language ---
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(l10n.settingsLanguage),
              trailing: DropdownButton<Locale>(
                value: locale,
                underline: const SizedBox.shrink(),
                onChanged: (v) {
                  if (v != null) onLocaleChanged(v);
                },
                items: supportedLocales.map((loc) {
                  return DropdownMenuItem(
                    value: loc,
                    child: Text(_localeLabel(loc)),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // --- Theme mode ---
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.palette),
                      const SizedBox(width: 16),
                      Text(
                        l10n.settingsTheme,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text(l10n.settingsThemeLight),
                        icon: const Icon(Icons.light_mode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text(l10n.settingsThemeDark),
                        icon: const Icon(Icons.dark_mode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text(l10n.settingsThemeSystem),
                        icon: const Icon(Icons.settings_brightness),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (selected) {
                      onThemeModeChanged(selected.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          // TODO(multi-device): re-enable when LAN sync is ready
          // const SizedBox(height: 16),
          // Card(
          //   child: ListTile(
          //     leading: const Icon(Icons.devices),
          //     title: const Text('Dispositivos'),
          //     subtitle: const Text(
          //       'Gestionar dispositivos de la red local',
          //     ),
          //     trailing: const Icon(Icons.chevron_right),
          //     onTap: () => context.goNamed('settings-devices'),
          //   ),
          // ),
          const SizedBox(height: 16),

          // --- Join network (client pairing) ---
          Card(
            child: ListTile(
              leading: const Icon(Icons.wifi_find),
              title: Text(l10n.pairingTitle),
              subtitle: const Text(
                'Conectar este dispositivo a un TPV existente',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.goNamed('settings-pairing'),
            ),
          ),
        ],
      ),
    );
  }

  String _localeLabel(Locale locale) {
    return switch (locale.languageCode) {
      'es' => 'Español',
      'en' => 'English',
      'ca' => 'Català',
      _ => locale.languageCode,
    };
  }
}
