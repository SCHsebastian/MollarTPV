import 'package:flutter/material.dart';
import 'package:mollar_design_system/src/atoms/mollar_button.dart';

typedef TaxLine = ({String label, String amount});

class MollarSummaryCard extends StatelessWidget {
  const MollarSummaryCard({
    required this.subtotal,
    required this.taxLines,
    required this.total,
    required this.actionLabel,
    required this.totalLabel,
    required this.subtotalLabel,
    this.onAction,
    super.key,
  });

  final String subtotal;
  final List<TaxLine> taxLines;
  final String total;
  final String actionLabel;
  final String totalLabel;
  final String subtotalLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dimOnPrimary = colors.onPrimary.withValues(alpha: 0.8);

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            totalLabel,
            style: textTheme.labelSmall?.copyWith(
              color: colors.primaryFixed,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            total,
            style: textTheme.displayMedium?.copyWith(
              color: colors.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 32),
          _buildRow(subtotalLabel, subtotal, dimOnPrimary, textTheme),
          ...taxLines.map(
            (line) => _buildRow(
              line.label, line.amount, dimOnPrimary, textTheme,
            ),
          ),
          const SizedBox(height: 32),
          MollarButton(
            label: actionLabel,
            onPressed: onAction,
            height: 56,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value,
    Color color,
    TextTheme textTheme,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: textTheme.bodySmall?.copyWith(color: color)),
          Text(value, style: textTheme.bodySmall?.copyWith(color: color)),
        ],
      ),
    );
  }
}
