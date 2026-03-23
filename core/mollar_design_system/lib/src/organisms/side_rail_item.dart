import 'package:flutter/material.dart';

/// Data class representing a navigation item in the side rail.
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
