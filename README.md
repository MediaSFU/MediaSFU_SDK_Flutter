<p align="center">
  <img src="https://www.mediasfu.com/logo192.png" width="96" alt="MediaSFU Logo">
</p>

<p align="center">
  <a href="https://pub.dev/packages/mediasfu_sdk"><img src="https://img.shields.io/pub/v/mediasfu_sdk.svg?style=flat-square" alt="pub.dev version" /></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square" alt="MIT License" /></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.38.1+-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.38.1+" /></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.10+-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart 3.10+" /></a>
</p>

# MediaSFU Flutter SDK

Build video meetings, webinars, broadcasts, live streams, and collaborative rooms in Flutter without assembling the whole real-time experience from scratch.

`mediasfu_sdk` is the official MediaSFU Flutter WebRTC SDK. It combines ready-made room UI with headless APIs for audio, video, chat, screen sharing, whiteboards, breakout rooms, recording, real-time translation, and AI-assisted meeting workflows across Android, iOS, web, macOS, Windows, and Linux.

<p align="center">
  <a href="https://mediasfu.com/storybook/?path=/story/mediasfu-components-modern-mediasfu-generic--default">
    <img src="https://mediasfu.com/images/demos/showcase_all.webp" width="960" alt="MediaSFU product showcase: video calls, classrooms, broadcasts, live commerce, podcasts, and AI experiences" />
  </a>
</p>

<p align="center"><a href="https://mediasfu.com/storybook/?path=/story/mediasfu-components-modern-mediasfu-generic--default">Open the live ModernMediasfuGeneric preview →</a></p>

[Quick start](#quick-start-prebuilt-room) · [Try the sandbox](https://www.mediasfu.com/sandbox) · [Flutter guide](https://www.mediasfu.com/docs/sdks/flutter/) · [API reference](https://www.mediasfu.com/docs/api/flutter/) · [Self-host with MediaSFU Open](https://github.com/MediaSFU/MediaSFUOpen)

## At A Glance

| | |
| --- | --- |
| Install | `flutter pub add mediasfu_sdk` |
| Import | `import 'package:mediasfu_sdk/mediasfu_sdk.dart';` |
| Complete room UI in one widget | `ModernMediasfuGeneric` ([quick start](#quick-start-prebuilt-room)) |
| Your own UI on the same runtime | `returnUI: false` ([headless mode](#headless-mode)) |
| Backend | MediaSFU Cloud (API key) or self-hosted [MediaSFU Open](https://github.com/MediaSFU/MediaSFUOpen) (`localLink`) |
| Platforms | Android, iOS, web, macOS, Windows, Linux |
| Pricing | Published per-stream rates, for example audio $0.10 and 320×180 video $0.375 per 1,000 minutes of one stream to one viewer. See [pricing](https://www.mediasfu.com/pricing) |
| License | MIT |

## What's New In 2.4.3

- **Readable names everywhere:** camera-off tiles now show a member's display name too, so a room creator who set one no longer appears as their user name.
- **Voice catalogue parity:** room-aware voice discovery for live translation, with Fish, Sarvam and xAI voices.
- **Waiting rooms for API rooms:** a guest joining a room that uses a waiting room waits until the host lets them in, then joins by itself.
- **Readable names:** cards, participant lists and join notices show a member's display name when the room has one.
- **Audio-only rooms:** participants can unmute in rooms created as audio-only.
- **New create options:** `region`, `regionStrict` and `waitRoom`.

Waiting rooms for API rooms and `regionStrict` take effect once your MediaSFU server supports them; older servers ignore the new options.

See the [changelog](CHANGELOG.md) for every release.

## Why Product Teams Choose MediaSFU

- **Launch sooner:** start with a complete meeting, webinar, broadcast, or chat interface instead of building every room interaction yourself.
- **Keep control as you grow:** customize individual cards and modals, or switch to headless mode and own the entire UI without replacing the room runtime.
- **Choose your deployment:** use MediaSFU Cloud for a managed backend, MediaSFU Open for self-hosting, or route room creation through your own secure proxy.
- **Build beyond basic calls:** use one SDK surface for collaboration features such as polls, breakout rooms, whiteboards, recording, translation, and telephony-ready rooms.
- **Ship across Flutter targets:** share the same integration model across mobile, web, and desktop while handling each platform's permissions and media requirements.

## Choose The Right Starting Point

| Your goal | Start with | Why |
| --- | --- | --- |
| Add a working room to a Flutter app quickly | `ModernMediasfuGeneric` | Current premium participant, media, chat, and collaboration UI |
| Match an existing product design | SDK components and `MediasfuUICustomOverrides` | Replace selected surfaces while retaining the room runtime |
| Own every pixel and interaction | Headless mode with `returnUI: false` | Receive `MediasfuParameters` state and helpers in your own widgets |
| Run managed production infrastructure | [MediaSFU Cloud](https://www.mediasfu.com/documentation/) | Hosted room creation, signaling, media routing, and platform services |
| Keep media infrastructure in your environment | [MediaSFU Open](https://github.com/MediaSFU/MediaSFUOpen) with `localLink` | Self-hosted deployment and infrastructure control |
| Work directly with mediasoup transports and producers | [`mediasfu_mediasoup_client`](https://pub.dev/packages/mediasfu_mediasoup_client) | Lower-level client primitives without this SDK's complete product layer |

Within this package, choose the integration depth that fits the product today:

| Integration style | Use this when | Main APIs |
| --- | --- | --- |
| Prebuilt UI | You want a complete room UI quickly | `MediasfuGeneric`, `MediasfuConference`, `MediasfuWebinar`, `MediasfuBroadcast`, `MediasfuChat`, `ModernMediasfuGeneric` |
| Headless runtime | You want MediaSFU connection/media logic but your own UI | `returnUI: false`, `updateSourceParameters`, `MediasfuParameters` |
| Custom UI with SDK components | You want to replace selected cards, modals, or layouts | custom builders, `MediasfuUICustomOverrides`, exported components |

For the complete implementation guide, see [README_DETAILED.md](./README_DETAILED.md). For native permissions and platform setup, see [PLATFORM_SETUP.md](./PLATFORM_SETUP.md).

## Table Of Contents

- [At A Glance](#at-a-glance)
- [What's New In 2.4.3](#whats-new-in-243)
- [Why Product Teams Choose MediaSFU](#why-product-teams-choose-mediasfu)
- [Choose The Right Starting Point](#choose-the-right-starting-point)
- [Install](#install)
- [Quick Start: Prebuilt Room](#quick-start-prebuilt-room)
- [Backend Model](#backend-model)
- [Try The UI Without A Live Room](#try-the-ui-without-a-live-room)
- [Choose A Room Widget](#choose-a-room-widget)
- [Headless Mode](#headless-mode)
- [Create And Join Rooms Programmatically](#create-and-join-rooms-programmatically)
- [Self-Hosted MediaSFU Open](#self-hosted-mediasfu-open)
- [Platform Setup](#platform-setup)
- [Common Options](#common-options)
- [Customization](#customization)
- [Feature Map](#feature-map)
- [Troubleshooting](#troubleshooting)
- [For AI Coding Assistants](#for-ai-coding-assistants)
- [Resources And Support](#resources-and-support)

## Install

```bash
flutter pub add mediasfu_sdk
```

Minimum package requirements:

| Requirement | Version |
| --- | --- |
| Dart | `>=3.10.0 <4.0.0` |
| Flutter | `>=3.38.1` |

Use the package barrel import in application code:

```dart
import 'package:mediasfu_sdk/mediasfu_sdk.dart';
```

Optional features may need extra dependencies in your app:

```yaml
# Android / iOS virtual backgrounds
google_mlkit_selfie_segmentation: ^0.10.0

# Web whiteboard and capture helpers
web: ^1.1.1
dart_webrtc: ^1.8.1
```

## Quick Start: Prebuilt Room

This is the fastest working path for MediaSFU Cloud. Get your API username and key from the [MediaSFU developer dashboard](https://www.mediasfu.com/dashboard?mode=regular), or use the [self-hosted path](#self-hosted-mediasfu-open) instead.

```dart
import 'package:flutter/material.dart';
import 'package:mediasfu_sdk/mediasfu_sdk.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ModernMediasfuGeneric(
        options: ModernMediasfuGenericOptions(
          credentials: Credentials(
            apiUserName: 'your-api-username',
            apiKey: 'your-64-character-api-key',
          ),
        ),
      ),
    );
  }
}
```

Run it:

```bash
flutter run
```

This is for development. Before you ship, keep your API key on your server and route room creation through it (see [Backend Model](#backend-model)).

The default `ModernMediasfuGeneric` flow shows the pre-join page, lets the user create or join a room, then renders the meeting experience with media controls, chat, participants, recording controls, polls, whiteboard, and related modals.

## Backend Model

MediaSFU is not a standalone offline video widget. The Flutter package needs a MediaSFU-compatible backend for room creation, signaling, media routing, and runtime coordination.

| Backend | Best for | What the Flutter app passes |
| --- | --- | --- |
| MediaSFU Cloud | Managed production rooms with minimal infrastructure | `Credentials(apiUserName, apiKey)` |
| MediaSFU Open / self-hosted | On-premise, private, or custom backend deployments | `localLink`, and optional local auth fields such as `localAppKey`, `localApiUserName`, `localApiKey`, `localSubUserName` |
| Your backend proxy | Production apps that should not expose privileged API keys | App-specific token/room data returned by your backend, then passed into SDK options |

The built-in helper endpoints are:

| Helper | MediaSFU Cloud endpoint | Self-hosted endpoint when `localLink` is not a MediaSFU domain |
| --- | --- | --- |
| `createRoomOnMediaSFU` | `https://mediasfu.com/v1/rooms` | `${localLink}/createRoom` |
| `joinRoomOnMediaSFU` | `https://mediasfu.com/v1/rooms/` | `${localLink}/joinRoom` |

For local-only development, a restricted and revocable MediaSFU API key is the fastest route. Before distributing an app, keep reusable credentials on an authenticated backend and inject **both** room callbacks. The client credentials below are syntactically valid placeholders only; the callbacks ignore them and send only the room payload.

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mediasfu_sdk/mediasfu_sdk.dart';

const clientPlaceholders = Credentials(
  apiUserName: 'client00',
  apiKey: '0000000000000000000000000000000000000000000000000000000000000000',
);

Future<String> currentAppAccessToken() async {
  // Return a short-lived token from your app's signed-in session.
  throw UnimplementedError('Connect this to your application authentication.');
}

Future<CreateJoinRoomResult> _proxyRoom(
  String operation,
  Map<String, dynamic> payload,
) async {
  final response = await http.post(
    Uri.parse('https://api.example.com/api/mediasfu/$operation'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${await currentAppAccessToken()}',
    },
    body: jsonEncode(payload),
  );
  final body = jsonDecode(response.body) as Map<String, dynamic>;
  if (response.statusCode < 200 || response.statusCode >= 300 || body['success'] == false) {
    return CreateJoinRoomResult(
      success: false,
      data: CreateJoinRoomError(
        error: body['error']?.toString() ?? 'Room request failed (${response.statusCode}).',
      ),
    );
  }
  final data = (body['data'] ?? body) as Map<String, dynamic>;
  return CreateJoinRoomResult(
    success: true,
    data: CreateJoinRoomResponse.fromJson(data),
  );
}

Future<CreateJoinRoomResult> createViaBackend(CreateMediaSFUOptions options) =>
    _proxyRoom('create-room', options.payload.toMap());

Future<CreateJoinRoomResult> joinViaBackend(JoinMediaSFUOptions options) =>
    _proxyRoom('join-room', options.payload.toMap());

final room = ModernMediasfuGeneric(
  options: ModernMediasfuGenericOptions(
    credentials: clientPlaceholders,
    createMediaSFURoom: createViaBackend,
    joinMediaSFURoom: joinViaBackend,
  ),
);
```

Your backend must authenticate the app user, validate and allowlist the payload, enforce room/role/duration/capacity policy, rate-limit requests, replace the placeholders with server-only credentials, call MediaSFU, and return only the authorized room result. Never let either callback fall back to the default client credential path. Use the [REST API Sandbox](https://mediasfu.com/sandbox) for GET/POST experiments, create credentials at [API Keys](https://mediasfu.com/api-keys), and read the room API contract in the [Developer Console guide](https://mediasfu.com/documentation).

## Try The UI Without A Live Room

Use local UI mode when you want to test layouts, demos, screenshots, or custom components without connecting to a live room.

```dart
MediasfuGeneric(
  options: MediasfuGenericOptions(
    useLocalUIMode: true,
    useSeed: true,
    seedData: SeedData(
      member: 'Demo User',
      eventType: EventType.conference,
    ),
  ),
)
```

This is useful for frontend work, visual QA, and rapid prototyping. It does not replace a real backend validation pass before release.

## Choose A Room Widget

Start with `ModernMediasfuGeneric` when you are still shaping the product. Use `MediasfuGeneric` for the classic shell, or move to an event-specific widget when the room type is fixed.

| Widget | Use case |
| --- | --- |
| `MediasfuGeneric` | General room experience that can support multiple event types |
| `ModernMediasfuGeneric` | Modern UI path with extra translation, fixed-link, and navigation options |
| `MediasfuConference` | Meeting and team collaboration rooms |
| `MediasfuWebinar` | Host, panelist, and attendee workflows |
| `MediasfuBroadcast` | Broadcast and one-to-many streaming experiences |
| `MediasfuChat` | Chat-first rooms with optional media workflows |

Example:

```dart
MediasfuConference(
  options: MediasfuConferenceOptions(
    credentials: Credentials(
      apiUserName: 'your-api-username',
      apiKey: 'your-64-character-api-key',
    ),
  ),
)
```

Modern UI example:

```dart
ModernMediasfuGeneric(
  options: ModernMediasfuGenericOptions(
    credentials: Credentials(
      apiUserName: 'your-api-username',
      apiKey: 'your-64-character-api-key',
    ),
    initialMeetingId: 'optional-room-id',
    onBack: () {
      // Route back with your app router.
    },
  ),
)
```

## Headless Mode

Set `returnUI: false` when your app should own the visual interface while MediaSFU owns connection setup, room state, media state, and helper methods.

```dart
import 'package:flutter/material.dart';
import 'package:mediasfu_sdk/mediasfu_sdk.dart';

class HeadlessMeeting extends StatefulWidget {
  const HeadlessMeeting({super.key});

  @override
  State<HeadlessMeeting> createState() => _HeadlessMeetingState();
}

class _HeadlessMeetingState extends State<HeadlessMeeting> {
  final room = MediasfuHeadlessController();
  late final Widget engine;

  @override
  void initState() {
    super.initState();
    engine = ModernMediasfuGeneric(
      options: ModernMediasfuGenericOptions(
        credentials: Credentials(
          apiUserName: 'your-api-username',
          apiKey: 'your-64-character-api-key',
        ),
        returnUI: false,
        updateSourceParameters: room.updateSourceParameters,
      ),
    );
  }

  @override
  void dispose() {
    room.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        engine,
        AnimatedBuilder(
          animation: room,
          builder: (context, _) {
            final parameters = room.parameters;
            return parameters == null
                ? const Center(child: CircularProgressIndicator())
                : MyMeetingSurface(parameters: parameters);
          },
        ),
      ],
    );
  }
}

class MyMeetingSurface extends StatelessWidget {
  final MediasfuParameters parameters;

  const MyMeetingSurface({super.key, required this.parameters});

  @override
  Widget build(BuildContext context) {
    final current = parameters.getCurrentParams();
    final readiness = getRoomReadiness(current);
    final screen = getScreenShareStream(current);
    final remote = getRemoteVideoStreams(current);
    final local = getLocalVideoStream(current);
    final primary = screen.stream ?? (remote.isNotEmpty ? remote.first.stream : local);

    return Column(
      children: [
        Text(readiness.ready ? 'Room ready' : readiness.reason),
        Text('Participants: ${listParticipantMediaStates(current).length}'),
        Expanded(
          child: primary == null
              ? const Center(child: Text('Waiting for media…'))
              : CardVideoDisplay(
                  options: CardVideoDisplayOptions(
                    remoteProducerId: screen.active ? current.screenId : 'primary',
                    eventType: current.eventType,
                    videoStream: primary,
                    forceFullDisplay: !screen.active,
                    doMirror: !screen.active && remote.isEmpty,
                  ),
                ),
        ),
        ElevatedButton(
          onPressed: readiness.ready
              ? () async {
                  final result = await runMediaControl(
                    current,
                    () => clickAudio(ClickAudioOptions(parameters: current)),
                  );
                  if (!result.ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(result.error)),
                    );
                  }
                }
              : null,
          child: Text(current.audioAlreadyOn ? 'Mute' : 'Unmute'),
        ),
        // Audio is independent from the visible video page. Mount every item.
        ...getAudioGridComponents(current),
      ],
    );
  }
}
```

Create the room engine and controller once, keep the engine mounted for the
call, and rebuild only the app-owned surface. Do not call `setState` around a
new `ModernMediasfuGeneric` for every parameter publication.

For headless mode you usually provide one of these pre-join payloads:

```dart
ModernMediasfuGeneric(
  options: ModernMediasfuGenericOptions(
    returnUI: false,
    credentials: credentials,
    noUIPreJoinOptionsCreate: CreateMediaSFURoomOptions(
      action: 'create',
      duration: 60,
      capacity: 25,
      userName: 'Host User',
      eventType: EventType.conference,
    ),
    updateSourceParameters: (parameters) {
      // Store parameters in app state.
    },
  ),
)
```

or:

```dart
ModernMediasfuGeneric(
  options: ModernMediasfuGenericOptions(
    returnUI: false,
    credentials: credentials,
    noUIPreJoinOptionsJoin: JoinMediaSFURoomOptions(
      action: 'join',
      meetingID: 'room-id',
      userName: 'Guest User',
    ),
    updateSourceParameters: (parameters) {
      // Store parameters in app state.
    },
  ),
)
```

For larger app-owned surfaces, use `MediasfuHeadlessController` as the
`updateSourceParameters` callback and rebuild with `AnimatedBuilder`. It accepts
every publication and exposes `readiness`, `remoteVideos`, `remoteAudios`,
`localVideo`, `localAudio`, `screenShare`, and participant state. The remaining
headless helpers cover permissions, moderation, recording, polls, breakout
rooms, whiteboards, session state, viewer sessions, safe media-production
capabilities, chat, and leave/end actions.

Need the complete standard modern interface after mounting the engine
headlessly? Render `ModernMediasfuGenericHead` with the latest published
parameters. It delegates to that same engine's widget tree, so it preserves the
normal controls, sidebars, modal visibility, and media lifecycle without a
second connection or a second copy of room state. See the
[Flutter headless guide](./HEADLESS_GUIDE.md#restore-the-complete-modern-ui-from-a-headless-engine)
for the complete pattern.

Headless rules that prevent the most common broken-call states:

- keep the room component mounted for the complete call;
- accept every parameter publication and call `getCurrentParams()` for pure
  reads—do not retain an older bag or use `getUpdatedAllParams()` in a build,
  timer, or listener;
- select screen share first, then remote camera, then local camera; render
  screens unmirrored with contain sizing;
- mount every value returned by `getAudioGridComponents`, independent of the
  visible video page;
- wait for `getRoomReadiness(parameters).ready` before enabling controls;
- display every `HeadlessActionResult.error`, gate host actions with the
  permission helpers, await leave/end, and dispose app-created tracks.

See [HEADLESS_GUIDE.md](./HEADLESS_GUIDE.md) and the [cross-SDK headless guide](https://mediasfu.com/docs/usage/headless/) for the complete state, action, moderation, session, and verification walkthrough.

## Create And Join Rooms Programmatically

To request optional server-side audio denoising for a new room, set `backendAudioDenoise: {'enabled': true}` on `CreateMediaSFURoomOptions`; pass `{'enabled': false}` to opt out, or omit it to use the account preset. `arnndn` is the only supported profile. The backend checks availability and entitlement; Flutter forwards the policy unchanged.

You can call the room helpers directly when your app has its own lobby, schedule screen, or invite flow.

```dart
final createResult = await createRoomOnMediaSFU(
  CreateMediaSFUOptions(
    apiUserName: 'your-api-username',
    apiKey: 'your-64-character-api-key',
    payload: CreateMediaSFURoomOptions(
      action: 'create',
      duration: 60,
      capacity: 25,
      userName: 'Host User',
      eventType: EventType.conference,
      supportTranslation: true,
    ),
  ),
);

if (createResult.success) {
  final room = createResult.data as CreateJoinRoomResponse;
  debugPrint('Created ${room.roomName}: ${room.link}');
} else {
  final error = createResult.data as CreateJoinRoomError;
  debugPrint('Room creation failed: ${error.error}');
}
```

Join an existing room:

```dart
final joinResult = await joinRoomOnMediaSFU(
  JoinMediaSFUOptions(
    apiUserName: 'your-api-username',
    apiKey: 'your-64-character-api-key',
    payload: JoinMediaSFURoomOptions(
      action: 'join',
      meetingID: 'room-id',
      userName: 'Guest User',
    ),
  ),
);

if (joinResult.success) {
  final room = joinResult.data as CreateJoinRoomResponse;
  debugPrint('Joined ${room.roomName}');
}
```

### Sign-language assistant (MediaSFU Cloud)

Ask for MediaSFU's sign-language assistant when you create a room. It turns the listed signers' signing into captions
(and into speech with `voice: true`), and its avatar can sign what is spoken. It is paid per started minute from the
account's sign credit, so create these rooms from your server or a trusted backend with the account API key.

```dart
final created = await createRoomOnMediaSFU(
  CreateMediaSFUOptions(
    apiUserName: 'your-api-username',
    apiKey: 'your-64-character-api-key',
    payload: CreateMediaSFURoomOptions(
      action: 'create',
      duration: 60,
      capacity: 10,
      userName: 'host01',
      // const SignAssistOptions() alone reads the host's signing with the avatar on.
      signAssist: const SignAssistOptions(signers: ['host01'], avatar: true, required: false),
    ),
  ),
);

final data = created.data;
if (data is CreateJoinRoomError) {
  debugPrint('${data.code}: ${data.error}'); // for example SIGN_CREDITS_REQUIRED (HTTP 402)
} else if (data is CreateJoinRoomResponse) {
  debugPrint('Assistant: ${data.signAssist?.state}'); // joining or joined; refused (with a reason) when required is false
}

// Later: state, minutes and charge so far, and a caption stream for your own player; or stop it early.
final options = SignAssistOnMediaSFUOptions(roomName: 'your-room-name', apiUserName: 'your-api-username', apiKey: 'your-64-character-api-key');
final status = await getSignAssistOnMediaSFU(options);
await stopSignAssistOnMediaSFU(options);
```

- `signers`: up to 4 participant names (2-10 letters or digits) whose signing is read. Default: the creating `userName`.
  An empty list with the avatar on is avatar-only.
- `required` (default `true`) refuses the whole create when the assistant cannot come (`SIGN_CREDITS_REQUIRED`,
  `SIGN_ASSIST_NOT_ENABLED`, `SIGN_ASSIST_UNAVAILABLE`, ...). With `false` the room opens without it.
- A refused create or join now also carries the server's `code` and the HTTP `status` on `CreateJoinRoomError`.

#### Send fields this SDK does not type yet, and read the whole reply

When MediaSFU adds a room field, you can use it the day it ships, with no SDK update: put it in `extra`, and read new
reply fields from `raw`. The server still checks every field, so `extra` is no way around a rule.

```dart
final created = await createRoomOnMediaSFU(
  CreateMediaSFUOptions(
    apiUserName: 'your-api-username',
    apiKey: 'your-64-character-api-key',
    payload: CreateMediaSFURoomOptions(
      action: 'create',
      duration: 60,
      capacity: 10,
      userName: 'host01',
      signAssist: const SignAssistOptions(signers: ['host01'], avatar: true),
      extra: {'someNewField': true}, // sent as is beside the typed fields
    ),
  ),
);

if (!created.success) {
  final error = created.data as CreateJoinRoomError;
  debugPrint('${error.code} ${error.status} ${created.raw}'); // code, HTTP status, the whole reply
} else {
  debugPrint('${created.raw?['someNewReplyField']}'); // any reply field, typed or not
}

final joined = await joinRoomOnMediaSFU(
  JoinMediaSFUOptions(
    apiUserName: 'your-api-username',
    apiKey: 'your-64-character-api-key',
    payload: JoinMediaSFURoomOptions(
      action: 'join',
      meetingID: 'your-room-name',
      userName: 'guest1',
      extra: {'someNewField': 1},
    ),
  ),
);
debugPrint('${joined.raw}'); // also on a refusal
```

- `extra` on `CreateMediaSFURoomOptions`, `JoinMediaSFURoomOptions` and `SignAssistOnMediaSFUOptions` (sent as the
  body of a stop): each field is sent unless a typed field already sets it. `action`, `userName`, `meetingID` and the
  credentials can never be set from `extra`. `fromMap` keeps fields it does not know in `extra`, so none are dropped.
- `raw` on `CreateJoinRoomResult` and `SignAssistOnMediaSFUResult`: the server's JSON reply as received, on success and
  on refusal. Null when the request never reached MediaSFU or the reply was not JSON.
- Prices and quality are not SDK options, in `extra` or anywhere else: MediaSFU sets them on the server.

## Self-Hosted MediaSFU Open

**MediaSFU Open is a media server that you deploy and operate yourself.** Start
and verify that server first, then set `localLink` to its URL. The Flutter prop
does not download or start MediaSFU Open; `localhost` reaches the device itself
and only works when the app and server truly share that host.

```dart
MediasfuGeneric(
  options: MediasfuGenericOptions(
    localLink: 'https://media.example.com',
    connectMediaSFU: true,
    credentials: Credentials(
      apiUserName: 'proxy-or-local-user',
      apiKey: 'your-64-character-api-key',
    ),
  ),
)
```

Modern self-hosted example with local socket handshake fields:

```dart
ModernMediasfuGeneric(
  options: ModernMediasfuGenericOptions(
    localLink: 'https://media.example.com',
    connectMediaSFU: true,
    credentials: credentials,
    localAppKey: 'your-app-key',
    localApiUserName: 'local-api-user',
    localApiKey: 'local-api-key',
    localSubUserName: 'team-member',
    useFixedLink: true,
    initialMeetingId: 'room-id',
  ),
)
```

When `localLink` is set to a non-MediaSFU domain, `createRoomOnMediaSFU` uses `${localLink}/createRoom` and `joinRoomOnMediaSFU` uses `${localLink}/joinRoom`.

## Platform Setup

Most media failures are caused by missing host-app permissions. Configure each target platform before testing production flows.

| Platform | Required setup |
| --- | --- |
| Android | Camera, microphone, internet permissions; min SDK and ProGuard rules as needed |
| iOS | `NSCameraUsageDescription`, `NSMicrophoneUsageDescription`, local network permissions if applicable |
| macOS | Camera, microphone, and network entitlements |
| Web | HTTPS in production, browser media permissions, CORS for self-hosted servers |
| Windows | Flutter desktop setup and camera/microphone device permissions |
| Linux | Flutter desktop setup plus system media dependencies |

See [PLATFORM_SETUP.md](./PLATFORM_SETUP.md) for copy-ready native configuration snippets.

## Common Options

These options appear across the prebuilt room widgets.

| Option | Type | Purpose |
| --- | --- | --- |
| `credentials` | `Credentials?` | MediaSFU Cloud or backend auth values |
| `localLink` | `String?` | Self-hosted/proxy server base URL |
| `connectMediaSFU` | `bool?` | Whether the SDK should connect to MediaSFU services |
| `returnUI` | `bool?` | `true` renders the prebuilt UI; `false` runs headless |
| `updateSourceParameters` | `Function(MediasfuParameters?)?` | Receives the runtime helper/state bundle |
| `noUIPreJoinOptionsCreate` | `CreateMediaSFURoomOptions?` | Create-room payload for headless mode |
| `noUIPreJoinOptionsJoin` | `JoinMediaSFURoomOptions?` | Join-room payload for headless mode |
| `createMediaSFURoom` | `CreateRoomOnMediaSFUType?` | Replace the create-room helper |
| `joinMediaSFURoom` | `JoinRoomOnMediaSFUType?` | Replace the join-room helper |
| `useLocalUIMode` | `bool?` | Run the UI without live room connections |
| `simulcastOff` | `bool` | Disable camera simulcast in larger rooms; defaults to `false` |
| `roomCapacity` | `int?` | Configured capacity hint for servers without capacity in the join response |
| `seedData` / `useSeed` | `SeedData?` / `bool?` | Seed demo participant and room data |
| `customVideoCard` | `VideoCardType?` | Replace video cards |
| `customAudioCard` | `AudioCardType?` | Replace audio cards |
| `customMiniCard` | `MiniCardType?` | Replace mini participant cards |
| `customComponent` | `CustomComponentType?` | Replace the whole room workspace |
| `containerStyle` | `ContainerStyleOptions?` | Style the room container |
| `containerWidthFraction` / `containerHeightFraction` | `double` | Size `ModernMediasfuGeneric` relative to an embedded parent; each defaults to `1` |
| `uiOverrides` | `MediasfuUICustomOverrides?` | Wrap or replace specific SDK widgets/functions |

Modern-only extras include `useFixedLink`, `localAppKey`, `localApiUserName`, `localApiKey`, `localSubUserName`, `initialMeetingId`, `canUsePersonalTranslation`, `personalTranslationUsername`, `userVoiceClones`, `onBack`, and `optimizeVideoRecord`.

### Camera bandwidth policy

Chat rooms and rooms configured for exactly two people use one full-resolution
camera encoding. Larger rooms retain simulcast unless `simulcastOff: true` is
provided on `MediasfuGenericOptions` or `ModernMediasfuGenericOptions` (including
modern headless sessions). Setting it to `false` does not override the two-person
or chat policy. Recording support does not increase camera encoder bitrates;
resolution-dependent bitrate budgets still apply. Audio and screen sharing are
unchanged.

The SDK prefers configured capacity returned by the media server. For older or
self-hosted servers without that field, pass `roomCapacity: 2` for a two-person
conference. Headless create sessions also use the create payload's capacity as a
hint. Never substitute the current participant count or the layout page limit.
These options apply when camera producer settings are initialized for a session;
they are not a live toggle for an already-running producer.

Embed a room without letting it claim the complete viewport:

```dart
SizedBox(
  width: 720,
  height: 540,
  child: ModernMediasfuGeneric(
    options: ModernMediasfuGenericOptions(
      credentials: credentials,
      containerWidthFraction: 0.75,
      containerHeightFraction: 0.75,
    ),
  ),
)
```

When either fraction is below `1`, internal layout calculations use the
embedded room dimensions instead of assuming a full-screen route.

## Customization

You can host SDK dialogs inside a custom headless layout while the room owns
their visibility and lifecycle. See [reusing SDK dialogs](HEADLESS_GUIDE.md#reuse-sdk-dialogs-in-your-own-layout)
for current-parameter handling, recording callbacks, and background lifecycle.

### Replace common media cards

```dart
MediasfuGeneric(
  options: MediasfuGenericOptions(
    credentials: credentials,
    customVideoCard: ({
      required participant,
      required stream,
      required width,
      required height,
      imageSize,
      doMirror,
      showControls,
      showInfo,
      name,
      backgroundColor,
      onVideoPress,
      parameters,
    }) {
      return SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.black,
            border: Border.all(color: Colors.blueAccent, width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              name ?? participant.name,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      );
    },
  ),
)
```

The exact builder signatures are exported by the package types. Use your editor autocomplete from `package:mediasfu_sdk/mediasfu_sdk.dart` for the required parameters.

### Wrap one SDK component with `MediasfuUICustomOverrides`

```dart
final overrides = MediasfuUICustomOverrides(
  participantsModal: ComponentOverride<ParticipantsModalOptions>(
    render: (context, options, defaultBuilder) {
      return Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        ),
        child: defaultBuilder(context, options),
      );
    },
  ),
);

MediasfuGeneric(
  options: MediasfuGenericOptions(
    credentials: credentials,
    uiOverrides: overrides,
  ),
)
```

Frequently overridden slots include `mainContainer`, `mainGrid`, `controlButtons`, `participantsModal`, `messagesModal`, `recordingModal`, `pollModal`, `breakoutRoomsModal`, `configureWhiteboardModal`, `backgroundModal`, `preJoinPage`, and `welcomePage`.

### Replace the full workspace

```dart
MediasfuGeneric(
  options: MediasfuGenericOptions(
    credentials: credentials,
    customComponent: ({required parameters}) {
      return MyFullMeetingWorkspace(parameters: parameters);
    },
  ),
)
```

Use this when you want MediaSFU to provide the runtime state and methods while your app owns the complete room UI.

### Custom icons and Font Awesome v11

The package uses `font_awesome_flutter` v11. When rendering Font Awesome icons directly, use `FaIcon`:

```dart
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

const FaIcon(FontAwesomeIcons.xmark)
```

For SDK share button options, both Flutter `IconData` values and Font Awesome `FaIconData` values are supported:

```dart
ShareButtonOptions(
  icon: FontAwesomeIcons.whatsapp,
  action: () {},
)
```

## Feature Map

| Feature area | SDK surface |
| --- | --- |
| Audio/video rooms | `MediasfuGeneric`, `MediasfuConference`, `MediasfuParameters`, media card builders |
| Webinars and panelists | `MediasfuWebinar`, panelist methods, modern panelist modal |
| Broadcasts | `MediasfuBroadcast` |
| Chat rooms | `MediasfuChat`, messages modal, message methods |
| Screen sharing | screen-share methods, screen producer helpers, screenboard components |
| Screen-share audio | automatic on web (Chromium desktop): asks "Share audio too?", plays for every listener with a "*name* · Screen audio" card; configure with `MediasfuScreenAudio.mode` (`ask`, `always`, `never`), `MediasfuScreenAudio.prompt`, `MediasfuScreenAudio.toggle` |
| Connection errors | `connectSocket` throws `MediaSocketConnectException` with `phase`, `elapsedMs`, `online`, the server's rejection `reason`/`stage`, `retryable` and a ready-to-show `userMessage` |
| Recording | recording modal and recording methods |
| Polls | poll modal and poll methods |
| Breakout rooms | breakout room modal and launch methods |
| Whiteboard | whiteboard, screenboard, configure whiteboard modal, capture helpers |
| Virtual backgrounds | background modal, processor service, platform-specific ML dependency |
| Waiting rooms | waiting modal and waiting methods |
| Co-hosts | co-host modal and co-host methods |
| Permissions | permission methods and modern permissions modal |
| Translation | modern translation settings, translation room config, personal translation options |
| SIP / telephony-ready rooms | `CreateMediaSFURoomOptions.supportSIP`, `directionSIP`, `preferPCMA` |
| AI notes and agents | configure from the MediaSFU dashboard/docs, then use room/runtime features in the SDK |

## Rejoining after a restart, and a second device

Reopening the app, or a brief network drop, rejoins as the same participant: same name, same role, and the host stays
host. The SDK remembers the room credential for each room and name (shared preferences) and proves it when the user joins
again. If the same person joins from another device or tab, the newest connection takes over and the older one shows
"You joined from another tab or device." with **Use this one**, which reconnects deliberately.

If your backend registers participants itself (`POST /v1/rooms` with `action: "join"`), keep the `secret` returned for
each room and user, and send it back as `rejoinSecret` when that user joins again. A refusal with
`code: "name-in-use-live"` means the person is still connected elsewhere and no matching credential was sent.

## Host Leave And Rejoin

The host exit modal now offers **Leave room** and **End for everyone**. Programmatic callers can keep the room active with `ConfirmExitOptions(..., endRoomOnHostExit: false)` or `leaveRoom(parameters, endRoomOnHostExit: false)`. The default remains `true`.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Pre-join shows credential errors | `apiUserName` must not be a placeholder and `apiKey` must be a valid 64-character key |
| "The room did not accept these credentials…" | The media server refused the room credentials (`invalid-credentials`). A second join with the same name issues a new secret, so join again through your backend. The SDK does not retry this automatically |
| "…has no meeting minutes left" | The room's account has no meeting minutes available; top up in the MediaSFU dashboard |
| "Could not reach the media server…" / "You appear to be offline…" | The connection never opened: check the network, DNS, firewall or proxy. `MediaSocketConnectException.phase` and `online` tell these apart from a refusal |
| Screen share has no sound | Display audio is captured on web in Chromium desktop browsers only; native apps and Firefox/Safari share video only. Choose **Screen + audio** and keep the browser's "Share audio" box ticked |
| Camera or microphone does not open | Native platform permissions, HTTPS on web, and OS privacy settings |
| Web works locally but not in production | HTTPS, browser permission prompts, CORS for self-hosted APIs, and TURN/STUN reachability |
| Self-hosted create/join fails | Verify `localLink`, `/createRoom`, `/joinRoom`, TLS, CORS, and backend auth headers |
| Headless mode renders no UI | This is expected with `returnUI: false`; render your own widgets from `MediasfuParameters` |
| Excessive memory use or an Android debug crash | Keep one engine mounted per call, use compatible dependencies, and verify native permissions. Compare with profile mode as a diagnostic, not proof of the cause. See [headless debugging guidance](./HEADLESS_GUIDE.md#5-efficient-lifecycle-and-debugging); redact private data before sharing logs. |
| Demo mode connects unexpectedly | Use `useLocalUIMode: true` with seed data and avoid live credentials for visual-only demos |
| Font Awesome compile error with `Icon(FontAwesomeIcons.xmark)` | Use `FaIcon(FontAwesomeIcons.xmark)` with `font_awesome_flutter` v11 |
| Analyzer reports only info-level lints | The package may still build; clean those lints separately if your CI treats infos as fatal |

## For AI Coding Assistants

Use these facts when generating code with `mediasfu_sdk`:

- Package `mediasfu_sdk`; import `package:mediasfu_sdk/mediasfu_sdk.dart`.
- New apps: `ModernMediasfuGeneric(options: ModernMediasfuGenericOptions(credentials: Credentials(apiUserName: ..., apiKey: ...)))` renders the pre-join page and the full room.
- A backend is always required: MediaSFU Cloud credentials, or `localLink` for MediaSFU Open. There is no offline mode except `useLocalUIMode` with seed data for UI work.
- Production apps must not ship a reusable API key: inject `createMediaSFURoom` and `joinMediaSFURoom` that call your backend (see [Backend Model](#backend-model)).
- Custom UI: `returnUI: false` plus `updateSourceParameters`; read state and call helpers from `MediasfuParameters`.
- Room member names (`userName`) are 2–10 letters or digits, starting with a letter. Send a readable `displayName` (up to 80 characters) when your backend creates or joins rooms; the SDK shows it in labels.
- Exact classes and signatures: [API reference](https://www.mediasfu.com/docs/api/flutter/). Platform-wide summary for LLM tools: [mediasfu.com/llms.txt](https://www.mediasfu.com/llms.txt).

## Resources And Support

Use the shortest path for the question you have:

| Need | Link |
| --- | --- |
| Flutter setup and concepts | [Flutter SDK guide](https://www.mediasfu.com/docs/sdks/flutter/) |
| Copy-and-run first integration | [Quick start guide](https://www.mediasfu.com/docs/usage/quickstart/) |
| Fully custom Flutter UI | [Headless guide](https://www.mediasfu.com/docs/usage/headless/) |
| Exact classes and signatures | [Generated Flutter API reference](https://www.mediasfu.com/docs/api/flutter/) |
| What changed in each release | [Changelog](CHANGELOG.md) |
| Browse all developer material | [MediaSFU docs portal](https://www.mediasfu.com/docs/) |
| Developer console and API configuration | [Developer console guide](https://www.mediasfu.com/documentation/) |
| Create and manage MediaSFU API credentials | [MediaSFU API Keys](https://www.mediasfu.com/api-keys) |
| Dashboard user guide | [mediasfu.com/user-guide](https://www.mediasfu.com/user-guide) |
| Test before integrating | [MediaSFU sandbox](https://www.mediasfu.com/sandbox) |
| Prototype embeddable experiences | [Widget Studio](https://www.mediasfu.com/widget-studio) |
| Self-host the media backend | [MediaSFU Open](https://github.com/MediaSFU/MediaSFUOpen) |
| AI agents | [mediasfu.com/agents](https://www.mediasfu.com/agents) |
| AI notes | [mediasfu.com/ai-notes-guide](https://www.mediasfu.com/ai-notes-guide) |
| Translation | [mediasfu.com/translation](https://www.mediasfu.com/translation) |
| SIP / telephony | [mediasfu.com/telephony](https://www.mediasfu.com/telephony) |
| Community support | [mediasfu.com/forums](https://www.mediasfu.com/forums) |
| Contact | [mediasfu.com/contact](https://www.mediasfu.com/contact) |
| GitHub organization | [github.com/MediaSFU](https://github.com/MediaSFU) |

Complete products and staged examples:

- [Familiar Calls](https://github.com/MediaSFU/mediasfu-familiar-calls) — chat-style audio and video calling with incoming-call accept/decline; includes a Flutter app and one shared backend.
- [Live Auction](https://github.com/MediaSFU/mediasfu-live-auction) — host and bidder views, timed lots, and live media; includes a Flutter app.
- [Watch Together](https://github.com/MediaSFU/mediasfu-watch-together) — a watch party with a realtime conversation floor and HLS audience; includes a Flutter app.
- [MediaSFU QuickStart Apps](https://github.com/MediaSFU/MediaSFU-QuickStart-Apps) — Cloud, MediaSFU Open, backend-proxy, custom-prejoin, and custom-UI starters.
- [SpacesTek Initial](https://github.com/MediaSFU/SpacesTekInitial) → [Final](https://github.com/MediaSFU/SpacesTekFinal) → [Advanced](https://github.com/MediaSFU/SpacesTekAdvanced) — a progressive app-owned collaboration product.
- [MediaSFU Agents](https://github.com/MediaSFU/Agents) — multimodal voice/vision agent clients.
- [MediaSFU VOIP](https://github.com/MediaSFU/VOIP) — telephony, dialer, and human/agent handoff clients.

For faster help, include the `mediasfu_sdk` version, Flutter target, chosen room widget, backend mode (MediaSFU Cloud or `localLink`), exact error text, and a minimal reproducible snippet. Those details also give coding assistants the context needed to suggest the correct MediaSFU APIs.

## Related SDKs

| Platform/framework | Package or docs |
| --- | --- |
| Flutter | [pub.dev/packages/mediasfu_sdk](https://pub.dev/packages/mediasfu_sdk) |
| React | [mediasfu.com/reactjs](https://www.mediasfu.com/reactjs) |
| Angular | [mediasfu.com/angular](https://www.mediasfu.com/angular) |
| Vue | [mediasfu.com/vue](https://www.mediasfu.com/vue) |
| React Native CLI | [mediasfu.com/reactnative](https://www.mediasfu.com/reactnative) |
| React Native Expo | [mediasfu.com/reactnativeexpo](https://www.mediasfu.com/reactnativeexpo) |
| JavaScript | [mediasfu.com/javascript](https://www.mediasfu.com/javascript) |

## License

MIT. See [LICENSE](./LICENSE).
