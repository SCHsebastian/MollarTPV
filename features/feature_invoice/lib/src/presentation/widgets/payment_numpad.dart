import 'package:flutter/material.dart';

/// A numeric keypad widget for entering payment amounts in the POS checkout
/// flow.
///
/// Displays:
/// - A labelled amount display at the top.
/// - A row of quick-amount shortcut buttons (20€, 50€, 100€, Exact, and
///   optionally "Rest").
/// - A standard 3×4 numpad grid (1-9, ., 0, ⌫).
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
    this.onQuickAmount,
    this.onExact,
    this.onRest,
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

  /// Called when the user taps a quick-amount button.
  final ValueChanged<double>? onQuickAmount;

  /// Called when the user taps "Exact" (fills remaining amount).
  final VoidCallback? onExact;

  /// Called when the user taps "Rest" (auto-fills remaining in split mode).
  final VoidCallback? onRest;

  /// Whether to show the "Rest" quick button.
  final bool showRestButton;

  static const _quickAmounts = [20.0, 50.0, 100.0];

  static const _numpadKeys = [
    '1', '2', '3',
    '4', '5', '6',
    '7', '8', '9',
    '.', '0', '⌫',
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

        // ── Quick-amount buttons ────────────────────────────────────────────
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final amount in _quickAmounts) ...[
                FilledButton.tonal(
                  onPressed: onQuickAmount != null
                      ? () => onQuickAmount!(amount)
                      : null,
                  child: Text(
                    '${amount.toStringAsFixed(0)}\u20AC',
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              FilledButton(
                onPressed: onExact,
                child: const Text('Exact'),
              ),
              if (showRestButton) ...[
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: onRest,
                  child: const Text('Rest'),
                ),
              ],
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
          childAspectRatio: 1.8,
          children: _numpadKeys.map((key) => _NumpadKey(
            label: key,
            onTap: key == '⌫'
                ? (onBackspace != null ? () => onBackspace!() : null)
                : (onDigit != null ? () => onDigit!(key) : null),
            onLongPress: key == '⌫' ? onClear : null,
            isAction: key == '⌫',
          )).toList(),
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

    return FilledButton.tonal(
      onPressed: onTap,
      style: style,
      child: child,
    );
  }
}
