import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/'
    'client_bloc.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/'
    'client_event.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/'
    'client_state.dart';
import 'package:mollar_tpv/features/feature_client/presentation/widgets/'
    'client_form_dialog.dart';

/// Main client list page with search and CRUD operations.
///
/// This page displays a searchable list of clients and allows
/// staff to create, edit, and delete clients.
class ClientListPage extends StatefulWidget {
  const ClientListPage({super.key});

  @override
  State<ClientListPage> createState() => _ClientListPageState();
}

class _ClientListPageState extends State<ClientListPage> {
  late final TextEditingController _searchCtrl;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
    context.read<ClientBloc>().add(const ClientsLoadRequested());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      context.read<ClientBloc>().add(ClientsSearchRequested(query: query));
    });
  }

  void _showClientDialog(Client? client) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => BlocProvider.value(
          value: context.read<ClientBloc>(),
          child: ClientFormDialog(client: client),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteClientWrapper(
    BuildContext context,
    Client client,
  ) async {
    await _confirmDeleteClient(client);
  }

  Future<void> _confirmDeleteClient(Client client) async {
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('¿Eliminar "${client.name}"?'),
        content: const Text(
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<ClientBloc>().add(ClientDeleteRequested(id: client.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Buscar clientes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<ClientBloc, ClientState>(
              builder: (context, state) {
                return switch (state) {
                  ClientInitial() || ClientLoading() => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ClientError(:final message) => Center(
                      child: Text(message),
                    ),
                  ClientSuccess(:final clients) => clients.isEmpty
                      ? const Center(
                          child: Text(
                            'Sin clientes.\nPulsa + para añadir.',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : _ClientListView(
                          clients: clients,
                          onEdit: _showClientDialog,
                          onDelete: _confirmDeleteClientWrapper,
                        ),
                };
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showClientDialog(null),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo cliente'),
      ),
    );
  }
}

class _ClientListView extends StatelessWidget {
  const _ClientListView({
    required this.clients,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Client> clients;
  final void Function(Client?) onEdit;
  final Future<void> Function(BuildContext, Client) onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
      itemCount: clients.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, index) {
        final client = clients[index];
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.person),
          ),
          title: Text(client.name),
          subtitle: Text(client.nif.value),
          trailing: SizedBox(
            width: 96,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => onEdit(client),
                  tooltip: 'Editar',
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => onDelete(context, client),
                  tooltip: 'Eliminar',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
