"""로그인한 사람의 찜 · 장바구니. (주소: routers/me.py)

여기서 정하는 것
  - 로그인 전 브라우저에 모은 것을 계정에 합치는 규칙: 찜은 합집합(계정에 있던 것이 앞), 같은 제품 수량은 큰 쪽.
    → 같은 합치기 요청이 두 번 와도(새로고침 등) 수량이 두 배가 되지 않습니다.
  - 한 사람당 상한(찜 300 · 장바구니 100줄)
DB 는 repo 의 함수로만 다루고, 모든 함수는 토큰에서 확인한 user_id 만 받습니다.
"""

from schemas import MAX_CART_LINES, MAX_FAVORITES, MAX_QTY, SavesMerge


class TooMany(Exception):
    """상한을 넘었을 때. 주소가 400 으로 바꿉니다."""


def get_saves(repo, user_id: str) -> dict:
    return {"favorites": repo.list_user_favorites(user_id), "cart": repo.get_user_cart(user_id)}


def merge_favorites(saved: list[str], incoming: list[str]) -> list[str]:
    """계정에 있던 것 다음에 새것을 (겹치는 것은 한 번만)."""
    return list(dict.fromkeys([*saved, *incoming]))


def merge_cart(saved: dict[str, int], incoming: dict[str, int]) -> dict[str, int]:
    """같은 제품은 큰 수량을 남깁니다 (더하지 않음 — 두 번 합쳐도 같은 결과)."""
    merged = dict(saved)
    for product_id, qty in incoming.items():
        merged[product_id] = min(MAX_QTY, max(merged.get(product_id, 0), qty))
    return merged


def merge(repo, user_id: str, data: SavesMerge) -> dict:
    saved = get_saves(repo, user_id)
    favorites = merge_favorites(saved["favorites"], data.favorites)
    cart = merge_cart(saved["cart"], data.cart)
    if len(favorites) > MAX_FAVORITES or len(cart) > MAX_CART_LINES:
        raise TooMany()
    new_keys = [k for k in favorites if k not in saved["favorites"]]
    if new_keys:
        repo.add_user_favorites(user_id, new_keys)
    changed = {pid: qty for pid, qty in cart.items() if saved["cart"].get(pid) != qty}
    if changed:
        repo.upsert_user_cart(user_id, changed)
    return {"favorites": favorites, "cart": cart}


def add_favorite(repo, user_id: str, key: str) -> None:
    saved = repo.list_user_favorites(user_id)
    if key in saved:
        return
    if len(saved) >= MAX_FAVORITES:
        raise TooMany()
    repo.add_user_favorites(user_id, [key])


def remove_favorite(repo, user_id: str, key: str) -> None:
    repo.remove_user_favorite(user_id, key)


def set_cart_qty(repo, user_id: str, product_id: str, qty: int) -> dict:
    if qty <= 0:
        repo.remove_user_cart_item(user_id, product_id)
        return {"product_id": product_id, "qty": 0}
    cart = repo.get_user_cart(user_id)
    if product_id not in cart and len(cart) >= MAX_CART_LINES:
        raise TooMany()
    repo.upsert_user_cart(user_id, {product_id: qty})
    return {"product_id": product_id, "qty": qty}
