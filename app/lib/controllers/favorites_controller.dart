import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../favorites.dart';
import 'account_controller.dart';
import 'safe_notifier.dart';

/// 찜 목록 (웹 hooks/useFavorites.ts 와 같은 일). 로그인 전에는 이 기기(shared_preferences),
/// 로그인하면 계정([AccountController])에 저장합니다.
/// 카드 · 상세 · 내 찜 화면이 같은 컨트롤러를 보므로 한 곳에서 바꾸면 모두 따라 바뀝니다.
/// 저장소를 못 쓰는 환경이어도 앱이 죽지 않게, 실패하면 켜 둔 동안만 기억합니다.
class FavoritesController extends ChangeNotifier with SafeNotifier {
  FavoritesController([this.account]) {
    account?.addListener(notifyListeners); // 계정 값이 바뀌면 하트 · 내 찜 화면도 다시 그림
  }

  final AccountController? account;
  List<String> _local = [];

  bool get _online => account?.inUse ?? false;

  /// 계정에 저장 중인지 (안내 문구용) / 계정에서 불러오는 중인지
  bool get usesAccount => _online;
  bool get loading => account?.status == AccountStatus.loading;

  List<String> get list => _online ? account!.favorites : _local;

  /// 로그인할 때 계정에 합칠 이 기기의 찜
  List<String> get localList => _local;

  /// 계정에 합친 뒤 이 기기의 찜 비우기
  Future<void> clearLocal() async {
    _local = [];
    await _save();
  }

  bool isFavorite(String kind, Object id) => list.contains(favKey(kind, id));

  Future<void> load() async {
    try {
      final saved = parseFavorites((await SharedPreferences.getInstance()).getString(favoritesKey));
      // 불러오는 사이에 누른 하트도 잃지 않게 합칩니다
      _local = [...saved, for (final k in _local) if (!saved.contains(k)) k];
    } catch (_) {}
    if (!isDisposed) notifyListeners();
  }

  Future<void> toggle(String kind, Object id) async {
    if (_online) return account!.toggleFavorite(favKey(kind, id));
    _local = toggleFavorite(_local, favKey(kind, id));
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _local.isEmpty ? await prefs.remove(favoritesKey) : await prefs.setString(favoritesKey, encodeFavorites(_local));
    } catch (_) {}
  }

  @override
  void dispose() {
    account?.removeListener(notifyListeners);
    super.dispose();
  }
}
