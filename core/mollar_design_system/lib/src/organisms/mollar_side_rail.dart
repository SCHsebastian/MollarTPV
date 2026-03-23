import 'package:flutter/material.dart';
import 'package:mollar_design_system/src/organisms/side_rail_item.dart';

/// Collapsible side rail organism for app navigation.
///
/// Displays navigation items with icons and optional labels.
/// Animates between expanded (labels visible) and collapsed (icons only)
/// states.
class MollarSideRail extends StatelessWidget {
  const MollarSideRail({
    required this.items,
    required this.currentLocation,
    required this.isExpanded,
    required this.onToggleExpanded,
    required this.onNavigate,
    super.key,
  });

  final List<SideRailItem> items;
  final String currentLocation;
  final bool isExpanded;
  final VoidCallback onToggleExpanded;
  final void Function(String routeName) onNavigate;

  bool _isActive(SideRailItem item) {
    // Special case: root route '/' only matches exactly.
    if (item.route == '/') return currentLocation == '/';

    final isMatch = currentLocation == item.route ||
        currentLocation.startsWith('${item.route}/');
    if (!isMatch) return false;

    return !items.any((other) =>
        other != item &&
        other.route.length > item.route.length &&
        (currentLocation == other.route ||
            currentLocation.startsWith('${other.route}/')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isExpanded ? 240 : 80,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Navigation items
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...items.map((item) => _NavItem(
                      item: item,
                      isActive: _isActive(item),
                      isExpanded: isExpanded,
                      onTap: () => onNavigate(item.routeName),
                    )),
                  ],
                ),
              ),
            ),
          ),

          // Collapse/expand button
          Padding(
            padding: const EdgeInsets.all(12),
            child: InkWell(
              onTap: onToggleExpanded,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  isExpanded ? Icons.chevron_left : Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Single navigation item in the side rail.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.isActive,
    required this.isExpanded,
    required this.onTap,
  });

  final SideRailItem item;
  final bool isActive;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = isActive ? theme.colorScheme.secondary : Colors.transparent;
    final fgColor = isActive
        ? theme.colorScheme.onSecondary
        : theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.icon, color: fgColor, size: 24),
                if (isExpanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: fgColor,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
