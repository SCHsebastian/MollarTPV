import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/src/dev/dev_seed_bloc.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';

/// Available seed templates with their display info.
enum SeedTemplate {
  peluqueria(
    label: 'Peluquería Demo',
    subtitle: '4 categorías, 12 productos, 2 clientes',
    assetPath: 'assets/seeds/peluqueria_demo.json',
    icon: Icons.content_cut,
  ),
  cafeteria(
    label: 'Cafetería Demo',
    subtitle: '4 categorías, 12 productos, 2 clientes',
    assetPath: 'assets/seeds/cafeteria_demo.json',
    icon: Icons.local_cafe,
  ),
  mix(
    label: 'Mix Demo',
    subtitle: '5 categorías, 15 productos, 3 clientes',
    assetPath: 'assets/seeds/mix_demo.json',
    icon: Icons.shuffle,
  );

  const SeedTemplate({
    required this.label,
    required this.subtitle,
    required this.assetPath,
    required this.icon,
  });

  final String label;
  final String subtitle;
  final String assetPath;
  final IconData icon;
}

class DevSeedPage extends StatelessWidget {
  const DevSeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<DevSeedBloc, DevSeedState>(
      listener: (context, state) {
        switch (state) {
          case DevSeedSuccess():
            GetIt.instance<OnboardingGuard>().markConfigured();
            context.go('/');
          case DevSeedError(:final message):
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          case _:
            break;
        }
      },
      child: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: BlocBuilder<DevSeedBloc, DevSeedState>(
                builder: (context, state) {
                  final loadingState =
                      state is DevSeedLoading ? state : null;
                  final isLoading = loadingState != null;
                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(
                            Icons.developer_mode,
                            size: 48,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Dev Seed Setup',
                            style: Theme.of(context).textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Populate the app with sample data',
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),

                          // --- Templates ---
                          Text(
                            'Templates',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          for (final template in SeedTemplate.values) ...[
                            _TemplateCard(
                              template: template,
                              enabled: !isLoading,
                              onTap: () => context.read<DevSeedBloc>().add(
                                    TemplateSeedRequested(template.assetPath),
                                  ),
                            ),
                            const SizedBox(height: 8),
                          ],

                          const SizedBox(height: 16),

                          // --- Custom JSON ---
                          Text(
                            'Custom',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed:
                                isLoading ? null : () => _importJson(context),
                            icon: const Icon(Icons.file_open),
                            label: const Text('Import from JSON'),
                          ),

                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 16),

                          // --- Skip ---
                          TextButton(
                            onPressed: isLoading
                                ? null
                                : () => context.go('/settings/business'),
                            child: const Text('Skip — start empty'),
                          ),

                          // --- Loading indicator ---
                          if (isLoading) ...[
                            const SizedBox(height: 24),
                            const Center(child: CircularProgressIndicator()),
                            const SizedBox(height: 8),
                            Text(
                              'Seeding ${loadingState.templateName}...',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _importJson(BuildContext context) async {
    final controller = TextEditingController();
    final json = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Paste JSON'),
        content: TextField(
          controller: controller,
          maxLines: 10,
          decoration: const InputDecoration(
            hintText: 'Paste your seed JSON here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (json != null && json.isNotEmpty && context.mounted) {
      context.read<DevSeedBloc>().add(JsonStringSeedRequested(json));
    }
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.enabled,
    required this.onTap,
  });

  final SeedTemplate template;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(template.icon),
        title: Text(template.label),
        subtitle: Text(template.subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        enabled: enabled,
        onTap: onTap,
      ),
    );
  }
}
