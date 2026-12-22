import 'package:game_app/views/constants/index.dart';

const _gold = Color(0xFFFFC83D);
const _card = Color(0xFF1B1B1F);

/// One novelty of the latest PUBG update, shown on the home page of the simple mode.
class PubgUpdate {
  const PubgUpdate({required this.image, required this.tagTm, required this.tagRu, required this.titleTm, required this.titleRu, required this.textTm, required this.textRu});

  /// A picture of `assets/image`.
  final String image;
  final String tagTm;
  final String tagRu;
  final String titleTm;
  final String titleRu;
  final String textTm;
  final String textRu;

  bool get _ru => Get.locale?.languageCode == 'ru';
  String get tag => _ru ? tagRu : tagTm;
  String get title => _ru ? titleRu : titleTm;
  String get text => _ru ? textRu : textTm;
}

/// The list the home page shows. It does not come from the server: edit it here when a new PUBG update is out.
/// The first one is the big card, the rest are the cards of the list under it.
/// A picture that is not in `assets/image` yet shows [_fallbackImage] instead (see `_picture`).
///
/// TODO: these are neutral texts. Put the real notes of the latest update here (title, short text, picture).
const List<PubgUpdate> pubgUpdates = [
  PubgUpdate(
    image: 'assets/image/lobby_active_plane.webp',
    tagTm: 'TÄZE WERSIÝA',
    tagRu: 'НОВАЯ ВЕРСИЯ',
    titleTm: 'PUBG Mobile täzelenişi',
    titleRu: 'Обновление PUBG Mobile',
    textTm: 'Iň soňky täzelenişiň esasy täzelikleri: täze möwsüm, täze mümkinçilikler we oýun deňagramlylygyndaky üýtgeşmeler.',
    textRu: 'Главное из последнего обновления: новый сезон, новые возможности и изменения баланса игры.',
  ),
  PubgUpdate(
    image: 'assets/image/4.png',
    tagTm: 'ÝARAGLAR',
    tagRu: 'ОРУЖИЕ',
    titleTm: 'Täze ýaraglar we enjamlar',
    titleRu: 'Новое оружие и снаряжение',
    textTm: 'Täzelenişde ýaraglaryň we enjamlaryň üýtgän aýratynlyklaryny, täze skinleri we sazlamalary gözden geçiriň.',
    textRu: 'Посмотрите изменённые характеристики оружия и снаряжения, новые скины и настройки.',
  ),
  PubgUpdate(
    image: 'assets/image/lobby_active_dawn.webp',
    tagTm: 'KARTA',
    tagRu: 'КАРТА',
    titleTm: 'Karta üýtgeşmeleri',
    titleRu: 'Изменения карты',
    textTm: 'Kartadaky täze ýerler, üýtgän zonalar we ýeňiş üçin täze strategiýalar.',
    textRu: 'Новые места на карте, изменённые зоны и новые стратегии для победы.',
  ),
  PubgUpdate(
    image: 'assets/image/lobby_finished_battlefield.webp',
    tagTm: 'ÇÄRELER',
    tagRu: 'СОБЫТИЯ',
    titleTm: 'Wagtlaýyn çärelere gatnaşyň',
    titleRu: 'Временные события',
    textTm: 'Möwsümiň wezipeleri we wagtlaýyn çäreler: sylaglary ýitirmezden öň gatnaşyň.',
    textRu: 'Сезонные задания и временные события: участвуйте, пока награды не исчезли.',
  ),
  PubgUpdate(
    image: 'assets/image/img1.jpg',
    tagTm: 'MASLAHAT',
    tagRu: 'СОВЕТЫ',
    titleTm: 'Täzelenişden soň nämä üns bermeli',
    titleRu: 'На что обратить внимание после обновления',
    textTm: 'Sazlamalary barlaň, täze duýduryşlary okaň we öz oýun usulyňyza laýyk enjamy saýlaň.',
    textRu: 'Проверьте настройки, прочитайте новые уведомления и выберите снаряжение под свой стиль игры.',
  ),
  PubgUpdate(
    image: 'assets/image/pubg_news_vehicle.webp',
    tagTm: 'TRANSPORT',
    tagRu: 'ТРАНСПОРТ',
    titleTm: 'Täze transport serişdeleri',
    titleRu: 'Новый транспорт',
    textTm: 'Täze maşynlar we olaryň sazlamalary: tizlik, berkligi we ýol şertlerine uýgunlaşmagy.',
    textRu: 'Новые машины и их настройки: скорость, прочность и адаптация к дорожным условиям.',
  ),
  PubgUpdate(
    image: 'assets/image/pubg_news_winter.webp',
    tagTm: 'MÖWSÜM',
    tagRu: 'СЕЗОН',
    titleTm: 'Möwsümleýin tema we karta',
    titleRu: 'Сезонная тема и карта',
    textTm: 'Möwsümiň täze keşbi: gyşky landşaft, täze desgalar we ýörite wezipeler.',
    textRu: 'Новый облик сезона: зимний ландшафт, новые постройки и особые задания.',
  ),
  PubgUpdate(
    image: 'assets/image/pubg_news_squad.webp',
    tagTm: 'TOPAR',
    tagRu: 'КОМАНДА',
    titleTm: 'Toparlaýyn oýun üçin täzelikler',
    titleRu: 'Новое для командной игры',
    textTm: 'Dostlaryňyz bilen oýnamak üçin täze aragatnaşyk we koordinasiýa mümkinçilikleri.',
    textRu: 'Новые возможности связи и координации для игры с друзьями.',
  ),
  PubgUpdate(
    image: 'assets/image/pubg_news_skins.webp',
    tagTm: 'SKINLER',
    tagRu: 'СКИНЫ',
    titleTm: 'Täze skinler we eşikler',
    titleRu: 'Новые скины и костюмы',
    textTm: 'Gahrymanlaryňyz üçin täze eşikler, ýaraglar üçin ýörite skinler we toplumlar.',
    textRu: 'Новые костюмы для героев, особые скины для оружия и наборы.',
  ),
  PubgUpdate(
    image: 'assets/image/pubg_news_ranked.webp',
    tagTm: 'REÝTING',
    tagRu: 'РЕЙТИНГ',
    titleTm: 'Reýting we çempionlar',
    titleRu: 'Рейтинг и чемпионы',
    textTm: 'Reýting möwsüminiň täze derejeleri, sylaglary we iň güýçli oýunçylaryň ýaryşy.',
    textRu: 'Новые ранги рейтингового сезона, награды и борьба сильнейших игроков.',
  ),
];

/// "What is new in the latest PUBG update": a big card and a row of small ones. A tap opens the full text.
class PubgUpdatesSection extends StatelessWidget {
  const PubgUpdatesSection({super.key});

  @override
  Widget build(BuildContext context) {
    if (pubgUpdates.isEmpty) {
      return const SizedBox.shrink();
    }
    final hero = pubgUpdates.first;
    final rest = pubgUpdates.skip(1).toList();
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(color: _gold, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('pubgNewsTitle'.tr, style: const TextStyle(color: Colors.white, fontFamily: gilroyBold, fontSize: 20)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _HeroCard(update: hero),
          ),
          if (rest.isNotEmpty) ...[
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('pubgNewsFeatures'.tr, style: const TextStyle(color: Colors.white, fontFamily: gilroyBold, fontSize: 18)),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              // The page itself scrolls; this list only lays its cards out.
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: rest.length,
              separatorBuilder: (context, index) => const SizedBox(height: 14),
              itemBuilder: (context, index) => _ListCard(update: rest[index]),
            ),
          ],
          const SizedBox(height: 120),
        ],
      ),
    );
  }
}

Widget _tag(String text) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(color: _gold, borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: const TextStyle(color: Color(0xFF111111), fontFamily: gilroyBold, fontSize: 11, letterSpacing: 0.4)),
  );
}

/// Shown while a picture has not been put into `assets/image` yet.
const String _fallbackImage = 'assets/image/lobby_active_dawn.webp';

Widget _picture(String path) {
  Widget image(String file, {Widget Function(BuildContext, Object, StackTrace?)? onError}) {
    return Image.asset(file, fit: BoxFit.cover, width: double.infinity, height: double.infinity, cacheWidth: 900, errorBuilder: onError);
  }

  return image(path, onError: (context, error, stack) => image(_fallbackImage, onError: (context, error, stack) => const ColoredBox(color: Color(0xFF2B2B30))));
}

void _open(PubgUpdate update) {
  Get.bottomSheet(_UpdateSheet(update: update), isScrollControlled: true, backgroundColor: Colors.transparent);
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.update});

  final PubgUpdate update;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _open(update),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: AspectRatio(
          aspectRatio: 1.45,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _picture(update.image),
              Align(
                alignment: Alignment.bottomCenter,
                // A flat dark panel keeps the text readable on any picture.
                child: Container(
                  width: double.infinity,
                  color: Colors.black.withValues(alpha: 0.66),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _tag(update.tag),
                      const SizedBox(height: 8),
                      Text(update.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontFamily: gilroyBold, fontSize: 20, height: 1.15)),
                      const SizedBox(height: 4),
                      Text(update.text, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontFamily: gilroyMedium, fontSize: 13, height: 1.3)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.update});

  final PubgUpdate update;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _open(update),
      child: Container(
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 2.1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _picture(update.image),
                  Positioned(left: 12, top: 12, child: _tag(update.tag)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(update.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontFamily: gilroyBold, fontSize: 17, height: 1.2)),
                        const SizedBox(height: 6),
                        Text(update.text, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: 0.62), fontFamily: gilroyMedium, fontSize: 13.5, height: 1.35)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: _gold.withValues(alpha: 0.14)),
                    child: const Icon(Icons.arrow_forward_rounded, color: _gold, size: 18),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpdateSheet extends StatelessWidget {
  const _UpdateSheet({required this.update});

  final PubgUpdate update;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      decoration: const BoxDecoration(color: _card, borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(aspectRatio: 1.7, child: _picture(update.image)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _tag(update.tag),
                  const SizedBox(height: 10),
                  Text(update.title, style: const TextStyle(color: Colors.white, fontFamily: gilroyBold, fontSize: 22, height: 1.2)),
                  const SizedBox(height: 10),
                  Text(update.text, style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontFamily: gilroyMedium, fontSize: 15, height: 1.45)),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: Get.back,
                    child: Container(
                      height: 50,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(25), color: _gold),
                      child: Text('pubgNewsClose'.tr, style: const TextStyle(color: Colors.black, fontFamily: gilroyBold, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The "News" tab of the simple mode: the news of the latest PUBG update on a page of their own.
class PubgNewsPage extends StatelessWidget {
  const PubgNewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: kPrimaryColorBlack,
        appBar: const MyAppBar(fontSize: 18.0, backArrow: false, iconRemove: true, name: 'newsTab', elevationWhite: true),
        body: ListView(
          physics: const BouncingScrollPhysics(),
          children: const [PubgUpdatesSection()],
        ),
      ),
    );
  }
}
