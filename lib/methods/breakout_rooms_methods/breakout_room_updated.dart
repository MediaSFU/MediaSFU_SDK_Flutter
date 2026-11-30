import 'package:flutter/foundation.dart';
import '../../types/types.dart'
    show
        BreakoutParticipant,
        BreakoutRoomUpdatedData,
        GeneratePageContentOptions,
        GeneratePageContentParameters,
        OnScreenChangesParameters,
        OnScreenChangesType,
        Participant,
        RePortType,
        OnScreenChangesOptions,
        RePortOptions,
        ShowAlert,
        generatePageContent;
import 'breakout_timer.dart' show BreakoutTimer;

// Type definitions
typedef UpdateBreakoutRooms =
    void Function(List<List<BreakoutParticipant>> rooms);
typedef UpdateBreakOutRoomStarted = void Function(bool started);
typedef UpdateBreakOutRoomEnded = void Function(bool ended);
typedef UpdateHostNewRoom = void Function(int room);
typedef UpdateMeetingDisplayType = void Function(String type);
typedef UpdateParticipantsAll = void Function(List<Participant> participants);
typedef UpdateParticipants = void Function(List<Participant> participants);

// Abstract class for parameters
abstract class BreakoutRoomUpdatedParameters
    implements OnScreenChangesParameters, GeneratePageContentParameters {
  bool get breakOutRoomStarted;
  bool get breakOutRoomEnded;
  List<List<BreakoutParticipant>> get breakoutRooms;
  int get hostNewRoom;
  String get islevel;
  List<Participant> get participantsAll;
  List<Participant> get participants;
  String get meetingDisplayType;
  String get prevMeetingDisplayType;

  UpdateBreakoutRooms get updateBreakoutRooms;
  UpdateBreakOutRoomStarted get updateBreakOutRoomStarted;
  UpdateBreakOutRoomEnded get updateBreakOutRoomEnded;
  UpdateHostNewRoom get updateHostNewRoom;
  UpdateMeetingDisplayType get updateMeetingDisplayType;
  UpdateParticipantsAll get updateParticipantsAll;
  UpdateParticipants get updateParticipants;

  /// Keeps the display type to restore when breakouts end (state, not a local copy).
  void Function(String) get updatePrevMeetingDisplayType;
  ShowAlert? get showAlert;

  OnScreenChangesType get onScreenChanges;
  RePortType get rePort;

  BreakoutRoomUpdatedParameters Function() get getUpdatedAllParams;
}

class BreakoutRoomUpdatedOptions {
  final BreakoutRoomUpdatedData data;
  final BreakoutRoomUpdatedParameters parameters;

  BreakoutRoomUpdatedOptions({
    required this.data,
    required this.parameters,
  });
}

typedef BreakoutRoomUpdatedType =
    Future<void> Function(BreakoutRoomUpdatedOptions options);

/// Handles breakout room updates based on the received data and parameters.
///
/// ### Parameters:
/// - `options` (`BreakoutRoomUpdatedOptions`): Contains:
///   - `data`: Breakout room update data with information like room status and participants.
///   - `parameters`: Provides access to state and update functions, including:
///     - `breakOutRoomStarted`, `breakOutRoomEnded`: Track breakout room states.
///     - `islevel`: Indicates the user’s permission level (e.g., host, participant).
///     - `participantsAll`, `participants`: Lists of all and active participants in the room.
///     - Update functions to change room states, participants, and meeting display type.
///
/// ### Workflow:
/// 1. **Host Room Update**:
///    - If the data is for the host (`data.forHost`), it updates the host's room and triggers a screen update.
///
/// 2. **Participant Updates for Level 2 (Host/Moderator)**:
///    - Updates the participant list if the user has a level 2 role and data for members is available.
///
/// 3. **Room Status Change**:
///    - If the room `status` is "started":
///      - Sets `breakOutRoomStarted` to true and updates display to show all participants.
///      - Triggers a port restart for level 2 users.
///    - If the room `status` is "ended":
///      - Sets `breakOutRoomEnded` to true and restores the previous meeting display type.
///
/// ### Example Usage:
/// ```dart
/// final data = BreakoutRoomUpdatedData(
///   forHost: true,
///   newRoom: 1,
///   status: 'started',
///   breakoutRooms: [],
///   members: [
///     Participant(name: 'John', audioID: 'a1', videoID: 'v1', isBanned: false)
///   ],
/// );
///
/// final parameters = BreakoutRoomUpdatedParameters(
///   breakOutRoomStarted: false,
///   breakOutRoomEnded: false,
///   meetingDisplayType: 'individual',
///   updateBreakOutRoomStarted: (started) => print('Breakout started: $started'),
///   // Additional required updates and properties...
/// );
///
/// final options = BreakoutRoomUpdatedOptions(data: data, parameters: parameters);
///
/// await breakoutRoomUpdated(options);
/// ```
///
/// ### Error Handling:
/// - If an error occurs during the update process, it prints the error message in debug mode.

Future<void> breakoutRoomUpdated(BreakoutRoomUpdatedOptions options) async {
  final parameters = options.parameters.getUpdatedAllParams();

  bool breakOutRoomStarted = parameters.breakOutRoomStarted;
  bool breakOutRoomEnded = parameters.breakOutRoomEnded;
  String islevel = parameters.islevel;
  List<Participant> participantsAll = parameters.participantsAll;
  List<Participant> participants = parameters.participants;
  String meetingDisplayType = parameters.meetingDisplayType;
  String prevMeetingDisplayType = parameters.prevMeetingDisplayType;

  final updateBreakoutRooms = parameters.updateBreakoutRooms;
  final updateBreakOutRoomStarted = parameters.updateBreakOutRoomStarted;
  final updateBreakOutRoomEnded = parameters.updateBreakOutRoomEnded;
  final updateHostNewRoom = parameters.updateHostNewRoom;
  final updateMeetingDisplayType = parameters.updateMeetingDisplayType;
  final updateParticipantsAll = parameters.updateParticipantsAll;
  final updateParticipants = parameters.updateParticipants;
  final onScreenChanges = parameters.onScreenChanges;
  final rePort = parameters.rePort;

  final data = options.data;
  final previousMemberRoom = _roomOf(parameters.breakoutRooms, parameters.member);
  final updatePrevMeetingDisplayType = parameters.updatePrevMeetingDisplayType;
  final showAlert = parameters.showAlert;

  // breakout-rooms-v2: the server-owned timer (countdown and the 60 s warning; the server ends the rooms).
  void applyTimer() {
    if (data.status == 'ended') {
      BreakoutTimer.clear();
      return;
    }
    if (data.endsAt == null && data.timerSeconds == null && data.timerOnly != true) return;
    BreakoutTimer.set(endsAt: data.endsAt, serverNow: data.serverNow, timerSeconds: data.timerSeconds);
    BreakoutTimer.scheduleWarning(() => showAlert?.call(
        message: 'Returning to the main room in 60 seconds', type: 'info', duration: 6000));
  }

  try {
    if (data.forHost != null && data.forHost!) {
      if (data.newRoom != null) {
        updateHostNewRoom(data.newRoom ?? -1);
      }
      applyTimer();
      await onScreenChanges(
        OnScreenChangesOptions(
          changed: true,
          parameters: parameters,
        ),
      );
      return;
    }

    if (data.timerOnly == true) {
      applyTimer();
      return;
    }
    applyTimer();

    // The server's record of the host's room (a reconnecting host gets it back).
    if (islevel == '2' &&
        data.hostBreakoutRoom != null &&
        data.status != 'ended' &&
        data.hostBreakoutRoom != parameters.hostNewRoom) {
      updateHostNewRoom(data.hostBreakoutRoom!);
    }

    if (islevel == '2' && data.members != null) {
      participantsAll = data.members!
          .map(
            (participant) => Participant(
              isBanned: participant.isBanned,
              name: participant.name,
              audioID: participant.audioID,
              videoID: participant.videoID,
            ),
          )
          .toList();
      updateParticipantsAll(participantsAll);

      participants = data.members!
          .where((participant) => !participant.isBanned!)
          .toList();
      updateParticipants(participants);
    }

    updateBreakoutRooms(data.breakoutRooms ?? []);

    // Bug 6 (v2): only the first "started" keeps the display type (the test was inverted, so every later update
    // overwrote it with 'all'), and it is kept in state, not a local copy.
    if (data.status == 'started' &&
        (!breakOutRoomStarted || breakOutRoomEnded)) {
      breakOutRoomStarted = true;
      breakOutRoomEnded = false;
      updateBreakOutRoomStarted(true);
      updateBreakOutRoomEnded(false);

      prevMeetingDisplayType = meetingDisplayType;
      updatePrevMeetingDisplayType(prevMeetingDisplayType);
      if (meetingDisplayType != 'all') {
        meetingDisplayType = 'all';
        updateMeetingDisplayType('all');
      }
      await onScreenChanges(
        OnScreenChangesOptions(
          changed: true,
          parameters: parameters,
        ),
      );
      if (islevel == '2') {
        await rePort(RePortOptions(restart: true, parameters: parameters));
      } else {
        await _openOwnRoomPage(parameters);
      }
    } else if (data.status == 'ended') {
      breakOutRoomEnded = true;
      updateBreakOutRoomEnded(true);
      // A participant goes back to the main room's first page, not whichever main page is last.
      if (islevel != '2' && parameters.currentUserPage != 0) {
        parameters.updateCurrentUserPage(0);
      }

      if (prevMeetingDisplayType.isNotEmpty &&
          meetingDisplayType != prevMeetingDisplayType) {
        updateMeetingDisplayType(prevMeetingDisplayType);
      }
      if (data.endReason == 'timer') {
        showAlert?.call(
            message: 'Breakout rooms have ended: time is up',
            type: 'info',
            duration: 5000);
      }
      await onScreenChanges(
        OnScreenChangesOptions(
          changed: true,
          parameters: parameters,
        ),
      );
      if (islevel == '2') {
        await rePort(RePortOptions(restart: true, parameters: parameters));
      }
    } else if (data.status == 'started' && breakOutRoomStarted) {
      breakOutRoomStarted = true;
      breakOutRoomEnded = false;
      updateBreakOutRoomStarted(true);
      updateBreakOutRoomEnded(false);
      await onScreenChanges(
        OnScreenChangesOptions(
          changed: true,
          parameters: parameters,
        ),
      );
      if (islevel == '2') {
        await rePort(RePortOptions(restart: true, parameters: parameters));
      } else if (_roomOf(data.breakoutRooms ?? [], parameters.member) != previousMemberRoom) {
        // Moved to another room while the rooms run: follow them there.
        await _openOwnRoomPage(parameters);
      }
    }
  } catch (error) {
    if (kDebugMode) {
      debugPrint('Error in breakoutRoomUpdated: $error');
    }
  }
}

int _roomOf(List<List<BreakoutParticipant>> rooms, String member) =>
    rooms.indexWhere((room) => room.any((p) => p.name == member));

/// Opens the participant's own breakout room page (main pages come first), as a tap on it would,
/// or Home when they are in no room. Without this the participant stays on Home, the main room,
/// while their room runs.
Future<void> _openOwnRoomPage(BreakoutRoomUpdatedParameters stale) async {
  try {
    final parameters = stale.getUpdatedAllParams();
    final room = _roomOf(parameters.breakoutRooms, parameters.member);
    final page = room < 0 ? 0 : parameters.mainRoomsLength + room;
    if (page == parameters.currentUserPage || page >= parameters.paginatedStreams.length) return;
    await generatePageContent(GeneratePageContentOptions(
      page: page,
      parameters: parameters,
      breakRoom: room,
      inBreakRoom: room >= 0,
    ));
  } catch (error) {
    if (kDebugMode) debugPrint('Error opening the breakout room page: $error');
  }
}
