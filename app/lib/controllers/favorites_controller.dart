import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../favorites.dart';
import 'safe_notifier.dart';

/// 찜 목록 (웹 hooks/useFavorites.ts 와 같은 일). 이 기기(shared_preferences)에 저장합니다.
/// 카드 · 상세 · 내 찜 화면이 같은 컨트롤러를 보므로 한 곳에서 바꾸면 모두 따라 바뀝니다.
/// 저장소를 못 쓰는 환경이어도 앱이 죽지 않게, 실패하면 켜 둔 동안만 기억합니다.
class FavoritesController extends ChangeNotifier with SafeNotifier {
  List<String> list = [];

  bool isFavorite(String kind, Object id) => list.contains(favKey(kind, id));

  Future<void> load() async {
    try {
      final saved = parseFavorites((await SharedPreferences.getInstance()).getString(favoritesKey));
      // 불러오는 사이에 누른 하트도 잃지 않게 합칩니다
      list = [...saved, for (final k in list) if (!saved.contains(k)) k];
    } catch (_) {}
    if (!isDisposed) notifyListeners();
  }

  Future<void> toggle(String kind, Object id) async {
    list = toggleFavorite(list, favKey(kind, id));
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      list.isEmpty ? await prefs.remove(favoritesKey) : await prefs.setString(favoritesKey, encodeFavorites(list));
    } catch (_) {}
  }
}
