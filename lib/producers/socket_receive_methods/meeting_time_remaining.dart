import 'dart:async';
import '../../types/types.dart' show EventType, ShowAlert;

/// The reason the server sends when people are in the room but nobody has shared audio or video for 15 minutes.
/// Every member gets the warning, in every event type (chat included), and the server ends the room when the time
/// runs out unless someone turns on a microphone, camera or screen share.
const String medialessOccupiedReason = 'mediless-occupied';

/// Defines options for handling meeting time remaining.
class MeetingTimeRemainingOptions {
  final int timeRemaining;
  final ShowAlert? showAlert;
  final EventType eventType;

  /// Why the server is ending the room early, if it is: [medialessOccupiedReason]. Older servers send none.
  final String? reason;

  MeetingTimeRemainingOptions({
    required this.timeRemaining,
    required this.eventType,
    this.showAlert,
    this.reason,
  });
}

typedef MeetingTimeRemainingType = Future<void> Function(
    MeetingTimeRemainingOptions options);

/// A time in milliseconds as `m:ss`.
String formatMeetingTimeRemaining(num timeRemaining) {
  final int ms = timeRemaining < 0 ? 0 : timeRemaining.toInt();
  final int minutes = ms ~/ 60000;
  final int seconds = (ms % 60000) ~/ 1000;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

/// The sentence shown when the room ends because nobody shares audio or video.
String medialessWarningMessage(num timeRemaining) =>
    'This room ends in ${formatMeetingTimeRemaining(timeRemaining)} unless someone shares audio or video.';

/// Reads the `meetingTimeRemaining` socket payload: `{ timeRemaining, reason? }`.
MeetingTimeRemainingOptions meetingTimeRemainingOptionsFromEvent(
  dynamic data, {
  required EventType eventType,
  ShowAlert? showAlert,
}) {
  final map = data is Map ? data : const {};
  final raw = map['timeRemaining'];
  final reason = map['reason'];
  return MeetingTimeRemainingOptions(
    timeRemaining: raw is num ? raw.toInt() : int.tryParse('$raw') ?? 0,
    eventType: eventType,
    showAlert: showAlert,
    reason: reason is String && reason.isNotEmpty ? reason : null,
  );
}

/// Shows the server's time-left warning.
///
/// - `reason: 'mediless-occupied'`: "This room ends in 5:00 unless someone shares audio or video." in every event
///   type, chat included.
/// - No reason: "The event will end in 7:30 minutes." for non-chat event types.
///
/// Example usage:
/// ```dart
/// await meetingTimeRemaining(
///   options: MeetingTimeRemainingOptions(
///     timeRemaining: 450000, // 7 minutes and 30 seconds
///     eventType: EventType.conference,
///     showAlert: ({required message, required type, duration = 3000}) => print(message),
///   ),
/// );
/// // "The event will end in 7:30 minutes."
/// ```
Future<void> meetingTimeRemaining({
  required MeetingTimeRemainingOptions options,
}) async {
  if (options.reason == medialessOccupiedReason) {
    options.showAlert?.call(
      message: medialessWarningMessage(options.timeRemaining),
      type: 'danger',
      duration: 10000,
    );
    return;
  }

  final String timeRemainingString =
      formatMeetingTimeRemaining(options.timeRemaining);

  // Show alert with time remaining if eventType is not 'chat'
  if (options.eventType != EventType.chat) {
    options.showAlert?.call(
      message: 'The event will end in $timeRemainingString minutes.',
      type: 'success',
      duration: 3000,
    );
  }
}
