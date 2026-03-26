import 'dart:async';

import 'package:flutter/material.dart';

/// A +/- stepper with long-press acceleration for POS quantity editing.
///
/// Single tap: ±1.
/// Long press: starts at +1 every 400ms, accelerates to +5 at 1s, +10 at 3s.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    super.key,
  });

  final int quantity;
  final ValueChanged<int> onIncrement;
  final ValueChanged<int> onDecrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AcceleratingButton(
          icon: Icons.remove,
          baseColor: theme.colorScheme.error,
          onSingleTap: () => onDecrement(1),
          onAcceleratedTick: onDecrement,
        ),
        SizedBox(
          width: 40,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        _AcceleratingButton(
          icon: Icons.add,
          baseColor: theme.colorScheme.primary,
          onSingleTap: () => onIncrement(1),
          onAcceleratedTick: onIncrement,
        ),
      ],
    );
  }
}

/// A single button that fires accelerating ticks on long press.
class _AcceleratingButton extends StatefulWidget {
  const _AcceleratingButton({
    required this.icon,
    required this.baseColor,
    required this.onSingleTap,
    required this.onAcceleratedTick,
  });

  final IconData icon;
  final Color baseColor;
  final VoidCallback onSingleTap;
  final ValueChanged<int> onAcceleratedTick;

  @override
  State<_AcceleratingButton> createState() => _AcceleratingButtonState();
}

class _AcceleratingButtonState extends State<_AcceleratingButton> {
  Timer? _timer;
  int _elapsed = 0; // milliseconds held

  // Acceleration tiers: (thresholdMs, stepSize, intervalMs)
  static const List<({int threshold, int step, int interval})> _tiers = [
    (threshold: 3000, step: 10, interval: 200),
    (threshold: 1000, step: 5, interval: 300),
    (threshold: 0, step: 1, interval: 400),
  ];

  void _startAcceleration() {
    _elapsed = 0;
    _scheduleNext();
  }

  void _scheduleNext() {
    final tier = _tiers.firstWhere((t) => _elapsed >= t.threshold);
    _timer = Timer(Duration(milliseconds: tier.interval), () {
      _elapsed += tier.interval;
      widget.onAcceleratedTick(tier.step);
      _scheduleNext();
    });
  }

  void _stopAcceleration() {
    _timer?.cancel();
    _timer = null;
    _elapsed = 0;
  }

  @override
  void dispose() {
    _stopAcceleration();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) => _startAcceleration(),
      onLongPressEnd: (_) => _stopAcceleration(),
      onLongPressCancel: _stopAcceleration,
      child: Material(
        color: widget.baseColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onSingleTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(widget.icon, size: 20, color: widget.baseColor),
          ),
        ),
      ),
    );
  }
}
