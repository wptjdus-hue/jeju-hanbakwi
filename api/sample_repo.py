"""DB 없이 도는 저장소(샘플 모드). api/data 의 JSON 파일을 DB 처럼 읽습니다.

언제 쓰나: SUPABASE_URL · SUPABASE_SERVICE_ROLE_KEY 가 비어 있을 때 (repo.get_repo 가 고릅니다).
  - 인터넷에 올린 서버가 아직 클라우드 DB 없이도 화면에 데이터를 보여 줄 수 있게.
  - 로컬에서는 api/.env 에 Docker DB 주소가 있으니 지금처럼 진짜 DB(SupabaseRepo)를 씁니다.

함수 이름과 돌려주는 모양은 repo.SupabaseRepo 와 같습니다. (읽기 전용)
"""

import json
from functools import lru_cache
from pathlib import Path

from config import settings
from constants import ALL_SEASONS
from repo import clean_search, cursor_page

DATA_DIR = Path(__file__).parent / "data"


@lru_cache
def _load(name: str):
    return json.loads((DATA_DIR / name).read_text(encoding="utf-8"))


# 한국관광공사 실제 데이터로 바꿀 수 있는 파일 (tools/fetch_real_wellness.py 가 data/real 에 만듦)
REAL_FILES = ("wellness_programs.json", "wellness_stays.json", "wellness_places.json", "wellness_beauty.json",
              "wellness_products.json")


def wellness_file(name: str, mode: str) -> str:
    """WELLNESS_DATA=real 이고 실제 데이터 파일이 있으면 그것을, 아니면 샘플을 읽습니다.
    시험(pytest)은 늘 샘플을 써서 결과가 바뀌지 않습니다."""
    if mode == "real" and name in REAL_FILES and (DATA_DIR / "real" / name).exists():
        return f"real/{name}"
    return name


def _page(rows: list[dict], page: int, size: int):
    start = (page - 1) * size
    return rows[start : start + size], len(rows)


class SampleRepo:
    # 샘플 모드의 챗봇 사용량: 요청마다 새 저장소를 만들므로 클래스에 두어 서버가 켜져 있는 동안 기억합니다
    chat_usage: list[dict] = []
    # 관리자가 고친 제품도 같은 까닭으로 클래스에 둡니다 (서버를 다시 켜면 처음 샘플로 돌아감)
    saved_products: dict[str, list[dict]] = {}
    # 로그인한 사람의 찜 · 장바구니 (user_id → 값). 위와 같은 까닭으로 클래스에 둡니다
    user_favorites: dict[str, list[str]] = {}
    user_cart: dict[str, dict[str, int]] = {}

    def __init__(self, mode: str | None = None):
        mode = settings.wellness_data if mode is None else mode
        self.spots = _load("sample_spots.json")
        # DB 처럼 id 를 1 부터 붙입니다 (시드 SQL 이 넣는 순서와 같음).
        self.wellness = [{"id": i, **item} for i, item in enumerate(_load(wellness_file("wellness_programs.json", mode))["items"], start=1)]
        self.stays = [{"id": i, **item} for i, item in enumerate(_load(wellness_file("wellness_stays.json", mode))["items"], start=1)]
        self.places = [{"id": i, **item} for i, item in enumerate(_load(wellness_file("wellness_places.json", mode))["items"], start=1)]
        products_file = wellness_file("wellness_products.json", mode)
        if products_file not in self.saved_products:
            self.saved_products[products_file] = [{"id": i, **item} for i, item in enumerate(_load(products_file)["items"], start=1)]
        self.products = self.saved_products[products_file]
        self.care_centers = [{"id": i, **item} for i, item in enumerate(_load("care_centers.json")["items"], start=1)]
        self.beauty = [{"id": i, **item} for i, item in enumerate(_load(wellness_file("wellness_beauty.json", mode))["items"], start=1)]

    # ---------- 관광지 ----------
    def list_spots(self, page=1, size=20):
        return _page(self.spots, page, size)

    def get_spot(self, spot_id: int):
        return next((s for s in self.spots if s["id"] == spot_id), None)

    # ---------- 내 주제: 제주 웰니스 ----------
    def list_wellness(self, category=None, season=None, page=1, size=20, party=None, intensity=None):
        rows = [
            w for w in self.wellness
            if (not category or w["category"] == category)
            and (not season or season in w["seasons"] or ALL_SEASONS in w["seasons"])
            and (not party or party in w["party"])
            and (not intensity or w["intensity"] == intensity)
        ]
        return _page(rows, page, size)

    def get_wellness(self, program_id: int):
        return next((w for w in self.wellness if w["id"] == program_id), None)

    def list_wellness_by_source_ids(self, source_ids: list[str]):
        return [w for w in self.wellness if w["source_id"] in source_ids]

    # ---------- 웰니스 숙소 ----------
    def list_stays(self, category=None, page=1, size=20, party=None):
        rows = [s for s in self.stays if (not category or s["category"] == category) and (not party or party in s["party"])]
        return _page(rows, page, size)

    def get_stay(self, stay_id: int):
        return next((s for s in self.stays if s["id"] == stay_id), None)

    # ---------- 집에서 이어 가는 웰니스 제품 ----------
    def list_products(self, kind=None, benefit=None, q=None, cursor=None, limit=20):
        word = clean_search(q).lower()

        def matches(p):
            text = " ".join(str(p.get(k) or "") for k in ("title", "overview", "brand")).lower()
            return (not kind or p["kind"] == kind) and (not benefit or benefit in p["benefits"])                 and (not word or word in text) and (not cursor or p["id"] > cursor)

        return cursor_page([p for p in self.products if matches(p)], limit)

    # 샘플 모드의 쓰기: 서버가 켜져 있는 동안만 기억합니다 (DB 에 저장되지 않음). 목록을 그 자리에서 바꿔야 다음 요청도 봅니다.
    def create_product(self, row):
        product = {**row, "id": max((p["id"] for p in self.products), default=0) + 1}
        self.products.append(product)
        return product

    def update_product(self, product_id, row):
        for p in self.products:
            if p["id"] == product_id:
                p.update(row)
                return p
        return None

    def delete_product(self, product_id):
        for i, p in enumerate(self.products):
            if p["id"] == product_id:
                del self.products[i]
                return True
        return False

    # ---------- 챗봇 사용량 ----------
    def count_free_chats(self, client_id, ip_hash):
        return sum(1 for r in self.chat_usage if r["key_source"] == "server" and (r["client_id"] == client_id or r["ip_hash"] == ip_hash))

    def add_chat_usage(self, client_id, ip_hash, key_source, tokens=0):
        self.chat_usage.append({"client_id": client_id, "ip_hash": ip_hash, "key_source": key_source, "tokens": tokens})

    # ---------- 로그인한 사람의 찜 · 장바구니 ----------
    # 샘플 모드는 로그인을 확인할 Supabase 가 없어 주소가 503 이므로, 실제로는 테스트(가짜 DB)에서만 씁니다.
    def list_user_favorites(self, user_id):
        return list(self.user_favorites.get(user_id, []))

    def add_user_favorites(self, user_id, keys):
        saved = self.user_favorites.setdefault(user_id, [])
        saved.extend(k for k in keys if k not in saved)

    def remove_user_favorite(self, user_id, key):
        if key in self.user_favorites.get(user_id, []):
            self.user_favorites[user_id].remove(key)

    def get_user_cart(self, user_id):
        return dict(self.user_cart.get(user_id, {}))

    def upsert_user_cart(self, user_id, lines):
        self.user_cart.setdefault(user_id, {}).update(lines)

    def remove_user_cart_item(self, user_id, product_id):
        self.user_cart.get(user_id, {}).pop(product_id, None)

    # ---------- 뷰티 · 스파 ----------
    def list_beauty(self, kind=None, party=None, page=1, size=20):
        rows = [b for b in self.beauty if (not kind or b["kind"] == kind) and (not party or party in b["party"])]
        return _page(rows, page, size)

    # ---------- 마음 돌봄: 공공 상담센터 ----------
    def list_care_centers(self, kind=None):
        return [c for c in self.care_centers if not kind or c["kind"] == kind]

    # ---------- 웰니스 카페 · 식당 ----------
    def list_places(self, kind=None, party=None, page=1, size=20):
        rows = [p for p in self.places if (not kind or p["kind"] == kind) and (not party or party in p["party"])]
        return _page(rows, page, size)
