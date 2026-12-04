### 2.7.0

* **Sign-language assistant on new rooms.** `CreateMediaSFURoomOptions.signAssist` takes `SignAssistOptions` (`signers`, `avatar`, `voice`, `required`; `const SignAssistOptions()` alone reads the host's signing). Before, `toMap()` dropped the field. The create answer's `CreateJoinRoomResponse.signAssist` says whether the assistant is joining, with its per-minute rate, or why it could not come. It runs on MediaSFU Cloud rooms created with the account's API key and is paid from the account's sign credit.
* **Read or stop the assistant.** `getSignAssistOnMediaSFU` returns its state, minutes and charge so far, and a caption stream for your own player; `stopSignAssistOnMediaSFU` stops it early, and billing stops with it.
* **Refused creates and joins keep the server's reason.** `CreateJoinRoomError` now has `code` (for example `SIGN_CREDITS_REQUIRED` or `region-unavailable`) and `status`. A refusal body without an `error` field now falls back to the HTTP message instead of failing to parse.
* **Send new server fields and read the whole reply.** `CreateMediaSFURoomOptions` and `JoinMediaSFURoomOptions` take `extra`: fields sent as they are beside the typed ones, so a field MediaSFU adds later works without an SDK update. A typed field that is set wins, and `extra` can never set `action`, `userName`, `meetingID` or the credentials; `fromMap` keeps unknown fields in `extra`. `CreateJoinRoomResult` and `SignAssistOnMediaSFUResult` now have `raw`, the server's whole JSON reply, on success and on refusal. `CreateMediaSFUOptions` and `JoinMediaSFUOptions` are now exported from the package, so `createRoomOnMediaSFU` and `joinRoomOnMediaSFU` need no deep import.
* **A warning before an empty call ends.** When people are in a room but nobody has shared audio or video for 15 minutes, everyone now sees "This room ends in 5:00 unless someone shares audio or video." (chat rooms included) before the server ends it. Turning on a microphone, camera or screen share keeps the room open.

### 2.6.0

* **Breakout room timers.** Hosts can give breakout rooms a length when starting them (classic and modern breakout modals: a timer choice before the start; while rooms run, the time left and **+5 min**). The server owns the deadline and ends the rooms itself. Participants see the time left on their own room's page button, "Returning to the main room in 60 seconds" one minute before the end, and "Breakout rooms have ended: time is up" when the timer ends them. The client clock is corrected with the server's clock. The modern breakout modal's timer row is readable in dark mode.
* **Participants open their own breakout room.** When rooms start, or a participant is moved while they run, their view goes to their room's page instead of staying on the main room. When rooms end, it returns to the first page. A reconnecting host gets their current room back.
* **The display type survives breakouts.** The first-start check was inverted, so every later "started" update overwrote the kept display type with `all`; it is now kept when rooms start and restored when they end.
* **Room plans are checked with the server's reasons**, for example "ann is in both Room 1 and Room 2". Hosts send each room's index instead of -1 for rooms not yet set, and an edit of running rooms may leave a room empty.
* **Modern UI: modal focus and motion.** A shared motion layer (`MediasfuMotion`: duration and easing tokens, focus ring, surface entrance and edge light, toast timer). Modern modals move focus in when they open, close on Esc and return focus; buttons show focus rings, press feedback and a loading state that keeps their width; toasts get a countdown bar. Motion is reduced when the platform asks for reduced motion.
* **Camera back on after a screen share.** Requires `mediasfu_mediasoup_client` 0.1.7, which keeps the header extensions when the first m-section is disabled. Before, once the first producer on a transport (often the camera) was closed, later offers on that transport failed, so the camera could not be turned back on. 0.1.7 also accepts `h264_profile_level_id` 0.2.0, which fixes `flutter pub get` for apps whose dev dependencies conflict with 0.2.1.

### 2.5.2

* **Calls connect on networks that block media ports.** When the media server offers a TURN relay, a transport that is still not connected a few seconds after ICE starts restarts ICE once through the relay, so participants behind corporate firewalls, hotel Wi-Fi or VPNs can join. Servers that offer the relay up front have it applied when the transport is created. The relay and its timing are chosen by the server; nothing changes for apps or servers without a relay.
* **Clear message instead of a silent call.** If a call still cannot connect through the network, participants see one message asking them to try another network or turn off their VPN, then rejoin.
* **Dropped connections recover again.** When a send or receive transport disconnects or fails, the SDK now restarts ICE as intended, and closes and resets the transport if the restart does not succeed. The state check never matched the mediasoup client's event payload, so this recovery did not run before.

### 2.5.1

* Fixed headless rooms (`returnUI: false`) not joining.

### 2.5.0

* **Leaner camera bitrates.** Rooms now use camera bitrates sized for webcam content at each tier's frame rate (HD 2.25×, FHD 3× the SD ladder instead of 4× and 8×). This lowers bandwidth and holds up better on weak links.
* **Smarter language pickers.** The translation settings modal groups listener languages by measured quality (natural voice, captions with a basic voice, captions only) and marks speaker languages as supported, beta or not offered. Ratings follow the room's preset, or a custom `{ stt, llm, tts }` stack passed as `languageCapabilityStack`. The ratings and helpers are in `translation_language_capabilities.dart`.

### 2.4.4

* Avoid redundant ICE restart requests when connectivity returns during retry backoff.
* Allow an explicit microphone retry to capture again after its paused producer or send transport has closed. Existing mute, permission and host restrictions are preserved.

### 2.4.3

* **Readable names on camera-off tiles.** Grid tiles for members with no camera or microphone (mini cards) now show the member's `displayName`, like video and audio cards already do, falling back to the member name. A room creator who set a display name no longer appears to others as their user name.

Voice catalogue parity:

- Room-aware, provider-authoritative voice discovery with bounded timeout and safe empty/error results.
- Fish/Sarvam/xAI provider types, neutral catalogue voices and version/model/status metadata.
- Picker stale-context protection, exact selected-ID/provider submission and scrollable full returned lists.
- Offline socket/parser and rendered-picker regression coverage. Publication/device acceptance tracked separately.

### 2.4.2

* **Unmute in audio-only rooms.** The microphone could not be turned on in rooms created with `mediaType: "audio"` (it showed a camera message). Audio-only rooms now only block cameras.
* **Readable names.** Video and audio cards, participant lists and the join notice show a member's `displayName` when the room has one, falling back to the member name. New `Participant.displayName` and `Participant.label` getters.
* **Waiting rooms for API rooms.** When a room uses a waiting room, a guest joining through the SDK now waits until the host lets them in and then joins by itself; a declined guest or an ended room gets a clear message. No integrator work; progress is published for custom screens (`addWaitingRoomListener`, `cancelWaitingRoom()`).
* New room-create options: `region` (`asia`, `europe`, `us`, `general`), `regionStrict` (refuse instead of placing the room in another region) and `waitRoom`. Servers that do not support them ignore them.
* **Modern room with a side panel open.** On desktop the video area now fills the space beside an open panel (participants, chat and others); it was shrunk twice and left an empty gap. In the participants panel, narrow rows show mute, message and remove in one menu so names stay readable.

### 2.4.1

* **One send transport per connection.** Concurrent callers reuse the transport being created, and simultaneous produces of the same kind share one producer. Fixes devices that sent silence after a quick rejoin or device switch.
* **No connect loop after a permanent refusal.** A refusal for invalid credentials, an invalid request or no meeting minutes is remembered for the same link and credentials (10 minutes; 60 seconds for meeting minutes), so calling `connectSocket` again returns the same `MediaSocketConnectException` at once instead of opening another connection. A success forgets it; `clearRefusedMediaCredentials()` forgets everything.

### 2.4.0

* **Screen-share audio (web).** In Chromium desktop browsers a screen share can carry the tab or screen audio: a "Share audio too?" dialog offers **Screen + audio** or **Screen only**, the audio is published as its own track that pauses and stops with the share, and the sharer is never shown as speaking because of it. Every platform plays it, with a "*name* · Screen audio" card listeners can mute. Configure with `MediasfuScreenAudio.mode`, `MediasfuScreenAudio.enabled` and `MediasfuScreenAudio.prompt`; the sharer can mute it with `MediasfuScreenAudio.toggle`. Native apps and media servers without support keep video-only sharing.
* **Consumer backup preference.** When a busy consuming node has a connected backup, new streams are taken from the backup when it announces them within 1.5 seconds; otherwise from the busy node as before.
* **Clear connection errors.** `connectSocket` throws `MediaSocketConnectException` with the failure `phase`, `elapsedMs`, the web `online` state, the server's rejection `reason` and `stage`, `retryable` and a ready-to-show `userMessage`. Join pages show that message, refused credentials are not retried in a loop, and network failures no longer count toward the join attempt limit.
* **Rejoin after a reload, one connection per participant.** The SDK remembers the room credential for a room and name and proves it when registering again, and reuses it if the server still refuses the name. When another tab or device takes over, a dialog says "You joined from another tab or device." and offers **Use this one** (reconnects deliberately); the SDK never rejoins on its own. New exports: `sessionReplaced`, `wasSessionReplaced`, `rememberRejoinCredential`, `readRejoinCredential`, `forgetRejoinCredential`. Needs media servers with participant-rejoin support; older servers behave as before.
* **One send transport per connection.** Turning the microphone and camera on together (or a rejoin during a toggle) could create two producer transports on one socket, leaving that device's microphone silent. Transport creation now runs once per socket; later requests wait for it and produce on the same transport, and a second produce of the same source while one is in flight is skipped.
* **Refused connections are not retried.** A permanent refusal from the media server (invalid credentials, invalid request, no meeting minutes) is remembered for those credentials, so calling `connectSocket` again fails at once instead of opening another connection (10 minutes; 60 s for meeting minutes). A reconnect refused for good after joining closes the socket. `clearRefusedMediaCredentials()` resets it.

### 2.3.8

* Use one full-resolution camera encoding in chat rooms and rooms with configured capacity two; preserve simulcast in larger rooms by default.
* Add `simulcastOff` to classic and modern generic options for an explicit camera simulcast opt-out, plus a `roomCapacity` hint for older servers.
* Read optional configured capacity from room-join responses. Server capacity takes precedence over caller hints.
* Preserve single-encoding bitrate and frame-rate options in both local and remote camera send transports.
* Keep recording-enabled and non-recording camera bitrate budgets identical; add regression coverage for quality scaling, source-preset isolation, and successive room updates.

### 2.3.7

* Fix remote audio/video reception when a consume-room join returns the typed `ResponseJoinRoom` response. A successful join now retains its consume socket instead of disconnecting it during cleanup.
* Align the consume-room callback type with its actual response and clear failed endpoint registrations so retries remain possible.
* Build room video encodings from fresh presets so repeated resolution updates cannot compound bitrate multipliers across calls or rooms.

### 2.3.6

* Expose the optional `backendAudioDenoise` room-create policy and preserve it in `MeetingRoomParams` serialization. Omitting it retains the account preset; explicit `enabled: false` remains an opt-out.
* Keep the lone side-panel video tile fully visible during screen sharing, even when cover/full-display is selected.
* Preserve the existing consume-transport, audio-processing, and reconnect improvements included in this release candidate.

### 2.3.5

* Declare the validated Linux desktop platform explicitly so pub.dev displays it alongside the existing desktop and mobile targets.
* Fix consume-socket lifecycle cleanup across room changes and reconnects.
* Dispose failed consume-room joins instead of leaving untracked sockets alive.
* Remove disconnected endpoint registrations so the same endpoint can reconnect without a hard refresh.
* Remove admission listeners after socket success or failure and retain the 12-second admission timeout.

### 2.3.4

* Reduce unnecessary startup work for headless and standard room interfaces while preserving existing parameter interfaces.
* Initialize prebuilt UI builders only when needed. Engine-only sessions using `returnUI: false` skip the standard room UI; custom interfaces and `ModernMediasfuGenericHead` remain supported.
* Update `flutter_webrtc` to `^1.6.2+hotfix.3`.
* Improve example listener cleanup and remove a duplicate classic display-settings modal.
* Complete the Android example's media permission declarations and screen-wake-lock integration. See `PLATFORM_SETUP.md` for host-app requirements.
* Report unavailable Android screen-sharing integration without proceeding into native capture.
* Expand lifecycle, Android configuration, and startup regression coverage.

### 2.3.3
* **Recording controls and layout reporting**:
  - Report the room layout to the recorder as soon as a recording starts, rather than waiting for the next participant or screen change.
  - The live recording indicator in the control bar now responds only to its Pause/Resume and Stop controls. Taps elsewhere on the indicator no longer open recording settings during a recording.
  - Enlarged the Pause/Resume and Stop touch targets and added accessible labels to both.

### 2.3.2
* **Consume socket de-duplication**:
  - Serialize concurrent consume-endpoint setup so overlapping room updates cannot create duplicate sockets.
  - Keep failed connection attempts retryable without reintroducing the race.

### 2.3.1
* **Headless rendering and release refinements**:
  - Refined embedded/headless room sizing and media-rendering contracts for custom UIs.
  - Improved virtual-background and local-media selection guidance for camera-on and camera-off flows.
  - Hardened room/session teardown and late callback handling after leave or reconnect.
  - Clarified custom-component, backend-proxy, and platform setup documentation for production apps.

### 2.3.0
* **Headless and embedded-room release**:
  - Added public headless helpers for room readiness, participant/media state, production controls, playback, moderation, and session actions.
  - Added pure current-parameter reads for render and polling paths, while retaining explicit parameter publication for state updates.
  - Added embedded-container sizing across the main container, aspect, and screen boundaries without changing full-page defaults.
  - Guarded late send-transport callbacks after teardown.
  - Added the host option to leave without ending the room, while preserving end-on-exit as the default.
  - Expanded public guidance for prebuilt UI, overrides, headless rendering, backend proxies, MediaSFU Cloud, and self-hosted MediaSFU Open.

### 2.2.9
* **Compatibility and dependency updates**:
  - Fixed static analysis on Flutter 3.44+ after `CupertinoPageTransitionsBuilder` moved to the Cupertino library.
  - Updated `mediasfu_mediasoup_client` to 0.1.4 and `flutter_webrtc` to 1.5.2.
  - Updated direct dependency baselines to their latest compatible releases.
  - Aligned the declared Dart and Flutter minimums with the supported dependency graph.

### 2.2.8
* **Minor Improvements**:
  - Minor UI enhancements and bug fixes across all components.

### 2.2.7
* **Minor Improvements**:
  - Updated `font_awesome_flutter` to version 11.0.0 for access to the latest icons and features.
  - Improved error handling and logging in permission-related socket receive methods.
  - Updated `flutter_webrtc` to version 1.4.1 for enhanced compatibility and performance.

### 2.2.6
* **Minor Bug Fixes**:
  - Resolved minor UI glitches in custom builder implementations.
  - Improved error handling and logging for custom builder functions.
  - Updated documentation with clearer examples for custom builder usage.

### 2.2.5
* **Major Bug Fixes**:
  - UI stability improvements across all components, especially in no-UI mode.
  - Resolved edge cases in custom builder implementations to prevent crashes.

### 2.2.4

* **Documentation Overhaul**:
  - New lightweight, usage-focused `README.md` following modern SDK patterns.
  - Moved comprehensive API reference to `README_DETAILED.md`.
  - Added `PLATFORM_SETUP.md` with detailed platform-specific configuration guides.

* **Modern UI Components**:
  - Documented `ModernMediasfuGeneric` with theme-aware glassmorphism design.
  - Added `MediasfuColors` design system documentation.

* **New Features Documented**:
  - **Panelists Mode**: Dedicated panel for webinar/broadcast presenters.
  - **Permissions System**: Individual and group-level media/feature permissions.
  - **Real-time Translation**: 50+ language support with speech-to-text.

* **Dependencies**:
  - Added `image_picker`, `cached_network_image`, `path_provider` for background/image handling.
  - Added `path_drawing`, `share_plus` for whiteboard functionality.
  - Platform-specific deps (`google_mlkit_selfie_segmentation`, `web`, `dart_webrtc`) documented as optional.
  - Upgraded all dependencies to latest compatible versions.

### 2.2.3

* Updated to latest mediasfu_mediasoup_client version for Chrome 140 support.

### 2.2.2

* Added custom overrides for all UI components in the SDK.
* Updated README.md with more easy-to-follow examples for overrides and complete usage.

### 2.2.1

* Updated README.md with more easy-to-follow examples for custom builders and complete custom interface usage.
* Added `getMediaDevicesList` function to `MediasfuParameters` for retrieving available media devices.
* Added `getParticipantMedia` function to `MediasfuParameters` for accessing media (video/audio) of specific participants.

### 2.2.0

* Custom builders support for VideoCard, AudioCard, and MiniCard components.
* Complete custom interface support using `CustomComponentType`.
* Return `CustomComponent` instances from the builders as well as the full display widgets.
* PCMU and PCMA audio codec support.
* Chrome 140 video production fix in progress.

### 2.1.9

* Support for the latest version of WebRTC.

### 2.1.8

* Bug fix for screen sharing not displaying in the correct video for the sharer.
* Update in order of simulcast layers for video quality.

### 2.1.7

* Support for current version of WebRTC.

### 2.1.6

* Bug fix for no-UI mode setState called after dispose.

### 2.1.5

* Bug fix for using custom join/create functions for room.

### 2.1.4

* Bug fix for event types defaulting to 'chat' for no-UI mode.

### 2.1.3

* Bug fix for 'setState' called after dispose for no-UI mode.
* Bug fix for 'MediasfuConference not supporting no-UI mode.

### 2.1.2

* Bug fix for 'MediasfuGeneric' handling of updateSourceParameters.
* Allowed null source parameters for all default views.

### 2.1.1

* README.md update and types_alt.dart file removal.

### 2.1.0

* Added support for the latest version of the MediaSFU server.
* Added no-UI option for the SDK to enable developers to use the SDK without the default UI components.

### 2.0.1

* Minor fix for initial values.

### 2.0.0

* Major refactor of the SDK to support the latest version of the MediaSFU server.
* Support provided for MediaSFU Community Edition.

### 1.0.0

* Major refactor of the SDK to support the latest version of the MediaSFU server.
* Explicit options declaration/requirement for classes.
* Added support for FHD and QHD video resolutions.

### 0.0.7

* Bug fix for interval updates of loudness.

### 0.0.6

* Mini audio player bug fix.

### 0.0.5

1. **Updated flutter_webrtc support**:
   * Enhanced compatibility and performance with the latest version of `flutter_webrtc`.

2. **General bug fixes**:
   * Resolved various issues to improve overall stability and reliability.

3. **Added Polls support**:
   * Introduced functionality to conduct real-time polls during sessions, allowing for instant feedback and interaction.

4. **Added Breakout rooms support**:
   * Enabled the creation of multiple sub-meetings within a single session to facilitate focused group discussions and collaboration.

### 0.0.4

* Minor update in README.md.

### 0.0.3

* Cleanup of warnings for static analysis pass.

### 0.0.2

#### Changes

* Removed dependence on `permission_handler` to broaden platform support.
* Updated QR code scanning functionality to utilize `mobile_scanner`.
* Moved QR code scanner implementation to `welcome_page_qrcode.dart`.
* Removed the QR code scanner from the default 'welcome page'.

#### Notes

These updates enhance the MediaSFU Flutter SDK's versatility by eliminating dependency on specific permission handling libraries and integrating a more platform-agnostic QR code scanning solution. Developers can now leverage the SDK across a wider range of platforms while maintaining seamless QR code scanning functionality.
To use the QR code scanner pass the `welcome_page_qrcode.dart` as your `PrejoinPage` option for your event room.

Additionally, an example has been added to demonstrate the usage of the SDK's QR code scanning feature.

### 0.0.1

* Initial release of the MediaSFU Flutter SDK.
