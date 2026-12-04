import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/filtered_list_controller.dart';
import '../i18n/i18n.dart';
import '../models/wellness.dart';
import '../widgets/choice_row.dart';
import '../widgets/live_beauty.dart';
import '../widgets/topic_header.dart';
import '../widgets/wellness_cards.dart';
import 'filtered_list_body.dart';

/// 뷰티 · 스파 (웹 /beauty): 주제 머리 → 마사지/에스테틱/피부 관리 칩 → 혼자/단체 칩 → 카드(누르면 구글 지도)
/// 뷰티도 웰니스입니다. 학습용 샘플(실제 가게 아님)이며 의료 시술이 아닙니다.
class BeautyScreen extends StatefulWidget {
  const BeautyScreen({super.key, this.party});
  final String? party;

  static Future<void> open(BuildContext context, {String? party}) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => BeautyScreen(party: party)));

  @override
  State<BeautyScreen> createState() => _BeautyScreenState();
}

class _BeautyScreenState extends State<BeautyScreen> with OfficialLink {
  late final _list = FilteredListController<WellnessBeauty>(
    (f) => AppScope.of(context).api.listBeauty(kind: f['kind'], party: f['party']),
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
        header: TopicHeader(title: s.t('beauty.title'), notice: s.t('beauty.notice'), official: official),
        filters: [
          ChoiceRow<String?>(
            scroll: false,
            options: [
              ChoiceOption(null, s.t('common.all')),
              for (final k in beautyKinds) ChoiceOption(k, s.t('bkind.$k')),
            ],
            selected: _list['kind'],
            onSelected: (v) => _list.setFilter('kind', v),
          ),
          PartyChips(value: _list['party'], onChanged: (v) => _list.setFilter('party', v)),
        ],
        loadingText: s.t('beauty.loading'),
        emptyTitle: s.t('beauty.empty'),
        emptyHint: s.t('beauty.empty_hint'),
        totalText: (n) => s.t('beauty.total', {'n': n}),
        card: (b) => BeautyCard(shop: b),
        footer: const LiveBeautySection(),
      ),
    );
  }
}
