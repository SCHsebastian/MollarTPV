import 'package:flutter/material.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// A numeric keypad widget for entering payment amounts in the POS checkout
/// flow.
///
/// Displays:
/// - A labelled amount display at the top.
/// - A standard 3×4 numpad grid (1-9, ., 0, ⌫).
/// - Quick-action buttons below: Exact, Rest (optional), 20€/50€/100€
///   presets (shown when [onQuickAmount] is provided).
///
/// All callbacks are optional — if null the corresponding button is disabled.
class PaymentNumpad extends StatelessWidget {
  const PaymentNumpad({
    required this.currentInput,
    required this.label,
    super.key,
    this.onDigit,
    this.onBackspace,
    this.onClear,
    this.onExact,
    this.onRest,
    this.onQuickAmount,
    this.showRestButton = false,
  });

  /// The raw string currently being typed (e.g. "12.5").
  final String currentInput;

  /// Label shown above the amount display (e.g. "Cash tendered").
  final String label;

  /// Called when the user taps a digit or the decimal point key.
  final ValueChanged<String>? onDigit;

  /// Called when the user taps the backspace key.
  final VoidCallback? onBackspace;

  /// Called when the user long-presses backspace (clear all).
  final VoidCallback? onClear;

  /// Called when the user taps "Exact" (fills remaining amount).
  final VoidCallback? onExact;

  /// Called when the user taps "Rest" (auto-fills remaining in split mode).
  final VoidCallback? onRest;

  /// Called when user taps a preset button (20€, 50€, 100€).
  /// Wires to [PaymentEvent.quickAmountPressed] in the bloc.
  final ValueChanged<double>? onQuickAmount;

  /// Whether to show the "Rest" quick button.
  final bool showRestButton;

  static const _numpadKeys = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '.',
    '0',
    '⌫',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final display = currentInput.isEmpty ? '0.00' : currentInput;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Amount display ──────────────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$display \u20AC',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── 3×4 numpad grid ─────────────────────────────────────────────────
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.4,
          children: _numpadKeys
              .map(
                (key) => _NumpadKey(
                  label: key,
                  onTap: key == '⌫'
                      ? (onBackspace != null ? () => onBackspace!() : null)
                      : (onDigit != null ? () => onDigit!(key) : null),
                  onLongPress: key == '⌫' ? onClear : null,
                  isAction: key == '⌫',
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),

        // ── Quick-action buttons ─────────────────────────────────────────────
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (onExact != null)
              OutlinedButton(
                onPressed: onExact,
                child: Text(context.l10n.paymentExact),
              ),
            if (showRestButton && onRest != null)
              OutlinedButton(
                onPressed: onRest,
                child: Text(context.l10n.paymentRest),
              ),
            if (onQuickAmount != null) ...[
              OutlinedButton(
                onPressed: () => onQuickAmount!(20),
                child: const Text('20 \u20AC'),
              ),
              OutlinedButton(
                onPressed: () => onQuickAmount!(50),
                child: const Text('50 \u20AC'),
              ),
              OutlinedButton(
                onPressed: () => onQuickAmount!(100),
                child: const Text('100 \u20AC'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// A single numpad key — uses [FilledButton.tonal] for digits/dot and
/// [FilledButton] for the backspace action key.
class _NumpadKey extends StatelessWidget {
  const _NumpadKey({
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.isAction = false,
  });

  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isAction;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );

    final child = label == '⌫'
        ? const Icon(Icons.backspace_outlined, size: 22)
        : Text(label);

    if (isAction) {
      return FilledButton(
        onPressed: onTap,
        onLongPress: onLongPress,
        style: style,
        child: child,
      );
    }

    return FilledButton.tonal(onPressed: onTap, style: style, child: child);
  }
}
