import 'package:flutter/material.dart';

/// Navigation item for the side rail.
class SideRailItem {
  const SideRailItem({
    required this.label,
    required this.icon,
    required this.routeName,
    required this.route,
  });

  final String label;      // Display text (e.g., "Catalog")
  final IconData icon;     // Material icon (e.g., Icons.inventory_2)
  final String routeName;  // GoRouter route name (e.g., "catalog")
  final String route;      // GoRouter path (e.g., "/catalog")
}

/// Main navigation items for the app.
const List<SideRailItem> navigationItems = [
  SideRailItem(
    label: 'Catalog',
    icon: Icons.inventory_2,
    routeName: 'catalog',
    route: '/catalog',
  ),
  SideRailItem(
    label: 'Invoice',
    icon: Icons.receipt_long,
    routeName: 'issue_invoice',
    route: '/invoice',
  ),
  SideRailItem(
    label: 'History',
    icon: Icons.history,
    routeName: 'invoice_history',
    route: '/invoice/history',
  ),
  SideRailItem(
    label: 'Settings',
    icon: Icons.settings,
    routeName: 'settings',
    route: '/settings',
  ),
];
