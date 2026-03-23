import 'package:flutter/material.dart';

class SideRailItem {
  const SideRailItem({
    required this.label,
    required this.icon,
    required this.routeName,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String routeName;
  final String route;
}

const List<SideRailItem> navigationItems = [
  SideRailItem(
    label: 'POS',
    icon: Icons.point_of_sale,
    routeName: 'pos',
    route: '/',
  ),
  SideRailItem(
    label: 'Catalog',
    icon: Icons.inventory_2,
    routeName: 'catalog',
    route: '/catalog',
  ),
  SideRailItem(
    label: 'History',
    icon: Icons.history,
    routeName: 'invoice_history',
    route: '/history',
  ),
  SideRailItem(
    label: 'Settings',
    icon: Icons.settings,
    routeName: 'settings',
    route: '/settings',
  ),
];
