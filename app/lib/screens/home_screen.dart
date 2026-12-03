import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/home_controller.dart';
import '../controllers/wellness_map_controller.dart';
import '../i18n/i18n.dart';
import '../models/wellness.dart';
import '../theme.dart';
import '../widgets/card_layouts.dart';
import '../widgets/choice_row.dart';
import '../widgets/home_hero.dart';
import '../widgets/motion.dart';
import '../widgets/spot_card.dart';
import '../widgets/state_views.dart';
import '../widgets/wellness_cards.dart';
import '../widgets/wellness_map.dart';
import 'map_screen.dart';
import 'beauty_screen.dart';
import 'places_screen.dart';
import 'products_screen.dart';
import 'stays_screen.dart';
import 'explore_screen.dart';

/// 홈: 내 주제(웰니스)가 먼저 보이도록 웹 홈과 같은 순서로 둡니다.
///   표지 → 웰니스 프로그램 · 숙소 · 카페/식당 · 제품 → 지도 → 제주 관광지(검색 · 테마 · 추천)
/// 지도와 관광지 묶음은 내릴 때 살며시 떠오릅니다(Reveal). 그래서 ListView 의 칸을 따로 나눕니다.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final _api = AppScope.of(context).api;
  late final HomeController _home = HomeController(_api)..load();
  late final WellnessMapController _map = WellnessMapController(_api)..load();
  final _search = TextEditingController();

  @override
  void dispose() {
    _home.dispose();
    _map.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final shell = AppScope.of(context).shell;
    const gap = SizedBox(height: 32);
    Widget block(Widget child) => CenteredBody(child: child);
    return RefreshIndicator(
      onRefresh: () => Future.wait([_home.load(), _map.load()]),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // 표지: 처음 들어왔을 때 "가 보고 싶다"를 만드는 자리
          block(HomeHero(
            onNeeds: () => shell.go(AppTab.needs),
            onCourse: () => shell.goCourse(),
            onMap: () => MapScreen.open(context),
          )),
          gap,
          // 내 주제: 웰니스 프로그램 · 숙소 · 카페/식당 · 제품 (서버에서 받아 옴)
          block(_WellnessRows(home: _home)),
          gap,
          // 지도로 보기: 프로그램 · 숙소 · 카페/식당 · 관광지
          block(Reveal(
            child: MapExplorer(controller: _map, height: 300, onOpenFull: () => MapScreen.open(context)),
          )),
          gap,
          // 제주 관광지: 검색 · 테마 · 지금 가기 좋은 곳 (웰니스 사이사이 들르기 좋은 곳)
          block(Reveal(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SearchPill(controller: _search, onSubmitted: (q) => ExploreScreen.open(context, q: q)),
                const SizedBox(height: 24),
                Text(s.t('home.themes'), style: AppText.section),
                const SizedBox(height: 10),
                ChoiceRow<String>(
                  options: [for (final t in spotThemes) ChoiceOption(t, s.label('theme', t))],
                  selected: '',
                  onSelected: (theme) => ExploreScreen.open(context, theme: theme),
                ),
                const SizedBox(height: 24),
                // 지금 가기 좋은 관광지: 서버(GET /spots)에서 받아 옴
                CardRow(title: s.t('home.spots'), loader: _home.spots, itemBuilder: (spot) => SpotCard(spot: spot)),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

/// 내 주제 영역: "누구와 가나요?"를 고르면 프로그램 · 숙소 · 카페/식당 세 줄이 함께 바뀝니다.
class _WellnessRows extends StatelessWidget {
  const _WellnessRows({required this.home});
  final HomeController home;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final shell = AppScope.of(context).shell;
    const gap = SizedBox(height: 26);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.emeraldSoft.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.emeraldSoft),
      ),
      child: ListenableBuilder(
        listenable: home,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(s.t('home.who_title'), subtitle: s.t('home.who_desc')),
            const SizedBox(height: 10),
            PartyChips(value: home.party, onChanged: home.setParty),
            gap,
            CardRow(
              title: s.t('home.row_programs'),
              subtitle: s.t('home.row_programs_sub'),
              loader: home.programs,
              onSeeAll: () => shell.goWellness(party: home.party),
              itemBuilder: (p) => WellnessCard(program: p),
            ),
            gap,
            CardRow(
              title: s.t('home.row_stays'),
              subtitle: s.t('home.row_stays_sub'),
              loader: home.stays,
              onSeeAll: () => StaysScreen.open(context, party: home.party),
              itemBuilder: (st) => StayCard(stay: st),
            ),
            gap,
            CardRow(
              title: s.t('home.row_places'),
              subtitle: s.t('home.row_places_sub'),
              loader: home.places,
              onSeeAll: () => PlacesScreen.open(context, party: home.party),
              itemBuilder: (p) => PlaceCard(place: p),
            ),
            gap,
            CardRow(
              title: s.t('home.row_beauty'),
              subtitle: s.t('home.row_beauty_sub'),
              loader: home.beauty,
              onSeeAll: () => BeautyScreen.open(context, party: home.party),
              itemBuilder: (b) => BeautyCard(shop: b),
            ),
            gap,
            CardRow(
              title: s.t('home.row_products'),
              subtitle: s.t('home.row_products_sub'),
              loader: home.products,
              onSeeAll: () => ProductsScreen.open(context),
              itemBuilder: (p) => ProductCard(product: p),
            ),
          ],
        ),
      ),
    );
  }
}
