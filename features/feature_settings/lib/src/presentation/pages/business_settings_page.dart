import 'package:feature_settings/src/presentation/bloc/business_settings_bloc.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_event.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_design_system/mollar_design_system.dart';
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
  late final TextEditingController _installationNumberController;
  late final TextEditingController _seriesPrefixController;

  late final FocusNode _nifFocus;
  late final FocusNode _nombreRazonFocus;
  late final FocusNode _nombreComercialFocus;
  late final FocusNode _streetFocus;
  late final FocusNode _postalCodeFocus;
  late final FocusNode _cityFocus;
  late final FocusNode _installationNumberFocus;

  String _seriesPrefix = 'A';
  Province? _selectedProvince = Province.values.first;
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
    _installationNumberController = TextEditingController();
    _seriesPrefixController = TextEditingController(text: _seriesPrefix);

    _nifFocus = FocusNode();
    _nombreRazonFocus = FocusNode();
    _nombreComercialFocus = FocusNode();
    _streetFocus = FocusNode();
    _postalCodeFocus = FocusNode();
    _cityFocus = FocusNode();
    _installationNumberFocus = FocusNode();
  }

  @override
  void dispose() {
    _nifController.dispose();
    _nombreRazonController.dispose();
    _nombreComercialController.dispose();
    _streetController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    _installationNumberController.dispose();
    _seriesPrefixController.dispose();

    _nifFocus.dispose();
    _nombreRazonFocus.dispose();
    _nombreComercialFocus.dispose();
    _streetFocus.dispose();
    _postalCodeFocus.dispose();
    _cityFocus.dispose();
    _installationNumberFocus.dispose();

    super.dispose();
  }

  void _populateForm(BusinessConfig config) {
    _nifController.text = config.nif.value;
    _nombreRazonController.text = config.nombreRazon;
    _nombreComercialController.text = config.nombreComercial ?? '';
    _streetController.text = config.street;
    _postalCodeController.text = config.postalCode;
    _cityController.text = config.city;
    _installationNumberController.text = config.installationNumber;
    setState(() {
      _seriesPrefix = config.invoiceSeriesPrefix.value;
      _selectedProvince = config.province;
    });
    _seriesPrefixController.text = _seriesPrefix;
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
            province: _selectedProvince!,
            invoiceSeriesPrefix: _seriesPrefixController.text.trim().toUpperCase(),
            installationNumber:
                _installationNumberController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<BusinessSettingsBloc, BusinessSettingsState>(
      listener: (context, state) {
        // Populate form on first successful load
        if (state.status == BusinessSettingsStatus.success &&
            !_populated &&
            state.config != null) {
          _populateForm(state.config!);
          _populated = true;
        }

        // Show snackbar on save
        if (state.justSaved) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.settingsSaved)),
          );
        }

        // Show error snackbar
        if (state.status == BusinessSettingsStatus.failure &&
            state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error!.message)),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.isLoading;

        return Scaffold(
          appBar: AppBar(title: Text(l10n.settingsBusinessData)),
          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    autovalidateMode:
                        AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        MollarSectionHeader(l10n.sectionFiscalId),
                        const SizedBox(height: 12),
                        MollarTextField(
                          label: l10n.fieldNifCifNie,
                          controller: _nifController,
                          focusNode: _nifFocus,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) =>
                              _nombreRazonFocus.requestFocus(),
                          prefixIcon: Icons.badge,
                          hintText: l10n.fieldNifCifNieHint,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [UpperCaseFormatter()],
                          validator: (v) =>
                              validateRequired(
                                v,
                                errorMessage: l10n.validationRequired,
                              ) ??
                              validateSpanishTaxId(
                                v,
                                errorMessage: l10n.validationInvalidNif,
                              ),
                        ),
                        const SizedBox(height: 16),
                        MollarTextField(
                          label: l10n.fieldRazonSocial,
                          hintText: l10n.hintRazonSocial,
                          controller: _nombreRazonController,
                          focusNode: _nombreRazonFocus,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) =>
                              _nombreComercialFocus.requestFocus(),
                          prefixIcon: Icons.business,
                          validator: (v) =>
                              validateRequired(
                                v,
                                errorMessage: l10n.validationRequired,
                              ) ??
                              validateMaxLength(
                                v,
                                max: 200,
                                errorMessage: l10n.validationMaxLength('200'),
                              ),
                        ),
                        const SizedBox(height: 16),
                        MollarTextField(
                          label: l10n.fieldNombreComercial,
                          hintText: l10n.hintNombreComercial,
                          controller: _nombreComercialController,
                          focusNode: _nombreComercialFocus,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) =>
                              _streetFocus.requestFocus(),
                          prefixIcon: Icons.storefront,
                          validator: (v) => validateMaxLength(
                            v,
                            max: 200,
                            errorMessage: l10n.validationMaxLength('200'),
                          ),
                        ),
                        const SizedBox(height: 32),
                        MollarSectionHeader(l10n.sectionAddress),
                        const SizedBox(height: 12),
                        MollarTextField(
                          label: l10n.fieldStreet,
                          hintText: l10n.hintStreet,
                          controller: _streetController,
                          focusNode: _streetFocus,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) =>
                              _postalCodeFocus.requestFocus(),
                          prefixIcon: Icons.location_on,
                          validator: (v) =>
                              validateRequired(
                                v,
                                errorMessage: l10n.validationRequired,
                              ) ??
                              validateMaxLength(
                                v,
                                max: 200,
                                errorMessage: l10n.validationMaxLength('200'),
                              ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: MollarTextField(
                                label: l10n.fieldPostalCode,
                                hintText: l10n.hintPostalCode,
                                controller: _postalCodeController,
                                focusNode: _postalCodeFocus,
                                textInputAction: TextInputAction.next,
                                onFieldSubmitted: (_) =>
                                    _cityFocus.requestFocus(),
                                keyboardType: TextInputType.number,
                                inputFormatters: [PostalCodeFormatter()],
                                validator: (v) =>
                                    validateRequired(
                                      v,
                                      errorMessage:
                                          l10n.validationShortRequired,
                                    ) ??
                                    validatePostalCode(
                                      v,
                                      errorMessage:
                                          l10n.validationInvalidPostalCode,
                                    ) ??
                                    validatePostalCodeMatchesProvince(
                                      v,
                                      _selectedProvince,
                                      errorMessage: l10n
                                          .validationPostalCodeProvinceMismatch,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 2,
                              child: MollarTextField(
                                label: l10n.fieldCity,
                                hintText: l10n.hintCity,
                                controller: _cityController,
                                focusNode: _cityFocus,
                                textInputAction: TextInputAction.next,
                                onFieldSubmitted: (_) =>
                                    _installationNumberFocus.requestFocus(),
                                validator: (v) =>
                                    validateRequired(
                                      v,
                                      errorMessage:
                                          l10n.validationShortRequired,
                                    ) ??
                                    validateMaxLength(
                                      v,
                                      max: 100,
                                      errorMessage:
                                          l10n.validationMaxLength('100'),
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        MollarDropdownField<Province>(
                          label: l10n.fieldProvince,
                          value: _selectedProvince,
                          prefixIcon: Icons.map,
                          items: Province.values
                              .map(
                                (p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p.name),
                                ),
                              )
                              .toList(),
                          onChanged: (p) =>
                              setState(() => _selectedProvince = p),
                          validator: (p) => p == null
                              ? l10n.validationRequired
                              : null,
                        ),
                        const SizedBox(height: 32),
                        MollarSectionHeader(l10n.sectionBilling),
                        const SizedBox(height: 12),
                        MollarTextField(
                          label: l10n.fieldInvoiceSeries,
                          controller: _seriesPrefixController,
                          prefixIcon: Icons.format_list_numbered,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [UpperCaseFormatter()],
                          hintText: 'A, AF2, RA…',
                          validator: (v) {
                            final result = InvoiceSeries.create(v ?? '');
                            return result.fold(
                              (failure) {
                                if (failure.code ==
                                    InvoiceSeriesValidationError.empty) {
                                  return l10n.validationRequired;
                                }
                                return l10n.validationInvalidInvoiceSeries;
                              },
                              (_) => null,
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        MollarTextField(
                          label: l10n.fieldInstallationNumber,
                          controller: _installationNumberController,
                          focusNode: _installationNumberFocus,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _onSave(),
                          prefixIcon: Icons.devices,
                          hintText: l10n.fieldInstallationNumberHint,
                          validator: (v) => validateRequired(
                            v,
                            errorMessage: l10n.validationRequired,
                          ),
                        ),
                        const SizedBox(height: 32),
                        FilledButton.icon(
                          onPressed: isLoading ? null : _onSave,
                          icon: const Icon(Icons.save),
                          label: Text(l10n.save),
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
