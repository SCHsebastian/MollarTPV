import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Result from the ad-hoc item entry sheet.
class AdHocItemResult {
  const AdHocItemResult({
    required this.name,
    required this.price,
    required this.ivaType,
  });

  final String name;
  final double price;
  final IvaType ivaType;
}

/// Bottom sheet for entering an ad-hoc (free-form) item.
class AdHocItemSheet extends StatefulWidget {
  const AdHocItemSheet({super.key});

  static Future<AdHocItemResult?> show(BuildContext context) {
    return showModalBottomSheet<AdHocItemResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AdHocItemSheet(),
    );
  }

  @override
  State<AdHocItemSheet> createState() => _AdHocItemSheetState();
}

class _AdHocItemSheetState extends State<AdHocItemSheet> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  IvaType _selectedIva = IvaType.general;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final priceText = _priceController.text.replaceAll(',', '.');
    final price = double.tryParse(priceText);

    if (name.isEmpty || price == null || price <= 0) return;

    Navigator.of(context).pop(AdHocItemResult(
      name: name,
      price: price,
      ivaType: _selectedIva,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.posAdHocTitle,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: context.l10n.posAdHocName,
                hintText: context.l10n.hintAdHocName,
                border: const OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceController,
              decoration: InputDecoration(
                labelText: context.l10n.posAdHocPrice,
                hintText: context.l10n.hintAdHocPrice,
                prefixText: '€ ',
                border: const OutlineInputBorder(),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<IvaType>(
              initialValue: _selectedIva,
              decoration: InputDecoration(
                labelText: context.l10n.posAdHocIvaType,
                border: const OutlineInputBorder(),
              ),
              items: IvaType.values.map((type) {
                final label = switch (type) {
                  IvaType.general =>
                    '${context.l10n.ivaGeneral21} (21%)',
                  IvaType.reducido =>
                    '${context.l10n.ivaReducido10} (10%)',
                  IvaType.superreducido =>
                    '${context.l10n.ivaSuperreducido4} (4%)',
                  IvaType.exento => context.l10n.ivaExento,
                };
                return DropdownMenuItem(value: type, child: Text(label));
              }).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedIva = v);
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submit,
              child: Text(context.l10n.posComplementsAdd),
            ),
          ],
        ),
      ),
    );
  }
}
