import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cart.dart';
import 'account_controller.dart';
import 'safe_notifier.dart';

/// 장바구니 (웹 hooks/useCart.ts 와 같은 일). 로그인 전에는 이 기기(shared_preferences),
/// 로그인하면 계정([AccountController])에 저장합니다.
/// 카드 · 머리글 · 장바구니 화면이 같은 컨트롤러를 봅니다. 저장소를 못 쓰는 환경이어도 앱이 죽지 않게,
/// 실패하면 켜 둔 동안만 기억합니다.
class CartController extends ChangeNotifier with SafeNotifier {
  CartController([this.account]) {
    account?.addListener(notifyListeners); // 계정 값이 바뀌면 머리글 숫자 · 장바구니 화면도 다시 그림
  }

  final AccountController? account;
  Cart _local = {};

  bool get _online => account?.inUse ?? false;

  /// 계정에 저장 중인지 (안내 문구용) / 계정에서 불러오는 중인지
  bool get usesAccount => _online;
  bool get loading => account?.status == AccountStatus.loading;

  Cart get cart => _online ? account!.cart : _local;

  /// 로그인할 때 계정에 합칠 이 기기의 장바구니
  Cart get localCart => _local;

  /// 계정에 합친 뒤 이 기기의 장바구니 비우기
  Future<void> clearLocal() => _set({});

  int get count => cartCount(cart);
  int qtyOf(String id) => cart[id] ?? 0;

  Future<void> load() async {
    try {
      final saved = parseCart((await SharedPreferences.getInstance()).getString(cartKey));
      // 불러오는 사이에 담은 것도 잃지 않게 합칩니다
      _local = {...saved, for (final e in _local.entries) e.key: e.value};
    } catch (_) {}
    if (!isDisposed) notifyListeners();
  }

  Future<void> add(String id) => _online ? account!.add(id) : _set(addToCart(_local, id));

  Future<void> change(String id, int qty) => _online ? account!.change(id, qty) : _set(setQty(_local, id, qty));

  Future<void> _set(Cart next) async {
    _local = next;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      _local.isEmpty ? await prefs.remove(cartKey) : await prefs.setString(cartKey, encodeCart(_local));
    } catch (_) {}
  }

  @override
  void dispose() {
    account?.removeListener(notifyListeners);
    super.dispose();
  }
}
