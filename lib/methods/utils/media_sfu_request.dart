/// Extras in, raw out (mediasfu-request-extra-v1, Dec 2026).
///
/// `extra` on the room options sends a field the server supports before this SDK types it; `raw` on the results
/// reads a reply field the same way. The server stays the authority that validates both: the SDK only passes them
/// through, so an app can use a new server feature the day it ships, with no SDK update.
library;

/// Keys `extra` can never set: what the request is (`action`), who sends it (`userName`), which room it joins
/// (`meetingID`), and the credentials, which travel in the Authorization header and never in the body.
const List<String> mediaSfuProtectedRequestKeys = [
  'action',
  'userName',
  'meetingID',
  'apiUserName',
  'apiKey',
  'extra',
];

/// The body to send: [typed] as given, plus each [extra] field that [typed] leaves unset (absent or null).
/// Protected keys in [extra] are ignored.
Map<String, dynamic> withMediaSfuExtra(Map<String, dynamic> typed, Map<String, dynamic>? extra) {
  if (extra == null || extra.isEmpty) return typed;
  final body = Map<String, dynamic>.from(typed);
  extra.forEach((key, value) {
    if (mediaSfuProtectedRequestKeys.contains(key)) return;
    if (body[key] == null) body[key] = value;
  });
  return body;
}

/// The fields of [map] that are not in [known] (and not protected), plus a nested `extra` map: what `fromMap`
/// keeps as `extra` so no unknown field is dropped. Null when there are none.
Map<String, dynamic>? mediaSfuExtraFrom(Map<String, dynamic> map, Set<String> known) {
  final extra = <String, dynamic>{};
  final nested = map['extra'];
  if (nested is Map) {
    nested.forEach((key, value) => extra[key.toString()] = value);
  }
  map.forEach((key, value) {
    if (known.contains(key) || mediaSfuProtectedRequestKeys.contains(key)) return;
    extra[key] = value;
  });
  extra.removeWhere((key, _) => mediaSfuProtectedRequestKeys.contains(key));
  return extra.isEmpty ? null : extra;
}
