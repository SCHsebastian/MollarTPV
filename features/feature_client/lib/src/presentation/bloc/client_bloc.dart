import 'package:feature_client/src/domain/usecases/delete_client_use_case.dart';
import 'package:feature_client/src/domain/usecases/get_clients_use_case.dart';
import 'package:feature_client/src/domain/usecases/search_clients_use_case.dart';
import 'package:feature_client/src/presentation/bloc/client_event.dart';
import 'package:feature_client/src/presentation/bloc/client_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_core/mollar_core.dart';

class ClientBloc extends Bloc<ClientEvent, ClientState> {
  ClientBloc({
    required GetClientsUseCase getClientsUseCase,
    required SearchClientsUseCase searchClientsUseCase,
    required DeleteClientUseCase deleteClientUseCase,
  })  : _getClients = getClientsUseCase,
        _searchClients = searchClientsUseCase,
        _deleteClient = deleteClientUseCase,
        super(const ClientState()) {
    on<ClientsLoadRequested>(_onLoad);
    on<ClientsSearchRequested>(_onSearch);
    on<ClientDeleteRequested>(_onDelete);
  }

  final GetClientsUseCase _getClients;
  final SearchClientsUseCase _searchClients;
  final DeleteClientUseCase _deleteClient;

  Future<void> _onLoad(
    ClientsLoadRequested event,
    Emitter<ClientState> emit,
  ) async {
    emit(state.copyWith(status: ClientStatus.loading, lastAction: () => null));
    final result = await _getClients(const NoParams());
    result.fold(
      (f) => emit(
        state.copyWith(status: ClientStatus.failure, failure: () => f),
      ),
      (clients) => emit(
        state.copyWith(status: ClientStatus.success, clients: clients),
      ),
    );
  }

  Future<void> _onSearch(
    ClientsSearchRequested event,
    Emitter<ClientState> emit,
  ) async {
    emit(state.copyWith(status: ClientStatus.loading, lastAction: () => null));
    final result = event.query.isEmpty
        ? await _getClients(const NoParams())
        : await _searchClients(event.query);
    // ignore: cascade_invocations — result is a local variable, not a receiver chain
    result.fold(
      (f) => emit(
        state.copyWith(status: ClientStatus.failure, failure: () => f),
      ),
      (clients) => emit(
        state.copyWith(status: ClientStatus.success, clients: clients),
      ),
    );
  }

  Future<void> _onDelete(
    ClientDeleteRequested event,
    Emitter<ClientState> emit,
  ) async {
    emit(state.copyWith(status: ClientStatus.loading));
    final result = await _deleteClient(event.id);
    await result.fold(
      (f) async => emit(
        state.copyWith(status: ClientStatus.failure, failure: () => f),
      ),
      (_) async {
        final refreshed = await _getClients(const NoParams());
        refreshed.fold(
          (f) => emit(
            state.copyWith(status: ClientStatus.failure, failure: () => f),
          ),
          (clients) => emit(
            state.copyWith(
              status: ClientStatus.success,
              clients: clients,
              lastAction: () => ClientAction.deleted,
            ),
          ),
        );
      },
    );
  }
}
