// ignore_for_file: deprecated_member_use
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:material_ui/material_ui.dart' as fm;
import 'package:game_app/utils/translations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/controllers/wallet_controller.dart';
import 'package:game_app/models/lucky_model.dart';
import 'package:game_app/utils/app_mode.dart';
import 'package:game_app/views/premium/lucky_page.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _TestWallet extends WalletController {
  @override
  Future<void> getUserMoney() async {}
}

const game = {
  'status': 'live',
  'prizes': [
    {'id': 1, 'label': '1', 'points': 1},
    {'id': 8, 'label': '1000', 'points': 1000},
  ],
};

void main() {
  test('an unmatched payout does not select an arbitrary prize', () {
    final spin = LuckySpinResult.fromJson({'points': 7.25, 'prize_index': 100});
    final prizes = LuckyGame.fromJson(game).prizes;
    expect(spin.resolvePrizeIndex(prizes), isNull);
  });
  test('explicit zero and numeric string counts survive spin parsing', () {
    expect(
      LuckySpinResult.fromJson({'spins_left': '0.0', 'cashback': 8}).spinsLeft,
      0,
    );
    expect(LuckySpinResult.fromJson({'spins_left': '2'}).spinsLeft, 2);
  });

  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory storageDir;
  setUpAll(() async {
    storageDir = Directory.systemTemp.createTempSync('lucky_tests_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => storageDir.path,
        );
    await GetStorage.init();
    AppMode.restricted.value = false;
  });
  tearDown(() {
    Get.reset();
  });
  tearDownAll(() {
    storageDir.deleteSync(recursive: true);
  });

  test('explicit spins_left zero overrides cashback', () {
    expect(LuckyData.fromJson({'cashback': 3, 'spins_left': 0}).spinsLeft, 0);
  });
  test('missing spins_left turns cashback 3 into 3 displayed chances', () {
    expect(LuckyData.fromJson({'cashback': 3}).spinsLeft, 3);
  });

  Future<void> withSpin(
    WidgetTester tester,
    Map<String, Object?> response,
    Future<void> Function(_TestWallet wallet) verify,
  ) async {
    final wallet = _TestWallet();
    wallet.userMoney.value = '312.00';
    Get.put<WalletController>(wallet);
    await http.runWithClient(
      () async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          GetMaterialApp(
            locale: const Locale('tr'),
            translations: MyTranslations(),
            localizationsDelegates: const [
              fm.GlobalMaterialLocalizations.delegate,
              fl.GlobalMaterialLocalizations.delegate,
              fl.GlobalWidgetsLocalizations.delegate,
              fl.GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('tr')],
            builder: (context, child) => fm.Theme(
              data: fm.ThemeData.dark(),
              child: fm.Material(
                type: fm.MaterialType.transparency,
                child: child!,
              ),
            ),
            home: const LuckyPage(),
          ),
        );
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        expect(find.text('Synanyşyk'), findsOneWidget);
        await tester.tap(find.text('ÇEKILIŞ'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 5300));
        await tester.pump(const Duration(milliseconds: 300));
        try {
          await verify(wallet);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
        }
      },
      () => MockClient((request) async {
        if (request.method == 'GET' &&
            request.url.path == '/api/games/lucky/') {
          return http.Response(
            jsonEncode({'cashback': 3, 'spins_left': 3, 'game': game}),
            200,
          );
        }
        if (request.method == 'POST' &&
            request.url.path == '/api/games/lucky/spin/') {
          return http.Response(jsonEncode(response), 200);
        }
        throw StateError(
          'Unexpected mocked request: ${request.method} ${request.url.path}',
        );
      }),
    );
  }

  testWidgets(
    'consistent response preserves server balance and remaining chances',
    (tester) async {
      String? observedBalance;
      var displayedCorrectCount = false;
      await withSpin(
        tester,
        {'points': 1, 'prize_index': 0, 'cashback': 2, 'points_balance': 313},
        (wallet) async {
          observedBalance = wallet.userMoney.value;
          displayedCorrectCount = find.text('2').evaluate().length == 2;
        },
      );
      expect(observedBalance, '313.00');
      expect(displayedCorrectCount, isTrue);
    },
  );

  testWidgets(
    'spin should preserve explicit remaining count instead of flooring cashback',
    (tester) async {
      var displayedCorrectCount = false;
      await withSpin(
        tester,
        {
          'points': 1,
          'prize_index': 0,
          'cashback': 7.5,
          'spins_left': 1,
          'points_balance': 313,
        },
        (_) async {
          displayedCorrectCount = find.text('1').evaluate().length == 1;
        },
      );
      expect(
        displayedCorrectCount,
        isTrue,
        reason: 'API spins_left=1 was replaced with floor(cashback)=7.',
      );
    },
  );

  testWidgets('missing balance should preserve known wallet amount', (
    tester,
  ) async {
    String? observedBalance;
    await withSpin(tester, {'points': 1, 'prize_index': 0, 'cashback': 2}, (
      wallet,
    ) async {
      observedBalance = wallet.userMoney.value;
    });
    expect(
      observedBalance,
      '312.00',
      reason: 'Missing points_balance must not reset balance to zero.',
    );
  });

  testWidgets(
    'inconsistent prize index should not visually award 1000 for payout 1',
    (tester) async {
      double? observedAngle;
      await withSpin(
        tester,
        {
          'points': 1,
          'prize_index': 1,
          'prize': {'id': 8, 'label': '1', 'points': 1},
          'cashback': 2,
          'points_balance': 313,
        },
        (_) async {
          final wheel = tester.widget<CustomPaint>(
            find.byWidgetPredicate(
              (w) =>
                  w is CustomPaint &&
                  w.painter.runtimeType.toString() == '_WheelPainter',
            ),
          );
          final dynamic painter = wheel.painter;
          final double normalized =
              (painter.angle as double) % (2 * 3.141592653589793);
          // For two slices, 1 TMT under the top pointer corresponds to 3*pi/2.
          observedAngle = normalized;
        },
      );
      expect(
        observedAngle,
        closeTo(3 * 3.141592653589793 / 2, 0.001),
        reason: 'Wheel lands on 1000 TMT despite payout of 1.',
      );
    },
  );
}
