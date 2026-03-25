import 'package:feature_invoice/src/presentation/bloc/payment_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/payment_event.dart';
import 'package:feature_invoice/src/presentation/bloc/payment_state.dart';
import 'package:feature_invoice/src/presentation/widgets/payment_numpad.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// The three tabs available in the payment bottom sheet.
enum _PaymentTab { cash, card, split }

/// Adaptive payment sheet shown when the user taps "Pay" in the POS.
///
/// - Phone (width < 600): single-column layout.
/// - Tablet / desktop (width >= 600): two-column layout with numpad on the
///   right.
/// - Desktop (width > 900): shown as a centred [Dialog] instead of a bottom
///   sheet.
///
/// Returns `List<PaymentEntry>?` when the user confirms (or `null` if
/// dismissed).
class PaymentBottomSheet extends StatelessWidget {
  const PaymentBottomSheet({required this.total, super.key});

  final double total;

  /// Shows the payment sheet adaptively.
  ///
  /// - Width > 900 → centred [Dialog].
  /// - Otherwise → modal bottom sheet.
  static Future<List<PaymentEntry>?> show(
    BuildContext context,
    double total,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 900) {
      return showDialog<List<PaymentEntry>>(
        context: context,
        builder: (_) => Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600, maxHeight: 500),
            child: PaymentBottomSheet(total: total),
          ),
        ),
      );
    }
    return showModalBottomSheet<List<PaymentEntry>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (_, __) => PaymentBottomSheet(total: total),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PaymentBloc(total: total),
      child: const _PaymentSheetContent(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Internal content — owns the active-tab local state.
// ─────────────────────────────────────────────────────────────────────────────

class _PaymentSheetContent extends StatefulWidget {
  const _PaymentSheetContent();

  @override
  State<_PaymentSheetContent> createState() => _PaymentSheetContentState();
}

class _PaymentSheetContentState extends State<_PaymentSheetContent> {
  _PaymentTab _activeTab = _PaymentTab.cash;

  void _selectTab(_PaymentTab tab) {
    setState(() => _activeTab = tab);

    // Keep the bloc's activeMethod in sync for the two "real" methods.
    final bloc = context.read<PaymentBloc>();
    switch (tab) {
      case _PaymentTab.cash:
        bloc.add(const PaymentEvent.methodSelected(PaymentMethod.cash));
      case _PaymentTab.card:
        bloc.add(const PaymentEvent.methodSelected(PaymentMethod.card));
      case _PaymentTab.split:
        // Split mode: default active method stays cash until user changes it.
        bloc.add(const PaymentEvent.methodSelected(PaymentMethod.cash));
    }
  }

  bool get _isSplitMode => _activeTab == _PaymentTab.split;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PaymentBloc, PaymentState>(
      builder: (context, state) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;

            final leftPanel = _LeftPanel(
              state: state,
              activeTab: _activeTab,
              isSplitMode: _isSplitMode,
              onTabSelected: _selectTab,
              onConfirm: () =>
                  Navigator.of(context).pop(state.entries),
            );

            if (!isWide) {
              // ── Phone: single column ──────────────────────────────────────
              return _SingleColumnLayout(
                state: state,
                isSplitMode: _isSplitMode,
                leftPanel: leftPanel,
              );
            }

            // ── Tablet / desktop: two columns ─────────────────────────────
            return _TwoColumnLayout(
              state: state,
              isSplitMode: _isSplitMode,
              leftPanel: leftPanel,
            );
          },
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Layouts
// ─────────────────────────────────────────────────────────────────────────────

class _SingleColumnLayout extends StatelessWidget {
  const _SingleColumnLayout({
    required this.state,
    required this.isSplitMode,
    required this.leftPanel,
  });

  final PaymentState state;
  final bool isSplitMode;
  final Widget leftPanel;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            leftPanel,
            // Numpad only for cash and split modes.
            if (state.activeMethod == PaymentMethod.cash || isSplitMode) ...[
              const SizedBox(height: 16),
              _NumpadSection(state: state, isSplitMode: isSplitMode),
            ],
          ],
        ),
      ),
    );
  }
}

class _TwoColumnLayout extends StatelessWidget {
  const _TwoColumnLayout({
    required this.state,
    required this.isSplitMode,
    required this.leftPanel,
  });

  final PaymentState state;
  final bool isSplitMode;
  final Widget leftPanel;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: const BorderRadius.all(Radius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left: total, method tabs, split entries, confirm button.
            Expanded(
              flex: 5,
              child: SingleChildScrollView(child: leftPanel),
            ),
            const SizedBox(width: 24),
            // Right: numpad (hidden for card-only mode).
            Expanded(
              flex: 5,
              child: (state.activeMethod == PaymentMethod.cash || isSplitMode)
                  ? SingleChildScrollView(
                      child: _NumpadSection(
                        state: state,
                        isSplitMode: isSplitMode,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Left panel: total, method tabs, split list, confirm button.
// ─────────────────────────────────────────────────────────────────────────────

class _LeftPanel extends StatelessWidget {
  const _LeftPanel({
    required this.state,
    required this.activeTab,
    required this.isSplitMode,
    required this.onTabSelected,
    required this.onConfirm,
  });

  final PaymentState state;
  final _PaymentTab activeTab;
  final bool isSplitMode;
  final ValueChanged<_PaymentTab> onTabSelected;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Total display ─────────────────────────────────────────────────
        Text('Total', style: theme.textTheme.labelLarge),
        Text(
          '${state.total.toStringAsFixed(2)} \u20AC',
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 20),

        // ── Method tabs ───────────────────────────────────────────────────
        SegmentedButton<_PaymentTab>(
          segments: const [
            ButtonSegment(
              value: _PaymentTab.cash,
              icon: Icon(Icons.payments_outlined),
              label: Text('Cash'),
            ),
            ButtonSegment(
              value: _PaymentTab.card,
              icon: Icon(Icons.credit_card_outlined),
              label: Text('Card'),
            ),
            ButtonSegment(
              value: _PaymentTab.split,
              icon: Icon(Icons.call_split_outlined),
              label: Text('Split'),
            ),
          ],
          selected: {activeTab},
          onSelectionChanged: (s) => onTabSelected(s.first),
        ),
        const SizedBox(height: 20),

        // ── Card mode: single confirm button ──────────────────────────────
        if (activeTab == _PaymentTab.card) ...[
          _CardModeContent(state: state, onConfirm: onConfirm),
        ],

        // ── Split mode: entry list + add button ───────────────────────────
        if (activeTab == _PaymentTab.split) ...[
          _SplitModeContent(state: state, onConfirm: onConfirm),
        ],

        // ── Cash mode: summary + confirm ──────────────────────────────────
        if (activeTab == _PaymentTab.cash) ...[
          _CashModeContent(state: state, onConfirm: onConfirm),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Mode-specific content widgets
// ─────────────────────────────────────────────────────────────────────────────

class _CashModeContent extends StatelessWidget {
  const _CashModeContent({required this.state, required this.onConfirm});

  final PaymentState state;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canConfirm = state.canConfirm;
    final change = state.change;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canConfirm) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Change',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                Text(
                  '${change.toStringAsFixed(2)} \u20AC',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        FilledButton.icon(
          onPressed: canConfirm ? onConfirm : null,
          icon: const Icon(Icons.check_circle_outline),
          label: Text(
            canConfirm
                ? 'Confirm — Change: ${change.toStringAsFixed(2)}\u20AC'
                : 'Enter amount',
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            textStyle: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }
}

class _CardModeContent extends StatelessWidget {
  const _CardModeContent({required this.state, required this.onConfirm});

  final PaymentState state;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Card payment',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${state.total.toStringAsFixed(2)} \u20AC',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () {
            // Card payment: create a card entry for the full total, then
            // confirm.
            context.read<PaymentBloc>().add(
              const PaymentEvent.exactAmountPressed(),
            );
            // Use a post-frame callback so the bloc has time to update before
            // we pop.
            WidgetsBinding.instance.addPostFrameCallback((_) => onConfirm());
          },
          icon: const Icon(Icons.credit_card),
          label: const Text('Confirm Card Payment'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            textStyle: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }
}

class _SplitModeContent extends StatelessWidget {
  const _SplitModeContent({required this.state, required this.onConfirm});

  final PaymentState state;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bloc = context.read<PaymentBloc>();
    final remaining = state.remaining;
    final canConfirm = state.canConfirm;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Remaining amount indicator ────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Remaining', style: theme.textTheme.labelLarge),
            Text(
              '${remaining.clamp(0, double.infinity).toStringAsFixed(2)}'
              ' \u20AC',
              style: theme.textTheme.titleMedium?.copyWith(
                color: canConfirm
                    ? colorScheme.primary
                    : colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ── Entry list ────────────────────────────────────────────────────
        if (state.entries.isNotEmpty) ...[
          ...state.entries.asMap().entries.map((e) {
            final index = e.key;
            final entry = e.value;
            final methodLabel =
                entry.method == PaymentMethod.cash ? 'Cash' : 'Card';
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  entry.method == PaymentMethod.cash
                      ? Icons.payments_outlined
                      : Icons.credit_card_outlined,
                  color: colorScheme.primary,
                ),
                title: Text(methodLabel),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${entry.amount.toStringAsFixed(2)} \u20AC',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      color: colorScheme.error,
                      onPressed: () => bloc.add(
                        PaymentEvent.splitEntryRemoved(index),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
        ],

        // ── Method selector for the next entry ───────────────────────────
        SegmentedButton<PaymentMethod>(
          segments: const [
            ButtonSegment(
              value: PaymentMethod.cash,
              icon: Icon(Icons.payments_outlined),
              label: Text('Cash'),
            ),
            ButtonSegment(
              value: PaymentMethod.card,
              icon: Icon(Icons.credit_card_outlined),
              label: Text('Card'),
            ),
          ],
          selected: {state.activeMethod},
          onSelectionChanged: (s) =>
              bloc.add(PaymentEvent.methodSelected(s.first)),
        ),
        const SizedBox(height: 12),

        // ── Add entry button ──────────────────────────────────────────────
        _AddEntryButton(state: state, bloc: bloc),
        const SizedBox(height: 12),

        // ── Confirm button ────────────────────────────────────────────────
        FilledButton.icon(
          onPressed: canConfirm ? onConfirm : null,
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Confirm Split Payment'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            textStyle: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }
}

/// Extracted to keep line lengths in check — shows the "Add Cash/Card X.XX€"
/// outlined button used in split mode.
class _AddEntryButton extends StatelessWidget {
  const _AddEntryButton({required this.state, required this.bloc});

  final PaymentState state;
  final PaymentBloc bloc;

  @override
  Widget build(BuildContext context) {
    final methodLabel =
        state.activeMethod == PaymentMethod.cash ? 'Cash' : 'Card';
    final amtLabel = state.currentAmount.toStringAsFixed(2);
    final hasAmount = state.currentAmount > 0;

    return OutlinedButton.icon(
      onPressed: hasAmount
          ? () => bloc.add(const PaymentEvent.splitEntryConfirmed())
          : null,
      icon: const Icon(Icons.add),
      label: Text(
        hasAmount
            ? 'Add $methodLabel $amtLabel\u20AC'
            : 'Enter amount above',
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Numpad section — dispatches events to PaymentBloc.
// ─────────────────────────────────────────────────────────────────────────────

class _NumpadSection extends StatelessWidget {
  const _NumpadSection({required this.state, required this.isSplitMode});

  final PaymentState state;
  final bool isSplitMode;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PaymentBloc>();

    final label = isSplitMode
        ? (state.activeMethod == PaymentMethod.cash
            ? 'Cash amount'
            : 'Card amount')
        : 'Cash tendered';

    return PaymentNumpad(
      currentInput: state.currentInput,
      label: label,
      showRestButton: isSplitMode,
      onDigit: (d) => bloc.add(PaymentEvent.digitPressed(d)),
      onBackspace: () => bloc.add(const PaymentEvent.backspacePressed()),
      onClear: () => bloc.add(const PaymentEvent.clearPressed()),
      onQuickAmount: (a) => bloc.add(PaymentEvent.quickAmountPressed(a)),
      onExact: () => bloc.add(const PaymentEvent.exactAmountPressed()),
      onRest: isSplitMode
          ? () => bloc.add(const PaymentEvent.restAmountPressed())
          : null,
    );
  }
}
