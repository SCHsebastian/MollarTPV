import 'package:equatable/equatable.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

enum ClientStatus { initial, loading, success, failure }

enum ClientAction { created, updated, deleted }

class ClientState extends Equatable {
  const ClientState({
    this.status = ClientStatus.initial,
    this.clients = const [],
    this.failure,
    this.lastAction,
  });

  final ClientStatus status;
  final List<Client> clients;
  final Failure? failure;
  final ClientAction? lastAction;

  bool get isLoading => status == ClientStatus.loading;
  bool get hasFailure => status == ClientStatus.failure && failure != null;

  ClientState copyWith({
    ClientStatus? status,
    List<Client>? clients,
    Failure? Function()? failure,
    ClientAction? Function()? lastAction,
  }) {
    return ClientState(
      status: status ?? this.status,
      clients: clients ?? this.clients,
      failure: failure != null ? failure() : this.failure,
      lastAction: lastAction != null ? lastAction() : this.lastAction,
    );
  }

  @override
  List<Object?> get props => [status, clients, failure, lastAction];
}
