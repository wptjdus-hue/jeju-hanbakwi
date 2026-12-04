// 장바구니 — 화면 없이 테스트할 계산. 웹 web/src/lib/cart.ts 와 같은 규칙입니다.
// 담은 것은 이 기기에만 두고 서버로 보내지 않습니다. 결제는 없고, 모아 보기만 합니다.
import 'dart:convert';

/// 제품 source_id → 수량
typedef Cart = Map<String, int>;

const cartKey = 'gyulmeong.cart'; // 웹 localStorage 와 같은 이름
const maxQty = 99;

/// 저장된 글을 장바구니로. 수량이 1~99 정수가 아닌 칸은 버리고, 아예 깨졌으면 빈 장바구니
Cart parseCart(String? raw) {
  if (raw == null || raw.isEmpty) return {};
  try {
    final data = jsonDecode(raw);
    if (data is! Map) return {};
    return {
      for (final e in data.entries)
        if (e.key is String && (e.key as String).isNotEmpty && e.value is int && (e.value as int) >= 1 && (e.value as int) <= maxQty)
          e.key as String: e.value as int,
    };
  } catch (_) {
    return {};
  }
}

String encodeCart(Cart cart) => jsonEncode(cart);

/// 하나 담기: 이미 있으면 수량 +1 (99개까지)
Cart addToCart(Cart cart, String id) => {...cart, id: ((cart[id] ?? 0) + 1).clamp(1, maxQty)};

/// 수량 바꾸기: 0 이하면 뺍니다
Cart setQty(Cart cart, String id, int qty) {
  final rest = {for (final e in cart.entries) if (e.key != id) e.key: e.value};
  return qty >= 1 ? {...rest, id: qty.clamp(1, maxQty)} : rest;
}

/// 담은 개수 합계 (머리글 숫자)
int cartCount(Cart cart) => cart.values.fold(0, (sum, q) => sum + q);

/// 합계 금액. 요금을 모르는(null) 제품은 합계에서 빼고 몇 개인지 알려 줍니다
({int total, int unknown}) cartTotal(List<({int? price, int qty})> lines) {
  var total = 0;
  var unknown = 0;
  for (final l in lines) {
    if (l.price == null) {
      unknown += 1;
    } else {
      total += l.price! * l.qty;
    }
  }
  return (total: total, unknown: unknown);
}
