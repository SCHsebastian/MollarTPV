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
        final refreshed =
            await _getClients(const NoParams());
        refreshed.fold(
          (f) => emit(ClientError(message: f.message)),
          (clients) =>
              emit(ClientSuccess(clients: clients)),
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
        final refreshed =
            await _getClients(const NoParams());
        refreshed.fold(
          (f) => emit(ClientError(message: f.message)),
          (clients) =>
              emit(ClientSuccess(clients: clients)),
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
        final refreshed =
            await _getClients(const NoParams());
        refreshed.fold(
          (f) => emit(ClientError(message: f.message)),
          (clients) =>
              emit(ClientSuccess(clients: clients)),
        );
      },
    );
  }
}
