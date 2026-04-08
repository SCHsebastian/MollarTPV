import 'package:bloc_test/bloc_test.dart';
import 'package:feature_invoice/src/presentation/bloc/payment_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/payment_event.dart';
import 'package:feature_invoice/src/presentation/bloc/payment_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  const total = 47.50;

  group('PaymentBloc — initial state', () {
    test('initial state has correct total and defaults', () {
      final bloc = PaymentBloc(total: total);
      expect(bloc.state.total, total);
      expect(bloc.state.activeMethod, PaymentMethod.cash);
      expect(bloc.state.entries, isEmpty);
      expect(bloc.state.currentInput, '');
      expect(bloc.state.isSplitMode, false);
      expect(bloc.state.canConfirmCash, false);
      expect(bloc.state.remaining, total);
      expect(bloc.state.confirmedEntries, isNull);
      bloc.close();
    });
  });

  // ─── Method selection ────────────────────────────────────────────────────

  group('PaymentBloc — method selection', () {
    blocTest<PaymentBloc, PaymentState>(
      'selecting card sets activeMethod to card and clears input',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(
        total: total,
        activeMethod: PaymentMethod.cash,
        currentInput: '20',
      ),
      act: (bloc) =>
          bloc.add(const PaymentEvent.methodSelected(PaymentMethod.card)),
      expect: () => const [
        PaymentState(
          total: total,
          activeMethod: PaymentMethod.card,
          currentInput: '',
        ),
      ],
    );
  });

  // ─── Cash single payment ─────────────────────────────────────────────────

  group('PaymentBloc — cash single payment', () {
    blocTest<PaymentBloc, PaymentState>(
      'exact amount fills currentInput with total',
      build: () => PaymentBloc(total: total),
      act: (bloc) => bloc.add(const PaymentEvent.exactAmountPressed()),
      expect: () => const [
        PaymentState(total: total, currentInput: '47.50'),
      ],
      verify: (bloc) {
        expect(bloc.state.canConfirmCash, true);
        expect(bloc.state.cashChange, closeTo(0, 0.001));
      },
    );

    blocTest<PaymentBloc, PaymentState>(
      'typing 50 on 47.50 total → canConfirmCash true, cashChange 2.50',
      build: () => PaymentBloc(total: total),
      act: (bloc) {
        bloc
          ..add(const PaymentEvent.digitPressed('5'))
          ..add(const PaymentEvent.digitPressed('0'));
      },
      verify: (bloc) {
        expect(bloc.state.currentInput, '50');
        expect(bloc.state.canConfirmCash, true);
        expect(bloc.state.cashChange, closeTo(2.50, 0.001));
      },
    );

    blocTest<PaymentBloc, PaymentState>(
      'confirmPressed in cash mode creates entry and sets confirmedEntries',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(total: total, currentInput: '50'),
      act: (bloc) => bloc.add(const PaymentEvent.confirmPressed()),
      verify: (bloc) {
        expect(bloc.state.confirmedEntries, isNotNull);
        expect(bloc.state.confirmedEntries!.length, 1);
        expect(
          bloc.state.confirmedEntries!.first,
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(50)),
        );
      },
    );

    blocTest<PaymentBloc, PaymentState>(
      'quickAmount sets currentInput (does not create entry)',
      build: () => PaymentBloc(total: total),
      act: (bloc) => bloc.add(const PaymentEvent.quickAmountPressed(50)),
      expect: () => const [
        PaymentState(total: total, currentInput: '50.00'),
      ],
      verify: (bloc) => expect(bloc.state.entries, isEmpty),
    );
  });

  // ─── Card single payment ─────────────────────────────────────────────────

  group('PaymentBloc — card single payment', () {
    blocTest<PaymentBloc, PaymentState>(
      'confirmPressed in card mode creates entry for full total',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(
        total: total,
        activeMethod: PaymentMethod.card,
      ),
      act: (bloc) => bloc.add(const PaymentEvent.confirmPressed()),
      verify: (bloc) {
        expect(bloc.state.confirmedEntries, isNotNull);
        expect(bloc.state.confirmedEntries!.length, 1);
        expect(
          bloc.state.confirmedEntries!.first,
          PaymentEntry(method: PaymentMethod.card, amount: Money.fromTrusted(total)),
        );
      },
    );
  });

  // ─── Split mode toggle ───────────────────────────────────────────────────

  group('PaymentBloc — split mode toggle', () {
    blocTest<PaymentBloc, PaymentState>(
      'splitModeToggled(enabled: true) sets isSplitMode and clears input',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(total: total, currentInput: '20'),
      act: (bloc) =>
          bloc.add(const PaymentEvent.splitModeToggled(enabled: true)),
      expect: () => const [
        PaymentState(
          total: total,
          isSplitMode: true,
          currentInput: '',
        ),
      ],
    );

    blocTest<PaymentBloc, PaymentState>(
      'splitModeToggled(enabled: false) exits split mode',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(total: total, isSplitMode: true),
      act: (bloc) =>
          bloc.add(const PaymentEvent.splitModeToggled(enabled: false)),
      expect: () => const [
        PaymentState(total: total, isSplitMode: false, currentInput: ''),
      ],
    );
  });

  // ─── Split mode ──────────────────────────────────────────────────────────

  group('PaymentBloc — split mode', () {
    blocTest<PaymentBloc, PaymentState>(
      'cash 30€ + card 17.50€ → canConfirmSplit on 47.50€ total',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(total: total, isSplitMode: true),
      act: (bloc) async {
        bloc
          ..add(const PaymentEvent.digitPressed('3'))
          ..add(const PaymentEvent.digitPressed('0'))
          ..add(const PaymentEvent.splitEntryConfirmed())
          ..add(const PaymentEvent.methodSelected(PaymentMethod.card))
          ..add(const PaymentEvent.digitPressed('1'))
          ..add(const PaymentEvent.digitPressed('7'))
          ..add(const PaymentEvent.digitPressed('.'))
          ..add(const PaymentEvent.digitPressed('5'))
          ..add(const PaymentEvent.digitPressed('0'))
          ..add(const PaymentEvent.splitEntryConfirmed());
      },
      verify: (bloc) {
        expect(bloc.state.canConfirmSplit, true);
        expect(bloc.state.entries.length, 2);
        expect(
          bloc.state.entries[0],
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(30)),
        );
        expect(
          bloc.state.entries[1],
          PaymentEntry(method: PaymentMethod.card, amount: Money.fromTrusted(17.50)),
        );
        expect(bloc.state.totalPaid, closeTo(47.50, 0.001));
      },
    );

    blocTest<PaymentBloc, PaymentState>(
      'confirmPressed in split mode sets confirmedEntries from entries',
      build: () => PaymentBloc(total: total),
      seed: () => PaymentState(
        total: total,
        isSplitMode: true,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(30)),
          PaymentEntry(method: PaymentMethod.card, amount: Money.fromTrusted(17.50)),
        ],
      ),
      act: (bloc) => bloc.add(const PaymentEvent.confirmPressed()),
      verify: (bloc) {
        expect(bloc.state.confirmedEntries, isNotNull);
        expect(bloc.state.confirmedEntries!.length, 2);
      },
    );

    blocTest<PaymentBloc, PaymentState>(
      'confirmPressed in split mode does nothing when not fully paid',
      build: () => PaymentBloc(total: total),
      seed: () => PaymentState(
        total: total,
        isSplitMode: true,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(20)),
        ],
      ),
      act: (bloc) => bloc.add(const PaymentEvent.confirmPressed()),
      expect: () => <PaymentState>[],
    );

    blocTest<PaymentBloc, PaymentState>(
      'remove entry by index → remaining recalculated',
      build: () => PaymentBloc(total: total),
      seed: () => PaymentState(
        total: total,
        isSplitMode: true,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(30)),
          PaymentEntry(method: PaymentMethod.card, amount: Money.fromTrusted(17.50)),
        ],
      ),
      act: (bloc) => bloc.add(const PaymentEvent.splitEntryRemoved(0)),
      verify: (bloc) {
        expect(bloc.state.remaining, closeTo(30, 0.001));
        expect(bloc.state.canConfirmSplit, false);
      },
    );

    blocTest<PaymentBloc, PaymentState>(
      'rest button fills remaining amount into currentInput',
      build: () => PaymentBloc(total: total),
      seed: () => PaymentState(
        total: total,
        isSplitMode: true,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(30)),
        ],
      ),
      act: (bloc) => bloc.add(const PaymentEvent.restAmountPressed()),
      expect: () => [
        PaymentState(
          total: total,
          isSplitMode: true,
          entries: [
            PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(30)),
          ],
          currentInput: '17.50',
        ),
      ],
    );

    blocTest<PaymentBloc, PaymentState>(
      'splitEntryConfirmed with zero amount → no state change',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(total: total, isSplitMode: true),
      act: (bloc) => bloc.add(const PaymentEvent.splitEntryConfirmed()),
      expect: () => <PaymentState>[],
    );

    blocTest<PaymentBloc, PaymentState>(
      'quickAmount in split mode sets currentInput, not entries',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(total: total, isSplitMode: true),
      act: (bloc) => bloc.add(const PaymentEvent.quickAmountPressed(20)),
      expect: () => const [
        PaymentState(
          total: total,
          isSplitMode: true,
          currentInput: '20.00',
        ),
      ],
      verify: (bloc) => expect(bloc.state.entries, isEmpty),
    );
  });

  // ─── Numpad ──────────────────────────────────────────────────────────────

  group('PaymentBloc — numpad', () {
    blocTest<PaymentBloc, PaymentState>(
      'digit sequence 1,5,.,0,0 → currentInput = "15.00"',
      build: () => PaymentBloc(total: 100),
      act: (bloc) async {
        bloc
          ..add(const PaymentEvent.digitPressed('1'))
          ..add(const PaymentEvent.digitPressed('5'))
          ..add(const PaymentEvent.digitPressed('.'))
          ..add(const PaymentEvent.digitPressed('0'))
          ..add(const PaymentEvent.digitPressed('0'));
      },
      verify: (bloc) => expect(bloc.state.currentInput, '15.00'),
    );

    blocTest<PaymentBloc, PaymentState>(
      'backspace removes last character',
      build: () => PaymentBloc(total: 100),
      seed: () => const PaymentState(total: 100, currentInput: '15.0'),
      act: (bloc) => bloc.add(const PaymentEvent.backspacePressed()),
      expect: () => const [PaymentState(total: 100, currentInput: '15.')],
    );

    blocTest<PaymentBloc, PaymentState>(
      'backspace on empty input → no state change',
      build: () => PaymentBloc(total: 100),
      act: (bloc) => bloc.add(const PaymentEvent.backspacePressed()),
      expect: () => <PaymentState>[],
    );

    blocTest<PaymentBloc, PaymentState>(
      'clear empties currentInput',
      build: () => PaymentBloc(total: 100),
      seed: () => const PaymentState(total: 100, currentInput: '42.99'),
      act: (bloc) => bloc.add(const PaymentEvent.clearPressed()),
      expect: () => const [PaymentState(total: 100, currentInput: '')],
    );

    blocTest<PaymentBloc, PaymentState>(
      'only 2 decimal places allowed — 3rd decimal digit ignored',
      build: () => PaymentBloc(total: 100),
      seed: () => const PaymentState(total: 100, currentInput: '1.23'),
      act: (bloc) => bloc.add(const PaymentEvent.digitPressed('4')),
      expect: () => <PaymentState>[],
    );

    blocTest<PaymentBloc, PaymentState>(
      'second decimal point is ignored',
      build: () => PaymentBloc(total: 100),
      seed: () => const PaymentState(total: 100, currentInput: '1.2'),
      act: (bloc) => bloc.add(const PaymentEvent.digitPressed('.')),
      expect: () => <PaymentState>[],
    );

    blocTest<PaymentBloc, PaymentState>(
      'decimal point on empty input prepends 0',
      build: () => PaymentBloc(total: 100),
      act: (bloc) => bloc.add(const PaymentEvent.digitPressed('.')),
      expect: () => const [PaymentState(total: 100, currentInput: '0.')],
    );
  });

  // ─── Computed getters ────────────────────────────────────────────────────

  group('PaymentState — computed getters', () {
    test('currentAmount returns 0 for empty input', () {
      const s = PaymentState(total: 50);
      expect(s.currentAmount, 0);
    });

    test('currentAmount parses currentInput correctly', () {
      const s = PaymentState(total: 50, currentInput: '15.50');
      expect(s.currentAmount, 15.50);
    });

    test('totalPaid sums all entries', () {
      final s = PaymentState(
        total: 50,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(20)),
          PaymentEntry(method: PaymentMethod.card, amount: Money.fromTrusted(15)),
        ],
      );
      expect(s.totalPaid, 35);
    });

    test('remaining = total - totalPaid', () {
      final s = PaymentState(
        total: 50,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(20)),
        ],
      );
      expect(s.remaining, 30);
    });

    test('canConfirmCash is false when currentAmount < total', () {
      const s = PaymentState(total: 50, currentInput: '20');
      expect(s.canConfirmCash, false);
    });

    test('canConfirmCash is true when currentAmount >= total', () {
      const s = PaymentState(total: 50, currentInput: '50');
      expect(s.canConfirmCash, true);
    });

    test('cashChange is 0 when not canConfirmCash', () {
      const s = PaymentState(total: 50);
      expect(s.cashChange, 0);
    });

    test('cashChange = 0 when exact amount tendered', () {
      const s = PaymentState(total: 50, currentInput: '50');
      expect(s.cashChange, closeTo(0, 0.001));
    });

    test('cashChange = 2.50 when 50€ tendered on 47.50€ total', () {
      const s = PaymentState(total: 47.50, currentInput: '50');
      expect(s.cashChange, closeTo(2.50, 0.001));
    });

    test('canConfirmSplit false when remaining > 0', () {
      const s = PaymentState(total: 50);
      expect(s.canConfirmSplit, false);
    });

    test('canConfirmSplit true when entries cover total', () {
      final s = PaymentState(
        total: 50,
        isSplitMode: true,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(50)),
        ],
      );
      expect(s.canConfirmSplit, true);
    });

    test('splitChange = 0 when card-only split', () {
      final s = PaymentState(
        total: 47.50,
        isSplitMode: true,
        entries: [
          PaymentEntry(method: PaymentMethod.card, amount: Money.fromTrusted(50)),
        ],
      );
      expect(s.splitChange, 0);
    });

    test(
      'splitChange = cash overage in split: '
      '30 cash + 20 card on 47.50 total',
      () {
        final s = PaymentState(
          total: 47.50,
          isSplitMode: true,
          entries: [
            PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(30)),
            PaymentEntry(method: PaymentMethod.card, amount: Money.fromTrusted(20)),
          ],
        );
        expect(s.splitChange, closeTo(2.50, 0.001));
      },
    );
  });
}
