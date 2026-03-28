import 'package:feature_client/src/domain/usecases/create_client_use_case.dart';
import 'package:feature_client/src/domain/usecases/update_client_use_case.dart';
import 'package:feature_client/src/presentation/form/client_form_state.dart';
import 'package:feature_client/src/presentation/form/inputs/email_input.dart';
import 'package:feature_client/src/presentation/form/inputs/name_input.dart';
import 'package:feature_client/src/presentation/form/inputs/nif_input.dart';
import 'package:feature_client/src/presentation/form/inputs/phone_input.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class ClientFormCubit extends Cubit<ClientFormState> {
  ClientFormCubit({
    required CreateClientUseCase createClientUseCase,
    required UpdateClientUseCase updateClientUseCase,
  })  : _createClient = createClientUseCase,
        _updateClient = updateClientUseCase,
        super(const ClientFormState());

  final CreateClientUseCase _createClient;
  final UpdateClientUseCase _updateClient;

  /// Pre-populates the form for edit mode. Call after construction.
  void initialize(Client client) {
    emit(
      ClientFormState(
        nif: NifInput.dirty(client.nif.value),
        name: NameInput.dirty(client.name.value),
        email: EmailInput.dirty(client.email?.value ?? ''),
        phone: PhoneInput.dirty(client.phone?.value ?? ''),
        street: client.street ?? '',
        postalCode: client.postalCode ?? '',
        city: client.city ?? '',
        province: client.province,
        editingClientId: client.id,
      ),
    );
  }

  void onNifChanged(String value) =>
      emit(state.copyWith(nif: NifInput.dirty(value)));

  void onNameChanged(String value) =>
      emit(state.copyWith(name: NameInput.dirty(value)));

  void onEmailChanged(String value) =>
      emit(state.copyWith(email: EmailInput.dirty(value)));

  void onPhoneChanged(String value) =>
      emit(state.copyWith(phone: PhoneInput.dirty(value)));

  void onStreetChanged(String value) => emit(state.copyWith(street: value));

  void onPostalCodeChanged(String value) =>
      emit(state.copyWith(postalCode: value));

  void onCityChanged(String value) => emit(state.copyWith(city: value));

  void onProvinceChanged(Province? value) =>
      emit(state.copyWith(province: () => value));

  Future<void> submit() async {
    // Mark all validated fields dirty so errors are visible.
    final validated = state.copyWith(
      nif: NifInput.dirty(state.nif.value),
      name: NameInput.dirty(state.name.value),
      email: EmailInput.dirty(state.email.value),
      phone: PhoneInput.dirty(state.phone.value),
    );
    emit(validated);

    if (!validated.isValid) return;

    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));

    final nif = SpanishTaxId.parse(state.nif.value).getOrElse(
      (_) => throw StateError('nif validated above'),
    );
    final name = ClientName.create(state.name.value).getOrElse(
      (_) => throw StateError('name validated above'),
    );
    final email = state.email.value.trim().isEmpty
        ? null
        : Email.create(state.email.value).getOrElse(
            (_) => throw StateError('email validated above'),
          );
    final phone = state.phone.value.trim().isEmpty
        ? null
        : PhoneNumber.create(state.phone.value).getOrElse(
            (_) => throw StateError('phone validated above'),
          );
    final street =
        state.street.trim().isEmpty ? null : state.street.trim();
    final postalCode =
        state.postalCode.trim().isEmpty ? null : state.postalCode.trim();
    final city = state.city.trim().isEmpty ? null : state.city.trim();

    final result = state.isEditing
        ? await _updateClient(
            UpdateClientParams(
              id: state.editingClientId!,
              nif: nif,
              name: name,
              email: email,
              phone: phone,
              street: street,
              postalCode: postalCode,
              city: city,
              province: state.province,
            ),
          )
        : await _createClient(
            CreateClientParams(
              nif: nif,
              name: name,
              email: email,
              phone: phone,
              street: street,
              postalCode: postalCode,
              city: city,
              province: state.province,
            ),
          );

    // ignore: cascade_invocations — result is a local variable, not a receiver chain
    result.fold(
      (f) => emit(
        state.copyWith(
          status: FormzSubmissionStatus.failure,
          submissionError: () => f,
        ),
      ),
      (_) => emit(state.copyWith(status: FormzSubmissionStatus.success)),
    );
  }
}
