import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../i18n/i18n.dart';
import '../models/wellness.dart';
import '../widgets/choice_row.dart';
import '../widgets/topic_header.dart';
import '../widgets/wellness_cards.dart';
import 'filtered_list_body.dart';
import 'stays_screen.dart';

/// 웰니스 프로그램 둘러보기 (웹 /wellness): 주제 머리 → 분류 · 계절 · 정적/동적 · 혼자/단체 칩 → 프로그램 카드
class WellnessScreen extends StatefulWidget {
  const WellnessScreen({super.key});

  @override
  State<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends State<WellnessScreen> with OfficialLink {
  late final _list = AppScope.of(context).shell.wellness; // 홈에서 '누구와'를 넘겨받으려고 탭 틀이 가지고 있습니다
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_list.data == null && !_list.loading) _list.reload();
    loadOfficial();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final shell = AppScope.of(context).shell;
    final season = _list['season'];
    return FilteredListBody(
      controller: _list,
      header: TopicHeader(
        title: s.t('wellness.title'),
        notice: s.t('topic.notice_programs'),
        official: official,
        actions: [
          OutlinedButton.icon(
            onPressed: () => StaysScreen.open(context, party: _list['party']),
            icon: const Icon(Icons.bed_outlined, size: 18),
            label: Text(s.t('wellness.to_stays')),
          ),
          FilledButton.icon(
            onPressed: () => shell.goCourse(),
            icon: const Icon(Icons.auto_awesome, size: 18),
            label: Text(s.t('wellness.to_course')),
          ),
        ],
      ),
      filters: [
        ChoiceRow<String?>(
          options: [
            ChoiceOption(null, s.t('common.all')),
            for (final c in wellnessCategories) ChoiceOption(c, s.t('category.$c')),
          ],
          selected: _list['category'],
          onSelected: (v) => _list.setFilter('category', v),
        ),
        ChoiceRow<String?>(
          options: [
            ChoiceOption(null, s.t('season.all')),
            for (final x in seasons) ChoiceOption(x, s.label('season', x)),
          ],
          selected: season,
          onSelected: (v) => _list.setFilter('season', v),
        ),
        ChoiceRow<String?>(
          options: [
            ChoiceOption(null, s.t('intensity.all')),
            for (final i in intensities) ChoiceOption(i, s.t('intensity.$i'), hint: s.t('intensity.${i}_hint')),
          ],
          selected: _list['intensity'],
          onSelected: (v) => _list.setFilter('intensity', v),
        ),
        PartyChips(value: _list['party'], onChanged: (v) => _list.setFilter('party', v)),
      ],
      loadingText: s.t('wellness.loading'),
      emptyTitle: s.t('wellness.empty'),
      emptyHint: s.t('wellness.empty_hint'),
      totalText: (n) =>
          s.t('common.total_programs', {'n': n}) +
          (season == null ? '' : s.t('wellness.season_note', {'season': s.label('season', season)})),
      card: (p) => WellnessCard(program: p),
    );
  }
}
