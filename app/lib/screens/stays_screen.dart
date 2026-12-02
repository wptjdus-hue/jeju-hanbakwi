import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/filtered_list_controller.dart';
import '../i18n/i18n.dart';
import '../models/wellness.dart';
import '../widgets/choice_row.dart';
import '../widgets/topic_header.dart';
import '../widgets/wellness_cards.dart';
import 'filtered_list_body.dart';

/// 웰니스 숙소 둘러보기 (웹 /stays): 주제 머리 → 분류 칩 → 혼자/단체 칩 → 숙소 카드
class StaysScreen extends StatefulWidget {
  const StaysScreen({super.key, this.party});
  final String? party;

  static Future<void> open(BuildContext context, {String? party}) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => StaysScreen(party: party)));

  @override
  State<StaysScreen> createState() => _StaysScreenState();
}

class _StaysScreenState extends State<StaysScreen> with OfficialLink {
  late final _list = FilteredListController<WellnessStay>(
    (f) => AppScope.of(context).api.listStays(category: f['category'], party: f['party']),
    initial: {'party': widget.party},
  );

  @override
  void initState() {
    super.initState();
    // context 가 준비된 다음(첫 그림 뒤)에 불러옵니다.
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
        header: TopicHeader(title: s.t('stays.title'), notice: s.t('topic.notice_stays'), official: official),
        filters: [
          ChoiceRow<String?>(
            options: [
              ChoiceOption(null, s.t('common.all')),
              for (final c in wellnessCategories) ChoiceOption(c, s.t('category.$c')),
            ],
            selected: _list['category'],
            onSelected: (v) => _list.setFilter('category', v),
          ),
          PartyChips(value: _list['party'], onChanged: (v) => _list.setFilter('party', v)),
        ],
        loadingText: s.t('stays.loading'),
        emptyTitle: s.t('stays.empty'),
        emptyHint: s.t('stays.empty_hint'),
        totalText: (n) => s.t('common.total_places', {'n': n}),
        card: (st) => StayCard(stay: st),
      ),
    );
  }
}
