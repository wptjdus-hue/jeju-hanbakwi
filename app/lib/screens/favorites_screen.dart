import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/loader.dart';
import '../favorites.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../models/spot.dart';
import '../models/wellness.dart';
import '../theme.dart';
import '../widgets/card_layouts.dart';
import '../widgets/language_menu.dart';
import '../widgets/spot_card.dart';
import '../widgets/state_views.dart';
import '../widgets/wellness_cards.dart';

/// 서버에서 받은 전체 목록 (찜한 번호와 맞춰 보는 데 씁니다)
class _All {
  const _All(this.programs, this.stays, this.places, this.beauty, this.spots);
  final List<WellnessProgram> programs;
  final List<WellnessStay> stays;
  final List<WellnessPlace> places;
  final List<WellnessBeauty> beauty;
  final List<Spot> spots;
}

/// 내 찜 (웹 /favorites): 하트를 누른 곳을 종류별로 모아 보여 줍니다.
/// 찜한 번호는 이 기기에 있고, 내용은 서버에서 목록을 받아 맞춰 봅니다. (찜이 하나라도 있을 때만 불러옵니다)
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FavoritesScreen()));

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late final _all = Loader<_All>(() async {
    final api = AppScope.of(context).api;
    final r = await Future.wait<Object>([api.listWellness(), api.listStays(), api.listPlaces(), api.listBeauty(), api.listSpots()]);
    return _All(
      (r[0] as PageList<WellnessProgram>).items,
      (r[1] as PageList<WellnessStay>).items,
      (r[2] as PageList<WellnessPlace>).items,
      (r[3] as PageList<WellnessBeauty>).items,
      (r[4] as PageList<Spot>).items,
    );
  });
  bool _asked = false;

  @override
  void dispose() {
    _all.dispose();
    super.dispose();
  }

  /// 찜한 순서(list 순서)를 지키며 목록에서 찾습니다
  List<T> _pick<T>(List<String> list, String kind, List<T> items, String Function(T) idOf) =>
      [for (final id in idsOf(list, kind)) ...items.where((x) => idOf(x) == id)];

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final favorites = AppScope.of(context).shell.favorites;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('fav.title')), actions: const [LanguageMenu(), SizedBox(width: 8)]),
      body: ListenableBuilder(
        listenable: Listenable.merge([favorites, _all]),
        builder: (context, _) {
          final list = favorites.list;
          if (list.isNotEmpty && !_asked) {
            _asked = true;
            WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _all.load() : null);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
            children: [
              CenteredBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.t('fav.lead'), style: const TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 4),
                    Text(s.t('fav.note'), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    const SizedBox(height: 16),
                    ..._content(context, s, list),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _content(BuildContext context, Strings s, List<String> list) {
    if (list.isEmpty) {
      return [EmptyView(title: s.t('fav.empty'), hint: s.t('fav.empty_hint'), icon: Icons.favorite_border)];
    }
    final all = _all.data;
    if (all == null) {
      if (_all.error != null) {
        return [
          EmptyView(title: s.t('fav.load_failed'), icon: Icons.cloud_off),
          ErrorView(message: errorText(s, _all.error), onRetry: _all.load),
        ];
      }
      return const [LoadingView()];
    }
    final programs = _pick(list, 'program', all.programs, (x) => '${x.id}');
    final stays = _pick(list, 'stay', all.stays, (x) => '${x.id}');
    final places = _pick(list, 'place', all.places, (x) => x.sourceId);
    final beauty = _pick(list, 'beauty', all.beauty, (x) => x.sourceId);
    final spots = _pick(list, 'spot', all.spots, (x) => '${x.id}');
    final shown = programs.length + stays.length + places.length + beauty.length + spots.length;
    Widget section(String key, List<Widget> cards) => cards.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [SectionTitle('${s.t(key)}  ${cards.length}'), const SizedBox(height: 10), CardGrid(children: cards)],
            ),
          );
    return [
      if (shown == 0) EmptyView(title: s.t('fav.empty'), hint: s.t('fav.empty_hint'), icon: Icons.favorite_border),
      section('fav.program', [for (final p in programs) WellnessCard(program: p)]),
      section('fav.stay', [for (final x in stays) StayCard(stay: x)]),
      section('fav.place', [for (final p in places) PlaceCard(place: p)]),
      section('fav.beauty', [for (final b in beauty) BeautyCard(shop: b)]),
      section('fav.spot', [for (final x in spots) SpotCard(spot: x)]),
      if (list.length > shown)
        Text(s.t('fav.gone', {'n': list.length - shown}), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
    ];
  }
}
