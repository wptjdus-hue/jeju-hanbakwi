import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/filtered_list_controller.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../theme.dart';
import '../widgets/card_layouts.dart';
import '../widgets/language_menu.dart';
import '../widgets/state_views.dart';

/// 칩으로 거르는 목록 화면의 공통 몸통: 머리 → 칩들 → (불러오는 중 / 오류 / 없음 / 총 n · 카드들).
/// 웰니스 프로그램 · 숙소 · 카페/식당 · 제품 화면이 함께 씁니다.
class FilteredListBody<T> extends StatelessWidget {
  const FilteredListBody({
    super.key,
    required this.controller,
    required this.header,
    required this.filters,
    required this.loadingText,
    required this.emptyTitle,
    required this.emptyHint,
    required this.totalText,
    required this.card,
    this.footer,
    this.moreText,
  });

  final FilteredListController<T> controller;
  final Widget header;
  final List<Widget> filters;
  final String loadingText;
  final String emptyTitle;
  final String emptyHint;
  final String Function(int total) totalText;
  final Widget Function(T item) card;

  /// 목록 아래에 덧붙이는 위젯 (뷰티의 '지도에서 찾은 근처 에스테틱' 같은 것)
  final Widget? footer;

  /// 커서 '더 보기' 버튼 글자 (컨트롤러에 fetchMore 가 있을 때만 보임)
  final String? moreText;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final list = controller.data;
        final Widget result;
        if (controller.loading || (list == null && controller.error == null)) {
          result = LoadingView(message: loadingText);
        } else if (controller.error != null) {
          result = ErrorView(message: errorText(s, controller.error), onRetry: controller.reload);
        } else if (list!.items.isEmpty) {
          result = EmptyView(title: emptyTitle, hint: emptyHint);
        } else {
          result = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(totalText(list.total), style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 10),
            CardGrid(children: [for (final item in list.items) card(item)]),
            if (controller.moreError != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(errorText(s, controller.moreError), style: const TextStyle(color: AppColors.danger)),
              ),
            if (controller.canLoadMore)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Center(
                  child: OutlinedButton(
                    onPressed: controller.loadingMore ? null : controller.loadMore,
                    child: Text(controller.loadingMore ? loadingText : (moreText ?? s.t('live.more'))),
                  ),
                ),
              ),
          ]);
        }
        return RefreshIndicator(
          onRefresh: controller.reload,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              CenteredBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    header,
                    const SizedBox(height: 16),
                    for (final f in filters) Padding(padding: const EdgeInsets.only(bottom: 10), child: f),
                    const SizedBox(height: 8),
                    result,
                    ?footer,
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 탭이 아닌 목록 화면(숙소 · 카페/식당 · 제품 · 지도)의 틀: 뒤로 가기 + 언어 고르기
class PushedScaffold extends StatelessWidget {
  const PushedScaffold({super.key, required this.body});
  final Widget body;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(actions: const [LanguageMenu(), SizedBox(width: 8)]), body: body);
}

/// 목록 화면이 처음 한 번 공식 출처 주소(/wellness/meta)를 받아 두는 도우미. 못 받아도 화면은 그대로입니다.
mixin OfficialLink<W extends StatefulWidget> on State<W> {
  String? official;

  void loadOfficial() {
    AppScope.of(context).api.getWellnessMeta().then((meta) {
      if (mounted) setState(() => official = meta.official);
    }).catchError((Object _) {});
  }
}
