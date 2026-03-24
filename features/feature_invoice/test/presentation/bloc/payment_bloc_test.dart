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
      expect(bloc.state.canConfirm, false);
      expect(bloc.state.remaining, total);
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

    blocTest<PaymentBloc, PaymentState>(
      'selecting same method still emits cleared input',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(
        total: total,
        activeMethod: PaymentMethod.cash,
        currentInput: '10',
      ),
      act: (bloc) =>
          bloc.add(const PaymentEvent.methodSelected(PaymentMethod.cash)),
      expect: () => const [
        PaymentState(
          total: total,
          activeMethod: PaymentMethod.cash,
          currentInput: '',
        ),
      ],
    );
  });

  // ─── Cash single payment ─────────────────────────────────────────────────

  group('PaymentBloc — cash single payment', () {
    blocTest<PaymentBloc, PaymentState>(
      'quick amount 50€ on 47.50€ total → entry added, canConfirm true',
      build: () => PaymentBloc(total: total),
      act: (bloc) => bloc.add(const PaymentEvent.quickAmountPressed(50)),
      expect: () => const [
        PaymentState(
          total: total,
          activeMethod: PaymentMethod.cash,
          entries: [PaymentEntry(method: PaymentMethod.cash, amount: 50)],
          currentInput: '',
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.canConfirm, true);
        expect(bloc.state.change, closeTo(2.50, 0.001));
        expect(bloc.state.remaining, lessThanOrEqualTo(0.001));
      },
    );

    blocTest<PaymentBloc, PaymentState>(
      'exact amount → entry with total amount, no change',
      build: () => PaymentBloc(total: total),
      act: (bloc) => bloc.add(const PaymentEvent.exactAmountPressed()),
      expect: () => const [
        PaymentState(
          total: total,
          activeMethod: PaymentMethod.cash,
          entries: [
            PaymentEntry(method: PaymentMethod.cash, amount: total),
          ],
          currentInput: '',
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.canConfirm, true);
        expect(bloc.state.change, closeTo(0, 0.001));
      },
    );

    blocTest<PaymentBloc, PaymentState>(
      'exact amount does nothing when already fully paid',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(
        total: total,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: total),
        ],
      ),
      act: (bloc) => bloc.add(const PaymentEvent.exactAmountPressed()),
      expect: () => <PaymentState>[],
    );

    test('change calculation: 50€ tendered on 47.50€ → change = 2.50', () {
      final bloc = PaymentBloc(total: total);
      bloc.add(const PaymentEvent.quickAmountPressed(50));
      expect(
        bloc.stream,
        emits(
          predicate<PaymentState>(
            (s) => (s.change - 2.50).abs() < 0.001,
            'change is 2.50',
          ),
        ),
      );
    });
  });

  // ─── Card single payment ─────────────────────────────────────────────────

  group('PaymentBloc — card single payment', () {
    blocTest<PaymentBloc, PaymentState>(
      'select card then exact amount → entry with total, canConfirm',
      build: () => PaymentBloc(total: total),
      act: (bloc) async {
        bloc
          ..add(const PaymentEvent.methodSelected(PaymentMethod.card))
          ..add(const PaymentEvent.exactAmountPressed());
      },
      expect: () => const [
        // After method selected
        PaymentState(
          total: total,
          activeMethod: PaymentMethod.card,
          currentInput: '',
        ),
        // After exact amount
        PaymentState(
          total: total,
          activeMethod: PaymentMethod.card,
          entries: [
            PaymentEntry(method: PaymentMethod.card, amount: total),
          ],
          currentInput: '',
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.canConfirm, true);
        // Card payments produce no change
        expect(bloc.state.change, 0);
      },
    );
  });

  // ─── Split mode ──────────────────────────────────────────────────────────

  group('PaymentBloc — split mode', () {
    blocTest<PaymentBloc, PaymentState>(
      'cash 30€ + card 17.50€ → canConfirm on 47.50€ total',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(total: total, isSplitMode: true),
      act: (bloc) async {
        // Add cash 30€
        bloc
          ..add(const PaymentEvent.digitPressed('3'))
          ..add(const PaymentEvent.digitPressed('0'))
          ..add(const PaymentEvent.splitEntryConfirmed())
          // Switch to card
          ..add(const PaymentEvent.methodSelected(PaymentMethod.card))
          // Add card 17.50€
          ..add(const PaymentEvent.digitPressed('1'))
          ..add(const PaymentEvent.digitPressed('7'))
          ..add(const PaymentEvent.digitPressed('.'))
          ..add(const PaymentEvent.digitPressed('5'))
          ..add(const PaymentEvent.digitPressed('0'))
          ..add(const PaymentEvent.splitEntryConfirmed());
      },
      verify: (bloc) {
        expect(bloc.state.canConfirm, true);
        expect(bloc.state.entries.length, 2);
        expect(
          bloc.state.entries[0],
          const PaymentEntry(method: PaymentMethod.cash, amount: 30),
        );
        expect(
          bloc.state.entries[1],
          const PaymentEntry(method: PaymentMethod.card, amount: 17.50),
        );
        expect(bloc.state.totalPaid, closeTo(47.50, 0.001));
      },
    );

    blocTest<PaymentBloc, PaymentState>(
      'remove entry by index → remaining recalculated',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(
        total: total,
        isSplitMode: true,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: 30),
          PaymentEntry(method: PaymentMethod.card, amount: 17.50),
        ],
      ),
      act: (bloc) => bloc.add(const PaymentEvent.splitEntryRemoved(0)),
      expect: () => const [
        PaymentState(
          total: total,
          isSplitMode: true,
          entries: [
            PaymentEntry(method: PaymentMethod.card, amount: 17.50),
          ],
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.remaining, closeTo(30, 0.001));
        expect(bloc.state.canConfirm, false);
      },
    );

    blocTest<PaymentBloc, PaymentState>(
      'remove entry with out-of-bounds index → no state change',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(
        total: total,
        isSplitMode: true,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: 30),
        ],
      ),
      act: (bloc) => bloc.add(const PaymentEvent.splitEntryRemoved(5)),
      expect: () => <PaymentState>[],
    );

    blocTest<PaymentBloc, PaymentState>(
      'rest button fills remaining amount into currentInput',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(
        total: total,
        isSplitMode: true,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: 30),
        ],
      ),
      act: (bloc) => bloc.add(const PaymentEvent.restAmountPressed()),
      expect: () => const [
        PaymentState(
          total: total,
          isSplitMode: true,
          entries: [
            PaymentEntry(method: PaymentMethod.cash, amount: 30),
          ],
          currentInput: '17.50',
        ),
      ],
    );

    blocTest<PaymentBloc, PaymentState>(
      'rest button does nothing when already fully paid',
      build: () => PaymentBloc(total: total),
      seed: () => const PaymentState(
        total: total,
        isSplitMode: true,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: 47.50),
        ],
      ),
      act: (bloc) => bloc.add(const PaymentEvent.restAmountPressed()),
      expect: () => <PaymentState>[],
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
      const s = PaymentState(
        total: 50,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: 20),
          PaymentEntry(method: PaymentMethod.card, amount: 15),
        ],
      );
      expect(s.totalPaid, 35);
    });

    test('remaining = total - totalPaid', () {
      const s = PaymentState(
        total: 50,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: 20),
        ],
      );
      expect(s.remaining, 30);
    });

    test('canConfirm is false when remaining > 0.001', () {
      const s = PaymentState(total: 50);
      expect(s.canConfirm, false);
    });

    test('canConfirm is true when remaining <= 0.001', () {
      const s = PaymentState(
        total: 50,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: 50),
        ],
      );
      expect(s.canConfirm, true);
    });

    test('change is 0 when not canConfirm', () {
      const s = PaymentState(total: 50);
      expect(s.change, 0);
    });

    test('change = 0 when paid exactly with cash', () {
      const s = PaymentState(
        total: 50,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: 50),
        ],
      );
      expect(s.change, closeTo(0, 0.001));
    });

    test('change = 2.50 when 50€ cash tendered on 47.50€ total', () {
      const s = PaymentState(
        total: 47.50,
        entries: [
          PaymentEntry(method: PaymentMethod.cash, amount: 50),
        ],
      );
      expect(s.change, closeTo(2.50, 0.001));
    });

    test('change = 0 when card overpays (card never gives change)', () {
      const s = PaymentState(
        total: 47.50,
        entries: [
          PaymentEntry(method: PaymentMethod.card, amount: 50),
        ],
      );
      // All payment is card: cashOwed = 47.50, cashTotal = 0 → no change
      expect(s.change, 0);
    });

    test(
      'change = cash overage in split: 30 cash + 20 card on 47.50 total',
      () {
        // cash covers: 47.50 - 20 = 27.50; cash paid 30 → change = 2.50
        const s = PaymentState(
          total: 47.50,
          entries: [
            PaymentEntry(method: PaymentMethod.cash, amount: 30),
            PaymentEntry(method: PaymentMethod.card, amount: 20),
          ],
        );
        expect(s.change, closeTo(2.50, 0.001));
      },
    );
  });
}
