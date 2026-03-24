import 'package:feature_client/src/presentation/bloc/client_bloc.dart';
import 'package:feature_client/src/presentation/bloc/client_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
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
  late final TextEditingController _streetCtrl;
  late final TextEditingController _postalCodeCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _provinceCtrl;

  bool get _isEditing => widget.client != null;

  @override
  void initState() {
    super.initState();
    _nifCtrl = TextEditingController(text: widget.client?.nif.value ?? '');
    _nameCtrl = TextEditingController(text: widget.client?.name ?? '');
    _streetCtrl = TextEditingController(text: widget.client?.street ?? '');
    _postalCodeCtrl =
        TextEditingController(text: widget.client?.postalCode ?? '');
    _cityCtrl = TextEditingController(text: widget.client?.city ?? '');
    _provinceCtrl =
        TextEditingController(text: widget.client?.province ?? '');
  }

  @override
  void dispose() {
    _nifCtrl.dispose();
    _nameCtrl.dispose();
    _streetCtrl.dispose();
    _postalCodeCtrl.dispose();
    _cityCtrl.dispose();
    _provinceCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final bloc = context.read<ClientBloc>();
    final nif = _nifCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    final street =
        _streetCtrl.text.trim().isEmpty ? null : _streetCtrl.text.trim();
    final postalCode = _postalCodeCtrl.text.trim().isEmpty
        ? null
        : _postalCodeCtrl.text.trim();
    final city =
        _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim();
    final province = _provinceCtrl.text.trim().isEmpty
        ? null
        : _provinceCtrl.text.trim();

    if (_isEditing) {
      bloc.add(
        ClientUpdateRequested(
          id: widget.client!.id,
          nif: nif,
          name: name,
          street: street,
          postalCode: postalCode,
          city: city,
          province: province,
        ),
      );
    } else {
      bloc.add(
        ClientCreateRequested(
          nif: nif,
          name: name,
          street: street,
          postalCode: postalCode,
          city: city,
          province: province,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _isEditing ? context.l10n.clientEdit : context.l10n.clientNew,
      ),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nifCtrl,
                autofocus: !_isEditing,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldNifCifNie,
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return context.l10n.clientValidationNifRequired;
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                autofocus: _isEditing,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldNombre,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return context.l10n.clientValidationNameRequired;
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _streetCtrl,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldCalle,
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _postalCodeCtrl,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldCp,
                  prefixIcon: const Icon(Icons.mail_outline),
                ),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cityCtrl,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldCity,
                  prefixIcon: const Icon(Icons.apartment_outlined),
                ),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _provinceCtrl,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldProvince,
                  prefixIcon: const Icon(Icons.domain_outlined),
                ),
                onFieldSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(
            _isEditing ? context.l10n.save : context.l10n.create,
          ),
        ),
      ],
    );
  }
}
