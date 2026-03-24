import 'package:flutter/material.dart';

enum MollarButtonVariant { primary, tonal, outlined }

class MollarButton extends StatelessWidget {
  const MollarButton({
    required this.label,
    required this.onPressed,
    this.variant = MollarButtonVariant.primary,
    this.icon,
    this.height = 48,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final MollarButtonVariant variant;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return switch (variant) {
      MollarButtonVariant.primary => _buildFilled(
        context,
        bg: colors.secondary,
        fg: colors.onSecondary,
      ),
      MollarButtonVariant.tonal => _buildFilled(
        context,
        bg: colors.primaryContainer,
        fg: colors.onPrimaryContainer,
      ),
      MollarButtonVariant.outlined => _buildOutlined(context),
    };
  }

  Widget _buildFilled(
    BuildContext context, {
    required Color bg,
    required Color fg,
  }) {
    final style = FilledButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      minimumSize: Size.fromHeight(height),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      textStyle: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      disabledBackgroundColor: bg.withValues(alpha: 0.5),
    );

    return icon != null
        ? FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 20),
            label: Text(label),
            style: style,
          )
        : FilledButton(
            onPressed: onPressed,
            style: style,
            child: Text(label),
          );
  }

  Widget _buildOutlined(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = OutlinedButton.styleFrom(
      foregroundColor: colors.onSurface,
      minimumSize: Size.fromHeight(height),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      side: BorderSide(color: colors.outlineVariant),
      disabledForegroundColor: colors.onSurface.withValues(alpha: 0.5),
      textStyle: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );

    return icon != null
        ? OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 20),
            label: Text(label),
            style: style,
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: style,
            child: Text(label),
          );
  }
}
