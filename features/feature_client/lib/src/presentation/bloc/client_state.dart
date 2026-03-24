import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';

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
