import 'package:feature_client/src/presentation/form/client_form_cubit.dart';
import 'package:feature_client/src/presentation/form/client_form_state.dart';
import 'package:feature_client/src/presentation/utils/failure_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_design_system/mollar_design_system.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Dialog for creating or editing a client.
///
/// Expects a [ClientFormCubit] in the widget tree (provided by the caller).
/// On successful submission the cubit emits [FormzSubmissionStatus.success]
/// and this dialog pops itself — the caller is responsible for reloading data.
class ClientFormDialog extends StatefulWidget {
  const ClientFormDialog({super.key});

  @override
  State<ClientFormDialog> createState() => _ClientFormDialogState();
}

class _ClientFormDialogState extends State<ClientFormDialog> {
  late final TextEditingController _nifCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _postalCodeCtrl;
  late final TextEditingController _cityCtrl;

  late final FocusNode _nifFocus;
  late final FocusNode _nameFocus;
  late final FocusNode _emailFocus;
  late final FocusNode _phoneFocus;
  late final FocusNode _streetFocus;
  late final FocusNode _postalCodeFocus;
  late final FocusNode _cityFocus;

  @override
  void initState() {
    super.initState();
    // Pre-populate from cubit state (handles both create and edit mode).
    final s = context.read<ClientFormCubit>().state;
    _nifCtrl = TextEditingController(text: s.nif.value);
    _nameCtrl = TextEditingController(text: s.name.value);
    _emailCtrl = TextEditingController(text: s.email.value);
    _phoneCtrl = TextEditingController(text: s.phone.value);
    _streetCtrl = TextEditingController(text: s.street);
    _postalCodeCtrl = TextEditingController(text: s.postalCode);
    _cityCtrl = TextEditingController(text: s.city);

    _nifFocus = FocusNode();
    _nameFocus = FocusNode();
    _emailFocus = FocusNode();
    _phoneFocus = FocusNode();
    _streetFocus = FocusNode();
    _postalCodeFocus = FocusNode();
    _cityFocus = FocusNode();
  }

  @override
  void dispose() {
    _nifCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _postalCodeCtrl.dispose();
    _cityCtrl.dispose();
    _nifFocus.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _streetFocus.dispose();
    _postalCodeFocus.dispose();
    _cityFocus.dispose();
    super.dispose();
  }

  String? _nifError(SpanishTaxIdValidationError e, AppLocalizations l10n) =>
      ValidationFailure(e).toLocalizedMessage(l10n);

  String? _nameError(ClientNameValidationError e, AppLocalizations l10n) =>
      ValidationFailure(e).toLocalizedMessage(l10n);

  String? _emailError(EmailValidationError e, AppLocalizations l10n) =>
      ValidationFailure(e).toLocalizedMessage(l10n);

  String? _phoneError(PhoneNumberValidationError e, AppLocalizations l10n) =>
      ValidationFailure(e).toLocalizedMessage(l10n);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<ClientFormCubit, ClientFormState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == FormzSubmissionStatus.success) {
          Navigator.of(context).pop(true);
        }
      },
      child: BlocBuilder<ClientFormCubit, ClientFormState>(
        builder: (context, state) {
          final cubit = context.read<ClientFormCubit>();
          return AlertDialog(
            title: Text(
              state.isEditing ? l10n.clientEdit : l10n.clientNew,
            ),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MollarTextField(
                      label: l10n.fieldNifCifNie,
                      hintText: l10n.hintClientNif,
                      controller: _nifCtrl,
                      focusNode: _nifFocus,
                      prefixIcon: Icons.badge_outlined,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [UpperCaseFormatter()],
                      textInputAction: TextInputAction.next,
                      autofocus: !state.isEditing,
                      onChanged: cubit.onNifChanged,
                      errorText: state.nif.displayError != null
                          ? _nifError(state.nif.displayError!, l10n)
                          : null,
                      onFieldSubmitted: (_) => _nameFocus.requestFocus(),
                    ),
                    const SizedBox(height: 16),
                    MollarTextField(
                      label: l10n.fieldNombre,
                      hintText: l10n.hintClientName,
                      controller: _nameCtrl,
                      focusNode: _nameFocus,
                      prefixIcon: Icons.person_outline,
                      textInputAction: TextInputAction.next,
                      autofocus: state.isEditing,
                      onChanged: cubit.onNameChanged,
                      errorText: state.name.displayError != null
                          ? _nameError(state.name.displayError!, l10n)
                          : null,
                      onFieldSubmitted: (_) => _emailFocus.requestFocus(),
                    ),
                    const SizedBox(height: 16),
                    MollarTextField(
                      label: 'Correo electrónico',
                      hintText: l10n.hintClientEmail,
                      controller: _emailCtrl,
                      focusNode: _emailFocus,
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      onChanged: cubit.onEmailChanged,
                      errorText: state.email.displayError != null
                          ? _emailError(state.email.displayError!, l10n)
                          : null,
                      onFieldSubmitted: (_) => _phoneFocus.requestFocus(),
                    ),
                    const SizedBox(height: 16),
                    MollarTextField(
                      label: 'Teléfono',
                      hintText: l10n.hintClientPhone,
                      controller: _phoneCtrl,
                      focusNode: _phoneFocus,
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      onChanged: cubit.onPhoneChanged,
                      errorText: state.phone.displayError != null
                          ? _phoneError(state.phone.displayError!, l10n)
                          : null,
                      onFieldSubmitted: (_) => _streetFocus.requestFocus(),
                    ),
                    const SizedBox(height: 16),
                    MollarTextField(
                      label: l10n.fieldCalle,
                      hintText: l10n.hintStreet,
                      controller: _streetCtrl,
                      focusNode: _streetFocus,
                      prefixIcon: Icons.location_on_outlined,
                      textInputAction: TextInputAction.next,
                      onChanged: cubit.onStreetChanged,
                      onFieldSubmitted: (_) =>
                          _postalCodeFocus.requestFocus(),
                    ),
                    const SizedBox(height: 16),
                    MollarTextField(
                      label: l10n.fieldCp,
                      hintText: l10n.hintPostalCode,
                      controller: _postalCodeCtrl,
                      focusNode: _postalCodeFocus,
                      prefixIcon: Icons.mail_outline,
                      keyboardType: TextInputType.number,
                      inputFormatters: [PostalCodeFormatter()],
                      textInputAction: TextInputAction.next,
                      onChanged: cubit.onPostalCodeChanged,
                      errorText: state.postalCode.isNotEmpty &&
                              !RegExp(r'^\d{5}$').hasMatch(state.postalCode)
                          ? l10n.validationInvalidPostalCode
                          : null,
                      onFieldSubmitted: (_) => _cityFocus.requestFocus(),
                    ),
                    const SizedBox(height: 16),
                    MollarTextField(
                      label: l10n.fieldCity,
                      hintText: l10n.hintCity,
                      controller: _cityCtrl,
                      focusNode: _cityFocus,
                      prefixIcon: Icons.apartment_outlined,
                      textInputAction: TextInputAction.done,
                      onChanged: cubit.onCityChanged,
                      onFieldSubmitted: (_) => cubit.submit(),
                    ),
                    const SizedBox(height: 16),
                    MollarDropdownField<Province>(
                      label: l10n.fieldProvince,
                      value: state.province,
                      prefixIcon: Icons.domain_outlined,
                      items: Province.values
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text(p.name),
                            ),
                          )
                          .toList(),
                      onChanged: cubit.onProvinceChanged,
                    ),
                    if (state.status == FormzSubmissionStatus.failure &&
                        state.submissionError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        state.submissionError!
                            .toLocalizedMessage(l10n),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed:
                    state.isSubmitting ? null : cubit.submit,
                child: Text(
                  state.isEditing ? l10n.save : l10n.create,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
