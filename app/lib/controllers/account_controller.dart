import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../cart.dart';
import '../favorites.dart' as fav;
import 'safe_notifier.dart';

/// 계정 저장 상태: 꺼짐(로그인 전) · 불러오는 중 · 준비됨 · 오류(서버 꺼짐 등 → 이 기기 저장으로 계속)
enum AccountStatus { off, loading, ready, error }

/// 로그인한 동안의 찜 · 장바구니 (웹 hooks/useAccountSaves.ts 와 같은 일).
/// 로그인 → 이 기기에 모인 것을 서버에 합치기([start]) → 이후 바꿀 때마다 서버에 저장.
/// 화면에 먼저 반영하고(기다리지 않게) 서버 저장이 실패하면 되돌린 뒤 [saveFailed] 로 알립니다.
class AccountController extends ChangeNotifier with SafeNotifier {
  AccountController(this._api);

  final ApiClient _api;
  AccountStatus status = AccountStatus.off;
  List<String> favorites = [];
  Cart cart = {};
  bool saveFailed = false;
  String? _token;
  String? _userId;

  /// 찜 · 장바구니 컨트롤러가 이 계정 값을 쓸지 (불러오는 중이거나 준비됐을 때)
  bool get inUse => status == AccountStatus.loading || status == AccountStatus.ready;

  void _set(void Function() change) {
    change();
    notifyListeners();
  }

  /// 로그인됐을 때. 같은 사람의 토큰만 새로 받은 경우(자동 갱신)에는 토큰만 바꿉니다.
  /// [clearLocal]: 합치기에 성공하면 이 기기의 것을 비웁니다 (로그아웃 뒤 남의 기기에 남지 않게).
  Future<void> start(String token, String userId,
      {required List<String> localFavorites, required Cart localCart, required VoidCallback clearLocal}) async {
    _token = token;
    if (_userId == userId && inUse) return;
    _userId = userId;
    _set(() {
      status = AccountStatus.loading;
      favorites = [];
      cart = {};
      saveFailed = false;
    });
    try {
      final saves = await _api.mergeMySaves(token, favorites: localFavorites, cart: localCart);
      if (_userId != userId || isDisposed) return; // 기다리는 사이 로그아웃했거나 다른 계정
      clearLocal();
      _set(() {
        status = AccountStatus.ready;
        favorites = saves.favorites;
        cart = saves.cart;
      });
    } catch (_) {
      if (_userId == userId) _set(() => status = AccountStatus.error);
    }
  }

  /// 로그아웃했을 때. 다시 이 기기 저장으로 돌아갑니다.
  void stop() {
    _token = null;
    _userId = null;
    _set(() {
      status = AccountStatus.off;
      favorites = [];
      cart = {};
      saveFailed = false;
    });
  }

  Future<void> toggleFavorite(String key) async {
    final token = _token;
    if (status != AccountStatus.ready || token == null) return;
    final on = !favorites.contains(key);
    _set(() {
      favorites = fav.toggleFavorite(favorites, key);
      saveFailed = false;
    });
    try {
      await _api.setMyFavorite(token, key, on: on);
    } catch (_) {
      // 되돌리기: 그 사이 다른 것을 눌렀어도 이 하나만 원래대로
      _set(() {
        if (favorites.contains(key) == on) favorites = fav.toggleFavorite(favorites, key);
        saveFailed = true;
      });
    }
  }

  Future<void> add(String id) async {
    if (status == AccountStatus.ready) await _saveQty(id, addToCart(cart, id));
  }

  Future<void> change(String id, int qty) async {
    if (status == AccountStatus.ready) await _saveQty(id, setQty(cart, id, qty));
  }

  Future<void> _saveQty(String id, Cart next) async {
    final token = _token;
    if (token == null) return;
    final before = cart[id] ?? 0;
    _set(() {
      cart = next;
      saveFailed = false;
    });
    try {
      await _api.setMyCartQty(token, id, next[id] ?? 0);
    } catch (_) {
      _set(() {
        cart = setQty(cart, id, before);
        saveFailed = true;
      });
    }
  }

  /// 알림을 닫을 때
  void dismiss() => _set(() => saveFailed = false);
}
