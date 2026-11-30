// breakout-rooms-v2 (Nov 28 2026): the client side of the server-owned breakout timer.
// The server owns the deadline (endsAt, epoch ms) and ends the rooms itself; clients only show it. serverNow (the
// server's clock when it sent the update) corrects for a client clock that is off. One store per app: a meeting joins
// one room at a time.
import 'dart:async';

import 'package:flutter/widgets.dart';

/// The warning comes this long before the end.
const Duration breakoutWarningBefore = Duration(seconds: 60);

/// Timer lengths offered when starting breakout rooms (seconds; 0 = no timer). Server bounds: 60 s to 8 h.
const List<MapEntry<String, int>> breakoutDurationChoices = [
  MapEntry('No timer', 0),
  MapEntry('5 min', 300),
  MapEntry('10 min', 600),
  MapEntry('15 min', 900),
  MapEntry('20 min', 1200),
  MapEntry('30 min', 1800),
  MapEntry('45 min', 2700),
  MapEntry('60 min', 3600),
];

class BreakoutTimerState {
  /// Deadline on this device's clock (ms since epoch), or null when no timer runs.
  final int? endsAt;

  /// The timer's length as the host set it (seconds), when known.
  final int? timerSeconds;

  const BreakoutTimerState({this.endsAt, this.timerSeconds});
}

int? _positive(dynamic v) {
  if (v is num && v.isFinite && v > 0) return v.round();
  return null;
}

/// The page-wide breakout timer. Listen to [notifier]; apply server updates with [set].
class BreakoutTimer {
  BreakoutTimer._();

  static final ValueNotifier<BreakoutTimerState> notifier =
      ValueNotifier<BreakoutTimerState>(const BreakoutTimerState());
  static Timer? _warning;

  /// Apply a server update. [now] is for tests.
  static BreakoutTimerState set({dynamic endsAt, dynamic serverNow, dynamic timerSeconds, int? now}) {
    final at = now ?? DateTime.now().millisecondsSinceEpoch;
    final serverEndsAt = _positive(endsAt);
    final server = _positive(serverNow);
    final skew = server != null ? at - server : 0;
    notifier.value = BreakoutTimerState(
      endsAt: serverEndsAt != null ? serverEndsAt + skew : null,
      timerSeconds: _positive(timerSeconds),
    );
    return notifier.value;
  }

  static void clear() {
    _warning?.cancel();
    _warning = null;
    if (notifier.value.endsAt == null && notifier.value.timerSeconds == null) return;
    notifier.value = const BreakoutTimerState();
  }

  /// Milliseconds left (0 when over), or null when no timer runs.
  static int? remainingMs({int? now}) {
    final endsAt = notifier.value.endsAt;
    if (endsAt == null) return null;
    final left = endsAt - (now ?? DateTime.now().millisecondsSinceEpoch);
    return left < 0 ? 0 : left;
  }

  /// Schedule the "returning to the main room" warning for the current deadline (a new deadline replaces it).
  /// Nothing is scheduled when the deadline is already inside the warning window.
  static void scheduleWarning(void Function() warn, {int? now}) {
    _warning?.cancel();
    _warning = null;
    final endsAt = notifier.value.endsAt;
    if (endsAt == null) return;
    final at = endsAt - breakoutWarningBefore.inMilliseconds;
    final delay = at - (now ?? DateTime.now().millisecondsSinceEpoch);
    if (delay <= 0) return;
    _warning = Timer(Duration(milliseconds: delay), () {
      _warning = null;
      try {
        warn();
      } catch (_) {}
    });
  }
}

/// "4:05", "1:02:03".
String formatBreakoutRemaining(int? ms) {
  if (ms == null) return '';
  final total = (ms / 1000).ceil();
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = (total % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

class BreakoutValidationResult {
  final bool ok;
  final String? reason;
  const BreakoutValidationResult(this.ok, [this.reason]);
}

/// The host's room plan, checked before it is sent, with the server's own reasons (the server checks again).
/// Starting needs at least one assigned participant and no empty room; an edit of running rooms may leave rooms
/// empty. A name may be in one room only.
BreakoutValidationResult validateBreakoutRooms(
  List<List<String>> rooms, {
  int? itemPageLimit,
  bool allowEmptyRooms = false,
}) {
  if (rooms.isEmpty) return const BreakoutValidationResult(false, 'Add at least one breakout room');
  final limit = (itemPageLimit != null && itemPageLimit > 0) ? itemPageLimit : null;
  final seen = <String, int>{};
  var assigned = 0;
  for (var i = 0; i < rooms.length; i++) {
    final room = rooms[i];
    final label = 'Room ${i + 1}';
    if (room.isEmpty && !allowEmptyRooms) return BreakoutValidationResult(false, '$label is empty');
    if (limit != null && room.length > limit) {
      return BreakoutValidationResult(false, '$label has more than $limit participants');
    }
    for (final name in room) {
      if (name.isEmpty) return BreakoutValidationResult(false, '$label has a participant without a valid name');
      final other = seen[name];
      if (other != null) {
        return BreakoutValidationResult(
            false, other == i + 1 ? '$name is listed twice in $label' : '$name is in both Room $other and $label');
      }
      seen[name] = i + 1;
      assigned++;
    }
  }
  if (!allowEmptyRooms && assigned == 0) return const BreakoutValidationResult(false, 'Assign at least one participant');
  return const BreakoutValidationResult(true);
}

/// Time left on the breakout timer, ticking once a second; nothing when no timer runs.
class BreakoutCountdown extends StatefulWidget {
  final TextStyle? style;
  final String? prefix;

  /// Colour for the last 60 s (default red); a coloured background may need another one to stay readable.
  final Color? warningColor;

  const BreakoutCountdown({super.key, this.style, this.prefix, this.warningColor});

  @override
  State<BreakoutCountdown> createState() => _BreakoutCountdownState();
}

class _BreakoutCountdownState extends State<BreakoutCountdown> {
  Timer? _tick;

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    BreakoutTimer.notifier.addListener(_changed);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _changed());
  }

  @override
  void dispose() {
    BreakoutTimer.notifier.removeListener(_changed);
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = BreakoutTimer.remainingMs();
    if (left == null) return const SizedBox.shrink();
    final warning = left <= breakoutWarningBefore.inMilliseconds;
    final base = widget.style ?? DefaultTextStyle.of(context).style;
    return Semantics(
      liveRegion: warning,
      label: 'Breakout rooms end in ${formatBreakoutRemaining(left)}',
      child: Text(
        '${widget.prefix != null ? '${widget.prefix} ' : ''}${formatBreakoutRemaining(left)}',
        style: base.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
          fontWeight: warning ? FontWeight.w700 : base.fontWeight,
          color: warning ? (widget.warningColor ?? const Color(0xFFD64545)) : base.color,
        ),
      ),
    );
  }
}
