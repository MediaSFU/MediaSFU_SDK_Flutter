import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mediasfu_sdk/methods/utils/create_join_room.dart';
import 'package:mediasfu_sdk/methods/utils/create_room_on_media_sfu.dart';
import 'package:mediasfu_sdk/methods/utils/sign_assist_on_media_sfu.dart';
import 'package:mediasfu_sdk/types/types.dart' show CreateMediaSFURoomOptions;
import 'package:shared_preferences/shared_preferences.dart';

// Sign assist on room create (sign-assist-developer-v1, Dec 2026): signAssist reaches POST /v1/rooms, the answer's
// signAssist block reaches the app, a refused create keeps the server's code, and the status/stop helpers.

final apiKey = 'b' * 64;
const apiUserName = 'acct123';

http.Response json(int code, Object body) =>
    http.Response(jsonEncode(body), code, headers: {'content-type': 'application/json'});

CreateMediaSFURoomOptions payload({SignAssistOptions? signAssist}) => CreateMediaSFURoomOptions(
      action: 'create',
      duration: 60,
      capacity: 4,
      userName: 'host01',
      signAssist: signAssist,
    );

final status = {
  'state': 'joined',
  'room': 's123abc',
  'minutes': 3,
  'chargedUsd': 0.66,
  'ratePerMinuteUsd': 0.22,
  'maxMinutes': 60,
  'avatar': true,
  'signers': ['host01'],
  'voice': false,
  'stopReason': null,
  'startedAt': '2026-12-04T10:00:00.000Z',
  'endedAt': null,
  'captions': {'url': 'https://bridge.example/captions', 'token': 'tok', 'expiresAt': '2026-12-04T11:00:00.000Z'},
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('signAssist is sent as true or as the fields that are set', () {
    expect(payload().toMap().containsKey('signAssist'), isFalse);
    expect(payload(signAssist: const SignAssistOptions()).toMap()['signAssist'], isTrue);
    expect(
      payload(signAssist: const SignAssistOptions(signers: ['host01', 'ann'], avatar: false, required: false))
          .toMap()['signAssist'],
      {'signers': ['host01', 'ann'], 'avatar': false, 'required': false},
    );
    final back = CreateMediaSFURoomOptions.fromMap(payload(signAssist: const SignAssistOptions(voice: true)).toMap());
    expect(back.signAssist?.voice, isTrue);
  });

  test('create returns the answer\'s signAssist block', () async {
    Map<String, dynamic>? sent;
    final result = await http.runWithClient(
      () => createRoomOnMediaSFU(CreateMediaSFUOptions(
        payload: payload(signAssist: const SignAssistOptions(avatar: true)),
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
          'signAssist': {'state': 'joining', 'member': 'capsign', 'ratePerMinuteUsd': 0.22, 'maxMinutes': 60, 'avatar': true, 'signers': ['host01'], 'voice': false},
        });
      }),
    );
    expect(sent?['signAssist'], {'avatar': true});
    expect(result.success, isTrue);
    final data = result.data as CreateJoinRoomResponse;
    expect(data.signAssist?.state, 'joining');
    expect(data.signAssist?.ratePerMinuteUsd, 0.22);
    expect(data.signAssist?.signers, ['host01']);
  });

  test('a refused create keeps the server message, code and status', () async {
    final result = await http.runWithClient(
      () => createRoomOnMediaSFU(CreateMediaSFUOptions(
        payload: payload(signAssist: const SignAssistOptions()),
        apiUserName: apiUserName,
        apiKey: apiKey,
      )),
      () => MockClient((_) async => json(402, {'error': 'Not enough sign credit.', 'code': 'SIGN_CREDITS_REQUIRED'})),
    );
    expect(result.success, isFalse);
    final error = result.data as CreateJoinRoomError;
    expect(error.error, 'Not enough sign credit.');
    expect(error.code, SignAssistRefusalCode.creditsRequired);
    expect(error.status, 402);
  });

  test('a refusal body without error falls back to the HTTP message', () async {
    final result = await http.runWithClient(
      () => createRoomOnMediaSFU(CreateMediaSFUOptions(payload: payload(), apiUserName: apiUserName, apiKey: apiKey)),
      () => MockClient((_) async => json(503, {'code': 'region-unavailable'})),
    );
    final error = result.data as CreateJoinRoomError;
    expect(error.error, contains('HTTP 503'));
    expect(error.code, 'region-unavailable');
    expect(error.status, 503);
  });

  test('status read and stop use the rooms API with the account key', () async {
    final calls = <http.Request>[];
    final client = MockClient((request) async {
      calls.add(request);
      if (request.url.path.endsWith('/stop')) {
        return json(200, {'signAssist': {...status, 'state': 'ended', 'stopReason': 'stopped_by_api', 'captions': null}});
      }
      return json(200, {'signAssist': status});
    });
    const options = SignAssistOnMediaSFUOptions(roomName: 's123abc', apiUserName: apiUserName, apiKey: '');
    final withKey = SignAssistOnMediaSFUOptions(roomName: options.roomName, apiUserName: apiUserName, apiKey: apiKey);

    final read = await getSignAssistOnMediaSFU(withKey, client: client);
    expect(read.success, isTrue);
    expect(read.data?.state, 'joined');
    expect(read.data?.captions?.token, 'tok');
    expect(calls[0].method, 'GET');
    expect(calls[0].url.toString(), 'https://mediasfu.com/v1/rooms/s123abc/sign-assist');
    expect(calls[0].headers['Authorization'], 'Bearer $apiUserName:$apiKey');

    final stopped = await stopSignAssistOnMediaSFU(withKey, client: client);
    expect(stopped.data?.state, 'ended');
    expect(stopped.data?.captions, isNull);
    expect(calls[1].method, 'POST');
    expect(calls[1].url.toString(), 'https://mediasfu.com/v1/rooms/s123abc/sign-assist/stop');

    final noKey = await getSignAssistOnMediaSFU(options, client: client);
    expect(noKey.error?.error, 'Invalid credentials');
    expect(calls.length, 2);
  });

  test('no assistant in the room: the server code comes through', () async {
    final result = await getSignAssistOnMediaSFU(
      SignAssistOnMediaSFUOptions(roomName: 's123abc', apiUserName: apiUserName, apiKey: apiKey),
      client: MockClient((_) async => json(404, {'error': 'No sign assistant in this room', 'code': 'SIGN_ASSIST_NOT_FOUND'})),
    );
    expect(result.success, isFalse);
    expect(result.error?.code, SignAssistRefusalCode.notFound);
    expect(result.error?.status, 404);
    expect(result.error?.error, 'Unable to read sign assist, No sign assistant in this room');
  });

  test('Community Edition links and bad room names never reach the network', () async {
    var called = false;
    final client = MockClient((_) async {
      called = true;
      return json(200, {});
    });
    final ce = await getSignAssistOnMediaSFU(
      SignAssistOnMediaSFUOptions(roomName: 's123abc', apiUserName: apiUserName, apiKey: apiKey, localLink: 'http://localhost:3000'),
      client: client,
    );
    expect(ce.error?.code, SignAssistRefusalCode.unavailable);
    final bad = await getSignAssistOnMediaSFU(
      SignAssistOnMediaSFUOptions(roomName: '../x', apiUserName: apiUserName, apiKey: apiKey),
      client: client,
    );
    expect(bad.error?.error, 'Invalid room name');
    expect(called, isFalse);
    expect(resolveSignAssistApi('https://mediasfu.com/v1/rooms', 'r_1-ab'), 'https://mediasfu.com/v1/rooms/r_1-ab/sign-assist');
  });
}
