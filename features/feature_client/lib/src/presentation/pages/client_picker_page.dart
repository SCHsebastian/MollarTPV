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
import 'package:go_router/go_router.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Client picker page — tap a client to select and return it.
///
/// Used by the POS checkout flow when an F1 invoice is needed.
/// Returns [Client] via `context.pop(client)`.
class ClientPickerPage extends StatefulWidget {
  const ClientPickerPage({super.key});

  @override
  State<ClientPickerPage> createState() => _ClientPickerPageState();
}

class _ClientPickerPageState extends State<ClientPickerPage> {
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

  Future<void> _showCreateClientDialog() async {
    await showDialog<void>(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) => GetIt.instance<ClientFormCubit>(),
        child: const ClientFormDialog(),
      ),
    );
    if (mounted) {
      context.read<ClientBloc>().add(const ClientsLoadRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.clientSelectTitle),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.l10n.clientsEmptyShort,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _showCreateClientDialog,
                          icon: const Icon(Icons.add),
                          label: Text(context.l10n.clientNew),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                  itemCount: state.clients.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final client = state.clients[index];
                    return ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.person),
                      ),
                      title: Text(client.name.value),
                      subtitle: Text(client.nif.value),
                      onTap: () => context.pop(client),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateClientDialog,
        icon: const Icon(Icons.add),
        label: Text(context.l10n.clientNew),
      ),
    );
  }
}
