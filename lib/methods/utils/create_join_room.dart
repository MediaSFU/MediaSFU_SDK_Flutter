import 'sign_assist_types.dart';

export 'sign_assist_types.dart';

/// **CreateJoinRoomResponse**
///
/// Represents the successful response from creating or joining a room.
class CreateJoinRoomResponse {
  final String message;
  final String roomName;
  final String? secureCode;
  final String publicURL;
  final String link;
  final String secret;
  final bool success;

  /// The sign-language assistant's state, when the create asked for `signAssist`.
  final SignAssistCreateResult? signAssist;

  CreateJoinRoomResponse({
    required this.message,
    required this.roomName,
    this.secureCode,
    required this.publicURL,
    required this.link,
    required this.secret,
    required this.success,
    this.signAssist,
  });

  factory CreateJoinRoomResponse.fromJson(Map<String, dynamic> json) {
    return CreateJoinRoomResponse(
      message: json['message'],
      roomName: json['roomName'],
      secureCode: json['secureCode'],
      publicURL: json['publicURL'],
      link: json['link'],
      secret: json['secret'],
      success: json['success'],
      signAssist: json['signAssist'] is Map
          ? SignAssistCreateResult.fromJson(Map<String, dynamic>.from(json['signAssist'] as Map))
          : null,
    );
  }
}

/// **CreateJoinRoomError**
///
/// Represents the error response from creating or joining a room.
class CreateJoinRoomError {
  final String error;
  final bool? success;

  /// The server's refusal code, when it sent one (for example `SIGN_CREDITS_REQUIRED` or `region-unavailable`).
  final String? code;

  /// The HTTP status of a refused request.
  final int? status;

  CreateJoinRoomError({
    required this.error,
    this.success,
    this.code,
    this.status,
  });

  /// Reads a refusal body. [status] is the HTTP status; [fallbackError] is used when the body has no `error`.
  factory CreateJoinRoomError.fromJson(
    Map<String, dynamic> json, {
    int? status,
    String? fallbackError,
  }) {
    final error = json['error'] ?? json['message'];
    final code = json['code'];
    return CreateJoinRoomError(
      error: error is String && error.isNotEmpty ? error : (fallbackError ?? 'Request failed'),
      success: json['success'] is bool ? json['success'] as bool : null,
      code: code is String && code.isNotEmpty ? code : null,
      status: status,
    );
  }
}

/// **CreateJoinRoomResult**
///
/// Represents the result of creating or joining a room.
/// Contains either a [CreateJoinRoomResponse], [CreateJoinRoomError], or `null`.
class CreateJoinRoomResult {
  final dynamic
      data; // Can be CreateJoinRoomResponse, CreateJoinRoomError, or null
  final bool success;

  /// The server's whole JSON reply, as received, on success and on refusal: read reply fields this SDK does not
  /// type yet. Null when the request never reached the server or the reply was not a JSON object.
  final Map<String, dynamic>? raw;

  CreateJoinRoomResult({
    this.data,
    required this.success,
    this.raw,
  });
}

typedef CreateJoinRoomType = Future<CreateJoinRoomResult> Function({
  required Map<String, dynamic> payload,
  required String apiUserName,
  required String apiKey,
});
