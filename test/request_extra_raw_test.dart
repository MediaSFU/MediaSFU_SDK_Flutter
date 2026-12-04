import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mediasfu_sdk/methods/utils/create_join_room.dart';
import 'package:mediasfu_sdk/methods/utils/create_room_on_media_sfu.dart';
import 'package:mediasfu_sdk/methods/utils/join_room_on_media_sfu.dart';
import 'package:mediasfu_sdk/methods/utils/sign_assist_on_media_sfu.dart';
import 'package:mediasfu_sdk/types/types.dart' show CreateMediaSFURoomOptions, JoinMediaSFURoomOptions;
import 'package:shared_preferences/shared_preferences.dart';

// Extras in, raw out (mediasfu-request-extra-v1, Dec 2026): `extra` fields reach the request body without overriding
// typed or protected fields, and the server's whole reply comes back as `raw` on success and on refusal.

final apiKey = 'b' * 64;
const apiUserName = 'acct123';

http.Response json(int code, Object body) =>
    http.Response(jsonEncode(body), code, headers: {'content-type': 'application/json'});

CreateMediaSFURoomOptions create({Map<String, dynamic>? extra}) => CreateMediaSFURoomOptions(
      action: 'create',
      duration: 60,
      capacity: 4,
      userName: 'host01',
      extra: extra,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('extra fills unset fields only; typed and protected fields win', () {
    final map = create(extra: {
      'futureFlag': true,
      'capacity': 99,
      'region': 'europe',
      'action': 'join',
      'userName': 'mallory',
      'apiKey': 'x',
      'meetingID': 'other',
    }).toMap();
    expect(map['futureFlag'], isTrue);
    expect(map['capacity'], 4);
    expect(map['region'], 'europe', reason: 'region is unset, so extra fills it');
    expect(map['action'], 'create');
    expect(map['userName'], 'host01');
    expect(map.containsKey('apiKey'), isFalse);
    expect(map.containsKey('meetingID'), isFalse);
    expect(map.containsKey('extra'), isFalse);

    final back = CreateMediaSFURoomOptions.fromMap({...map, 'laterField': 'kept'});
    expect(back.extra?['futureFlag'], isTrue, reason: 'fromMap keeps unknown keys as extra');
    expect(back.extra?['laterField'], 'kept');
    expect(back.toMap()['laterField'], 'kept');

    final join = JoinMediaSFURoomOptions(
      action: 'join',
      meetingID: 's123abc',
      userName: 'guest1',
      extra: {'futureFlag': 1, 'meetingID': 'other'},
    ).toMap();
    expect(join['futureFlag'], 1);
    expect(join['meetingID'], 's123abc');
  });

  test('create sends extra and returns the whole reply as raw', () async {
    Map<String, dynamic>? sent;
    final result = await http.runWithClient(
      () => createRoomOnMediaSFU(CreateMediaSFUOptions(
        payload: create(extra: {'futureFlag': 'on', 'capacity': 99}),
        apiUserName: apiUserName,
        apiKey: apiKey,
      )),
      () => MockClient((request) async {
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return json(201, {
          'message': 'Room created successfully',
          'roomName': 's123abc',
          'publicURL': 'https://meeting.mediasfu.com/meet/s123abc',
          'link': 'https://sp00001.mediasfu.com',
          'secret': 'c' * 64,
          'success': true,
          'futureReply': {'nested': [1, 2]},
        });
      }),
    );
    expect(sent?['futureFlag'], 'on');
    expect(sent?['capacity'], 4);
    expect(result.success, isTrue);
    expect(result.raw?['futureReply'], {'nested': [1, 2]});
    expect((result.data as CreateJoinRoomResponse).roomName, 's123abc');
  });

  test('a refused create keeps code, status and the whole reply', () async {
    final refusal = {'error': 'Not enough sign credit.', 'code': 'SIGN_CREDITS_REQUIRED', 'needUsd': 1.2, 'futureHint': 'top-up'};
    final result = await http.runWithClient(
      () => createRoomOnMediaSFU(CreateMediaSFUOptions(payload: create(), apiUserName: apiUserName, apiKey: apiKey)),
      () => MockClient((_) async => json(402, refusal)),
    );
    expect(result.success, isFalse);
    final error = result.data as CreateJoinRoomError;
    expect(error.code, 'SIGN_CREDITS_REQUIRED');
    expect(error.status, 402);
    expect(result.raw, refusal);
  });

  test('join sends extra; success and refusal keep raw', () async {
    final bodies = <Map<String, dynamic>>[];
    final replies = [
      json(200, {
        'message': 'Room joined successfully',
        'roomName': 's123abc',
        'publicURL': 'u',
        'link': 'l',
        'secret': 'd' * 64,
        'success': true,
        'futureReply': 7,
      }),
      json(403, {'error': 'Room is locked', 'code': 'ROOM_LOCKED', 'futureHint': 'ask the host'}),
    ];
    final client = MockClient((request) async {
      bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
      return replies.removeAt(0);
    });
    final joined = await http.runWithClient(
      () => joinRoomOnMediaSFU(JoinMediaSFUOptions(
        payload: JoinMediaSFURoomOptions(action: 'join', meetingID: 's123abc', userName: 'guest1', extra: {'futureFlag': 1}),
        apiUserName: apiUserName,
        apiKey: apiKey,
      )),
      () => client,
    );
    final refused = await http.runWithClient(
      () => joinRoomOnMediaSFU(JoinMediaSFUOptions(
        payload: JoinMediaSFURoomOptions(action: 'join', meetingID: 's123abd', userName: 'guest2'),
        apiUserName: apiUserName,
        apiKey: apiKey,
      )),
      () => client,
    );
    expect(bodies[0]['futureFlag'], 1);
    expect(joined.raw?['futureReply'], 7);
    expect((refused.data as CreateJoinRoomError).code, 'ROOM_LOCKED');
    expect(refused.raw?['futureHint'], 'ask the host');
  });

  test('sign assist: raw on success and refusal; stop sends extra as its body', () async {
    final calls = <http.Request>[];
    final client = MockClient((request) async {
      calls.add(request);
      if (request.url.path.endsWith('/stop')) {
        return json(200, {
          'signAssist': {'state': 'ended', 'room': 's123abc', 'minutes': 1},
          'futureReply': 'x',
        });
      }
      return json(404, {'error': 'No sign assistant in this room', 'code': 'SIGN_ASSIST_NOT_FOUND', 'futureHint': 'y'});
    });
    final stopped = await stopSignAssistOnMediaSFU(
      SignAssistOnMediaSFUOptions(
        roomName: 's123abc',
        apiUserName: apiUserName,
        apiKey: apiKey,
        extra: const {'reasonNote': 'host left', 'action': 'x'},
      ),
      client: client,
    );
    expect(jsonDecode(calls[0].body), {'reasonNote': 'host left'});
    expect(stopped.raw?['futureReply'], 'x');
    final missing = await getSignAssistOnMediaSFU(
      SignAssistOnMediaSFUOptions(roomName: 's123abc', apiUserName: apiUserName, apiKey: apiKey),
      client: client,
    );
    expect(calls[1].body, isEmpty);
    expect(missing.error?.code, 'SIGN_ASSIST_NOT_FOUND');
    expect(missing.raw?['futureHint'], 'y');
  });
}
