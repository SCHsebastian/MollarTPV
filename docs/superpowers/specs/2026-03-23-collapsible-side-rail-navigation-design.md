# Collapsible Side Rail Navigation

**Date:** 2026-03-23
**Status:** In Review
**Scope:** Add a Material 3 collapsible side rail for app-wide navigation with 4 main sections: Catalog, Invoice (create), Invoice History, Settings.

---

## Summary

Build a **collapsible side rail organism** following the Atomic Design system. The side rail will:
- Display navigation items (Catalog, Invoice, Invoice History, Settings) with icons + labels
- Collapse/expand on user tap with smooth animation
- Highlight the active route based on `GoRouter` location
- Persist expanded/collapsed state to local storage
- Reuse `MollarButton` atoms for consistent styling

The side rail is an **Organism** (composed from atoms), integrated into an **AppScaffold template** at the app level.

---

## Architecture

### Component Hierarchy

```
MollarSideRail (Organism)
  ├─ MollarButton atoms (navigation items)
  └─ Collapse/expand toggle button (atom)

AppScaffold (Template)
  ├─ Manages: expanded state, persistence, route highlighting
  ├─ Contains: MollarSideRail + router navigator
  └─ Wraps: App root widget tree
```

### File Structure

```
lib/core/design_system/organisms/
└── mollar_side_rail.dart           # Stateless side rail component

lib/app/scaffold/
├── app_scaffold.dart               # Stateful wrapper with state management
├── navigation_config.dart          # Navigation item definitions
└── navigation_state.dart           # State management (expand/collapse + persistence)
```

---

## Design Specifications

### MollarSideRail (Organism)

**Purpose:** Render collapsible navigation items using Material 3 `NavigationRail` pattern with custom button styling.

#### Props

| Param | Type | Notes |
|-------|------|-------|
| `items` | `List<SideRailItem>` | Navigation items with icon, label, route name |
| `currentLocation` | `String` | Current GoRouter location (e.g., `/catalog`) |
| `isExpanded` | `bool` | Expanded (labels visible) or collapsed (icons only) |
| `onToggleExpanded` | `VoidCallback` | Fired when user taps collapse/expand button |
| `onNavigate` | `Function(String routeName)` | Fired when user taps a nav item |

#### SideRailItem Model

```dart
class SideRailItem {
  final String icon;           // Material icon name (e.g., "inventory_2")
  final String label;          // Display text (e.g., "Catalog")
  final String routeName;      // GoRouter route name (e.g., "catalog")
  final String route;          // GoRouter path (e.g., "/catalog")
}
```

#### Visual Behavior

- **Width:** 80dp when collapsed, 240dp when expanded
- **Animation:** 300ms AnimatedContainer transition
- **Items:** Stack vertically, spaced 8dp apart
- **Active state:** Item with matching `routeName` uses `secondary` bg (terracotta), white text
- **Inactive state:** `onSurfaceVariant` icon + text
- **Collapse button:** Bottom of rail, toggles expand/collapse
- **Elevation:** 2, subtle shadow to separate from content

#### Styling (via Theme)

- Use `Theme.of(context).colorScheme` for colors
- Active item: `secondary` bg (terracotta COBRAR), `onSecondary` text
- Inactive item: `onSurfaceVariant` text
- Bg: `surface`
- Divider: `outlineVariant` at 20% opacity

**Implementation notes:**
- Reuse `MollarButton` with `variant: tonal` for nav items
- Single icon + label per item (no sub-routes in this MVP)
- AnimatedContainer handles expand/collapse smoothly

---

### AppScaffold (Template)

**Purpose:** Wrap the entire app router with the side rail, managing state and persistence.

#### Props

| Param | Type | Notes |
|-------|------|-------|
| `child` | `Widget` | Router navigator widget (from `GoRouter`) |

#### Responsibilities

1. **State Management:** Track `isExpanded` state
2. **Persistence:** Save/load `isExpanded` to `SharedPreferences` or Drift
3. **Route Awareness:** Listen to `GoRouter` location changes, pass current location to `MollarSideRail`
4. **Navigation:** Navigate via `context.go()` when user taps nav items

#### State Lifecycle

```
AppScaffold created
  ↓
Load saved isExpanded state from storage
  ↓
Listen to GoRouter location changes
  ↓
User taps nav item → context.go(routeName)
  ↓
GoRouter updates location → rebuild MollarSideRail with new location
  ↓
User taps collapse button → toggle isExpanded, save to storage
```

#### Navigation Configuration

Define nav items in `navigation_config.dart`:

```dart
const List<SideRailItem> navigationItems = [
  SideRailItem(
    icon: 'inventory_2',
    label: 'Catalog',
    routeName: 'catalog',
    route: '/catalog',
  ),
  SideRailItem(
    icon: 'receipt_long',
    label: 'Invoice',
    routeName: 'issue_invoice',
    route: '/invoice',
  ),
  SideRailItem(
    icon: 'history',
    label: 'History',
    routeName: 'invoice_history',
    route: '/invoice/history',
  ),
  SideRailItem(
    icon: 'settings',
    label: 'Settings',
    routeName: 'settings',
    route: '/settings',
  ),
];
```

---

## Implementation Plan

### Phase 1: Organism (`MollarSideRail`)

1. Create `lib/core/design_system/organisms/mollar_side_rail.dart`
2. Build stateless widget with props above
3. Render collapsible layout using `AnimatedContainer`
4. Reuse `MollarButton` for nav items
5. Add to `lib/core/design_system/design_system.dart` exports

**Output:** Reusable, testable organism that knows nothing about routing.

### Phase 2: Templates & App Integration

1. Create `lib/app/scaffold/navigation_config.dart` with nav item definitions
2. Create `lib/app/scaffold/navigation_state.dart` with state management logic
3. Create `lib/app/scaffold/app_scaffold.dart` wrapping the router
4. Modify `lib/app/app.dart` to wrap `MaterialApp.router` in `AppScaffold`
5. Add route names to `CatalogRoutes`, `InvoiceRoutes` (ensure consistency with config)

**Output:** Side rail integrated into app, persists state, highlights active route.

### Phase 3: Invoice History Feature

1. Create `feature_invoice_history` package with route, BLoC, page
2. Add `InvoiceHistoryRoutes` to `AppRouter`
3. Wire up navigation in `navigation_config.dart`

---

## Design Decisions

1. **Organism pattern** — Side rail is a composed UI element (organism), not a template. Atoms (`MollarButton`) inside. App layer (`AppScaffold`) provides state/routing awareness.
2. **No circular dependencies** — Design system doesn't import from app or features. App layer wires them together.
3. **Simple state** — Collapse/expand state managed at app level with `Provider` or `ValueNotifier`, not a full Bloc (KISS).
4. **Persistence** — Save to `SharedPreferences` initially; can migrate to Drift later if needed.
5. **Material 3 compliance** — Follow Material Design 3 navigation rail specs for accessibility and consistency.
6. **Route-aware highlighting** — Listen to `GoRouter.of(context).location` to determine active nav item.

---

## Testing Strategy

- **Unit tests:** `SideRailItem` model
- **Widget tests:** `MollarSideRail` with various props (expanded/collapsed, active routes)
- **Integration tests:** `AppScaffold` with full router, verify navigation and state persistence

---

## Future Enhancements

- **Settings persistence:** Allow users to customize nav item visibility or order
- **Nested routes:** Support sub-items under main routes (e.g., Categories → Products within Catalog)
- **Analytics:** Track nav item taps for usage insights
- **Animations:** Add icon-label stagger animation on expand

---

## Acceptance Criteria

✅ Side rail renders with icon + label when expanded
✅ Side rail shows icons only when collapsed
✅ Collapse/expand animation smooth (300ms)
✅ Active route highlights correctly (secondary bg)
✅ Expanded/collapsed state persists across app restarts
✅ Navigation via nav item taps works (context.go)
✅ No circular dependencies (design system clean)
✅ Reuses `MollarButton` atoms
