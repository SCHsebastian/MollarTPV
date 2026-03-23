# Collapsible Side Rail Navigation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement a collapsible Material 3 side rail navigation organism integrated into the app with route awareness and state persistence.

**Architecture:** Build `MollarSideRail` as a stateless organism in the design system, compose it into `AppScaffold` template that manages expanded state and routing integration, then integrate `AppScaffold` into the root `App` widget.

**Tech Stack:** Flutter, Material 3, GoRouter, Provider (for simple state), SharedPreferences (for persistence)

---

## File Structure

### New Files
```
lib/core/design_system/organisms/
└── mollar_side_rail.dart           # Stateless side rail component + SideRailItem model

lib/app/scaffold/
├── app_scaffold.dart               # Stateful template wrapping router
├── navigation_config.dart          # Navigation item definitions
└── navigation_state.dart           # State management (expand/collapse + persistence)
```

### Modified Files
```
lib/core/design_system/design_system.dart    # Export MollarSideRail
lib/app/app.dart                             # Wrap MaterialApp.router in AppScaffold
lib/app/router/app_router.dart               # Ensure route names match config
lib/features/feature_catalog/routes/catalog_routes.dart    # Add route name
lib/features/feature_invoice/routes/invoice_routes.dart    # Add route names
pubspec.yaml                                 # Add provider package (if not present)
```

---

## Task Breakdown

### Task 1: Add Provider Dependency

**Files:**
- Modify: `pubspec.yaml`

- [ ] **Step 1: Check if provider is already added**

Run: `grep -i "provider:" pubspec.yaml`

- [ ] **Step 2: If not present, add provider to pubspec.yaml**

Add to `dependencies:` section (after `flutter_bloc`):
```yaml
  provider: ^6.4.0
```

- [ ] **Step 3: Get dependencies**

Run: `flutter pub get`
Expected: "packages pub get succeeded"

---

### Task 2: Create SideRailItem Model

**Files:**
- Create: `lib/app/scaffold/navigation_config.dart`

- [ ] **Step 1: Write navigation_config.dart with SideRailItem class and nav items**

```dart
import 'package:flutter/material.dart';

/// Navigation item for the side rail.
class SideRailItem {
  final String label;      // Display text (e.g., "Catalog")
  final IconData icon;     // Material icon (e.g., Icons.inventory_2)
  final String routeName;  // GoRouter route name (e.g., "catalog")
  final String route;      // GoRouter path (e.g., "/catalog")

  const SideRailItem({
    required this.label,
    required this.icon,
    required this.routeName,
    required this.route,
  });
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
```

- [ ] **Step 2: Commit**

```bash
git add lib/app/scaffold/navigation_config.dart pubspec.yaml pubspec.lock
git commit -m "feat: add navigation config with SideRailItem model

Define navigation items for Catalog, Invoice, History, and Settings.

Co-Authored-By: Claude Haiku 4.5 <noreply@anthropic.com>"
```

---

### Task 3: Create Navigation State Management

**Files:**
- Create: `lib/app/scaffold/navigation_state.dart`

- [ ] **Step 1: Write navigation_state.dart**

```dart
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
```

- [ ] **Step 2: Commit**

```bash
git add lib/app/scaffold/navigation_state.dart
git commit -m "feat: add navigation state management

Manages side rail expanded/collapsed state with SharedPreferences persistence.

Co-Authored-By: Claude Haiku 4.5 <noreply@anthropic.com>"
```

---

### Task 4: Create MollarSideRail Organism

**Files:**
- Create: `lib/core/design_system/organisms/mollar_side_rail.dart`

- [ ] **Step 1: Write MollarSideRail widget**

```dart
import 'package:flutter/material.dart';
import 'package:mollar_tpv/app/scaffold/navigation_config.dart';
import 'package:mollar_tpv/core/design_system/atoms/mollar_button.dart';

/// Collapsible side rail organism for app navigation.
///
/// Displays navigation items with icons and optional labels.
/// Animates between expanded (labels visible) and collapsed (icons only) states.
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
  final Function(String routeName) onNavigate;

  bool _isActive(SideRailItem item) {
    return currentLocation.startsWith(item.route);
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Navigation items
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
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
            child: Tooltip(
              message: isExpanded ? 'Collapse' : 'Expand',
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
```

- [ ] **Step 2: Export MollarSideRail from design_system.dart**

In `lib/core/design_system/design_system.dart`, add to organisms section:
```dart
// Organisms
export 'organisms/mollar_side_rail.dart';
export 'organisms/mollar_summary_card.dart';
```

- [ ] **Step 3: Commit**

```bash
git add lib/core/design_system/organisms/mollar_side_rail.dart lib/core/design_system/design_system.dart
git commit -m "feat(design_system): add MollarSideRail organism

Implement collapsible side rail with navigation items, active state
highlighting, and smooth expand/collapse animation using Material 3.

Co-Authored-By: Claude Haiku 4.5 <noreply@anthropic.com>"
```

---

### Task 5: Create AppScaffold Template

**Files:**
- Create: `lib/app/scaffold/app_scaffold.dart`

- [ ] **Step 1: Write AppScaffold widget**

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/app/scaffold/navigation_config.dart';
import 'package:mollar_tpv/app/scaffold/navigation_state.dart';
import 'package:mollar_tpv/core/design_system/organisms/mollar_side_rail.dart';
import 'package:provider/provider.dart';

/// App-level scaffold wrapping the router with side rail navigation.
///
/// Manages side rail state (expanded/collapsed), persists it to storage,
/// and provides route-aware highlighting for active nav items.
class AppScaffold extends StatefulWidget {
  const AppScaffold({required this.child, super.key});

  final Widget child;

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  late final NavigationState _navigationState;

  @override
  void initState() {
    super.initState();
    _navigationState = NavigationState();
    _navigationState.loadState();
  }

  @override
  void dispose() {
    _navigationState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NavigationState>.value(
      value: _navigationState,
      child: Consumer<NavigationState>(
        builder: (context, navState, _) {
          return Router(
            routerDelegate: _AppScaffoldRouter(child: widget.child),
            routeInformationProvider:
                GoRouter.of(context).routeInformationProvider,
            routeInformationParser:
                GoRouter.of(context).routeInformationParser,
            backButtonDispatcher: RootBackButtonDispatcher(),
          );
        },
      ),
    );
  }
}

/// Custom router delegate that wraps the child with side rail.
class _AppScaffoldRouter extends RouterDelegate<RouteSettings> {
  final Widget child;

  _AppScaffoldRouter({required this.child});

  @override
  Widget build(BuildContext context) {
    final navState = context.watch<NavigationState>();
    final location = GoRouter.of(context).location;

    return Scaffold(
      body: Row(
        children: [
          MollarSideRail(
            items: navigationItems,
            currentLocation: location,
            isExpanded: navState.isExpanded,
            onToggleExpanded: () => navState.toggleExpanded(),
            onNavigate: (routeName) {
              final item = navigationItems
                  .firstWhere((i) => i.routeName == routeName);
              context.go(item.route);
            },
          ),
          Expanded(child: child),
        ],
      ),
    );
  }

  @override
  Future<void> setNewRoutePath(RouteSettings configuration) async {}

  @override
  RouteSettings? get currentConfiguration => null;
}
```

**Wait, this approach is too complex.** Let me simplify using a direct widget instead of RouterDelegate.

- [ ] **Step 1 (Revised): Write simplified AppScaffold widget**

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/app/scaffold/navigation_config.dart';
import 'package:mollar_tpv/app/scaffold/navigation_state.dart';
import 'package:mollar_tpv/core/design_system/organisms/mollar_side_rail.dart';
import 'package:provider/provider.dart';

/// App-level scaffold wrapping content with side rail navigation.
///
/// Manages side rail state (expanded/collapsed), persists it to storage,
/// and provides route-aware highlighting for active nav items.
class AppScaffold extends StatefulWidget {
  const AppScaffold({required this.child, super.key});

  final Widget child;

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  late final NavigationState _navigationState;

  @override
  void initState() {
    super.initState();
    _navigationState = NavigationState();
    _navigationState.loadState();
  }

  @override
  void dispose() {
    _navigationState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NavigationState>.value(
      value: _navigationState,
      child: _ScaffoldContent(child: widget.child),
    );
  }
}

/// Inner widget that rebuilds when navigation state changes.
class _ScaffoldContent extends StatelessWidget {
  const _ScaffoldContent({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final navState = context.watch<NavigationState>();
    final location = GoRouter.of(context).location;

    return Scaffold(
      body: Row(
        children: [
          MollarSideRail(
            items: navigationItems,
            currentLocation: location,
            isExpanded: navState.isExpanded,
            onToggleExpanded: () => navState.toggleExpanded(),
            onNavigate: (routeName) {
              final item = navigationItems
                  .firstWhere((i) => i.routeName == routeName);
              context.go(item.route);
            },
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/app/scaffold/app_scaffold.dart
git commit -m "feat(app): add AppScaffold template with side rail integration

Wraps router content with collapsible side rail, manages navigation state,
and provides route-aware highlighting via GoRouter integration.

Co-Authored-By: Claude Haiku 4.5 <noreply@anthropic.com>"
```

---

### Task 6: Add shared_preferences Dependency

**Files:**
- Modify: `pubspec.yaml`

- [ ] **Step 1: Add shared_preferences to pubspec.yaml**

Add to `dependencies:` section:
```yaml
  shared_preferences: ^2.2.0
```

- [ ] **Step 2: Get dependencies**

Run: `flutter pub get`
Expected: "packages pub get succeeded"

- [ ] **Step 3: Commit**

```bash
git add pubspec.yaml pubspec.lock
git commit -m "chore: add shared_preferences dependency

Required for side rail state persistence.

Co-Authored-By: Claude Haiku 4.5 <noreply@anthropic.com>"
```

---

### Task 7: Update App Widget to Use AppScaffold

**Files:**
- Modify: `lib/app/app.dart`

- [ ] **Step 1: Read current app.dart to see structure**

- [ ] **Step 2: Update App widget to wrap MaterialApp.router in AppScaffold**

Old code:
```dart
import 'package:flutter/material.dart';
import 'package:mollar_tpv/app/router/app_router.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Mollar TPV',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: AppRouter.router,
    );
  }
}
```

New code:
```dart
import 'package:flutter/material.dart';
import 'package:mollar_tpv/app/router/app_router.dart';
import 'package:mollar_tpv/app/scaffold/app_scaffold.dart';
import 'package:mollar_tpv/core/design_system/theme/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Mollar TPV',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: AppRouter.router,
      builder: (context, child) {
        return AppScaffold(child: child ?? const SizedBox.shrink());
      },
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/app/app.dart
git commit -m "feat(app): integrate AppScaffold for side rail navigation

Wrap MaterialApp.router builder with AppScaffold to add collapsible
side rail to all routes.

Co-Authored-By: Claude Haiku 4.5 <noreply@anthropic.com>"
```

---

### Task 8: Ensure Route Names Consistency

**Files:**
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/features/feature_catalog/routes/catalog_routes.dart`
- Modify: `lib/features/feature_invoice/routes/invoice_routes.dart`

- [ ] **Step 1: Read catalog_routes.dart and verify route names**

Verify that the `catalogName` constant is `'catalog'` (should match `navigationItems` in config).

- [ ] **Step 2: Read invoice_routes.dart and verify route names**

Verify route name for "Issue Invoice" is `'issue_invoice'`.

- [ ] **Step 3: Check if invoice_history route exists**

If not, we'll add a placeholder for now. Invoice History feature can be implemented later.

- [ ] **Step 4: If invoice_history route is missing, add placeholder to invoice_routes.dart**

Add after the main invoice route:
```dart
GoRoute(
  path: 'history',
  name: 'invoice_history',
  builder: (context, state) {
    return const Scaffold(
      body: Center(
        child: Text('Invoice History (Coming Soon)'),
      ),
    );
  },
),
```

- [ ] **Step 5: Verify route names in app_router.dart match navigation_config.dart**

Routes should be:
- `catalog` → `/catalog`
- `issue_invoice` → `/invoice`
- `invoice_history` → `/invoice/history`
- (Settings route will be added in a future task)

- [ ] **Step 6: Commit**

```bash
git add lib/features/feature_invoice/routes/invoice_routes.dart
git commit -m "feat(invoice): add placeholder for invoice history route

Add invoice_history route with temporary Coming Soon view.
Will be implemented with full InvoiceHistoryPage feature.

Co-Authored-By: Claude Haiku 4.5 <noreply@anthropic.com>"
```

---

### Task 9: Test Navigation Integration

**Files:**
- Manual testing (no unit tests for this task)

- [ ] **Step 1: Run the app**

```bash
flutter run -d chrome
```

Expected: App launches, side rail visible on left with 4 nav items (Catalog, Invoice, History, Settings placeholder).

- [ ] **Step 2: Test expand/collapse**

Tap the collapse/expand icon (chevron) at bottom of side rail.
Expected: Side rail animates to icon-only width, labels disappear. Tap again to expand.

- [ ] **Step 3: Test navigation**

Tap "Catalog" in side rail.
Expected: Route changes to `/catalog`, side rail item highlights in secondary color.

Tap "Invoice" in side rail.
Expected: Route changes to `/invoice`, highlights change.

- [ ] **Step 4: Test persistence**

Collapse the side rail.
Hot restart the app (`r` in terminal).
Expected: Side rail remains collapsed (state persisted).

Expand it.
Close and reopen app.
Expected: Side rail remains expanded.

- [ ] **Step 5: Verify no circular dependencies**

Run:
```bash
flutter pub check
```

Expected: No errors or warnings about circular imports.

---

### Task 10: Final Commit and Code Review

**Files:**
- All files from above tasks

- [ ] **Step 1: Review all changes**

```bash
git log --oneline -10
```

Verify commits are in order (design_system, navigation_state, side_rail, app_scaffold, dependencies, app.dart, routes).

- [ ] **Step 2: Check git status is clean**

```bash
git status
```

Expected: "On branch feature/catalog" with no untracked files.

---

## Acceptance Criteria

✅ MollarSideRail renders with icon + label when expanded
✅ MollarSideRail shows icons only when collapsed
✅ Collapse/expand animation is smooth (300ms)
✅ Active route highlights with secondary color background
✅ Expanded/collapsed state persists across app restarts
✅ Navigation via side rail taps works (context.go)
✅ No circular dependencies (design_system stays clean)
✅ Reuses MollarButton atoms for consistent styling
✅ All nav items functional (Catalog, Invoice, History placeholder, Settings placeholder)

---

## Notes for Implementer

- **If you encounter import issues:** Make sure all `pubspec.yaml` dependencies are added before writing code that imports them.
- **If navigation doesn't work:** Verify `GoRouter.of(context)` is available where `AppScaffold` is used. The `builder` callback in `MaterialApp.router` should have access to it.
- **If state doesn't persist:** Ensure `SharedPreferences` is initialized before `navigLoadState()` is called.
- **Settings route placeholder:** Can be left as-is for now. Will be implemented as a real feature later.
