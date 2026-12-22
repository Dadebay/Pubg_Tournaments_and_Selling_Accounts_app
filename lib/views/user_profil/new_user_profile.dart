// ignore_for_file: file_names

import 'package:cached_network_image/cached_network_image.dart';
import 'package:game_app/controllers/settings_controller.dart';
import 'package:game_app/models/user_models/user_sign_in_model.dart';
import 'package:game_app/views/constants/dialogs.dart';
import 'package:game_app/views/constants/index.dart';
import 'package:game_app/views/user_profil/auth/tab_bar_view.dart';
import 'package:game_app/views/user_profil/pages/about_us.dart';
import 'package:game_app/views/user_profil/pages/legal_page.dart';
import 'package:game_app/views/user_profil/pages/profile_settings.dart';
import 'package:game_app/views/user_profil/pages/settings.dart' as page;


const _gold = Color(0xFFFFC83D);
const _cardTop = Color(0xFF232327);
const _cardBottom = Color(0xFF151517);

class NewUserProfil extends StatefulWidget {
  const NewUserProfil({super.key});

  @override
  State<NewUserProfil> createState() => _NewUserProfilState();
}

class _NewUserProfilState extends State<NewUserProfil> {
  final SettingsController settingsController = Get.put(SettingsController());

  /// My account; the same answer updates the balance, so one request is enough.
  late Future<GetMeModel> _me = GetMeModel().getMeAndBalance();

  Future<void> _reload() async {
    final future = GetMeModel().getMeAndBalance();
    setState(() => _me = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryColorBlack,
      appBar: const MyAppBar(
        backArrow: false,
        fontSize: 0.0,
        iconRemove: true,
        name: 'profil',
        elevationWhite: true,
        dividerOpacity: 0.4,
      ),
      body: FutureBuilder<GetMeModel>(
        future: _me,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: spinKit());
          } else if (snapshot.hasError) {
            return errorData(onTap: _reload);
          } else if (snapshot.data == null) {
            return emptyData();
          }
          final me = snapshot.data!;
          return Obx(() {
            final loggedIn = settingsController.loginUser.value;
            return RefreshIndicator(
              color: _gold,
              backgroundColor: _cardTop,
              onRefresh: _reload,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                children: [
                  if (loggedIn) ...[
                    ProfileUserCard(
                      me: me,
                      onEdit: () async {
                        await Get.to(() => ProfileSettings(medata: me, image: me.image ?? ''));
                        _reload();
                      },
                    ),
                  ] else
                    _GuestCard(
                      onTap: () => Get.to(() => const TabBarViewPage()),
                    ),
                  const SizedBox(height: 14),
                  _Group(
                    children: [
                      _MenuTile(
                        icon: IconlyLight.setting,
                        title: 'settings',
                        onTap: () => Get.to(() => const page.Settings()),
                      ),
                      _MenuTile(
                        icon: IconlyLight.infoSquare,
                        title: 'aboutUs',
                        onTap: () => Get.to(() => const AboutUs()),
                      ),
                      _MenuTile(
                        icon: IconlyLight.document,
                        title: 'termsOfUse',
                        onTap: () => Get.to(() => const LegalPage(kind: LegalKind.terms)),
                      ),
                      _MenuTile(
                        icon: IconlyLight.shieldDone,
                        title: 'privacy',
                        onTap: () => Get.to(() => const LegalPage(kind: LegalKind.privacy)),
                      ),
                    ],
                  ),
                  if (loggedIn) ...[
                    const SizedBox(height: 14),
                    _Group(
                      children: [
                        _MenuTile(
                          icon: IconlyLight.logout,
                          title: 'log_out',
                          danger: true,
                          onTap: () => logOut(context),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          });
        },
      ),
    );
  }
}

BoxDecoration _cardDecoration() => BoxDecoration(
  borderRadius: BorderRadius.circular(24),
  gradient: const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [_cardTop, _cardBottom],
  ),
  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
);

/// Avatar, name, phone and the PUBG id of the signed-in user.
/// The user's card: picture, name, phone, PUBG id and referral code. Used by the profile page of the
/// simple mode and by the one of the normal mode.
class ProfileUserCard extends StatelessWidget {
  const ProfileUserCard({required this.me, this.onEdit, super.key});

  final GetMeModel me;

  /// The pencil on the right of the card (the profile settings); no pencil when null.
  final VoidCallback? onEdit;

  static String? _clean(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty || text == 'null' ? null : text;
  }

  /// "62990344" -> "+993 62 99 03 44" (the code is not doubled when it is already there).
  static String? _withCode(String? value) {
    if (value == null) {
      return null;
    }
    var digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('993') && digits.length > 8) {
      digits = digits.substring(3);
    }
    if (digits.length == 8) {
      return '+993 ${digits.substring(0, 2)} ${digits.substring(2, 4)} ${digits.substring(4, 6)} ${digits.substring(6)}';
    }
    return digits.isEmpty ? value : '+993 $digits';
  }

  String get _name {
    final nickname = _clean(me.nickname);
    if (nickname != null) {
      return nickname;
    }
    final full = [
      _clean(me.firstName),
      _clean(me.lastName),
    ].whereType<String>().join(' ');
    return full.isNotEmpty ? full : _clean(me.phone) ?? 'profil'.tr;
  }

  String? get _imageUrl {
    final image = _clean(me.image);
    if (image == null) {
      return null;
    }
    return image.startsWith('http') ? image : '$serverURL$image';
  }

  @override
  Widget build(BuildContext context) {
    final phone = _withCode(_clean(me.phone));
    final url = _imageUrl;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFD866), Color(0xFFFF9800)],
                  ),
                ),
                child: ClipOval(
                  child: SizedBox(
                    width: 68,
                    height: 68,
                    child: url == null
                        ? _initial()
                        : CachedNetworkImage(
                            imageUrl: url,
                            fit: BoxFit.cover,
                            placeholder: (context, _) => _initial(),
                            errorWidget: (context, _, _) => _initial(),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: gilroyBold,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        if (me.verified == true) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified_rounded,
                            color: Color(0xFF3DA5FF),
                            size: 18,
                          ),
                        ],
                        if (me.vip == true) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.workspace_premium_rounded,
                            color: _gold,
                            size: 18,
                          ),
                        ],
                      ],
                    ),
                    if (phone != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        phone,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontFamily: gilroyMedium,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onEdit != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _gold.withValues(alpha: 0.14),
                      border: Border.all(color: _gold.withValues(alpha: 0.4)),
                    ),
                    child: const Icon(IconlyLight.editSquare, color: _gold, size: 20),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _initial() {
    final letter = _name.characters.first.toUpperCase();
    return ColoredBox(
      color: const Color(0xFF2C2C31),
      child: Center(
        child: Text(
          letter,
          style: const TextStyle(
            color: _gold,
            fontFamily: gilroyBold,
            fontSize: 28,
          ),
        ),
      ),
    );
  }
}
class _GuestCard extends StatelessWidget {
  const _GuestCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _gold.withValues(alpha: 0.12),
            ),
            child: const Icon(IconlyBold.profile, color: _gold, size: 34),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onTap,
            child: Container(
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD866), Color(0xFFFF9800)],
                ),
              ),
              child: Text(
                'signUp'.tr,
                style: const TextStyle(
                  color: Color(0xFF1A1200),
                  fontFamily: gilroyBold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded block that stacks menu tiles with hairline dividers between them.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 70,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? const Color(0xFFFF5A5F) : Colors.white;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: (danger ? const Color(0xFFFF5A5F) : _gold).withValues(
                  alpha: 0.12,
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: danger ? color : _gold, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontFamily: gilroyMedium,
                  fontSize: 16,
                ),
              ),
            ),
            if (!danger)
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.white.withValues(alpha: 0.35),
              ),
          ],
        ),
      ),
    );
  }
}
