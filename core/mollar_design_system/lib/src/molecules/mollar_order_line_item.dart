import 'package:flutter/material.dart';

/// A list-row molecule for displaying a single order line item.
///
/// Shows a leading icon container, a title + subtitle column, and a trailing
/// price + quantity column. Tapping the row triggers [onTap].
class MollarOrderLineItem extends StatelessWidget {
  const MollarOrderLineItem({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.quantity,
    required this.icon,
    this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final String price;
  final int quantity;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: colors.surfaceContainer),
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Leading icon container
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colors.primaryFixed.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: colors.primary),
            ),
            const SizedBox(width: 16),
            // Title + subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle.toUpperCase(),
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      letterSpacing: 1.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // Trailing price + quantity
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  price,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'x$quantity',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
