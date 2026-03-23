import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages side rail expanded/collapsed state and persistence.
class NavigationState extends ChangeNotifier {
  static const String _expandedKey = 'side_rail_expanded';

  bool _isExpanded = true;

  bool get isExpanded => _isExpanded;

  /// Load saved state from SharedPreferences.
  Future<void> loadState() async {
    final prefs = await SharedPreferences.getInstance();
    _isExpanded = prefs.getBool(_expandedKey) ?? true;
    notifyListeners();
  }

  /// Toggle expanded state and persist to SharedPreferences.
  Future<void> toggleExpanded() async {
    _isExpanded = !_isExpanded;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_expandedKey, _isExpanded);
    notifyListeners();
  }
}
