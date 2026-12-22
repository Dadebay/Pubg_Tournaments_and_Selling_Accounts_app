import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:game_app/views/constants/constants.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

/// The simple ("restricted") mode of the app: the pages that sell things are hidden, the app is the
/// small version (Home, Premium, Best players, Profile). The normal mode is the whole app.
///
/// The server decides it with a switch of the admin's settings page, one for each platform (no token, they
/// work during maintenance too):
///
///  * Android: `GET /api/show/`       -> `{"show": true | false}`
///  * iOS:     `GET /api/show-apple/` -> `{"show": true | false}`
///
///  * `true`  -> the simple mode
///  * `false` -> the normal mode (every page)
///
/// It is read on the splash screen and again every 30 seconds and when the app returns from the
/// background, so a change of the switch reaches a running app. The last answer is kept on the phone: when
/// the request fails the kept value is used; with nothing kept yet (first start without network) the app
/// opens in the simple mode.
class AppMode {
  const AppMode._();

  static const String _storageKey = 'appMode.restricted';

  /// True while the simple mode is on. A page that wants to follow a change while the app runs can listen to it.
  static final ValueNotifier<bool> restricted = ValueNotifier<bool>(GetStorage().read<bool>(_storageKey) ?? true);

  /// The switch of this platform: Apple devices have their own one.
  static String get endpoint => Platform.isIOS ? '/api/show-apple/' : '/api/show/';

  /// The boolean of an answer: `show` (also `show_apple` / `showApple`), or the only boolean of the answer.
  /// Null when there is none, then nothing changes.
  static bool? _readFlag(dynamic data) {
    if (data is! Map) {
      return null;
    }
    for (final key in const ['show', 'show_apple', 'showApple']) {
      if (data[key] is bool) {
        return data[key] as bool;
      }
    }
    final flags = data.values.whereType<bool>().toList();
    return flags.length == 1 ? flags.first : null;
  }

  /// Asks the server once. A failed request, or an answer without a `show` boolean, changes nothing.
  static Future<void> refresh() async {
    try {
      final response = await http.get(Uri.parse('$serverURL$endpoint'), headers: {'Content-Type': 'application/json;charset=UTF-8'}).timeout(const Duration(seconds: 6));
      if (response.statusCode != 200) {
        return;
      }
      final data = json.decode(utf8.decode(response.bodyBytes));
      final flag = _readFlag(data);
      if (flag != null) {
        setRestricted(flag);
      }
    } catch (_) {
      // No internet or a timeout: the kept value stays.
    }
  }

  /// Turns the simple mode on or off and keeps it for the next start.
  static void setRestricted(bool on) {
    restricted.value = on;
    GetStorage().write(_storageKey, on);
  }
}
