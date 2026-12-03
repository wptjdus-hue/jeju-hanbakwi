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
import 'filtered_list_body.dart';

/// 탐색: 검색어와 테마로 관광지 찾기 (웹 /explore).
/// 하단 탭 자리는 '귤멍'에게 주고(웹과 같음), 홈의 검색 · 테마 칩 · 관광지 태그에서 이 화면을 엽니다.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  /// 그 조건으로 탐색 화면 열기. 조건과 받아 온 관광지는 탭 틀(ShellController)이 가지고 있어 다시 열어도 이어집니다.
  static Future<void> open(BuildContext context, {String q = '', String theme = ''}) {
    AppScope.of(context).shell.explore
      ..setQuery(q)
      ..setTheme(theme);
    return Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PushedScaffold(body: ExploreScreen())));
  }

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
    _syncSearch();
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
                  Text(s.t('explore.title'), style: AppText.page(context)),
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
