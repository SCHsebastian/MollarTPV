import 'package:freezed_annotation/freezed_annotation.dart';

part 'client_event.freezed.dart';

@freezed
sealed class ClientEvent with _$ClientEvent {
  const factory ClientEvent.loadRequested() = ClientsLoadRequested;

  const factory ClientEvent.searchRequested({
    required String query,
  }) = ClientsSearchRequested;

  const factory ClientEvent.deleteRequested({
    required String id,
  }) = ClientDeleteRequested;
}
