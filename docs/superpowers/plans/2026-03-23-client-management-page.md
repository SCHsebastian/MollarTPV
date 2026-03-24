# Client Management Page & Settings Routes — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Searchable client list page with add/edit/delete via form dialog, accessible at `/settings/clients` subroute.

**Architecture:** Client use cases live in `feature_client/domain/usecases/` (domain ownership). The `ClientBloc` and UI live in `feature_client/presentation/` (not in feature_settings — the client feature owns its own presentation). The settings routes wire `/settings/clients` to the client page, crossing the feature boundary at the route level only. This mirrors how POS routes reference catalog BLoCs.

**Tech Stack:** Flutter, flutter_bloc, freezed, go_router, get_it, fpdart, uuid

---

## File Structure

| Action | Path | Responsibility |
|--------|------|----------------|
| Create | `lib/features/feature_client/domain/usecases/get_clients_use_case.dart` | Fetch all clients |
| Create | `lib/features/feature_client/domain/usecases/search_clients_use_case.dart` | Search by name/NIF |
| Create | `lib/features/feature_client/domain/usecases/create_client_use_case.dart` | Validate NIF + create |
| Create | `lib/features/feature_client/domain/usecases/update_client_use_case.dart` | Validate NIF + update |
| Create | `lib/features/feature_client/domain/usecases/delete_client_use_case.dart` | Delete by ID |
| Create | `lib/features/feature_client/presentation/bloc/client_event.dart` | Freezed events |
| Create | `lib/features/feature_client/presentation/bloc/client_state.dart` | Freezed states |
| Create | `lib/features/feature_client/presentation/bloc/client_bloc.dart` | Event handlers |
| Create | `lib/features/feature_client/presentation/pages/client_list_page.dart` | Searchable list + FAB |
| Create | `lib/features/feature_client/presentation/widgets/client_form_dialog.dart` | Add/edit dialog with NIF validation |
| Modify | `lib/features/feature_client/di/client_injection.dart` | Register use cases + bloc |
| Modify | `lib/features/feature_settings/routes/settings_routes.dart` | Add `/settings/clients` subroute |
| Modify | `lib/features/feature_settings/presentation/pages/business_settings_page.dart` | Add "Manage Clients" navigation button |

---

### Task 1: Client Use Cases

**Files:**
- Create: `lib/features/feature_client/domain/usecases/get_clients_use_case.dart`
- Create: `lib/features/feature_client/domain/usecases/search_clients_use_case.dart`
- Create: `lib/features/feature_client/domain/usecases/create_client_use_case.dart`
- Create: `lib/features/feature_client/domain/usecases/update_client_use_case.dart`
- Create: `lib/features/feature_client/domain/usecases/delete_client_use_case.dart`

- [ ] **Step 1: Create GetClientsUseCase**

```dart
// lib/features/feature_client/domain/usecases/get_clients_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class GetClientsUseCase extends UseCase<List<Client>, NoParams> {
  GetClientsUseCase(this._repository);

  final ClientRepository _repository;

  @override
  Future<Either<Failure, List<Client>>> call(NoParams params) {
    return _repository.getClients();
  }
}
```

- [ ] **Step 2: Create SearchClientsUseCase**

```dart
// lib/features/feature_client/domain/usecases/search_clients_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class SearchClientsUseCase extends UseCase<List<Client>, String> {
  SearchClientsUseCase(this._repository);

  final ClientRepository _repository;

  @override
  Future<Either<Failure, List<Client>>> call(String params) {
    return _repository.searchClients(params);
  }
}
```

- [ ] **Step 3: Create CreateClientUseCase**

NIF validation happens here (use case boundary), not in the BLoC.

```dart
// lib/features/feature_client/domain/usecases/create_client_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';
import 'package:uuid/uuid.dart';

class CreateClientUseCase
    extends UseCase<Client, CreateClientParams> {
  CreateClientUseCase(this._repository, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();

  final ClientRepository _repository;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Client>> call(
    CreateClientParams params,
  ) async {
    if (params.name.trim().isEmpty) {
      return const Left(
        ValidationFailure('El nombre del cliente es obligatorio'),
      );
    }

    final nifResult = SpanishTaxId.parse(params.nif);
    return nifResult.fold(
      (failure) => Left(failure),
      (nif) {
        final client = Client(
          id: _uuid.v4(),
          nif: nif,
          name: params.name.trim(),
          street: params.street?.trim(),
          postalCode: params.postalCode?.trim(),
          city: params.city?.trim(),
          province: params.province?.trim(),
        );
        return _repository.createClient(client);
      },
    );
  }
}

class CreateClientParams {
  const CreateClientParams({
    required this.nif,
    required this.name,
    this.street,
    this.postalCode,
    this.city,
    this.province,
  });

  final String nif;
  final String name;
  final String? street;
  final String? postalCode;
  final String? city;
  final String? province;
}
```

- [ ] **Step 4: Create UpdateClientUseCase**

```dart
// lib/features/feature_client/domain/usecases/update_client_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

class UpdateClientUseCase
    extends UseCase<Client, UpdateClientParams> {
  UpdateClientUseCase(this._repository);

  final ClientRepository _repository;

  @override
  Future<Either<Failure, Client>> call(
    UpdateClientParams params,
  ) async {
    if (params.name.trim().isEmpty) {
      return const Left(
        ValidationFailure('El nombre del cliente es obligatorio'),
      );
    }

    final nifResult = SpanishTaxId.parse(params.nif);
    return nifResult.fold(
      (failure) => Left(failure),
      (nif) {
        final client = Client(
          id: params.id,
          nif: nif,
          name: params.name.trim(),
          street: params.street?.trim(),
          postalCode: params.postalCode?.trim(),
          city: params.city?.trim(),
          province: params.province?.trim(),
        );
        return _repository.updateClient(client);
      },
    );
  }
}

class UpdateClientParams {
  const UpdateClientParams({
    required this.id,
    required this.nif,
    required this.name,
    this.street,
    this.postalCode,
    this.city,
    this.province,
  });

  final String id;
  final String nif;
  final String name;
  final String? street;
  final String? postalCode;
  final String? city;
  final String? province;
}
```

- [ ] **Step 5: Create DeleteClientUseCase**

```dart
// lib/features/feature_client/domain/usecases/delete_client_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class DeleteClientUseCase extends UseCase<Unit, String> {
  DeleteClientUseCase(this._repository);

  final ClientRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String params) {
    return _repository.deleteClient(params);
  }
}
```

- [ ] **Step 6: Run analysis**

Run: `dart analyze lib/features/feature_client/domain/usecases/`
Expected: No issues found

- [ ] **Step 7: Commit**

```bash
git add lib/features/feature_client/domain/usecases/
git commit -m "feat(client): add CRUD use cases with NIF validation"
```

---

### Task 2: ClientBloc Events, States & Bloc

**Files:**
- Create: `lib/features/feature_client/presentation/bloc/client_event.dart`
- Create: `lib/features/feature_client/presentation/bloc/client_state.dart`
- Create: `lib/features/feature_client/presentation/bloc/client_bloc.dart`

- [ ] **Step 1: Create client_event.dart**

```dart
// lib/features/feature_client/presentation/bloc/client_event.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'client_event.freezed.dart';

@freezed
sealed class ClientEvent with _$ClientEvent {
  const factory ClientEvent.loadRequested() =
      ClientsLoadRequested;

  const factory ClientEvent.searchRequested({
    required String query,
  }) = ClientsSearchRequested;

  const factory ClientEvent.createRequested({
    required String nif,
    required String name,
    String? street,
    String? postalCode,
    String? city,
    String? province,
  }) = ClientCreateRequested;

  const factory ClientEvent.updateRequested({
    required String id,
    required String nif,
    required String name,
    String? street,
    String? postalCode,
    String? city,
    String? province,
  }) = ClientUpdateRequested;

  const factory ClientEvent.deleteRequested({
    required String id,
  }) = ClientDeleteRequested;
}
```

- [ ] **Step 2: Create client_state.dart**

```dart
// lib/features/feature_client/presentation/bloc/client_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';

part 'client_state.freezed.dart';

@freezed
sealed class ClientState with _$ClientState {
  const factory ClientState.initial() = ClientInitial;

  const factory ClientState.loading() = ClientLoading;

  const factory ClientState.success({
    required List<Client> clients,
  }) = ClientSuccess;

  const factory ClientState.error({
    required String message,
  }) = ClientError;
}
```

- [ ] **Step 3: Create client_bloc.dart**

Follows CategoryBloc pattern exactly: after every mutation, refresh the full list.

```dart
// lib/features/feature_client/presentation/bloc/client_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/create_client_use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/delete_client_use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/get_clients_use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/search_clients_use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/update_client_use_case.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/client_event.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/client_state.dart';

class ClientBloc extends Bloc<ClientEvent, ClientState> {
  ClientBloc({
    required GetClientsUseCase getClientsUseCase,
    required SearchClientsUseCase searchClientsUseCase,
    required CreateClientUseCase createClientUseCase,
    required UpdateClientUseCase updateClientUseCase,
    required DeleteClientUseCase deleteClientUseCase,
  })  : _getClients = getClientsUseCase,
        _searchClients = searchClientsUseCase,
        _createClient = createClientUseCase,
        _updateClient = updateClientUseCase,
        _deleteClient = deleteClientUseCase,
        super(const ClientInitial()) {
    on<ClientsLoadRequested>(_onLoad);
    on<ClientsSearchRequested>(_onSearch);
    on<ClientCreateRequested>(_onCreate);
    on<ClientUpdateRequested>(_onUpdate);
    on<ClientDeleteRequested>(_onDelete);
  }

  final GetClientsUseCase _getClients;
  final SearchClientsUseCase _searchClients;
  final CreateClientUseCase _createClient;
  final UpdateClientUseCase _updateClient;
  final DeleteClientUseCase _deleteClient;

  Future<void> _onLoad(
    ClientsLoadRequested event,
    Emitter<ClientState> emit,
  ) async {
    emit(const ClientLoading());
    final result = await _getClients(const NoParams());
    result.fold(
      (f) => emit(ClientError(message: f.message)),
      (clients) => emit(ClientSuccess(clients: clients)),
    );
  }

  Future<void> _onSearch(
    ClientsSearchRequested event,
    Emitter<ClientState> emit,
  ) async {
    emit(const ClientLoading());
    final result = event.query.isEmpty
        ? await _getClients(const NoParams())
        : await _searchClients(event.query);
    result.fold(
      (f) => emit(ClientError(message: f.message)),
      (clients) => emit(ClientSuccess(clients: clients)),
    );
  }

  Future<void> _onCreate(
    ClientCreateRequested event,
    Emitter<ClientState> emit,
  ) async {
    emit(const ClientLoading());
    final result = await _createClient(
      CreateClientParams(
        nif: event.nif,
        name: event.name,
        street: event.street,
        postalCode: event.postalCode,
        city: event.city,
        province: event.province,
      ),
    );
    await result.fold(
      (f) async => emit(ClientError(message: f.message)),
      (_) async {
        final refreshed = await _getClients(const NoParams());
        refreshed.fold(
          (f) => emit(ClientError(message: f.message)),
          (clients) => emit(ClientSuccess(clients: clients)),
        );
      },
    );
  }

  Future<void> _onUpdate(
    ClientUpdateRequested event,
    Emitter<ClientState> emit,
  ) async {
    emit(const ClientLoading());
    final result = await _updateClient(
      UpdateClientParams(
        id: event.id,
        nif: event.nif,
        name: event.name,
        street: event.street,
        postalCode: event.postalCode,
        city: event.city,
        province: event.province,
      ),
    );
    await result.fold(
      (f) async => emit(ClientError(message: f.message)),
      (_) async {
        final refreshed = await _getClients(const NoParams());
        refreshed.fold(
          (f) => emit(ClientError(message: f.message)),
          (clients) => emit(ClientSuccess(clients: clients)),
        );
      },
    );
  }

  Future<void> _onDelete(
    ClientDeleteRequested event,
    Emitter<ClientState> emit,
  ) async {
    emit(const ClientLoading());
    final result = await _deleteClient(event.id);
    await result.fold(
      (f) async => emit(ClientError(message: f.message)),
      (_) async {
        final refreshed = await _getClients(const NoParams());
        refreshed.fold(
          (f) => emit(ClientError(message: f.message)),
          (clients) => emit(ClientSuccess(clients: clients)),
        );
      },
    );
  }
}
```

- [ ] **Step 4: Run build_runner for freezed codegen**

Run: `dart run build_runner build --delete-conflicting-outputs`
Expected: Generates `client_event.freezed.dart` and `client_state.freezed.dart`

- [ ] **Step 5: Run analysis**

Run: `dart analyze lib/features/feature_client/`
Expected: No issues found

- [ ] **Step 6: Commit**

```bash
git add lib/features/feature_client/presentation/bloc/
git commit -m "feat(client): add ClientBloc with CRUD and search events"
```

---

### Task 3: Client List Page & Form Dialog

**Files:**
- Create: `lib/features/feature_client/presentation/pages/client_list_page.dart`
- Create: `lib/features/feature_client/presentation/widgets/client_form_dialog.dart`

- [ ] **Step 1: Create client_form_dialog.dart**

Dialog for adding and editing clients. Receives optional `Client` for edit mode.

```dart
// lib/features/feature_client/presentation/widgets/client_form_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/client_bloc.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/client_event.dart';

class ClientFormDialog extends StatefulWidget {
  const ClientFormDialog({this.client, super.key});

  final Client? client;

  bool get isEditing => client != null;

  @override
  State<ClientFormDialog> createState() => _ClientFormDialogState();
}

class _ClientFormDialogState extends State<ClientFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nifController;
  late final TextEditingController _nameController;
  late final TextEditingController _streetController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _cityController;
  late final TextEditingController _provinceController;

  @override
  void initState() {
    super.initState();
    final c = widget.client;
    _nifController = TextEditingController(
      text: c?.nif.value ?? '',
    );
    _nameController = TextEditingController(
      text: c?.name ?? '',
    );
    _streetController = TextEditingController(
      text: c?.street ?? '',
    );
    _postalCodeController = TextEditingController(
      text: c?.postalCode ?? '',
    );
    _cityController = TextEditingController(
      text: c?.city ?? '',
    );
    _provinceController = TextEditingController(
      text: c?.province ?? '',
    );
  }

  @override
  void dispose() {
    _nifController.dispose();
    _nameController.dispose();
    _streetController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    _provinceController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) return;

    final bloc = context.read<ClientBloc>();
    final nif = _nifController.text.trim();
    final name = _nameController.text.trim();
    final street = _streetController.text.trim();
    final postalCode = _postalCodeController.text.trim();
    final city = _cityController.text.trim();
    final province = _provinceController.text.trim();

    if (widget.isEditing) {
      bloc.add(ClientUpdateRequested(
        id: widget.client!.id,
        nif: nif,
        name: name,
        street: street.isEmpty ? null : street,
        postalCode: postalCode.isEmpty ? null : postalCode,
        city: city.isEmpty ? null : city,
        province: province.isEmpty ? null : province,
      ));
    } else {
      bloc.add(ClientCreateRequested(
        nif: nif,
        name: name,
        street: street.isEmpty ? null : street,
        postalCode: postalCode.isEmpty ? null : postalCode,
        city: city.isEmpty ? null : city,
        province: province.isEmpty ? null : province,
      ));
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isEditing ? 'Editar cliente' : 'Nuevo cliente',
      ),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nifController,
                  decoration: const InputDecoration(
                    labelText: 'NIF / CIF / NIE *',
                    prefixIcon: Icon(Icons.badge),
                  ),
                  textCapitalization:
                      TextCapitalization.characters,
                  validator: (v) => v == null || v.isEmpty
                      ? 'Campo obligatorio'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre *',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (v) => v == null || v.isEmpty
                      ? 'Campo obligatorio'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _streetController,
                  decoration: const InputDecoration(
                    labelText: 'Calle',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _postalCodeController,
                        decoration: const InputDecoration(
                          labelText: 'C.P.',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _cityController,
                        decoration: const InputDecoration(
                          labelText: 'Ciudad',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _provinceController,
                  decoration: const InputDecoration(
                    labelText: 'Provincia',
                    prefixIcon: Icon(Icons.map),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _onSubmit,
          child: Text(widget.isEditing ? 'Guardar' : 'Crear'),
        ),
      ],
    );
  }
}
```

- [ ] **Step 2: Create client_list_page.dart**

Searchable list with FAB. Follows CatalogPage pattern: `BlocBuilder` for state, `showDialog` for form.

```dart
// lib/features/feature_client/presentation/pages/client_list_page.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/client_bloc.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/client_event.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/client_state.dart';
import 'package:mollar_tpv/features/feature_client/presentation/widgets/client_form_dialog.dart';

class ClientListPage extends StatefulWidget {
  const ClientListPage({super.key});

  @override
  State<ClientListPage> createState() => _ClientListPageState();
}

class _ClientListPageState extends State<ClientListPage> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      context.read<ClientBloc>().add(
            ClientsSearchRequested(query: query),
          );
    });
  }

  void _showFormDialog({Client? client}) {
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

  Future<bool?> _confirmDelete(
    BuildContext context,
    Client client,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar cliente'),
        content: Text(
          '¿Eliminar a ${client.name} (${client.nif})?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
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
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre o NIF...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          Expanded(
            child: BlocBuilder<ClientBloc, ClientState>(
              builder: (context, state) {
                return switch (state) {
                  ClientInitial() ||
                  ClientLoading() =>
                    const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ClientError(:final message) => Center(
                      child: Text(message),
                    ),
                  ClientSuccess(:final clients) =>
                    clients.isEmpty
                        ? const Center(
                            child: Text(
                              'Sin clientes.\nPulsa + para añadir.',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : _ClientList(
                            clients: clients,
                            onEdit: (c) =>
                                _showFormDialog(client: c),
                            onDelete: (c) async {
                              final confirmed =
                                  await _confirmDelete(
                                context,
                                c,
                              );
                              if (confirmed == true &&
                                  context.mounted) {
                                context.read<ClientBloc>().add(
                                      ClientDeleteRequested(
                                        id: c.id,
                                      ),
                                    );
                              }
                            },
                          ),
                };
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFormDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo cliente'),
      ),
    );
  }
}

class _ClientList extends StatelessWidget {
  const _ClientList({
    required this.clients,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Client> clients;
  final ValueChanged<Client> onEdit;
  final ValueChanged<Client> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
      itemCount: clients.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final client = clients[index];
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.person),
          ),
          title: Text(client.name),
          subtitle: Text(client.nif.value),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => onEdit(client),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => onDelete(client),
              ),
            ],
          ),
        );
      },
    );
  }
}
```

- [ ] **Step 3: Run analysis**

Run: `dart analyze lib/features/feature_client/presentation/`
Expected: No issues found (after codegen from Task 2)

- [ ] **Step 4: Commit**

```bash
git add lib/features/feature_client/presentation/pages/ lib/features/feature_client/presentation/widgets/
git commit -m "feat(client): add client list page and form dialog"
```

---

### Task 4: DI Registration & Route Wiring

**Files:**
- Modify: `lib/features/feature_client/di/client_injection.dart`
- Modify: `lib/features/feature_settings/routes/settings_routes.dart`
- Modify: `lib/features/feature_settings/presentation/pages/business_settings_page.dart`

- [ ] **Step 1: Update client_injection.dart**

Add use cases and bloc registration. Follow the catalog pattern: lazy singletons for use cases, factory for bloc.

```dart
// lib/features/feature_client/di/client_injection.dart
import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/features/feature_client/data/datasources/client_dao.dart';
import 'package:mollar_tpv/features/feature_client/data/repositories/client_repository_impl.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/create_client_use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/delete_client_use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/get_clients_use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/search_clients_use_case.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/update_client_use_case.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/client_bloc.dart';

void registerClientFeature(GetIt sl) {
  sl
    // --- DAOs ---
    ..registerLazySingleton(() => ClientDao(sl()))

    // --- Repositories (registered against core interface) ---
    ..registerLazySingleton<ClientRepository>(
      () => ClientRepositoryImpl(clientDao: sl()),
    )

    // --- Use Cases ---
    ..registerLazySingleton(() => GetClientsUseCase(sl()))
    ..registerLazySingleton(() => SearchClientsUseCase(sl()))
    ..registerLazySingleton(() => CreateClientUseCase(sl()))
    ..registerLazySingleton(() => UpdateClientUseCase(sl()))
    ..registerLazySingleton(() => DeleteClientUseCase(sl()))

    // --- BLoCs (factory: new instance per screen) ---
    ..registerFactory(
      () => ClientBloc(
        getClientsUseCase: sl(),
        searchClientsUseCase: sl(),
        createClientUseCase: sl(),
        updateClientUseCase: sl(),
        deleteClientUseCase: sl(),
      ),
    );
}
```

- [ ] **Step 2: Add `/settings/clients` subroute to settings_routes.dart**

Nest the clients route under the existing settings route using GoRoute children.

The key pattern: the clients route provides the `ClientBloc` via `BlocProvider`, keeping feature boundaries clean. Settings routes only import client bloc + page — no direct client feature domain coupling.

```dart
// lib/features/feature_settings/routes/settings_routes.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/app/router/onboarding_guard.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/client_bloc.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/client_event.dart';
import 'package:mollar_tpv/features/feature_client/presentation/pages/client_list_page.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/bloc/business_settings_bloc.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/bloc/business_settings_event.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/bloc/business_settings_state.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/pages/business_settings_page.dart';

abstract final class SettingsRoutes {
  static const String basePath = '/settings';
  static const String settingsName = 'settings';
  static const String clientsPath = 'clients';
  static const String clientsName = 'settings-clients';

  static List<RouteBase> get routes => [
        GoRoute(
          path: basePath,
          name: settingsName,
          builder: (context, state) {
            return BlocProvider(
              create: (_) =>
                  GetIt.instance<BusinessSettingsBloc>()
                    ..add(
                      const BusinessSettingsLoadRequested(),
                    ),
              child: BlocListener<BusinessSettingsBloc,
                  BusinessSettingsState>(
                listenWhen: (previous, current) =>
                    current is BusinessSettingsSaved,
                listener: (context, state) {
                  GetIt.instance<OnboardingGuard>()
                      .markConfigured();
                },
                child: const BusinessSettingsPage(),
              ),
            );
          },
          routes: [
            GoRoute(
              path: clientsPath,
              name: clientsName,
              builder: (context, state) {
                return BlocProvider(
                  create: (_) =>
                      GetIt.instance<ClientBloc>()
                        ..add(const ClientsLoadRequested()),
                  child: const ClientListPage(),
                );
              },
            ),
          ],
        ),
      ];
}
```

- [ ] **Step 3: Add "Gestionar clientes" button to business_settings_page.dart**

Add a navigation button between the save button and the end of the form. Use `context.goNamed('settings-clients')`.

Insert after the save `FilledButton` and before the closing `],` of the Column children:

```dart
const SizedBox(height: 16),
OutlinedButton.icon(
  onPressed: () =>
      context.goNamed('settings-clients'),
  icon: const Icon(Icons.people),
  label: const Text('Gestionar clientes'),
),
```

This requires adding `import 'package:go_router/go_router.dart';` to business_settings_page.dart.

- [ ] **Step 4: Run analysis on all modified files**

Run: `dart analyze lib/features/feature_client/ lib/features/feature_settings/`
Expected: No issues found

- [ ] **Step 5: Run all tests**

Run: `flutter test test/core/ test/features/`
Expected: All 153+ tests pass

- [ ] **Step 6: Commit**

```bash
git add lib/features/feature_client/di/ lib/features/feature_settings/routes/ lib/features/feature_settings/presentation/pages/business_settings_page.dart
git commit -m "feat(client): wire DI, route /settings/clients, and navigation button"
```

---

### Task 5: Use Case Unit Tests

**Files:**
- Create: `test/features/feature_client/domain/usecases/create_client_use_case_test.dart`
- Create: `test/features/feature_client/domain/usecases/update_client_use_case_test.dart`

Test the validation paths in `CreateClientUseCase` and `UpdateClientUseCase` — empty name rejection and invalid NIF rejection. These are the use cases with business logic; the others are pure delegation and don't need dedicated tests.

- [ ] **Step 1: Create create_client_use_case_test.dart**

```dart
// test/features/feature_client/domain/usecases/create_client_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/create_client_use_case.dart';

class MockClientRepository extends Mock implements ClientRepository {}

class FakeClient extends Fake implements Client {}

void main() {
  late MockClientRepository repository;
  late CreateClientUseCase useCase;

  setUpAll(() => registerFallbackValue(FakeClient()));

  setUp(() {
    repository = MockClientRepository();
    useCase = CreateClientUseCase(repository);
  });

  test('returns ValidationFailure when name is empty', () async {
    final result = await useCase(const CreateClientParams(
      nif: '12345678Z',
      name: '',
    ));

    expect(result, isA<Left>());
    result.fold(
      (f) => expect(f, isA<ValidationFailure>()),
      (_) => fail('Expected failure'),
    );
  });

  test('returns ValidationFailure when NIF is invalid', () async {
    final result = await useCase(const CreateClientParams(
      nif: 'INVALID',
      name: 'Test Client',
    ));

    expect(result, isA<Left>());
    result.fold(
      (f) => expect(f, isA<ValidationFailure>()),
      (_) => fail('Expected failure'),
    );
  });

  test('delegates to repository with valid params', () async {
    when(() => repository.createClient(any()))
        .thenAnswer((_) async => Right(FakeClient()));

    final result = await useCase(const CreateClientParams(
      nif: '12345678Z',
      name: 'Test Client',
      city: 'Palma',
    ));

    expect(result, isA<Right>());
    verify(() => repository.createClient(any())).called(1);
  });
}
```

- [ ] **Step 2: Create update_client_use_case_test.dart**

```dart
// test/features/feature_client/domain/usecases/update_client_use_case_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/client_repository.dart';
import 'package:mollar_tpv/features/feature_client/domain/usecases/update_client_use_case.dart';

class MockClientRepository extends Mock implements ClientRepository {}

class FakeClient extends Fake implements Client {}

void main() {
  late MockClientRepository repository;
  late UpdateClientUseCase useCase;

  setUpAll(() => registerFallbackValue(FakeClient()));

  setUp(() {
    repository = MockClientRepository();
    useCase = UpdateClientUseCase(repository);
  });

  test('returns ValidationFailure when name is empty', () async {
    final result = await useCase(const UpdateClientParams(
      id: '123',
      nif: '12345678Z',
      name: '  ',
    ));

    expect(result, isA<Left>());
    result.fold(
      (f) => expect(f, isA<ValidationFailure>()),
      (_) => fail('Expected failure'),
    );
  });

  test('returns ValidationFailure when NIF is invalid', () async {
    final result = await useCase(const UpdateClientParams(
      id: '123',
      nif: 'BAD',
      name: 'Test Client',
    ));

    expect(result, isA<Left>());
  });

  test('delegates to repository with valid params', () async {
    when(() => repository.updateClient(any()))
        .thenAnswer((_) async => Right(FakeClient()));

    final result = await useCase(const UpdateClientParams(
      id: '123',
      nif: '12345678Z',
      name: 'Updated Client',
    ));

    expect(result, isA<Right>());
    verify(() => repository.updateClient(any())).called(1);
  });
}
```

- [ ] **Step 3: Run tests**

Run: `flutter test test/features/feature_client/domain/`
Expected: All 6 tests pass

- [ ] **Step 4: Commit**

```bash
git add test/features/feature_client/domain/
git commit -m "test(client): add unit tests for create and update use cases"
```

---

## Summary

| Task | What | Files |
|------|------|-------|
| 1 | Client use cases (CRUD + search, NIF validation) | 5 new files |
| 2 | ClientBloc events/states/bloc | 3 new files + codegen |
| 3 | Client list page + form dialog | 2 new files |
| 4 | DI registration, route wiring, navigation button | 3 modified files |
| 5 | Use case unit tests | 2 new test files |
