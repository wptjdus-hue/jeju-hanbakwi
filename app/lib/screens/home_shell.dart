import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../i18n/i18n.dart';
import '../theme.dart';
import '../widgets/language_menu.dart';
import '../widgets/motion.dart';
import 'course_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'needs_screen.dart';
import 'wellness_screen.dart';

/// 탭 5개를 담는 틀 (웹의 하단 탭과 같은 순서: 홈 · 탐색 · 쉼 찾기 · 웰니스 · 맞춤 코스).
/// 좁은 화면은 하단 탭, 넓은 화면(웹)은 왼쪽 메뉴. 위쪽에는 서비스 이름과 언어 고르기.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _tabs = [
    (tab: AppTab.home, icon: Icons.home_outlined, selected: Icons.home),
    (tab: AppTab.explore, icon: Icons.explore_outlined, selected: Icons.explore),
    (tab: AppTab.needs, icon: Icons.search, selected: Icons.saved_search),
    (tab: AppTab.wellness, icon: Icons.spa_outlined, selected: Icons.spa),
    (tab: AppTab.course, icon: Icons.auto_awesome_outlined, selected: Icons.auto_awesome),
  ];

  @override
  Widget build(BuildContext context) {
    final shell = AppScope.of(context).shell;
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: shell,
      builder: (context, _) {
        final index = shell.tab.index;
        // IndexedStack: 탭을 바꿔도 각 화면이 상태(검색 결과, 입력 중인 답)를 유지합니다.
        // 탭을 바꾸면 새 화면이 0.45초 동안 살며시 나타납니다 (웹 page-enter).
        final body = PageEnter(
          changeKey: index,
          child: IndexedStack(
            index: index,
            children: const [HomeScreen(), ExploreScreen(), NeedsScreen(), WellnessScreen(), CourseScreen()],
          ),
        );
        final appBar = AppBar(
          title: Text(s.t('brand.name'), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary)),
          actions: const [LanguageMenu(), SizedBox(width: 8)],
        );
        void select(int i) => shell.go(_tabs[i].tab);

        if (MediaQuery.sizeOf(context).width >= 768) {
          return Scaffold(
            appBar: appBar,
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: index,
                  onDestinationSelected: select,
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: AppColors.surface,
                  destinations: [
                    for (final t in _tabs)
                      NavigationRailDestination(
                          icon: Icon(t.icon), selectedIcon: Icon(t.selected), label: Text(s.t('nav.${t.tab.name}'))),
                  ],
                ),
                const VerticalDivider(width: 1, color: AppColors.line),
                Expanded(child: body),
              ],
            ),
          );
        }
        return Scaffold(
          appBar: appBar,
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: select,
            destinations: [
              for (final t in _tabs)
                NavigationDestination(icon: Icon(t.icon), selectedIcon: Icon(t.selected), label: s.t('nav.${t.tab.name}')),
            ],
          ),
        );
      },
    );
  }
}
