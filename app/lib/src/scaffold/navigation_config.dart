import 'package:flutter/material.dart';
import 'package:mollar_design_system/mollar_design_system.dart';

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
    label: 'Clients',
    icon: Icons.people,
    routeName: 'clients',
    route: '/clients',
  ),
  SideRailItem(
    label: 'Settings',
    icon: Icons.settings,
    routeName: 'settings',
    route: '/settings',
  ),
];
