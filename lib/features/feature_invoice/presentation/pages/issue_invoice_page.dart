import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_state.dart';

/// Page for issuing a new invoice.
///
/// Uses [BlocListener] for side effects (snackbars) and [BlocBuilder]
/// for rendering the UI based on the current [InvoiceState].
class IssueInvoicePage extends StatefulWidget {
  const IssueInvoicePage({super.key});

  @override
  State<IssueInvoicePage> createState() => _IssueInvoicePageState();
}

class _IssueInvoicePageState extends State<IssueInvoicePage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  final List<InvoiceLineItem> _lineItems = [];

  @override
  void dispose() {
    _descriptionCtrl.dispose();
    _quantityCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _addLineItem() {
    final description = _descriptionCtrl.text.trim();
    final quantity = int.tryParse(_quantityCtrl.text) ?? 0;
    final price = double.tryParse(_priceCtrl.text) ?? 0.0;

    if (description.isEmpty || quantity <= 0 || price <= 0) return;

    setState(() {
      _lineItems.add(
        InvoiceLineItem(
          description: description,
          quantity: quantity,
          unitPrice: price,
          ivaType: IvaType.general,
        ),
      );
      _descriptionCtrl.clear();
      _quantityCtrl.clear();
      _priceCtrl.clear();
    });
  }

  void _submitInvoice() {
    if (!_formKey.currentState!.validate()) return;
    if (_lineItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one line item'),
        ),
      );
      return;
    }

    context.read<InvoiceBloc>().add(
          InvoiceIssuePressed(
            lineItems: List.unmodifiable(_lineItems),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Issue Invoice')),
      body: BlocListener<InvoiceBloc, InvoiceState>(
        listener: (context, state) {
          switch (state) {
            case InvoiceSuccess(:final invoice):
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Invoice ${invoice.id.substring(0, 8)} issued '
                    'for €${invoice.totalAmount.toStringAsFixed(2)}',
                  ),
                ),
              );
              _formKey.currentState?.reset();
              setState(_lineItems.clear);
            case InvoiceError(:final message):
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: theme.colorScheme.error,
                ),
              );
            case InvoiceInitial() || InvoiceLoading():
              break;
          }
        },
        child: BlocBuilder<InvoiceBloc, InvoiceState>(
          builder: (context, state) {
            final isLoading = state is InvoiceLoading;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // --- Add Line Item Section ---
                    Text(
                      'Line Items',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    _buildLineItemInput(),
                    const SizedBox(height: 12),

                    // --- Line Items List ---
                    if (_lineItems.isNotEmpty)
                      _buildLineItemsList(theme),
                    const SizedBox(height: 24),

                    // --- Submit Button ---
                    FilledButton.icon(
                      onPressed: isLoading ? null : _submitInvoice,
                      icon: isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.receipt_long),
                      label: const Text('Issue Invoice'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLineItemInput() {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: TextField(
            controller: _descriptionCtrl,
            decoration: const InputDecoration(
              labelText: 'Description',
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _quantityCtrl,
            decoration: const InputDecoration(
              labelText: 'Qty',
            ),
            keyboardType: TextInputType.number,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _priceCtrl,
            decoration: const InputDecoration(
              labelText: 'Price',
            ),
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          onPressed: _addLineItem,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }

  Widget _buildLineItemsList(ThemeData theme) {
    return Card(
      child: Column(
        children: [
          for (final (index, item) in _lineItems.indexed)
            ListTile(
              leading: CircleAvatar(
                child: Text('${index + 1}'),
              ),
              title: Text(item.description),
              subtitle: Text(
                '${item.quantity} × '
                '€${item.unitPrice.toStringAsFixed(2)}',
              ),
              trailing: Text(
                '€${item.totalPrice.toStringAsFixed(2)}',
                style: theme.textTheme.titleSmall,
              ),
            ),
        ],
      ),
    );
  }
}
