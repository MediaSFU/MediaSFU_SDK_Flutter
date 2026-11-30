// breakout-rooms-v2 (Nov 28 2026): display type kept in state (bug 6), the server-owned timer, client validation.
import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediasfu_sdk/components/breakout_components/breakout_timer_controls.dart';
import 'package:mediasfu_sdk/components_modern/display_components/modern_pagination.dart';
import 'package:mediasfu_sdk/methods/breakout_rooms_methods/breakout_timer.dart';
import 'package:mediasfu_sdk/types/types.dart';

/// Just what the modern pagination reads; the rest of the parameter surface is never touched.
class _PageParams implements PaginationParameters {
  @override
  int mainRoomsLength = 1;
  @override
  int memberRoom = 0;
  @override
  bool breakOutRoomStarted = true;
  @override
  bool breakOutRoomEnded = false;
  @override
  String islevel = '1';
  @override
  int hostNewRoom = -1;
  @override
  dynamic Function() get getCurrentParams => () => this;
  @override
  PaginationParameters Function() get getUpdatedAllParams => () => this;
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Params implements BreakoutRoomUpdatedParameters {
  @override
  bool breakOutRoomStarted = false;
  @override
  bool breakOutRoomEnded = false;
  @override
  List<List<BreakoutParticipant>> breakoutRooms = [];
  @override
  int hostNewRoom = -1;
  @override
  String islevel = '1';
  @override
  List<Participant> participantsAll = [];
  @override
  List<Participant> participants = [];
  @override
  String meetingDisplayType = 'video';
  @override
  String prevMeetingDisplayType = 'video';
  final List<String> alerts = [];
  int screenChanges = 0;
  @override
  String member = 'me';
  @override
  int mainRoomsLength = 1;
  @override
  int currentUserPage = 0;
  @override
  List<List<Stream>> paginatedStreams = [];
  @override
  bool updateMainWindow = false;
  final List<DispStreamsOptions> shown = [];
  @override
  void Function(int) get updateCurrentUserPage => (v) => currentUserPage = v;
  @override
  void Function(bool) get updateUpdateMainWindow => (v) => updateMainWindow = v;
  @override
  DispStreamsType get dispStreams => (options) async => shown.add(options);

  @override
  UpdateBreakoutRooms get updateBreakoutRooms => (v) => breakoutRooms = v;
  @override
  UpdateBreakOutRoomStarted get updateBreakOutRoomStarted => (v) => breakOutRoomStarted = v;
  @override
  UpdateBreakOutRoomEnded get updateBreakOutRoomEnded => (v) => breakOutRoomEnded = v;
  @override
  UpdateHostNewRoom get updateHostNewRoom => (v) => hostNewRoom = v;
  @override
  UpdateMeetingDisplayType get updateMeetingDisplayType => (v) => meetingDisplayType = v;
  @override
  void Function(String) get updatePrevMeetingDisplayType => (v) => prevMeetingDisplayType = v;
  @override
  UpdateParticipantsAll get updateParticipantsAll => (v) => participantsAll = v;
  @override
  UpdateParticipants get updateParticipants => (v) => participants = v;
  @override
  ShowAlert? get showAlert => ({required String message, required String type, required int duration}) => alerts.add(message);
  @override
  OnScreenChangesType get onScreenChanges => (options) async => screenChanges++;
  @override
  RePortType get rePort => (options) async {};
  @override
  BreakoutRoomUpdatedParameters Function() get getUpdatedAllParams => () => this;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

List<List<BreakoutParticipant>> _rooms(List<List<String>> names) => [
      for (var i = 0; i < names.length; i++) [for (final n in names[i]) BreakoutParticipant(name: n, breakRoom: i)]
    ];

Future<void> _update(_Params p, BreakoutRoomUpdatedData data) =>
    breakoutRoomUpdated(BreakoutRoomUpdatedOptions(data: data, parameters: p));

void main() {
  tearDown(BreakoutTimer.clear);

  test('bug 6: the first start keeps the display type in state; later updates do not overwrite it; the end restores it',
      () async {
    final p = _Params();
    await _update(p, BreakoutRoomUpdatedData(status: 'started', breakoutRooms: _rooms([['ann']])));
    expect(p.prevMeetingDisplayType, 'video');
    expect(p.meetingDisplayType, 'all');
    // A second "started" (an edit, a join) used to overwrite the kept value with 'all'.
    await _update(p, BreakoutRoomUpdatedData(status: 'started', breakoutRooms: _rooms([['ann', 'ben']])));
    expect(p.prevMeetingDisplayType, 'video');
    await _update(p, BreakoutRoomUpdatedData(status: 'ended', breakoutRooms: []));
    expect(p.meetingDisplayType, 'video');
  });

  test('a participant opens their own breakout room page, follows a move, and goes Home at the end', () async {
    // One main page, then a page per room (as changeVids lays them out).
    final p = _Params()..paginatedStreams = [[], [], [], []];
    await _update(p, BreakoutRoomUpdatedData(status: 'started', breakoutRooms: _rooms([['ann'], ['me'], ['ben']])));
    expect(p.currentUserPage, 2);
    expect(p.shown.single.ind, 2);
    expect(p.shown.single.breakRoom, 1);
    expect(p.shown.single.inBreakRoom, isTrue);

    // An update that leaves them where they are does not pull them back after they open Home themselves.
    p.currentUserPage = 0;
    await _update(p, BreakoutRoomUpdatedData(status: 'started', breakoutRooms: _rooms([['ann', 'cat'], ['me'], ['ben']])));
    expect(p.currentUserPage, 0);
    expect(p.shown, hasLength(1));

    // Moved to another room: follow them there.
    await _update(p, BreakoutRoomUpdatedData(status: 'started', breakoutRooms: _rooms([['ann', 'me'], ['cat'], ['ben']])));
    expect(p.currentUserPage, 1);
    expect(p.shown.last.breakRoom, 0);

    await _update(p, BreakoutRoomUpdatedData(status: 'ended', breakoutRooms: []));
    expect(p.currentUserPage, 0);
  });

  test('the host keeps their page when the rooms start; a participant in no room stays Home', () async {
    final host = _Params()
      ..islevel = '2'
      ..paginatedStreams = [[], [], []];
    await _update(host, BreakoutRoomUpdatedData(status: 'started', breakoutRooms: _rooms([['me'], ['ben']])));
    expect(host.currentUserPage, 0);
    expect(host.shown, isEmpty);

    final outside = _Params()..paginatedStreams = [[], [], []];
    await _update(outside, BreakoutRoomUpdatedData(status: 'started', breakoutRooms: _rooms([['ann'], ['ben']])));
    expect(outside.currentUserPage, 0);
    expect(outside.shown, isEmpty);
  });

  test('fromMap reads the timer fields (numbers may arrive as doubles)', () {
    final d = BreakoutRoomUpdatedData.fromMap({
      'status': 'started',
      'breakoutRooms': [],
      'endsAt': 1795876000000.0,
      'serverNow': 1795875000000,
      'timerSeconds': 600,
      'timerOnly': true,
      'hostBreakoutRoom': 1,
      'endReason': null,
    });
    expect(d.endsAt, 1795876000000);
    expect(d.serverNow, 1795875000000);
    expect(d.timerSeconds, 600);
    expect(d.timerOnly, true);
    expect(d.hostBreakoutRoom, 1);
    expect(d.endReason, isNull);
  });

  test('timer: endsAt moves onto the device clock; a timer-only update touches nothing else', () async {
    final p = _Params()..breakOutRoomStarted = true;
    final now = DateTime.now().millisecondsSinceEpoch;
    await _update(
        p,
        BreakoutRoomUpdatedData(
            status: 'started', timerOnly: true, endsAt: now - 5000 + 600000, serverNow: now - 5000, timerSeconds: 600));
    final left = BreakoutTimer.remainingMs()!;
    expect(left, greaterThan(598000));
    expect(left, lessThanOrEqualTo(600000));
    expect(BreakoutTimer.notifier.value.timerSeconds, 600);
    expect(p.screenChanges, 0);
  });

  test('timer: the 60 s warning fires once; the end by timer says so and clears the countdown', () {
    fakeAsync((async) {
      final p = _Params();
      final now = DateTime.now().millisecondsSinceEpoch;
      BreakoutTimer.set(endsAt: now + 90000, serverNow: now, now: now);
      BreakoutTimer.scheduleWarning(() => p.alerts.add('warn'), now: now);
      async.elapse(const Duration(seconds: 29));
      expect(p.alerts, isEmpty);
      async.elapse(const Duration(seconds: 2));
      expect(p.alerts, ['warn']);
      // A deadline inside the window schedules nothing.
      BreakoutTimer.set(endsAt: now + 30000, serverNow: now, now: now);
      BreakoutTimer.scheduleWarning(() => p.alerts.add('again'), now: now);
      async.elapse(const Duration(seconds: 40));
      expect(p.alerts, ['warn']);
    });
  });

  test('the end by timer alerts and clears the countdown; the host gets its room from the server', () async {
    final p = _Params()..islevel = '2';
    await _update(
        p,
        BreakoutRoomUpdatedData(
            status: 'started', breakoutRooms: _rooms([['ann'], ['cat']]), hostBreakoutRoom: 1, endsAt: DateTime.now().millisecondsSinceEpoch + 600000));
    expect(p.hostNewRoom, 1);
    expect(BreakoutTimer.remainingMs(), isNotNull);
    await _update(p, BreakoutRoomUpdatedData(status: 'ended', breakoutRooms: [], endReason: 'timer'));
    expect(p.alerts.any((a) => a.contains('time is up')), isTrue);
    expect(BreakoutTimer.remainingMs(), isNull);
  });

  test('formatBreakoutRemaining', () {
    expect(formatBreakoutRemaining(null), '');
    expect(formatBreakoutRemaining(0), '0:00');
    expect(formatBreakoutRemaining(61000), '1:01');
    expect(formatBreakoutRemaining(3723000), '1:02:03');
  });

  test("validateBreakoutRooms: the server's rules and reasons", () {
    expect(validateBreakoutRooms([]).reason, 'Add at least one breakout room');
    expect(validateBreakoutRooms([['ann'], []]).reason, 'Room 2 is empty');
    expect(validateBreakoutRooms([['ann'], []], allowEmptyRooms: true).ok, isTrue);
    expect(validateBreakoutRooms([['ann', 'ben'], ['cat', 'ann']]).reason, 'ann is in both Room 1 and Room 2');
    expect(validateBreakoutRooms([['ann', 'ann']]).reason, 'ann is listed twice in Room 1');
    expect(validateBreakoutRooms([['ann', 'ben', 'cat']], itemPageLimit: 2).reason, 'Room 1 has more than 2 participants');
    expect(validateBreakoutRooms([['ann'], ['ben']], itemPageLimit: 2).ok, isTrue);
  });

  testWidgets('timer controls: a length before the start; time left and +5 min while running', (tester) async {
    int chosen = 0;
    int extended = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => BreakoutTimerControls(
            running: false,
            durationSeconds: chosen,
            onDurationChanged: (v) => setState(() => chosen = v),
            onExtend: (s) => extended += s,
          ),
        ),
      ),
    ));
    await tester.tap(find.byKey(const Key('breakoutDuration')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10 min').last);
    await tester.pumpAndSettle();
    expect(chosen, 600);

    final now = DateTime.now().millisecondsSinceEpoch;
    BreakoutTimer.set(endsAt: now + 125000, serverNow: now);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BreakoutTimerControls(
          running: true,
          durationSeconds: 0,
          onDurationChanged: (_) {},
          onExtend: (s) => extended += s,
        ),
      ),
    ));
    expect(find.textContaining(RegExp(r'^2:0[45]$')), findsOneWidget);
    await tester.tap(find.byKey(const Key('breakoutExtend')));
    expect(extended, 300);
    BreakoutTimer.clear();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('timer controls: a running breakout without a timer says "No timer" and still offers +5 min',
      (tester) async {
    BreakoutTimer.clear();
    int extended = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BreakoutTimerControls(
          running: true,
          durationSeconds: 0,
          onDurationChanged: (_) {},
          onExtend: (s) => extended += s,
        ),
      ),
    ));
    expect(find.text('No timer'), findsOneWidget);
    await tester.tap(find.byKey(const Key('breakoutExtend')));
    expect(extended, 300);

    // +5 min answered by the server: the row switches to the countdown.
    final now = DateTime.now().millisecondsSinceEpoch;
    BreakoutTimer.set(endsAt: now + 300000, serverNow: now);
    await tester.pump();
    expect(find.text('No timer'), findsNothing);
    expect(find.textContaining(RegExp(r'^(5:00|4:59)$')), findsOneWidget);
    BreakoutTimer.clear();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('timer controls: the label and the countdown take the modal text colour (dark modal)', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BreakoutTimerControls(
          running: false,
          durationSeconds: 0,
          onDurationChanged: (_) {},
          onExtend: (_) {},
          textColor: Colors.white,
        ),
      ),
    ));
    expect(tester.widget<Text>(find.text('Timer:')).style?.color, Colors.white);

    final now = DateTime.now().millisecondsSinceEpoch;
    BreakoutTimer.set(endsAt: now + 300000, serverNow: now);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BreakoutTimerControls(
          running: true,
          durationSeconds: 0,
          onDurationChanged: (_) {},
          onExtend: (_) {},
          textColor: Colors.white,
        ),
      ),
    ));
    expect(tester.widget<Text>(find.text('Ends in ')).style?.color, Colors.white);
    expect(tester.widget<Text>(find.textContaining(RegExp(r'^(5:00|4:59)$'))).style?.color, Colors.white);
    BreakoutTimer.clear();
    await tester.pump(const Duration(seconds: 1));
  });

  Future<void> pumpModernPagination(WidgetTester tester, _PageParams params, {int currentPage = 1}) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 600,
            child: ModernPagination(
              options: PaginationOptions(
                totalPages: 2,
                currentUserPage: currentPage,
                parameters: params,
                handlePageChange: (_) async {},
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 600));
  }

  Size ownRoomButton(WidgetTester tester) => tester.getSize(find
      .ancestor(of: find.byIcon(Icons.meeting_room_rounded), matching: find.byType(AnimatedContainer))
      .first);

  testWidgets('modern pagination: the own breakout room shows the countdown, follows +5 min, and goes when it ends',
      (tester) async {
    BreakoutTimer.clear();
    final params = _PageParams();
    await pumpModernPagination(tester, params);
    // No timer: the own room is the usual 48 px button with no countdown.
    expect(find.byIcon(Icons.meeting_room_rounded), findsOneWidget);
    expect(find.textContaining(RegExp(r'^\d+:\d\d$')), findsNothing);
    expect(ownRoomButton(tester).width, 48 + 6); // 48 px plus its 3 px margins

    final now = DateTime.now().millisecondsSinceEpoch;
    BreakoutTimer.set(endsAt: now + 125000, serverNow: now, timerSeconds: 600);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('modernPaginationBreakoutCountdown')), findsOneWidget);
    expect(find.textContaining(RegExp(r'^2:0[45]$')), findsOneWidget);
    expect(ownRoomButton(tester).width, greaterThan(48 + 6));
    expect(tester.takeException(), isNull);

    // The host's +5 min reaches the participant as a new deadline.
    BreakoutTimer.set(endsAt: now + 425000, serverNow: now, timerSeconds: 900);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining(RegExp(r'^7:0[45]$')), findsOneWidget);

    // The last minute switches to the warning colour (amber on the active teal button).
    BreakoutTimer.set(endsAt: now + 30000, serverNow: now);
    await tester.pump(const Duration(seconds: 1));
    final warn = tester.widget<Text>(find.textContaining(RegExp(r'^0:[23]\d$')));
    expect(warn.style?.color, const Color(0xFFFBBF24));

    // The end clears it and the button returns to its usual width.
    BreakoutTimer.clear();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining(RegExp(r'^\d+:\d\d$')), findsNothing);
    expect(ownRoomButton(tester).width, 48 + 6); // 48 px plus its 3 px margins
  });

  testWidgets("modern pagination: only the participant's own room carries the countdown", (tester) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    BreakoutTimer.set(endsAt: now + 125000, serverNow: now);
    final params = _PageParams()..memberRoom = 1; // assigned to room 2; room 1 is someone else's
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 600,
          child: ModernPagination(
            options: PaginationOptions(
              totalPages: 2,
              currentUserPage: 2,
              parameters: params,
              handlePageChange: (_) async {},
            ),
          ),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('modernPaginationBreakoutCountdown')), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    BreakoutTimer.clear();
    await tester.pump(const Duration(seconds: 1));
  });
}
