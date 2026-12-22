import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:game_app/views/constants/constants.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const _gold = Color(0xFFFFC83D);

/// Update check: `GET /api/app-version/?platform=&version=` answers
/// `{update_required, update_available, force, latest_version, store_url, message_tm, message_ru}`.
///
///  * `update_required` (the admin's "block the app until updated" box is on and this build is older):
///    a window that can not be closed covers the app, with a store button.
///  * `update_available` only (the box is off): a notice that can be closed with "Later"; it is shown once
///    for each new version, so it does not nag on every return to the app.
///
/// A failed request never blocks. Checked at start and whenever the app returns from the background.
class AppUpdate with WidgetsBindingObserver {
  AppUpdate._();

  static final AppUpdate instance = AppUpdate._();

  static const _dismissedKey = 'appUpdate.dismissedVersion';

  bool _started = false;
  bool _open = false;

  /// Checks now and on every resume. Safe to call more than once.
  void start() {
    if (_started) {
      return;
    }
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    check();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      check();
    }
  }

  /// The link of the store. When the admin left it empty, the app's own store page is used, so the
  /// window never has a missing button.
  static String _storeLink(String fromServer) {
    final link = fromServer.trim();
    if (link.isNotEmpty) {
      return link;
    }
    return Platform.isIOS ? appStoreLink : playStoreLink;
  }

  Future<void> check() async {
    if (_open) {
      return;
    }
    try {
      final info = await PackageInfo.fromPlatform();
      final platform = Platform.isIOS ? 'ios' : 'android';
      final response = await http.get(Uri.parse('$serverURL/api/app-version/?platform=$platform&version=${info.version}')).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        return;
      }
      final data = json.decode(utf8.decode(response.bodyBytes));
      if (data is! Map) {
        return;
      }
      final required = data['update_required'] == true;
      final available = data['update_available'] == true;
      if (!required && !available) {
        return;
      }
      final latest = '${data['latest_version'] ?? ''}';
      // An optional update is offered once for each version.
      if (!required && latest.isNotEmpty && GetStorage().read<String>(_dismissedKey) == latest) {
        return;
      }
      final ru = Get.locale?.languageCode == 'ru';
      final message = '${data[ru ? 'message_ru' : 'message_tm'] ?? ''}'.trim();
      _open = true;
      final later = await Get.dialog<bool>(
        _UpdateWindow(message: message, version: latest, storeUrl: _storeLink('${data['store_url'] ?? ''}'), isRequired: required),
        barrierDismissible: !required,
        barrierColor: Colors.black.withValues(alpha: 0.92),
      );
      if (!required && later == true && latest.isNotEmpty) {
        await GetStorage().write(_dismissedKey, latest);
      }
    } catch (_) {
      // No internet or a timeout: the user is let in.
    } finally {
      _open = false;
    }
  }
}

class _UpdateWindow extends StatelessWidget {
  const _UpdateWindow({required this.message, required this.version, required this.storeUrl, required this.isRequired});

  final String message;
  final String version;
  final String storeUrl;

  /// True: the window can not be closed. False: an optional update, "Later" closes it.
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isRequired,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _gold.withValues(alpha: 0.4)),
            color: const Color(0xFF1B1B1F),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.system_update_rounded, color: _gold, size: 56),
              const SizedBox(height: 16),
              Text(isRequired ? 'updateRequiredTitle'.tr : 'updateAvailableTitle'.tr, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontFamily: gilroyBold, fontSize: 22)),
              if (message.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(message, textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontFamily: gilroyMedium, fontSize: 15, height: 1.35)),
              ],
              if (version.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text('updateNewVersion'.trParams({'version': version}), style: const TextStyle(color: _gold, fontFamily: gilroySemiBold, fontSize: 14)),
              ],
              const SizedBox(height: 22),
              GestureDetector(
                onTap: () => launchUrl(Uri.parse(storeUrl), mode: LaunchMode.externalApplication),
                child: Container(
                  height: 52,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: _gold),
                  child: Text('updateButton'.tr, style: const TextStyle(color: Colors.black, fontFamily: gilroyBold, fontSize: 16)),
                ),
              ),
              if (!isRequired)
                TextButton(
                  onPressed: () => Get.back(result: true),
                  child: Text('updateLater'.tr, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontFamily: gilroySemiBold, fontSize: 15)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
