import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/filtered_list_controller.dart';
import '../i18n/i18n.dart';
import '../models/wellness.dart';
import '../widgets/choice_row.dart';
import '../widgets/topic_header.dart';
import '../widgets/wellness_cards.dart';
import 'filtered_list_body.dart';

/// 웰니스 카페 · 식당 (웹 /places): 주제 머리 → 카페/식당 칩 → 혼자/단체 칩 → 카드(누르면 구글 지도)
class PlacesScreen extends StatefulWidget {
  const PlacesScreen({super.key, this.party});
  final String? party;

  static Future<void> open(BuildContext context, {String? party}) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlacesScreen(party: party)));

  @override
  State<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<PlacesScreen> with OfficialLink {
  late final _list = FilteredListController<WellnessPlace>(
    (f) => AppScope.of(context).api.listPlaces(kind: f['kind'], party: f['party']),
    initial: {'party': widget.party},
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _list.reload();
      loadOfficial();
    });
  }

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return PushedScaffold(
      body: FilteredListBody(
        controller: _list,
        header: TopicHeader(title: s.t('places.title'), notice: s.t('topic.notice_places'), official: official),
        filters: [
          ChoiceRow<String?>(
            scroll: false,
            options: [
              ChoiceOption(null, s.t('common.all')),
              for (final k in placeKinds) ChoiceOption(k, s.t('kind.$k')),
            ],
            selected: _list['kind'],
            onSelected: (v) => _list.setFilter('kind', v),
          ),
          PartyChips(value: _list['party'], onChanged: (v) => _list.setFilter('party', v)),
        ],
        loadingText: s.t('places.loading'),
        emptyTitle: s.t('places.empty'),
        emptyHint: s.t('places.empty_hint'),
        totalText: (n) => s.t('places.total', {'n': n}),
        card: (p) => PlaceCard(place: p),
      ),
    );
  }
}
