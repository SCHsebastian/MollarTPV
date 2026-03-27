import 'package:feature_invoice/src/presentation/bloc/payment_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/payment_event.dart';
import 'package:feature_invoice/src/presentation/bloc/payment_state.dart';
import 'package:feature_invoice/src/presentation/widgets/payment_numpad.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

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
  static Future<List<PaymentEntry>?> show(
    BuildContext context,
    double total,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 900) {
      return showDialog<List<PaymentEntry>>(
        context: context,
        builder: (_) => Dialog(
          child: FractionallySizedBox(
            widthFactor: 0.6,
            heightFactor: 0.85,
            child: PaymentBottomSheet(total: total),
          ),
        ),
      );
    }
    return showModalBottomSheet<List<PaymentEntry>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.92,
        child: PaymentBottomSheet(total: total),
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

    final bloc = context.read<PaymentBloc>();
    switch (tab) {
      case _PaymentTab.cash:
        bloc.add(const PaymentEvent.methodSelected(PaymentMethod.cash));
      case _PaymentTab.card:
        bloc.add(const PaymentEvent.methodSelected(PaymentMethod.card));
      case _PaymentTab.split:
        bloc.add(const PaymentEvent.methodSelected(PaymentMethod.cash));
    }
  }

  bool get _isSplitMode => _activeTab == _PaymentTab.split;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PaymentBloc, PaymentState>(
      listenWhen: (prev, curr) => curr.confirmedEntries != null,
      listener: (context, state) {
        Navigator.of(context).pop(state.confirmedEntries);
      },
      child: BlocBuilder<PaymentBloc, PaymentState>(
        builder: (context, state) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;

              final leftPanel = _LeftPanel(
                state: state,
                activeTab: _activeTab,
                isSplitMode: _isSplitMode,
                onTabSelected: _selectTab,
              );

              if (!isWide) {
                return _SingleColumnLayout(
                  state: state,
                  isSplitMode: _isSplitMode,
                  leftPanel: leftPanel,
                );
              }

              return _TwoColumnLayout(
                state: state,
                isSplitMode: _isSplitMode,
                leftPanel: leftPanel,
              );
            },
          );
        },
      ),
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
            _TotalHeader(total: state.total),
            leftPanel,
            if (state.activeMethod == PaymentMethod.cash ||
                isSplitMode) ...[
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TotalHeader(total: state.total),
            if (_showNumpad)
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(child: leftPanel),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(
                        child: _NumpadSection(
                          state: state,
                          isSplitMode: isSplitMode,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Expanded(child: SingleChildScrollView(child: leftPanel)),
          ],
        ),
      ),
    );
  }

  bool get _showNumpad =>
      state.activeMethod == PaymentMethod.cash || isSplitMode;
}

// ─────────────────────────────────────────────────────────────────────────────
// Header and pill widgets
// ─────────────────────────────────────────────────────────────────────────────

/// Full-width header showing the invoice total in displayLarge.
/// Rendered at the top of both single-column and two-column layouts.
class _TotalHeader extends StatelessWidget {
  const _TotalHeader({required this.total});

  final double total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            context.l10n.paymentTotal,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            '${total.toStringAsFixed(2)} \u20AC',
            style: theme.textTheme.displayLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Prominent pill showing cash change, exact, or insufficient-amount state.
class _ChangePill extends StatelessWidget {
  const _ChangePill({
    required this.canConfirm,
    required this.change,
  });

  final bool canConfirm;
  final double change;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    // Insufficient amount entered — prompt the cashier.
    if (!canConfirm) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.arrow_upward, size: 16, color: cs.onErrorContainer),
            const SizedBox(width: 6),
            Text(
              context.l10n.paymentEnterAmount,
              style: theme.textTheme.titleMedium?.copyWith(
                color: cs.onErrorContainer,
              ),
            ),
          ],
        ),
      );
    }

    // Exact amount — confirmation indicator.
    if (change.abs() < 0.005) {
      return Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline,
                size: 16, color: cs.onSurface),
            const SizedBox(width: 6),
            Text(
              context.l10n.paymentExact,
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    // Change due — large green pill.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: cs.primary,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Column(
        children: [
          Text(
            context.l10n.paymentChange,
            style: theme.textTheme.labelMedium?.copyWith(
              color: cs.onPrimary.withValues(alpha: 0.8),
            ),
          ),
          Text(
            '${change.toStringAsFixed(2)} \u20AC',
            style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Left panel: method tabs, mode content.
// ─────────────────────────────────────────────────────────────────────────────

class _LeftPanel extends StatelessWidget {
  const _LeftPanel({
    required this.state,
    required this.activeTab,
    required this.isSplitMode,
    required this.onTabSelected,
  });

  final PaymentState state;
  final _PaymentTab activeTab;
  final bool isSplitMode;
  final ValueChanged<_PaymentTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<_PaymentTab>(
          segments: [
            ButtonSegment(
              value: _PaymentTab.cash,
              icon: Icon(Icons.payments_outlined),
              label: Text(context.l10n.paymentCash),
            ),
            ButtonSegment(
              value: _PaymentTab.card,
              icon: Icon(Icons.credit_card_outlined),
              label: Text(context.l10n.paymentCard),
            ),
            ButtonSegment(
              value: _PaymentTab.split,
              icon: Icon(Icons.call_split_outlined),
              label: Text(context.l10n.paymentSplit),
            ),
          ],
          selected: {activeTab},
          onSelectionChanged: (s) => onTabSelected(s.first),
        ),
        const SizedBox(height: 20),

        if (activeTab == _PaymentTab.card) ...[
          _CardModeContent(state: state),
        ],
        if (activeTab == _PaymentTab.split) ...[
          _SplitModeContent(state: state),
        ],
        if (activeTab == _PaymentTab.cash) ...[
          _CashModeContent(state: state),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Mode-specific content widgets — only read state, dispatch events.
// ─────────────────────────────────────────────────────────────────────────────

class _CashModeContent extends StatelessWidget {
  const _CashModeContent({required this.state});

  final PaymentState state;

  @override
  Widget build(BuildContext context) {
    final canConfirm = state.canConfirmCash;
    final change = state.cashChange;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChangePill(canConfirm: canConfirm, change: change),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: canConfirm
              ? () => context
                  .read<PaymentBloc>()
                  .add(const PaymentEvent.confirmPressed())
              : null,
          icon: const Icon(Icons.check_circle_outline),
          label: Text(
            canConfirm
                ? context.l10n.paymentConfirmChange(
                    change.toStringAsFixed(2),
                  )
                : context.l10n.paymentEnterAmount,
          ),
        ),
      ],
    );
  }
}

class _CardModeContent extends StatelessWidget {
  const _CardModeContent({required this.state});

  final PaymentState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Icon(
            Icons.contactless,
            size: 64,
            color: cs.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${state.total.toStringAsFixed(2)} \u20AC',
          style: theme.textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: cs.primary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.paymentCardInstruction,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => context
              .read<PaymentBloc>()
              .add(const PaymentEvent.confirmPressed()),
          icon: const Icon(Icons.credit_card),
          label: Text(context.l10n.paymentConfirmCard),
        ),
      ],
    );
  }
}

class _SplitModeContent extends StatelessWidget {
  const _SplitModeContent({required this.state});

  final PaymentState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bloc = context.read<PaymentBloc>();
    final remaining = state.remaining;
    final canConfirm = state.canConfirmSplit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.paymentRemaining,
              style: theme.textTheme.labelLarge,
            ),
            Text(
              '${remaining.clamp(0, double.infinity).toStringAsFixed(2)}'
              ' \u20AC',
              style: theme.textTheme.titleMedium?.copyWith(
                color: canConfirm ? colorScheme.primary : colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (state.entries.isNotEmpty) ...[
          ...state.entries.asMap().entries.map((e) {
            final index = e.key;
            final entry = e.value;
            final methodLabel = entry.method == PaymentMethod.cash
                ? context.l10n.paymentCash
                : context.l10n.paymentCard;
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

        SegmentedButton<PaymentMethod>(
          segments: [
            ButtonSegment(
              value: PaymentMethod.cash,
              icon: Icon(Icons.payments_outlined),
              label: Text(context.l10n.paymentCash),
            ),
            ButtonSegment(
              value: PaymentMethod.card,
              icon: Icon(Icons.credit_card_outlined),
              label: Text(context.l10n.paymentCard),
            ),
          ],
          selected: {state.activeMethod},
          onSelectionChanged: (s) =>
              bloc.add(PaymentEvent.methodSelected(s.first)),
        ),
        const SizedBox(height: 12),

        _AddEntryButton(state: state),
        const SizedBox(height: 12),

        FilledButton.icon(
          onPressed: canConfirm
              ? () => bloc.add(const PaymentEvent.confirmPressed())
              : null,
          icon: const Icon(Icons.check_circle_outline),
          label: Text(context.l10n.paymentConfirmSplit),
        ),
      ],
    );
  }
}

class _AddEntryButton extends StatelessWidget {
  const _AddEntryButton({required this.state});

  final PaymentState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PaymentBloc>();
    final methodLabel = state.activeMethod == PaymentMethod.cash
        ? context.l10n.paymentCash
        : context.l10n.paymentCard;
    final amtLabel = state.currentAmount.toStringAsFixed(2);
    final hasAmount = state.currentAmount > 0;

    return OutlinedButton.icon(
      onPressed: hasAmount
          ? () => bloc.add(const PaymentEvent.splitEntryConfirmed())
          : null,
      icon: const Icon(Icons.add),
      label: Text(
        hasAmount
            ? context.l10n.paymentAddMethod(methodLabel, amtLabel)
            : context.l10n.paymentEnterAmountAbove,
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
            ? context.l10n.paymentCashAmount
            : context.l10n.paymentCardAmount)
        : context.l10n.paymentCashTendered;

    return PaymentNumpad(
      currentInput: state.currentInput,
      label: label,
      showRestButton: isSplitMode,
      onDigit: (d) => bloc.add(PaymentEvent.digitPressed(d)),
      onBackspace: () => bloc.add(const PaymentEvent.backspacePressed()),
      onClear: () => bloc.add(const PaymentEvent.clearPressed()),
      onExact: () => bloc.add(const PaymentEvent.exactAmountPressed()),
      onRest: isSplitMode
          ? () => bloc.add(const PaymentEvent.restAmountPressed())
          : null,
      onQuickAmount: (amount) =>
          bloc.add(PaymentEvent.quickAmountPressed(amount)),
    );
  }
}
