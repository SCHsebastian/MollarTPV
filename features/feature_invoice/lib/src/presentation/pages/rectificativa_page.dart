import 'package:feature_invoice/src/presentation/bloc/rectificativa_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/rectificativa_event.dart';
import 'package:feature_invoice/src/presentation/bloc/rectificativa_state.dart';
import 'package:feature_invoice/src/presentation/widgets/payment_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_design_system/mollar_design_system.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// 3-step wizard for creating a rectificativa invoice.
///
/// Step 1 — Choose correction method (sustitución / diferencias).
/// Step 2 — Edit line items (sustitución) or enter adjustment (diferencias).
/// Step 3 — Confirm summary and trigger payment.
class RectificativaPage extends StatelessWidget {
  const RectificativaPage({required this.invoiceId, super.key});

  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.rectificativaTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final bloc = context.read<RectificativaBloc>();
            final s = bloc.state;
            if (s.step == RectificativaStep.loading ||
                s.step == RectificativaStep.chooseMethod) {
              GoRouter.of(context).pop();
            } else {
              bloc.add(const RectificativaEvent.backPressed());
            }
          },
        ),
      ),
      body: BlocConsumer<RectificativaBloc, RectificativaState>(
        listener: (context, state) {
          if (state.step == RectificativaStep.success) {
            GoRouter.of(context).go('/history');
          }
        },
        builder: (context, state) {
          return switch (state.step) {
            RectificativaStep.loading || RectificativaStep.processing =>
              const Center(child: CircularProgressIndicator()),
            RectificativaStep.chooseMethod when state.original != null =>
              _ChooseMethodStep(original: state.original!),
            RectificativaStep.editItems when state.original != null =>
              _EditItemsStep(
                original: state.original!,
                lineItems: state.lineItems,
              ),
            RectificativaStep.enterAdjustment when state.original != null =>
              _AdjustmentStep(
                original: state.original!,
                description: state.description,
                amount: state.adjustmentAmount,
                ivaType: state.adjustmentIvaType,
              ),
            RectificativaStep.confirm => _ConfirmStep(state: state),
            // Handled by BlocConsumer listener — show nothing while navigating.
            RectificativaStep.success => const SizedBox.shrink(),
            RectificativaStep.failure => _ErrorView(
              message: state.error?.message ?? '',
            ),
            // Fallback for edge cases where data is not yet loaded.
            _ => const Center(child: CircularProgressIndicator()),
          };
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step 1 — Choose correction method
// ─────────────────────────────────────────────────────────────────────────────

class _ChooseMethodStep extends StatelessWidget {
  const _ChooseMethodStep({required this.original});

  final Invoice original;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Original invoice reference ──────────────────────────────────
          Card(
            color: colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.receipt_long, color: colorScheme.primary),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.rectificativaCorrectingInvoice,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        original.displayNumber,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          Text(
            context.l10n.rectificativaChooseMethod,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.rectificativaChooseMethodDesc,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),

          // ── Method cards ────────────────────────────────────────────────
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;
              final sustitutionCard = _MethodCard(
                title: context.l10n.rectificativaSustitution,
                subtitle: context.l10n.rectificativaSustitutionDesc,
                icon: Icons.find_replace_outlined,
                method: CorrectionMethod.sustitution,
              );
              final diferenciasCard = _MethodCard(
                title: context.l10n.rectificativaDiferencias,
                subtitle: context.l10n.rectificativaDiferenciasDesc,
                icon: Icons.tune_outlined,
                method: CorrectionMethod.diferencias,
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: sustitutionCard),
                    Expanded(child: diferenciasCard),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [sustitutionCard, diferenciasCard],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.method,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final CorrectionMethod method;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 16, right: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.read<RectificativaBloc>().add(
          RectificativaEvent.methodChosen(method),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 32, color: colorScheme.primary),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => context.read<RectificativaBloc>().add(
                  RectificativaEvent.methodChosen(method),
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                ),
                child: Text(context.l10n.rectificativaSelect),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step 2a — Edit line items (sustitución)
// ─────────────────────────────────────────────────────────────────────────────

class _EditItemsStep extends StatefulWidget {
  const _EditItemsStep({required this.original, required this.lineItems});

  final Invoice original;
  final List<InvoiceLineItem> lineItems;

  @override
  State<_EditItemsStep> createState() => _EditItemsStepState();
}

class _EditItemsStepState extends State<_EditItemsStep> {
  late List<_EditableItem> _items;

  @override
  void initState() {
    super.initState();
    _items = widget.lineItems
        .map(
          (item) => _EditableItem(
            description: item.description,
            quantity: item.quantity,
            unitPrice: item.unitPrice.value,
            ivaType: item.ivaType,
            productId: item.productId,
          ),
        )
        .toList();
  }

  double get _runningTotal =>
      _items.fold(0.0, (sum, item) => sum + item.quantity * item.unitPrice);

  void _commit() {
    final items = _items
        .map(
          (e) => InvoiceLineItem(
            description: e.description,
            quantity: e.quantity,
            unitPrice: Money.fromTrusted(e.unitPrice),
            ivaType: e.ivaType,
            productId: e.productId,
          ),
        )
        .toList();
    context.read<RectificativaBloc>().add(
      RectificativaEvent.lineItemsUpdated(items),
    );
    context.read<RectificativaBloc>().add(
      const RectificativaEvent.proceedToConfirm(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            itemCount: _items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = _items[index];
              return _LineItemEditor(
                item: item,
                onChanged: (updated) {
                  setState(() => _items[index] = updated);
                },
              );
            },
          ),
        ),

        // ── Running total + continue button ─────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.rectificativaNewTotal,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      '${_runningTotal.toStringAsFixed(2)} \u20AC',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _items.isNotEmpty ? _commit : null,
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(context.l10n.rectificativaContinue),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Holds mutable state for one editable line item.
class _EditableItem {
  _EditableItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.ivaType,
    this.productId,
  });

  String description;
  int quantity;
  double unitPrice;
  IvaType ivaType;
  String? productId;

  _EditableItem copyWith({
    String? description,
    int? quantity,
    double? unitPrice,
    IvaType? ivaType,
  }) {
    return _EditableItem(
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      ivaType: ivaType ?? this.ivaType,
      productId: productId,
    );
  }
}

class _LineItemEditor extends StatefulWidget {
  const _LineItemEditor({required this.item, required this.onChanged});

  final _EditableItem item;
  final ValueChanged<_EditableItem> onChanged;

  @override
  State<_LineItemEditor> createState() => _LineItemEditorState();
}

class _LineItemEditorState extends State<_LineItemEditor> {
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _qtyCtrl = TextEditingController(text: widget.item.quantity.toString());
    _priceCtrl = TextEditingController(
      text: widget.item.unitPrice.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final lineTotal = (widget.item.quantity * widget.item.unitPrice)
        .toStringAsFixed(2);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.item.description,
              style: theme.textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                // Quantity
                Expanded(
                  flex: 2,
                  child: MollarTextField(
                    label: context.l10n.rectificativaQty,
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (v) {
                      final qty = int.tryParse(v) ?? widget.item.quantity;
                      widget.onChanged(widget.item.copyWith(quantity: qty));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                // Unit price
                Expanded(
                  flex: 3,
                  child: MollarTextField(
                    label: context.l10n.rectificativaUnitPrice,
                    controller: _priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: const [CurrencyInputFormatter()],
                    validator: (v) => validateMaxDecimals(
                      v,
                      max: 2,
                      errorMessage: context.l10n.validationMaxDecimals('2'),
                    ),
                    onChanged: (v) {
                      final price =
                          double.tryParse(v.replaceAll(',', '.')) ??
                          widget.item.unitPrice;
                      widget.onChanged(widget.item.copyWith(unitPrice: price));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                // IVA type
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<IvaType>(
                    initialValue: widget.item.ivaType,
                    decoration: InputDecoration(
                      labelText: context.l10n.rectificativaIva,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: IvaType.values
                        .map(
                          (t) => DropdownMenuItem<IvaType>(
                            value: t,
                            child: Text(_ivaLabel(context, t)),
                          ),
                        )
                        .toList(),
                    onChanged: (IvaType? t) {
                      if (t != null) {
                        widget.onChanged(widget.item.copyWith(ivaType: t));
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                context.l10n.rectificativaLineTotal(lineTotal),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step 2b — Enter adjustment (diferencias)
// ─────────────────────────────────────────────────────────────────────────────

class _AdjustmentStep extends StatefulWidget {
  const _AdjustmentStep({
    required this.original,
    required this.description,
    required this.amount,
    required this.ivaType,
  });

  final Invoice original;
  final String description;
  final double amount;
  final IvaType ivaType;

  @override
  State<_AdjustmentStep> createState() => _AdjustmentStepState();
}

class _AdjustmentStepState extends State<_AdjustmentStep> {
  late final TextEditingController _descCtrl;
  late final TextEditingController _amountCtrl;
  late IvaType _ivaType;

  @override
  void initState() {
    super.initState();
    _descCtrl = TextEditingController(text: widget.description);
    _amountCtrl = TextEditingController(
      text: widget.amount == 0.0 ? '' : widget.amount.toStringAsFixed(2),
    );
    _ivaType = widget.ivaType;
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  double get _parsedAmount =>
      double.tryParse(_amountCtrl.text.replaceAll(',', '.')) ?? 0.0;

  bool get _isRefund => _parsedAmount < 0;

  bool get _canContinue => _parsedAmount != 0.0;

  void _dispatchUpdate() {
    context.read<RectificativaBloc>().add(
      RectificativaEvent.adjustmentUpdated(
        description: _descCtrl.text,
        amount: _parsedAmount,
        ivaType: _ivaType,
      ),
    );
  }

  void _proceed() {
    _dispatchUpdate();
    context.read<RectificativaBloc>().add(
      const RectificativaEvent.proceedToConfirm(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Original reference ──────────────────────────────────────────
          Card(
            color: colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.receipt_long, color: colorScheme.primary),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.rectificativaCorrectingInvoice,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        widget.original.displayNumber,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          Text(
            context.l10n.rectificativaEnterAdjustment,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.rectificativaAdjustmentDesc,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),

          // ── Description ─────────────────────────────────────────────────
          TextField(
            controller: _descCtrl,
            decoration: InputDecoration(
              labelText: context.l10n.rectificativaDescription,
              hintText: context.l10n.rectificativaDescriptionHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          // ── Amount + badge ───────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _amountCtrl,
                  decoration: InputDecoration(
                    labelText: context.l10n.rectificativaAmount,
                    hintText: context.l10n.rectificativaAmountHint,
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true,
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              if (_amountCtrl.text.isNotEmpty && _parsedAmount != 0.0)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Chip(
                    label: Text(
                      _isRefund
                          ? context.l10n.rectificativaRefund
                          : context.l10n.rectificativaSurcharge,
                    ),
                    backgroundColor: _isRefund
                        ? colorScheme.errorContainer
                        : colorScheme.primaryContainer,
                    labelStyle: TextStyle(
                      color: _isRefund
                          ? colorScheme.onErrorContainer
                          : colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // ── IVA type ─────────────────────────────────────────────────────
          DropdownButtonFormField<IvaType>(
            initialValue: _ivaType,
            decoration: InputDecoration(
              labelText: context.l10n.rectificativaIvaType,
              border: const OutlineInputBorder(),
            ),
            items: IvaType.values
                .map(
                  (t) => DropdownMenuItem(
                    value: t,
                    child: Text(_ivaLabel(context, t)),
                  ),
                )
                .toList(),
            onChanged: (t) {
              if (t != null) setState(() => _ivaType = t);
            },
          ),
          const SizedBox(height: 32),

          FilledButton.icon(
            onPressed: _canContinue ? _proceed : null,
            icon: const Icon(Icons.arrow_forward),
            label: Text(context.l10n.rectificativaContinue),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              textStyle: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step 3 — Confirm
// ─────────────────────────────────────────────────────────────────────────────

class _ConfirmStep extends StatelessWidget {
  const _ConfirmStep({required this.state});

  final RectificativaState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalAmount = state.totalAmount;
    final isRefund = totalAmount != null && totalAmount.value < 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.rectificativaConfirmTitle,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.rectificativaConfirmDesc,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),

          // ── Summary card ─────────────────────────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _SummaryRow(
                    label: context.l10n.rectificativaOriginalInvoice,
                    value: state.original?.displayNumber ?? '',
                  ),
                  const Divider(height: 24),
                  _SummaryRow(
                    label: context.l10n.rectificativaType,
                    value: state.rectificativaType != null
                        ? _invoiceTypeLabel(context, state.rectificativaType!)
                        : '',
                  ),
                  const SizedBox(height: 8),
                  _SummaryRow(
                    label: context.l10n.rectificativaMethod,
                    value: state.method != null
                        ? _correctionMethodLabel(context, state.method!)
                        : '',
                  ),
                  const SizedBox(height: 8),
                  _SummaryRow(
                    label: context.l10n.rectificativaSeriesPrefix,
                    value: state.seriesPrefix ?? '',
                  ),
                  const Divider(height: 24),
                  _SummaryRow(
                    label: context.l10n.rectificativaAmount,
                    value: totalAmount != null
                        ? '${totalAmount.toFixedString()} \u20AC'
                        : '',
                    valueStyle: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isRefund ? colorScheme.error : colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Line items summary ───────────────────────────────────────────
          if (state.lineItems.isNotEmpty) ...[
            Text(
              context.l10n.rectificativaLineItems,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...state.lineItems.map(
              (item) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(item.description),
                  subtitle: Text(
                    '${item.quantity} × '
                    '${item.unitPrice.toFixedString()} \u20AC '
                    '(${_ivaLabel(context, item.ivaType)})',
                  ),
                  trailing: Text(
                    '${item.totalPrice.toFixedString()} \u20AC',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // ── Issue button ─────────────────────────────────────────────────
          FilledButton.icon(
            onPressed: () async {
              final payAmount = totalAmount?.value.abs() ?? 0;
              final payments = await PaymentBottomSheet.show(
                context,
                payAmount,
              );
              if (payments != null && payments.isNotEmpty && context.mounted) {
                context.read<RectificativaBloc>().add(
                  RectificativaEvent.confirmed(payments),
                );
              }
            },
            icon: const Icon(Icons.check_circle_outline),
            label: Text(context.l10n.rectificativaIssue),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              textStyle: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style:
              valueStyle ??
              theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Error view
// ─────────────────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 64, color: colorScheme.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────

String _ivaLabel(BuildContext context, IvaType type) => switch (type) {
  IvaType.general => context.l10n.ivaGeneral21,
  IvaType.reducido => context.l10n.ivaReducido10,
  IvaType.superreducido => context.l10n.ivaSuperreducido4,
  IvaType.exento => context.l10n.ivaExento,
};

String _invoiceTypeLabel(BuildContext context, InvoiceType type) =>
    switch (type) {
      InvoiceType.r1 => context.l10n.invoiceTypeR1Label,
      InvoiceType.r5 => context.l10n.invoiceTypeR5Label,
      InvoiceType.f1 => context.l10n.invoiceTypeF1,
      InvoiceType.f2 => context.l10n.invoiceTypeF2,
      InvoiceType.f3 => context.l10n.invoiceTypeF3,
    };

String _correctionMethodLabel(BuildContext context, CorrectionMethod method) =>
    switch (method) {
      CorrectionMethod.sustitution => context.l10n.rectificativaSustitution,
      CorrectionMethod.diferencias => context.l10n.rectificativaDiferencias,
    };
