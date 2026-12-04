import 'dart:convert';

import 'package:http/http.dart' as http;

import 'create_join_room.dart';
import 'media_sfu_http_response.dart';
import 'media_sfu_request.dart';

/// Options for [getSignAssistOnMediaSFU] and [stopSignAssistOnMediaSFU].
class SignAssistOnMediaSFUOptions {
  /// The room's name, as the create answered it (`roomName`).
  final String roomName;
  final String apiUserName;
  final String apiKey;

  /// A MediaSFU Cloud link, when not the default. Community Edition servers have no sign assistant.
  final String localLink;

  /// Stop only: fields to send in the request body, for server fields this SDK does not type yet. The status read
  /// (a GET) sends no body.
  final Map<String, dynamic>? extra;

  const SignAssistOnMediaSFUOptions({
    required this.roomName,
    required this.apiUserName,
    required this.apiKey,
    this.localLink = '',
    this.extra,
  });
}

/// The answer of a sign assist call: [data] on success, else [error] (with the server's `code` when it sent one).
class SignAssistOnMediaSFUResult {
  final bool success;
  final SignAssistStatus? data;
  final CreateJoinRoomError? error;

  /// The server's whole JSON reply, as received, on success and on refusal.
  final Map<String, dynamic>? raw;

  const SignAssistOnMediaSFUResult({required this.success, this.data, this.error, this.raw});
}

final RegExp _roomName = RegExp(r'^[a-z0-9_-]{4,80}$', caseSensitive: false);

/// The sign-assist URL for a room, or null where there is no sign assistant (a Community Edition `localLink`).
String? resolveSignAssistApi(String localLink, String roomName, {bool stop = false}) {
  final link = localLink.trim();
  String base;
  if (link.isEmpty) {
    base = 'https://mediasfu.com/v1/rooms/';
  } else if (link.contains('mediasfu.com')) {
    final trimmed = link.replaceAll(RegExp(r'/$'), '');
    base = trimmed.contains('/v1/rooms') ? '$trimmed/' : '$trimmed/v1/rooms/';
  } else {
    return null;
  }
  return '$base${Uri.encodeComponent(roomName)}/sign-assist${stop ? '/stop' : ''}';
}

Future<SignAssistOnMediaSFUResult> _callSignAssist(
  SignAssistOnMediaSFUOptions options, {
  required bool stop,
  http.Client? client,
}) async {
  final verb = stop ? 'stop' : 'read';
  SignAssistOnMediaSFUResult refused(String error, {String? code, int? status, Map<String, dynamic>? raw}) =>
      SignAssistOnMediaSFUResult(
        success: false,
        error: CreateJoinRoomError(error: error, code: code, status: status),
        raw: raw,
      );

  final apiUserName = options.apiUserName;
  final apiKey = options.apiKey;
  if (apiUserName.isEmpty ||
      apiKey.isEmpty ||
      apiUserName == 'yourAPIUSERNAME' ||
      apiKey == 'yourAPIKEY' ||
      apiKey.length != 64 ||
      apiUserName.length < 6) {
    return refused('Invalid credentials');
  }
  if (!_roomName.hasMatch(options.roomName)) return refused('Invalid room name');
  final url = resolveSignAssistApi(options.localLink, options.roomName, stop: stop);
  if (url == null) {
    return refused('Sign assist is available on MediaSFU Cloud only', code: SignAssistRefusalCode.unavailable);
  }

  final owned = client == null;
  final httpClient = client ?? http.Client();
  try {
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiUserName:$apiKey',
    };
    final uri = Uri.parse(url);
    final sent = withMediaSfuExtra(const {}, options.extra);
    final response = stop
        ? await httpClient.post(uri, headers: headers, body: sent.isEmpty ? null : jsonEncode(sent))
        : await httpClient.get(uri, headers: headers);
    final body = decodeMediaSfuJsonObject(response.body);
    final raw = decodeMediaSfuJsonObject(response.body);
    final block = body?['signAssist'];
    if (response.statusCode >= 200 && response.statusCode < 300 && block is Map) {
      return SignAssistOnMediaSFUResult(
        success: true,
        data: SignAssistStatus.fromJson(Map<String, dynamic>.from(block)),
        raw: raw,
      );
    }
    final message = mediaSfuResponseError(response, action: '$verb sign assist');
    final code = body?['code'];
    return refused(
      'Unable to $verb sign assist, $message',
      code: code is String && code.isNotEmpty ? code : null,
      status: response.statusCode,
      raw: raw,
    );
  } catch (error) {
    return refused('Unable to $verb sign assist, ${mediaSfuConnectionError(error, action: '$verb sign assist')}');
  } finally {
    if (owned) httpClient.close();
  }
}

/// Reads the sign-language assistant in a room the account created with `signAssist`: its state ('starting',
/// 'joining', 'joined', 'ended'), minutes and charge so far, and [SignAssistStatus.captions] for reading its captions
/// in your own player while it is in the room. A room without an assistant answers code 'SIGN_ASSIST_NOT_FOUND'.
///
/// ```dart
/// final status = await getSignAssistOnMediaSFU(SignAssistOnMediaSFUOptions(
///   roomName: created.roomName, apiUserName: apiUserName, apiKey: apiKey));
/// if (status.success) print('${status.data!.state} ${status.data!.minutes}');
/// ```
Future<SignAssistOnMediaSFUResult> getSignAssistOnMediaSFU(
  SignAssistOnMediaSFUOptions options, {
  http.Client? client,
}) =>
    _callSignAssist(options, stop: false, client: client);

/// Stops the sign-language assistant in a room now; billing stops with it. Answers the final state ('ended').
Future<SignAssistOnMediaSFUResult> stopSignAssistOnMediaSFU(
  SignAssistOnMediaSFUOptions options, {
  http.Client? client,
}) =>
    _callSignAssist(options, stop: true, client: client);
