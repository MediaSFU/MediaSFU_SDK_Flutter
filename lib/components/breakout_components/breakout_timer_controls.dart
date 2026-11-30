// breakout-rooms-v2 (Nov 28 2026): the host's breakout timer controls, shared by the classic and modern modals.
// Before the start: a timer length. While running: the time left and +5 min (the server owns the deadline).
import 'package:flutter/material.dart';

import '../../methods/breakout_rooms_methods/breakout_timer.dart';

class BreakoutTimerControls extends StatelessWidget {
  /// Breakout rooms are running (countdown and +5 min) or not yet (the timer length).
  final bool running;
  final int durationSeconds;
  final ValueChanged<int> onDurationChanged;
  final ValueChanged<int> onExtend;
  final Color? textColor;

  const BreakoutTimerControls({
    super.key,
    required this.running,
    required this.durationSeconds,
    required this.onDurationChanged,
    required this.onExtend,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: textColor, fontSize: 14);
    if (!running) {
      return Row(
        children: [
          Text('Timer:', style: style),
          const SizedBox(width: 8),
          DropdownButton<int>(
            key: const Key('breakoutDuration'),
            value: durationSeconds,
            style: style,
            dropdownColor: Theme.of(context).cardColor,
            items: [
              for (final c in breakoutDurationChoices)
                DropdownMenuItem<int>(value: c.value, child: Text(c.key)),
            ],
            onChanged: (v) => onDurationChanged(v ?? 0),
          ),
        ],
      );
    }
    return ValueListenableBuilder<BreakoutTimerState>(
      valueListenable: BreakoutTimer.notifier,
      builder: (context, state, _) => Row(
        children: [
          if (state.endsAt == null)
            Text('No timer', style: style)
          else ...[
            Text('Ends in ', style: style),
            BreakoutCountdown(style: style),
          ],
          const SizedBox(width: 8),
          TextButton(
            key: const Key('breakoutExtend'),
            onPressed: () => onExtend(300),
            child: const Text('+5 min'),
          ),
        ],
      ),
    );
  }
}
