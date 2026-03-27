import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'client_event.freezed.dart';

@freezed
sealed class ClientEvent with _$ClientEvent {
  const factory ClientEvent.loadRequested() = ClientsLoadRequested;

  const factory ClientEvent.searchRequested({
    required String query,
  }) = ClientsSearchRequested;

  const factory ClientEvent.createRequested({
    required String nif,
    required String name,
    String? email,
    String? phone,
    String? street,
    String? postalCode,
    String? city,
    Province? province,
  }) = ClientCreateRequested;

  const factory ClientEvent.updateRequested({
    required String id,
    required String nif,
    required String name,
    String? email,
    String? phone,
    String? street,
    String? postalCode,
    String? city,
    Province? province,
  }) = ClientUpdateRequested;

  const factory ClientEvent.deleteRequested({
    required String id,
  }) = ClientDeleteRequested;
}
