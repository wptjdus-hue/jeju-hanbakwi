import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../models/wellness.dart';
import '../theme.dart';
import '../widgets/card_layouts.dart';
import '../widgets/choice_row.dart';
import '../widgets/spot_card.dart';
import '../widgets/state_views.dart';

/// 탐색: 검색어와 테마로 관광지 찾기 (웹 /explore)
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final _explore = AppScope.of(context).shell.explore;
  final _search = TextEditingController();

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // 홈에서 넘어온 검색어를 입력창에도 맞춥니다.
    _explore.addListener(_syncSearch);
    // 처음 한 번만 불러옵니다. (컨트롤러는 탭 틀이 가지고 있어 다른 탭에서 조건을 넘겨줄 수 있습니다)
    if (_explore.data == null && !_explore.loading) _explore.load();
  }

  void _syncSearch() {
    if (_search.text != _explore.q) _search.text = _explore.q;
  }

  @override
  void dispose() {
    _explore.removeListener(_syncSearch);
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: _explore,
      builder: (context, _) {
        final spots = _explore.visible(s);
        final Widget result;
        if (_explore.loading && _explore.data == null) {
          result = const LoadingView();
        } else if (_explore.error != null) {
          result = ErrorView(message: errorText(s, _explore.error), onRetry: _explore.load);
        } else if (spots.isEmpty) {
          result = EmptyView(title: s.t('explore.empty'), hint: s.t('explore.empty_hint'));
        } else {
          result = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.t('common.total_places', {'n': spots.length}), style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 10),
            CardGrid(children: [for (final spot in spots) SpotCard(spot: spot)]),
          ]);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            CenteredBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.t('explore.title'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
                  SearchPill(controller: _search, onSubmitted: _explore.setQuery),
                  const SizedBox(height: 12),
                  // 이미 고른 테마를 다시 누르면 풀립니다.
                  ChoiceRow<String>(
                    options: [for (final t in spotThemes) ChoiceOption(t, s.label('theme', t))],
                    selected: _explore.theme,
                    onSelected: (t) => _explore.setTheme(t == _explore.theme ? '' : t),
                  ),
                  const SizedBox(height: 16),
                  result,
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
