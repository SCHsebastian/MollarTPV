import 'package:feature_settings/src/presentation/bloc/business_settings_bloc.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_event.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Business configuration form page.
///
/// Allows the user to enter or edit their business identity data
/// (NIF, name, address) and invoice series configuration.
class BusinessSettingsPage extends StatefulWidget {
  const BusinessSettingsPage({super.key});

  @override
  State<BusinessSettingsPage> createState() =>
      _BusinessSettingsPageState();
}

class _BusinessSettingsPageState extends State<BusinessSettingsPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nifController;
  late final TextEditingController _nombreRazonController;
  late final TextEditingController _nombreComercialController;
  late final TextEditingController _streetController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _cityController;
  late final TextEditingController _provinceController;
  late final TextEditingController _installationNumberController;

  String _seriesPrefix = 'A';
  bool _populated = false;

  @override
  void initState() {
    super.initState();
    _nifController = TextEditingController();
    _nombreRazonController = TextEditingController();
    _nombreComercialController = TextEditingController();
    _streetController = TextEditingController();
    _postalCodeController = TextEditingController();
    _cityController = TextEditingController();
    _provinceController = TextEditingController();
    _installationNumberController = TextEditingController();
  }

  @override
  void dispose() {
    _nifController.dispose();
    _nombreRazonController.dispose();
    _nombreComercialController.dispose();
    _streetController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    _provinceController.dispose();
    _installationNumberController.dispose();
    super.dispose();
  }

  void _populateForm(BusinessConfig config) {
    _nifController.text = config.nif.value;
    _nombreRazonController.text = config.nombreRazon;
    _nombreComercialController.text = config.nombreComercial ?? '';
    _streetController.text = config.street;
    _postalCodeController.text = config.postalCode;
    _cityController.text = config.city;
    _provinceController.text = config.province;
    _installationNumberController.text =
        config.installationNumber;
    setState(() => _seriesPrefix = config.invoiceSeriesPrefix);
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;

    context.read<BusinessSettingsBloc>().add(
          BusinessSettingsSaveRequested(
            nif: _nifController.text.trim(),
            nombreRazon: _nombreRazonController.text.trim(),
            nombreComercial:
                _nombreComercialController.text.trim().isEmpty
                    ? null
                    : _nombreComercialController.text.trim(),
            street: _streetController.text.trim(),
            postalCode: _postalCodeController.text.trim(),
            city: _cityController.text.trim(),
            province: _provinceController.text.trim(),
            invoiceSeriesPrefix: _seriesPrefix,
            installationNumber:
                _installationNumberController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BusinessSettingsBloc, BusinessSettingsState>(
      listener: (context, state) {
        switch (state) {
          case BusinessSettingsLoaded(:final config):
            if (!_populated && config != null) {
              _populateForm(config);
              _populated = true;
            }
          case BusinessSettingsSaved():
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.l10n.settingsSaved),
              ),
            );
          case BusinessSettingsError(:final message):
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message)),
            );
          case _:
            break;
        }
      },
      builder: (context, state) {
        final isLoading = state is BusinessSettingsLoading;

        return Scaffold(
          appBar: AppBar(title: Text(context.l10n.settingsBusinessData)),
          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                      children: [
                        _SectionHeader(context.l10n.sectionFiscalId),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _nifController,
                          decoration: InputDecoration(
                            labelText: context.l10n.fieldNifCifNie,
                            prefixIcon: const Icon(Icons.badge),
                            hintText: context.l10n.fieldNifCifNieHint,
                          ),
                          textCapitalization:
                              TextCapitalization.characters,
                          validator: (v) => v == null || v.isEmpty
                              ? context.l10n.validationRequired
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nombreRazonController,
                          decoration: InputDecoration(
                            labelText: context.l10n.fieldRazonSocial,
                            prefixIcon: const Icon(Icons.business),
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? context.l10n.validationRequired
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nombreComercialController,
                          decoration: InputDecoration(
                            labelText: context.l10n.fieldNombreComercial,
                            prefixIcon: const Icon(Icons.storefront),
                          ),
                        ),
                        const SizedBox(height: 32),
                        _SectionHeader(context.l10n.sectionAddress),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _streetController,
                          decoration: InputDecoration(
                            labelText: context.l10n.fieldStreet,
                            prefixIcon: const Icon(Icons.location_on),
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? context.l10n.validationRequired
                              : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _postalCodeController,
                                decoration: InputDecoration(
                                  labelText: context.l10n.fieldPostalCode,
                                ),
                                keyboardType:
                                    TextInputType.number,
                                validator: (v) =>
                                    v == null || v.isEmpty
                                        ? context.l10n.validationShortRequired
                                        : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _cityController,
                                decoration: InputDecoration(
                                  labelText: context.l10n.fieldCity,
                                ),
                                validator: (v) =>
                                    v == null || v.isEmpty
                                        ? context.l10n.validationShortRequired
                                        : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _provinceController,
                          decoration: InputDecoration(
                            labelText: context.l10n.fieldProvince,
                            prefixIcon: const Icon(Icons.map),
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? context.l10n.validationRequired
                              : null,
                        ),
                        const SizedBox(height: 32),
                        _SectionHeader(context.l10n.sectionBilling),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _seriesPrefix,
                          decoration: InputDecoration(
                            labelText: context.l10n.fieldInvoiceSeries,
                            prefixIcon:
                                const Icon(Icons.format_list_numbered),
                          ),
                          items: List.generate(26, (i) {
                            final letter = String.fromCharCode(
                              'A'.codeUnitAt(0) + i,
                            );
                            return DropdownMenuItem(
                              value: letter,
                              child: Text(context.l10n.seriesLabel(letter)),
                            );
                          }),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _seriesPrefix = v);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller:
                              _installationNumberController,
                          decoration: InputDecoration(
                            labelText:
                                context.l10n.fieldInstallationNumber,
                            prefixIcon: const Icon(Icons.devices),
                            hintText: context.l10n.fieldInstallationNumberHint,
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? context.l10n.validationRequired
                              : null,
                        ),
                        const SizedBox(height: 32),
                        FilledButton.icon(
                          onPressed: isLoading ? null : _onSave,
                          icon: const Icon(Icons.save),
                          label: Text(context.l10n.save),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }
}
