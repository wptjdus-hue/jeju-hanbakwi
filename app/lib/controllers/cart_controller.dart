import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cart.dart';
import 'safe_notifier.dart';

/// 장바구니 (웹 hooks/useCart.ts 와 같은 일). 이 기기(shared_preferences)에 저장합니다.
/// 카드 · 머리글 · 장바구니 화면이 같은 컨트롤러를 봅니다. 저장소를 못 쓰는 환경이어도 앱이 죽지 않게,
/// 실패하면 켜 둔 동안만 기억합니다.
class CartController extends ChangeNotifier with SafeNotifier {
  Cart cart = {};

  int get count => cartCount(cart);
  int qtyOf(String id) => cart[id] ?? 0;

  Future<void> load() async {
    try {
      final saved = parseCart((await SharedPreferences.getInstance()).getString(cartKey));
      // 불러오는 사이에 담은 것도 잃지 않게 합칩니다
      cart = {...saved, for (final e in cart.entries) e.key: e.value};
    } catch (_) {}
    if (!isDisposed) notifyListeners();
  }

  Future<void> add(String id) => _set(addToCart(cart, id));

  Future<void> change(String id, int qty) => _set(setQty(cart, id, qty));

  Future<void> _set(Cart next) async {
    cart = next;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      cart.isEmpty ? await prefs.remove(cartKey) : await prefs.setString(cartKey, encodeCart(cart));
    } catch (_) {}
  }
}
