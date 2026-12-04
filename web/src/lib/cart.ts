// 장바구니 — 화면 없이 테스트할 수 있는 계산만 모았습니다.
// 담은 것은 이 기기(localStorage)에만 두고 서버로 보내지 않습니다. 결제는 없고, 모아 보기만 합니다.
// (앱: app/lib/cart.dart 와 같은 규칙)

/** 제품 source_id → 수량 */
export type Cart = Record<string, number>;

export const CART_KEY = "gyulmeong.cart";
export const MAX_QTY = 99;

/** 저장된 글을 장바구니로. 모양이 틀린 칸(수량이 1~99 정수가 아닌 것)은 버리고, 아예 깨졌으면 빈 장바구니 */
export function parseCart(raw: string | null): Cart {
  if (!raw) return {};
  try {
    const data = JSON.parse(raw);
    if (!data || typeof data !== "object" || Array.isArray(data)) return {};
    const cart: Cart = {};
    for (const [id, qty] of Object.entries(data)) {
      if (id && typeof qty === "number" && Number.isInteger(qty) && qty >= 1 && qty <= MAX_QTY) cart[id] = qty;
    }
    return cart;
  } catch {
    return {};
  }
}

/** 하나 담기: 이미 있으면 수량 +1 (99개까지) */
export function addToCart(cart: Cart, id: string): Cart {
  return { ...cart, [id]: Math.min(MAX_QTY, (cart[id] ?? 0) + 1) };
}

/** 수량 바꾸기: 0 이하면 뺍니다 */
export function setQty(cart: Cart, id: string, qty: number): Cart {
  const rest = Object.fromEntries(Object.entries(cart).filter(([key]) => key !== id));
  const n = Math.min(MAX_QTY, Math.floor(qty));
  return n >= 1 ? { ...rest, [id]: n } : rest;
}

/** 담은 개수 합계 (머리글 숫자) */
export function cartCount(cart: Cart): number {
  return Object.values(cart).reduce((sum, q) => sum + q, 0);
}

/** 합계 금액. 요금을 모르는(null) 제품은 합계에서 빼고 몇 개인지 알려 줍니다 */
export function cartTotal(lines: { price: number | null; qty: number }[]): { total: number; unknown: number } {
  let total = 0;
  let unknown = 0;
  for (const l of lines) {
    if (l.price === null) unknown += 1;
    else total += l.price * l.qty;
  }
  return { total, unknown };
}
