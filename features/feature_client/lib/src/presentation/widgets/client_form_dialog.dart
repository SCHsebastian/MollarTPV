import 'package:feature_client/src/presentation/bloc/client_bloc.dart';
import 'package:feature_client/src/presentation/bloc/client_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_design_system/mollar_design_system.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Dialog for adding or editing clients.
///
/// Receives optional [client] parameter. When non-null, the dialog
/// operates in edit mode and pre-populates fields.
class ClientFormDialog extends StatefulWidget {
  const ClientFormDialog({super.key, this.client});

  /// When non-null this dialog is in edit mode.
  final Client? client;

  @override
  State<ClientFormDialog> createState() => _ClientFormDialogState();
}

class _ClientFormDialogState extends State<ClientFormDialog> {
  final _formKey = GlobalKey<FormState>();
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

  Province? _selectedProvince;

  bool get _isEditing => widget.client != null;

  @override
  void initState() {
    super.initState();
    _nifCtrl = TextEditingController(text: widget.client?.nif.value ?? '');
    _nameCtrl =
        TextEditingController(text: widget.client?.name.value ?? '');
    _emailCtrl =
        TextEditingController(text: widget.client?.email?.value ?? '');
    _phoneCtrl =
        TextEditingController(text: widget.client?.phone?.value ?? '');
    _streetCtrl = TextEditingController(text: widget.client?.street ?? '');
    _postalCodeCtrl =
        TextEditingController(text: widget.client?.postalCode ?? '');
    _cityCtrl = TextEditingController(text: widget.client?.city ?? '');
    _selectedProvince = widget.client?.province;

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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final bloc = context.read<ClientBloc>();
    final nif = _nifCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    final email =
        _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim();
    final phone =
        _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim();
    final street =
        _streetCtrl.text.trim().isEmpty ? null : _streetCtrl.text.trim();
    final postalCode = _postalCodeCtrl.text.trim().isEmpty
        ? null
        : _postalCodeCtrl.text.trim();
    final city =
        _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim();

    if (_isEditing) {
      bloc.add(
        ClientUpdateRequested(
          id: widget.client!.id,
          nif: nif,
          name: name,
          email: email,
          phone: phone,
          street: street,
          postalCode: postalCode,
          city: city,
          province: _selectedProvince,
        ),
      );
    } else {
      bloc.add(
        ClientCreateRequested(
          nif: nif,
          name: name,
          email: email,
          phone: phone,
          street: street,
          postalCode: postalCode,
          city: city,
          province: _selectedProvince,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        _isEditing ? l10n.clientEdit : l10n.clientNew,
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MollarTextField(
                  label: l10n.fieldNifCifNie,
                  controller: _nifCtrl,
                  focusNode: _nifFocus,
                  prefixIcon: Icons.badge_outlined,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [UpperCaseFormatter()],
                  textInputAction: TextInputAction.next,
                  autofocus: !_isEditing,
                  validator: (v) =>
                      validateRequired(
                        v,
                        errorMessage: l10n.clientValidationNifRequired,
                      ) ??
                      validateSpanishTaxId(
                        v,
                        errorMessage: l10n.validationInvalidNif,
                      ),
                  onFieldSubmitted: (_) => _nameFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                MollarTextField(
                  label: l10n.fieldNombre,
                  controller: _nameCtrl,
                  focusNode: _nameFocus,
                  prefixIcon: Icons.person_outline,
                  textInputAction: TextInputAction.next,
                  autofocus: _isEditing,
                  validator: (v) => validateRequired(
                    v,
                    errorMessage: l10n.clientValidationNameRequired,
                  ),
                  onFieldSubmitted: (_) => _emailFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                MollarTextField(
                  label: 'Correo electrónico',
                  controller: _emailCtrl,
                  focusNode: _emailFocus,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _phoneFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                MollarTextField(
                  label: 'Teléfono',
                  controller: _phoneCtrl,
                  focusNode: _phoneFocus,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _streetFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                MollarTextField(
                  label: l10n.fieldCalle,
                  controller: _streetCtrl,
                  focusNode: _streetFocus,
                  prefixIcon: Icons.location_on_outlined,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _postalCodeFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                MollarTextField(
                  label: l10n.fieldCp,
                  controller: _postalCodeCtrl,
                  focusNode: _postalCodeFocus,
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.number,
                  inputFormatters: [PostalCodeFormatter()],
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      validatePostalCode(
                        v,
                        errorMessage: l10n.validationInvalidPostalCode,
                      ) ??
                      validatePostalCodeMatchesProvince(
                        v,
                        _selectedProvince,
                        errorMessage: l10n.validationPostalCodeProvinceMismatch,
                      ),
                  onFieldSubmitted: (_) => _cityFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                MollarTextField(
                  label: l10n.fieldCity,
                  controller: _cityCtrl,
                  focusNode: _cityFocus,
                  prefixIcon: Icons.apartment_outlined,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 16),
                MollarDropdownField<Province>(
                  label: l10n.fieldProvince,
                  value: _selectedProvince,
                  prefixIcon: Icons.domain_outlined,
                  items: Province.values
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text(p.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedProvince = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(
            _isEditing ? l10n.save : l10n.create,
          ),
        ),
      ],
    );
  }
}
