import 'package:flutter/material.dart';

class MollarCurrencyField extends StatefulWidget {
  const MollarCurrencyField({
    required this.label,
    required this.value,
    this.onChanged,
    this.errorText,
    super.key,
  });

  final String label;
  final String value;
  final ValueChanged<String>? onChanged;
  final String? errorText;

  @override
  State<MollarCurrencyField> createState() => _MollarCurrencyFieldState();
}

class _MollarCurrencyFieldState extends State<MollarCurrencyField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(MollarCurrencyField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      // Preserve cursor position when updating value externally.
      final offset = _controller.selection.baseOffset.clamp(
        0,
        widget.value.length,
      );
      _controller.value = _controller.value.copyWith(
        text: widget.value,
        selection: TextSelection.collapsed(offset: offset),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final hasError = widget.errorText != null;

    final labelColor = hasError ? colors.error : colors.onSurfaceVariant;

    final fillColor = hasError
        ? colors.errorContainer.withValues(alpha: 0.2)
        : colors.surfaceContainerLowest;

    final enabledBorderColor = hasError
        ? colors.error.withValues(alpha: 0.5)
        : colors.outlineVariant.withValues(alpha: 0.3);

    final enabledBorderWidth = hasError ? 2.0 : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label.toUpperCase(),
          style: textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 48,
          child: TextField(
            controller: _controller,
            onChanged: widget.onChanged,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '€',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.outline,
                  ),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(),
              filled: true,
              fillColor: fillColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: enabledBorderColor,
                  width: enabledBorderWidth,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: colors.primary,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(
            widget.errorText!,
            style: TextStyle(
              color: colors.error,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
