import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:game_app/models/home_page_model.dart';
import 'package:game_app/models/user_models/abous_us_model.dart';
import 'package:game_app/utils/support_push.dart';
import 'package:game_app/views/constants/blocked_dialog.dart';
import 'package:game_app/views/constants/index.dart';
import 'package:game_app/views/constants/notification_bell.dart';
import 'package:game_app/views/constants/support_chat_button.dart';
import 'package:game_app/views/home_page/home_banner.dart';
import 'package:game_app/views/home_page/pubg_updates.dart';
import 'package:http/http.dart' as http;
import 'package:game_app/views/constants/refresh_header.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../models/user_models/auth_model.dart';
import '../../models/user_models/user_sign_in_model.dart';

class NewHomePage extends StatefulWidget {
  const NewHomePage({super.key});

  @override
  State<NewHomePage> createState() => _NewHomePageState();
}

class _NewHomePageState extends State<NewHomePage> {
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );

  late Future<List<BannerModel>> _futureBanners;
  bool showPage = false;

  @override
  void initState() {
    super.initState();
    SupportPush.subscribe();
    SupportPush.markHomeReady();
    getMe();
    _futureBanners = BannerModel().getBanners();
    getData();
  }

  @override
  void dispose() {
    _refreshController.dispose();

    super.dispose();
  }

  void _onRefresh() async {
    final token = await Auth().getToken();
    log('Token in NewHomePage initState: ${token.toString()}');
    setState(() {
      _futureBanners = BannerModel().getBanners();
    });
    _refreshController.refreshCompleted();
  }

  dynamic getData() async {
    int a = 0;
    await AboutUsModel().getAboutUs().then((value) {
      print(value);
      for (var element in value) {
        if (element.pageShow == true) {
          a++;
        }
      }
    });
    // The page can be left while the request runs.
    if (!mounted) {
      return;
    }
    if (a == 3) {
      showPage = true;
    }
    setState(() {});
  }

  Future<GetMeModel?> getMe() async {
    final token = await Auth().getToken();
    if (token == null) {
      print('Token not found for getMe');
      return null;
    }
    try {
      final response = await http.get(
        Uri.parse('$serverURL/api/accounts/get-my-account/'),
        headers: <String, String>{
          HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
          HttpHeaders.authorizationHeader: 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        final decoded = utf8.decode(response.bodyBytes);
        final responseJson = json.decode(decoded);
        final bool blocked = responseJson['blocked'] ?? false;

        if (blocked == true) {
          if (!mounted) {
            return null;
          }
          // The reason and a live countdown; when the time is up the player continues and the server is asked again.
          final continued = await showBlockedDialog(
            context,
            ban: BanInfo.fromJson(responseJson),
          );
          if (continued) {
            return await getMe();
          }
        }
        return GetMeModel.fromJson(responseJson);
      } else {
        print('GetMe request failed with status: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error in getMe: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: kPrimaryColorBlack,
        appBar: const MyAppBar(
          fontSize: 0,
          backArrow: false,
          iconRemove: false,
          icon: NotificationBell(),
          name: appName,
          elevationWhite: false,
        ),
        body: Stack(
          children: [
            SmartRefresher(
              controller: _refreshController,
              onRefresh: _onRefresh,
              enablePullDown: true,
              enablePullUp: false,
              physics: const BouncingScrollPhysics(),
              header: appRefreshHeader(),
              child: ListView(
                children: [
                  HomeBanner(future: _futureBanners),
                  // The sections and the accounts for sale are not part of the simple mode: the news of the
                  // latest PUBG update take their place (static, see pubg_updates.dart).
                  const PubgUpdatesSection(),
                ],
              ),
            ),
            // Placed by hand: the Scaffold FAB slot did not land at the corner here.
            const Positioned(
              right: 16,
              bottom: 16,
              child: SupportChatButton(floating: true),
            ),
          ],
        ),
      ),
    );
  }

}
