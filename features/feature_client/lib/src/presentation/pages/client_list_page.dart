import 'dart:async';

import 'package:feature_client/src/presentation/bloc/client_bloc.dart';
import 'package:feature_client/src/presentation/bloc/client_event.dart';
import 'package:feature_client/src/presentation/bloc/client_state.dart';
import 'package:feature_client/src/presentation/form/client_form_cubit.dart';
import 'package:feature_client/src/presentation/utils/failure_l10n.dart';
import 'package:feature_client/src/presentation/widgets/client_form_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Main client list page with search and CRUD operations.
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

  Future<void> _showClientDialog(Client? client) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) {
          final cubit = GetIt.instance<ClientFormCubit>();
          if (client != null) cubit.initialize(client);
          return cubit;
        },
        child: const ClientFormDialog(),
      ),
    );
    if (mounted) {
      if (saved ?? false) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              client != null
                  ? context.l10n.clientUpdated
                  : context.l10n.clientCreated,
            ),
          ),
        );
      }
      context.read<ClientBloc>().add(const ClientsLoadRequested());
    }
  }

  Future<void> _confirmDeleteClient(
    BuildContext context,
    Client client,
  ) async {
    final bloc = context.read<ClientBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.clientDeleteConfirm(client.name.value)),
        content: Text(context.l10n.actionCannotBeUndone),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );

    if ((confirmed ?? false) && mounted) {
      bloc.add(ClientDeleteRequested(id: client.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClientBloc, ClientState>(
      listenWhen: (prev, curr) =>
          curr.lastAction != null && prev.lastAction == null,
      listener: (context, state) {
        final message = switch (state.lastAction!) {
          ClientAction.created => context.l10n.clientCreated,
          ClientAction.updated => context.l10n.clientUpdated,
          ClientAction.deleted => context.l10n.clientDeleted,
        };
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.clientsTitle),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: context.l10n.clientsSearchHint,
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
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.hasFailure) {
                    return Center(
                      child: Text(
                        state.failure!.toLocalizedMessage(context.l10n),
                      ),
                    );
                  }
                  if (state.clients.isEmpty) {
                    return Center(
                      child: Text(
                        context.l10n.clientsEmpty,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return _ClientListView(
                    clients: state.clients,
                    onEdit: _showClientDialog,
                    onDelete: _confirmDeleteClient,
                  );
                },
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showClientDialog(null),
          icon: const Icon(Icons.add),
          label: Text(context.l10n.clientNew),
        ),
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
  final Future<void> Function(Client?) onEdit;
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
          title: Text(client.name.value),
          subtitle: Text(client.nif.value),
          trailing: SizedBox(
            width: 96,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => onEdit(client),
                  tooltip: context.l10n.clientTooltipEdit,
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => onDelete(context, client),
                  tooltip: context.l10n.clientTooltipDelete,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
