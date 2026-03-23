import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/'
    'client_bloc.dart';
import 'package:mollar_tpv/features/feature_client/presentation/bloc/'
    'client_event.dart';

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
      title: Text(_isEditing ? 'Editar cliente' : 'Nuevo cliente'),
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
                decoration: const InputDecoration(
                  labelText: 'NIF / CIF / NIE *',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'NIF/CIF/NIE es requerido';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                autofocus: _isEditing,
                decoration: const InputDecoration(
                  labelText: 'Nombre *',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Nombre es requerido';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _streetCtrl,
                decoration: const InputDecoration(
                  labelText: 'Calle',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _postalCodeCtrl,
                decoration: const InputDecoration(
                  labelText: 'C.P.',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cityCtrl,
                decoration: const InputDecoration(
                  labelText: 'Ciudad',
                  prefixIcon: Icon(Icons.apartment_outlined),
                ),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _provinceCtrl,
                decoration: const InputDecoration(
                  labelText: 'Provincia',
                  prefixIcon: Icon(Icons.domain_outlined),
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
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Guardar' : 'Crear'),
        ),
      ],
    );
  }
}
