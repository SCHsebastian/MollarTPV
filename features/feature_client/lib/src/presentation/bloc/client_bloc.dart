import 'package:feature_client/src/domain/usecases/create_client_use_case.dart';
import 'package:feature_client/src/domain/usecases/delete_client_use_case.dart';
import 'package:feature_client/src/domain/usecases/get_clients_use_case.dart';
import 'package:feature_client/src/domain/usecases/search_clients_use_case.dart';
import 'package:feature_client/src/domain/usecases/update_client_use_case.dart';
import 'package:feature_client/src/presentation/bloc/client_event.dart';
import 'package:feature_client/src/presentation/bloc/client_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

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

    final params = _buildCreateParams(event);
    if (params.isLeft()) {
      params.fold(
        (f) => emit(ClientError(message: f.message)),
        (_) {},
      );
      return;
    }

    final result = await _createClient(
      params.getOrElse((_) => throw StateError('unreachable')),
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

    final params = _buildUpdateParams(event);
    if (params.isLeft()) {
      params.fold(
        (f) => emit(ClientError(message: f.message)),
        (_) {},
      );
      return;
    }

    final result = await _updateClient(
      params.getOrElse((_) => throw StateError('unreachable')),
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

  Either<ValidationFailure, CreateClientParams> _buildCreateParams(
    ClientCreateRequested event,
  ) {
    final nameResult = ClientName.create(event.name);
    final nifResult = SpanishTaxId.parse(event.nif);
    final emailResult = _parseOptional(event.email, Email.create);
    final phoneResult = _parseOptional(event.phone, PhoneNumber.create);

    return nameResult.flatMap(
      (name) => nifResult.flatMap(
        (nif) => emailResult.flatMap(
          (email) => phoneResult.map(
            (phone) => CreateClientParams(
              nif: nif,
              name: name,
              email: email,
              phone: phone,
              street: event.street,
              postalCode: event.postalCode,
              city: event.city,
              province: event.province,
            ),
          ),
        ),
      ),
    );
  }

  Either<ValidationFailure, UpdateClientParams> _buildUpdateParams(
    ClientUpdateRequested event,
  ) {
    final nameResult = ClientName.create(event.name);
    final nifResult = SpanishTaxId.parse(event.nif);
    final emailResult = _parseOptional(event.email, Email.create);
    final phoneResult = _parseOptional(event.phone, PhoneNumber.create);

    return nameResult.flatMap(
      (name) => nifResult.flatMap(
        (nif) => emailResult.flatMap(
          (email) => phoneResult.map(
            (phone) => UpdateClientParams(
              id: event.id,
              nif: nif,
              name: name,
              email: email,
              phone: phone,
              street: event.street,
              postalCode: event.postalCode,
              city: event.city,
              province: event.province,
            ),
          ),
        ),
      ),
    );
  }

  static Either<ValidationFailure, T?> _parseOptional<T>(
    String? raw,
    Either<ValidationFailure, T> Function(String) parser,
  ) {
    if (raw == null || raw.trim().isEmpty) return const Right(null);
    return parser(raw);
  }
}
