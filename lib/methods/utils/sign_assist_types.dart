/// Sign assist on MediaSFU Cloud rooms (sign-assist-developer-v1).
///
/// Ask for the sign-language assistant with [SignAssistOptions] on `CreateMediaSFURoomOptions.signAssist`; the create
/// answer's `CreateJoinRoomResponse.signAssist` says whether it is coming. It is paid per started minute from the
/// account's sign credit only.
library;

/// What a room create may ask of the sign-language assistant.
///
/// `SignAssistOptions()` with no fields is the same as `signAssist: true` in the REST API: read the creating user's
/// signing, with the avatar on.
class SignAssistOptions {
  /// Participant names (2-10 letters or digits, starting with a letter; at most 4) whose signing is read. Defaults to
  /// the creating `userName`. An empty list with the avatar on is avatar-only: speech is captioned and signed.
  final List<String>? signers;

  /// Show the signing avatar. Default true.
  final bool? avatar;

  /// Speak what the signers sign into the room as the assistant's own audio. Needs at least one signer. Default false.
  final bool? voice;

  /// Refuse the whole create when the assistant cannot come. Default true; `false` opens the room without it.
  final bool? required;

  const SignAssistOptions({this.signers, this.avatar, this.voice, this.required});

  /// The value sent as `signAssist`: `true` when nothing is set, else only the fields that are set.
  Object toJsonValue() {
    final map = <String, dynamic>{
      if (signers != null) 'signers': List<String>.from(signers!),
      if (avatar != null) 'avatar': avatar,
      if (voice != null) 'voice': voice,
      if (required != null) 'required': required,
    };
    return map.isEmpty ? true : map;
  }

  /// Reads `true` or an options map (as sent to the REST API).
  static SignAssistOptions? fromJsonValue(Object? value) {
    if (value == true) return const SignAssistOptions();
    if (value is! Map) return null;
    final signers = value['signers'];
    return SignAssistOptions(
      signers: signers is List ? signers.map((s) => s.toString()).toList() : null,
      avatar: value['avatar'] is bool ? value['avatar'] as bool : null,
      voice: value['voice'] is bool ? value['voice'] as bool : null,
      required: value['required'] is bool ? value['required'] as bool : null,
    );
  }
}

/// Codes MediaSFU answers when it refuses sign assist: the HTTP `code` of a refused create, or
/// [SignAssistCreateResult.reason] when the create sent `required: false`.
class SignAssistRefusalCode {
  static const invalid = 'SIGN_ASSIST_INVALID';
  static const unavailable = 'SIGN_ASSIST_UNAVAILABLE';
  static const busy = 'SIGN_ASSIST_BUSY';
  static const keyNotAllowed = 'SIGN_ASSIST_KEY_NOT_ALLOWED';
  static const productionOnly = 'SIGN_ASSIST_PRODUCTION_ONLY';
  static const notEnabled = 'SIGN_ASSIST_NOT_ENABLED';
  static const subscriptionRequired = 'SIGN_ASSIST_SUBSCRIPTION_REQUIRED';
  static const nameReserved = 'SIGN_ASSIST_NAME_RESERVED';
  static const creditsRequired = 'SIGN_CREDITS_REQUIRED';
  static const notFound = 'SIGN_ASSIST_NOT_FOUND';
}

double? _number(Object? value) => value is num ? value.toDouble() : null;
int? _integer(Object? value) => value is num ? value.toInt() : null;
List<String>? _names(Object? value) => value is List ? value.map((s) => s.toString()).toList() : null;

/// `signAssist` in a create answer, as MediaSFU returns it. A refused assistant carries only [state] and [reason].
class SignAssistCreateResult {
  /// 'joining', 'joined', 'ended' or 'refused'.
  final String state;

  /// The assistant's participant name in the room (`capsign`).
  final String? member;

  /// Per started minute, in US dollars, from sign credit.
  final double? ratePerMinuteUsd;

  /// Most minutes the held sign credit covers.
  final int? maxMinutes;
  final bool? avatar;
  final List<String>? signers;
  final bool? voice;

  /// Why the assistant did not come (state 'refused'), for example [SignAssistRefusalCode.creditsRequired].
  final String? reason;

  const SignAssistCreateResult({
    required this.state,
    this.member,
    this.ratePerMinuteUsd,
    this.maxMinutes,
    this.avatar,
    this.signers,
    this.voice,
    this.reason,
  });

  factory SignAssistCreateResult.fromJson(Map<String, dynamic> json) => SignAssistCreateResult(
        state: (json['state'] ?? '').toString(),
        member: json['member'] as String?,
        ratePerMinuteUsd: _number(json['ratePerMinuteUsd']),
        maxMinutes: _integer(json['maxMinutes']),
        avatar: json['avatar'] as bool?,
        signers: _names(json['signers']),
        voice: json['voice'] as bool?,
        reason: json['reason'] as String?,
      );
}

/// Where to read the assistant's captions: send [token] as a Bearer header, never in the URL.
class SignAssistCaptionStream {
  final String url;
  final String token;

  /// ISO time the token stops working; read the status again for a fresh one.
  final String expiresAt;

  const SignAssistCaptionStream({required this.url, required this.token, required this.expiresAt});

  factory SignAssistCaptionStream.fromJson(Map<String, dynamic> json) => SignAssistCaptionStream(
        url: (json['url'] ?? '').toString(),
        token: (json['token'] ?? '').toString(),
        expiresAt: (json['expiresAt'] ?? '').toString(),
      );
}

/// The assistant in a room, from `GET /v1/rooms/:roomName/sign-assist` or `.../sign-assist/stop`.
class SignAssistStatus {
  /// 'starting', 'joining', 'joined' or 'ended'.
  final String state;
  final String room;

  /// Minutes billed so far.
  final int minutes;
  final double chargedUsd;
  final double ratePerMinuteUsd;
  final int maxMinutes;
  final bool avatar;
  final List<String> signers;
  final bool voice;
  final String? stopReason;
  final String? startedAt;
  final String? endedAt;

  /// Present on the status read while the assistant is in the room; null once it has ended.
  final SignAssistCaptionStream? captions;

  const SignAssistStatus({
    required this.state,
    required this.room,
    required this.minutes,
    required this.chargedUsd,
    required this.ratePerMinuteUsd,
    required this.maxMinutes,
    required this.avatar,
    required this.signers,
    required this.voice,
    this.stopReason,
    this.startedAt,
    this.endedAt,
    this.captions,
  });

  factory SignAssistStatus.fromJson(Map<String, dynamic> json) => SignAssistStatus(
        state: (json['state'] ?? '').toString(),
        room: (json['room'] ?? '').toString(),
        minutes: _integer(json['minutes']) ?? 0,
        chargedUsd: _number(json['chargedUsd']) ?? 0,
        ratePerMinuteUsd: _number(json['ratePerMinuteUsd']) ?? 0,
        maxMinutes: _integer(json['maxMinutes']) ?? 0,
        avatar: json['avatar'] == true,
        signers: _names(json['signers']) ?? const [],
        voice: json['voice'] == true,
        stopReason: json['stopReason'] as String?,
        startedAt: json['startedAt']?.toString(),
        endedAt: json['endedAt']?.toString(),
        captions: json['captions'] is Map
            ? SignAssistCaptionStream.fromJson(Map<String, dynamic>.from(json['captions'] as Map))
            : null,
      );
}
