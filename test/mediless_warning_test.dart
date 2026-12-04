// mediless-occupied-v1: the server warns every member of a room that has people but no audio or video, then ends it
// 5 minutes later. `meetingTimeRemaining` carries `reason: 'mediless-occupied'`; the alert shows in every event type.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mediasfu_sdk/producers/socket_receive_methods/meeting_time_remaining.dart';
import 'package:mediasfu_sdk/types/types.dart' show EventType;

void main() {
  late List<Map<String, Object>> alerts;
  void showAlert({required String message, required String type, required int duration}) =>
      alerts.add({'message': message, 'type': type, 'duration': duration});

  setUp(() => alerts = []);

  test('mediless warning shows in every event type, chat included', () async {
    for (final eventType in EventType.values) {
      alerts.clear();
      await meetingTimeRemaining(
        options: meetingTimeRemainingOptionsFromEvent(
          {'timeRemaining': 300000, 'reason': 'mediless-occupied'},
          eventType: eventType,
          showAlert: showAlert,
        ),
      );
      expect(alerts, hasLength(1), reason: '$eventType');
      expect(alerts.single['message'], 'This room ends in 5:00 unless someone shares audio or video.');
      expect(alerts.single['type'], 'danger');
    }
  });

  test('later ticks show the time left', () async {
    await meetingTimeRemaining(
      options: meetingTimeRemainingOptionsFromEvent({'timeRemaining': 185000.0, 'reason': 'mediless-occupied'},
          eventType: EventType.chat, showAlert: showAlert),
    );
    expect(alerts.single['message'], 'This room ends in 3:05 unless someone shares audio or video.');
  });

  test('no reason: the booked-duration countdown as before, none for chat', () async {
    await meetingTimeRemaining(
      options: meetingTimeRemainingOptionsFromEvent({'timeRemaining': 450000},
          eventType: EventType.conference, showAlert: showAlert),
    );
    expect(alerts.single['message'], 'The event will end in 7:30 minutes.');
    expect(alerts.single['type'], 'success');

    alerts.clear();
    await meetingTimeRemaining(
      options: meetingTimeRemainingOptionsFromEvent({'timeRemaining': 450000},
          eventType: EventType.chat, showAlert: showAlert),
    );
    expect(alerts, isEmpty);
  });

  test('odd payloads do not throw', () async {
    final options = meetingTimeRemainingOptionsFromEvent(null, eventType: EventType.chat, showAlert: showAlert);
    expect(options.timeRemaining, 0);
    expect(options.reason, isNull);
    await meetingTimeRemaining(
      options: meetingTimeRemainingOptionsFromEvent({'timeRemaining': '-5', 'reason': 'mediless-occupied'},
          eventType: EventType.chat),
    );
    expect(medialessWarningMessage(-5), 'This room ends in 0:00 unless someone shares audio or video.');
  });

  test('every room component passes the payload reason through', () {
    const files = [
      'lib/components/mediasfu_components/mediasfu_broadcast.dart',
      'lib/components/mediasfu_components/mediasfu_chat.dart',
      'lib/components/mediasfu_components/mediasfu_conference.dart',
      'lib/components/mediasfu_components/mediasfu_generic.dart',
      'lib/components/mediasfu_components/mediasfu_webinar.dart',
      'lib/components_modern/mediasfu_components/modern_mediasfu_generic.dart',
    ];
    for (final f in files) {
      final src = File(f).readAsStringSync();
      final at = src.indexOf("socketDefault.on('meetingTimeRemaining'");
      expect(at, greaterThan(0), reason: f);
      expect(src.substring(at, at + 400), contains('meetingTimeRemainingOptionsFromEvent(data'), reason: f);
    }
  });
}
