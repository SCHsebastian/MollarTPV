import 'package:flutter/material.dart';
import 'package:mollar_design_system/mollar_design_system.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

List<SideRailItem> navigationItems(BuildContext context) => [
      SideRailItem(
        label: context.l10n.navPos,
        icon: Icons.point_of_sale,
        routeName: 'pos',
        route: '/',
      ),
      SideRailItem(
        label: context.l10n.navCatalog,
        icon: Icons.inventory_2,
        routeName: 'catalog',
        route: '/catalog',
      ),
      SideRailItem(
        label: context.l10n.navHistory,
        icon: Icons.history,
        routeName: 'invoice_history',
        route: '/history',
      ),
      SideRailItem(
        label: context.l10n.navClients,
        icon: Icons.people,
        routeName: 'clients',
        route: '/clients',
      ),
      SideRailItem(
        label: context.l10n.navSettings,
        icon: Icons.settings,
        routeName: 'settings',
        route: '/settings',
      ),
    ];
