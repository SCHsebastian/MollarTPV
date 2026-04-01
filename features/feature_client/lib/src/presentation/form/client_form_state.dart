import 'package:equatable/equatable.dart';
import 'package:feature_client/src/presentation/form/inputs/email_input.dart';
import 'package:feature_client/src/presentation/form/inputs/name_input.dart';
import 'package:feature_client/src/presentation/form/inputs/nif_input.dart';
import 'package:feature_client/src/presentation/form/inputs/phone_input.dart';
import 'package:formz/formz.dart';
import 'package:mollar_core/mollar_core.dart';

class ClientFormState extends Equatable {
  ClientFormState({
    this.nif = const NifInput.pure(),
    this.name = const NameInput.pure(),
    this.email = const EmailInput.pure(),
    this.phone = const PhoneInput.pure(),
    this.street = '',
    this.postalCode = '',
    this.city = '',
    Province? province,
    this.editingClientId,
    this.status = FormzSubmissionStatus.initial,
    this.submissionError,
  }) : province = province ?? Province.values.first;

  final NifInput nif;
  final NameInput name;
  final EmailInput email;
  final PhoneInput phone;
  final String street;
  final String postalCode;
  final String city;
  final Province? province;

  /// Non-null when the dialog is in edit mode.
  final String? editingClientId;

  final FormzSubmissionStatus status;
  final Failure? submissionError;

  bool get isEditing => editingClientId != null;
  bool get isValid => Formz.validate([nif, name, email, phone]);
  bool get isSubmitting => status == FormzSubmissionStatus.inProgress;

  ClientFormState copyWith({
    NifInput? nif,
    NameInput? name,
    EmailInput? email,
    PhoneInput? phone,
    String? street,
    String? postalCode,
    String? city,
    Province? Function()? province,
    String? Function()? editingClientId,
    FormzSubmissionStatus? status,
    Failure? Function()? submissionError,
  }) {
    return ClientFormState(
      nif: nif ?? this.nif,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      street: street ?? this.street,
      postalCode: postalCode ?? this.postalCode,
      city: city ?? this.city,
      province: province != null ? province() : this.province,
      editingClientId:
          editingClientId != null ? editingClientId() : this.editingClientId,
      status: status ?? this.status,
      submissionError:
          submissionError != null ? submissionError() : this.submissionError,
    );
  }

  @override
  List<Object?> get props => [
        nif,
        name,
        email,
        phone,
        street,
        postalCode,
        city,
        province,
        editingClientId,
        status,
        submissionError,
      ];
}
