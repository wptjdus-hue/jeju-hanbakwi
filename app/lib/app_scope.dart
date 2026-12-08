import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'auth/auth_service.dart';
import 'controllers/account_controller.dart';
import 'controllers/cart_controller.dart';
import 'controllers/course_controller.dart';
import 'controllers/explore_controller.dart';
import 'controllers/favorites_controller.dart';
import 'controllers/filtered_list_controller.dart';
import 'models/wellness.dart';

/// 하단 탭 순서 (웹의 NAV_ITEMS 와 같음). 탐색은 탭이 아니라 홈의 검색 · 테마에서 여는 화면입니다.
enum AppTab { home, rest, needs, wellness, course }

/// 탭 이동과 탭 사이 전달을 맡는 작은 컨트롤러.
/// 탐색 · 웰니스 · 맞춤 코스 컨트롤러를 여기 두는 까닭: 다른 탭에서 "이 조건으로 보여 줘" 하고 값을 넘겨야 하기 때문입니다.
///   홈의 검색 · 테마 칩 → 탐색(열 때마다 같은 조건 · 결과를 이어 씀),  홈의 '전체 보기'(누구와) → 웰니스,  쉼 찾기 결과 → 맞춤 코스
class ShellController extends ChangeNotifier {
  ShellController(ApiClient api, {AuthService? auth}) : this._(api, auth ?? AuthService.disabled(), AccountController(api));

  ShellController._(ApiClient api, this.auth, this.account)
      : explore = ExploreController(api),
        wellness = FilteredListController(
          (f) => api.listWellness(category: f['category'], season: f['season'], party: f['party'], intensity: f['intensity']),
        ),
        course = CourseController(api),
        favorites = FavoritesController(account),
        cart = CartController(account) {
    // 이 기기의 찜 · 장바구니를 다 읽은 뒤에 로그인 상태를 봐야 합칠 것을 빠뜨리지 않습니다
    _localLoaded = Future.wait([favorites.load(), cart.load()]);
    auth.addListener(syncAccount);
    syncAccount();
  }

  final AuthService auth; // 구글 로그인 (설정이 없으면 꺼진 상태)
  final AccountController account; // 로그인한 동안의 찜 · 장바구니 (계정 저장)
  late final Future<void> _localLoaded;

  final ExploreController explore;
  final FilteredListController<WellnessProgram> wellness;
  final CourseController course;
  final FavoritesController favorites; // 찜 (로그인 전 이 기기, 로그인하면 계정)
  final CartController cart; // 장바구니 (로그인 전 이 기기, 로그인하면 계정)
  AppTab tab = AppTab.home;

  /// 로그인되면 이 기기의 것을 계정에 합치고, 로그아웃되면 이 기기 저장으로. 합치기 실패 뒤 '다시 시도'도 이것.
  Future<void> syncAccount() async {
    await _localLoaded;
    final token = auth.accessToken;
    final userId = auth.userId;
    if (token != null && userId != null) {
      await account.start(token, userId,
          localFavorites: favorites.localList,
          localCart: cart.localCart,
          clearLocal: () {
            favorites.clearLocal();
            cart.clearLocal();
          });
    } else if (account.status != AccountStatus.off) {
      account.stop();
    }
  }

  void go(AppTab next) {
    tab = next;
    notifyListeners();
  }

  /// 웰니스 프로그램 탭으로 (홈에서 고른 "누구와"를 그대로)
  void goWellness({String? party}) {
    wellness.setFilter('party', party);
    go(AppTab.wellness);
  }

  /// 쉼 찾기 결과로 하루 코스 만들기
  void goCourse({CourseHint? hint, bool fromChat = false}) {
    if (hint != null) course.startFrom(hint, fromChat: fromChat);
    go(AppTab.course);
  }

  @override
  void dispose() {
    explore.dispose();
    wellness.dispose();
    course.dispose();
    auth.removeListener(syncAccount);
    favorites.dispose();
    cart.dispose();
    account.dispose();
    super.dispose();
  }
}

/// 화면 어디서든 api · 탭 컨트롤러를 꺼내 쓰게 해 주는 통로.
/// (provider 같은 패키지 없이 Flutter 기본 InheritedWidget 만 씁니다.)
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.api, required this.shell, required super.child});

  final ApiClient api;
  final ShellController shell;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 가 위젯 트리에 없어요.');
    return scope!;
  }

  // 안에 든 객체들은 바뀌지 않으므로 다시 그릴 필요가 없습니다.
  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}
