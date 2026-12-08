import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../i18n/i18n.dart';
import '../theme.dart';
import '../widgets/account_button.dart';
import '../widgets/gyul_logo.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import '../widgets/language_menu.dart';
import '../widgets/motion.dart';
import 'course_screen.dart';
import 'care_screen.dart';
import 'chat_screen.dart';
import 'home_screen.dart';
import 'needs_screen.dart';
import 'rest_screen.dart';
import 'wellness_screen.dart';

/// 탭 5개를 담는 틀 (웹의 하단 탭과 같은 순서: 홈 · 귤멍 · 쉼 찾기 · 웰니스 · 맞춤 코스).
/// 좁은 화면은 하단 탭, 넓은 화면(웹)은 왼쪽 메뉴. 위쪽에는 서비스 이름 · 마음 돌봄 · 언어 고르기.
/// 웹은 '마음이 힘들 때'를 모든 화면 맨 아래(footer)에 두지만, 앱은 스크롤 끝까지 내려가지 않아도 되도록
/// 위쪽 막대에 늘 보이는 버튼으로 둡니다.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _tabs = [
    (tab: AppTab.home, icon: Icons.home_outlined, selected: Icons.home),
    (tab: AppTab.rest, icon: Icons.self_improvement_outlined, selected: Icons.self_improvement),
    (tab: AppTab.needs, icon: Icons.search, selected: Icons.saved_search),
    (tab: AppTab.wellness, icon: Icons.spa_outlined, selected: Icons.spa),
    (tab: AppTab.course, icon: Icons.auto_awesome_outlined, selected: Icons.auto_awesome),
  ];

  /// 탭 그림. 귤멍 탭은 로고 그림(멍하니 쉬는 귤)을 그대로 씁니다 (웹 하단 탭과 같음).
  static Widget _icon(AppTab tab, IconData icon) => tab == AppTab.rest ? const GyulLogo(size: 26) : Icon(icon);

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
        // 맨 위에는 계정 저장에 문제가 있을 때만 한 줄 안내 (AccountNotice)
        final body = Column(
          children: [
            const AccountNotice(),
            Expanded(
              child: PageEnter(
                changeKey: index,
                child: IndexedStack(
                  index: index,
                  children: const [HomeScreen(), RestScreen(), NeedsScreen(), WellnessScreen(), CourseScreen()],
                ),
              ),
            ),
          ],
        );
        final appBar = AppBar(
          // 로고(멍하니 쉬는 귤) + 이름 — 웹 머리글과 같은 모양
          title: const GyulWordmark(),
          actions: [
            ListenableBuilder(
              listenable: AppScope.of(context).shell.cart,
              builder: (context, _) {
                final n = AppScope.of(context).shell.cart.count;
                return IconButton(
                  tooltip: n > 0 ? '${s.t('cart.open')} ($n)' : s.t('cart.open'),
                  icon: Badge(
                    isLabelVisible: n > 0,
                    label: Text(n > 99 ? '99+' : '$n'),
                    child: const Icon(Icons.shopping_basket_outlined),
                  ),
                  onPressed: () => CartScreen.open(context),
                );
              },
            ),
            IconButton(
              tooltip: s.t('fav.open'),
              icon: const Icon(Icons.favorite_border),
              onPressed: () => FavoritesScreen.open(context),
            ),
            IconButton(
              tooltip: s.t('footer.care'),
              icon: const Icon(Icons.volunteer_activism_outlined, color: AppColors.pinCare),
              onPressed: () => CareScreen.open(context),
            ),
            const AccountButton(),
            const LanguageMenu(),
            const SizedBox(width: 8),
          ],
        );
        void select(int i) => shell.go(_tabs[i].tab);
        // 어느 탭에서나 오른쪽 아래에 떠 있는 '쉼 도우미' 버튼 (웹 ChatButton 과 같음).
        // 휴대폰 폭(640 미만)에서는 글자를 빼고 동그란 아이콘만: 글자까지 넣으면 넓어져 귤 까기 안내 같은 내용을 가립니다.
        final chatButton = MediaQuery.sizeOf(context).width < 640
            ? FloatingActionButton(
                heroTag: 'chat',
                onPressed: () => ChatScreen.open(context),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                tooltip: s.t('chat.fab'),
                child: const Icon(Icons.chat_bubble_outline),
              )
            : FloatingActionButton.extended(
                heroTag: 'chat',
                onPressed: () => ChatScreen.open(context),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.chat_bubble_outline),
                label: Text(s.t('tab.chat')),
              );

        if (MediaQuery.sizeOf(context).width >= 768) {
          return Scaffold(
            appBar: appBar,
            floatingActionButton: chatButton,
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
                          icon: _icon(t.tab, t.icon), selectedIcon: _icon(t.tab, t.selected), label: Text(s.t('nav.${t.tab.name}'))),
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
          floatingActionButton: chatButton,
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: select,
            destinations: [
              for (final t in _tabs)
                NavigationDestination(icon: _icon(t.tab, t.icon), selectedIcon: _icon(t.tab, t.selected), label: s.t('nav.${t.tab.name}')),
            ],
          ),
        );
      },
    );
  }
}
