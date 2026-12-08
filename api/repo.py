"""DB(Supabase)에 묻고 답을 받아 오는 곳. (저장소 패턴)

서버의 다른 파일은 DB 를 직접 만지지 않고 여기 있는 함수만 부릅니다.
=> DB 가 바뀌어도 이 파일만 고치면 되고, 테스트에서는 가짜(tests/fakes.py)로 바꿔 끼울 수 있습니다.

다른 파일이 기대하는 함수는 아래가 전부입니다. 가짜 DB 도 이 이름과 모양만 맞추면 됩니다.
  list_spots(page, size) → (목록, 전체 개수)
  get_spot(spot_id) → 한 곳 또는 None
  list_wellness(category, season, page, size, party) → (목록, 전체 개수)
  get_wellness(program_id) → 한 프로그램 또는 None
  list_wellness_by_source_ids(source_ids) → 프로그램 목록
  list_stays(category, page, size, party) → (숙소 목록, 전체 개수)
  get_stay(stay_id) → 한 숙소 또는 None
  list_places(kind, party, page, size) → (카페 · 식당 목록, 전체 개수)
  list_products(kind, benefit, q, cursor, limit) → (집에서 쓰는 웰니스 제품, next_cursor)  ← 커서 페이지네이션
  create_product(row) → 만든 제품 / update_product(product_id, row) → 고친 제품 또는 None / delete_product(product_id) → 지웠는지
  list_care_centers(kind) → 제주 공공 상담센터 목록 (몇 곳뿐이라 쪽 나눔 없음)
  list_beauty(kind, party, page, size) → (뷰티 · 스파 가게, 전체 개수)
  count_free_chats(client_id, ip_hash) → 서버 키로 답한 횟수 (그 기기 또는 그 IP)
  add_chat_usage(client_id, ip_hash, key_source, tokens) → 한 줄 적기
  로그인한 사람의 찜 · 장바구니 (모두 user_id 조건이 붙습니다):
  list_user_favorites(user_id) → ["stay:3", ...] 먼저 찜한 순 / add_user_favorites(user_id, keys) / remove_user_favorite(user_id, key)
  get_user_cart(user_id) → {source_id: 수량} / upsert_user_cart(user_id, {source_id: 수량}) / remove_user_cart_item(user_id, product_id)
"""

from datetime import datetime, timezone
from functools import lru_cache

from supabase import Client, create_client

from config import settings
from constants import ALL_SEASONS


def cursor_page(rows: list[dict], limit: int):
    """limit 보다 1개 더 받아 온 rows 를 잘라 (목록, next_cursor) 로. 하나 더 있으면 다음 쪽이 있다는 뜻입니다.
    offset(건너뛸 개수) 대신 '마지막으로 본 id' 를 커서로 쓰면, 그 사이 줄이 더해지거나 지워져도 겹치거나 빠지지 않습니다."""
    items = rows[:limit]
    next_cursor = items[-1]["id"] if len(rows) > limit else None
    return items, next_cursor


def clean_search(q: str | None) -> str:
    """검색어에서 PostgREST 조건 글자(쉼표 · 괄호 · % · * · 따옴표 · 역슬래시)를 지웁니다.
    or_( ) 안에 그대로 넣으면 조건을 바꿔 끼울 수 있어서입니다."""
    return "".join(ch for ch in (q or "") if ch not in ',()%*"\\').strip()


@lru_cache
def get_client() -> Client:
    """Supabase 연결은 한 번만 만들어 계속 씁니다."""
    if not settings.supabase_url or not settings.supabase_service_role_key:
        raise RuntimeError("api/.env 에 SUPABASE_URL 과 SUPABASE_SERVICE_ROLE_KEY 를 넣어 주세요.")
    return create_client(settings.supabase_url, settings.supabase_service_role_key)


class SupabaseRepo:
    def __init__(self, client: Client):
        self.db = client

    # ---------- 관광지 ----------
    def list_spots(self, page=1, size=20):
        """관광지를 id 순서로 쪽을 나눠 돌려줍니다. → (목록, 전체 개수)"""
        query = self.db.table("spots").select("*", count="exact")
        start = (page - 1) * size
        result = query.order("id").range(start, start + size - 1).execute()
        return result.data, result.count or 0

    def get_spot(self, spot_id: int):
        result = self.db.table("spots").select("*").eq("id", spot_id).limit(1).execute()
        return result.data[0] if result.data else None

    # ---------- 내 주제: 제주 웰니스 ----------
    def list_wellness(self, category=None, season=None, page=1, size=20, party=None, intensity=None):
        """웰니스 프로그램을 id 순서로. category · season · party 로 거를 수 있습니다. → (목록, 전체 개수)

        season 을 주면 그 계절 프로그램과 '사계절' 프로그램을 함께 돌려줍니다.
        party(solo 혼자 · group 단체)를 주면 그 인원에 맞는 프로그램만 돌려줍니다.
        """
        query = self.db.table("wellness_programs").select("*", count="exact")
        if category:
            query = query.eq("category", category)
        if season:
            query = query.or_(f"seasons.cs.{{{season}}},seasons.cs.{{{ALL_SEASONS}}}")
        if party:
            query = query.contains("party", [party])
        if intensity:
            query = query.eq("intensity", intensity)
        start = (page - 1) * size
        result = query.order("id").range(start, start + size - 1).execute()
        return result.data, result.count or 0

    def get_wellness(self, program_id: int):
        result = self.db.table("wellness_programs").select("*").eq("id", program_id).limit(1).execute()
        return result.data[0] if result.data else None

    def list_wellness_by_source_ids(self, source_ids: list[str]):
        """숙소가 운영하는 프로그램처럼, source_id 목록으로 프로그램을 찾습니다."""
        if not source_ids:
            return []
        return self.db.table("wellness_programs").select("*").in_("source_id", source_ids).order("id").execute().data

    # ---------- 웰니스 숙소 ----------
    def list_stays(self, category=None, page=1, size=20, party=None):
        query = self.db.table("wellness_stays").select("*", count="exact")
        if category:
            query = query.eq("category", category)
        if party:
            query = query.contains("party", [party])
        start = (page - 1) * size
        result = query.order("id").range(start, start + size - 1).execute()
        return result.data, result.count or 0

    def get_stay(self, stay_id: int):
        result = self.db.table("wellness_stays").select("*").eq("id", stay_id).limit(1).execute()
        return result.data[0] if result.data else None

    # ---------- 집에서 이어 가는 웰니스 제품 ----------
    def list_products(self, kind=None, benefit=None, q=None, cursor=None, limit=20):
        """id 순서로 cursor(마지막으로 본 id) 다음부터 limit 개. q 는 이름 · 소개 · 업체에서 찾습니다. → (목록, next_cursor)"""
        query = self.db.table("wellness_products").select("*")
        if kind:
            query = query.eq("kind", kind)
        if benefit:
            query = query.contains("benefits", [benefit])
        word = clean_search(q)
        if word:
            query = query.or_(f"title.ilike.%{word}%,overview.ilike.%{word}%,brand.ilike.%{word}%")
        if cursor:
            query = query.gt("id", cursor)
        rows = query.order("id").limit(limit + 1).execute().data
        return cursor_page(rows, limit)

    def create_product(self, row: dict) -> dict:
        return self.db.table("wellness_products").insert(row).execute().data[0]

    def update_product(self, product_id: int, row: dict):
        result = self.db.table("wellness_products").update(row).eq("id", product_id).execute()
        return result.data[0] if result.data else None

    def delete_product(self, product_id: int) -> bool:
        return bool(self.db.table("wellness_products").delete().eq("id", product_id).execute().data)

    # ---------- 챗봇 사용량 ----------
    def count_free_chats(self, client_id: str, ip_hash: str) -> int:
        # client_id 는 라우터에서 글자 모양을 검사해 받은 값이라 or 조건에 그대로 넣어도 안전합니다
        result = (
            self.db.table("chat_usage").select("id", count="exact")
            .eq("key_source", "server").or_(f"client_id.eq.{client_id},ip_hash.eq.{ip_hash}")
            .limit(1).execute()
        )
        return result.count or 0

    def add_chat_usage(self, client_id: str, ip_hash: str, key_source: str, tokens: int = 0) -> None:
        self.db.table("chat_usage").insert(
            {"client_id": client_id, "ip_hash": ip_hash, "key_source": key_source, "tokens": tokens}
        ).execute()

    # ---------- 로그인한 사람의 찜 · 장바구니 ----------
    # 서버는 비밀 키로 접속해 RLS 를 건너뜁니다. 그래서 모든 질의에 user_id 조건을 직접 붙입니다.
    def list_user_favorites(self, user_id: str) -> list[str]:
        rows = self.db.table("user_favorites").select("item_key").eq("user_id", user_id).order("id").execute().data
        return [r["item_key"] for r in rows]

    def add_user_favorites(self, user_id: str, keys: list[str]) -> None:
        rows = [{"user_id": user_id, "item_key": k} for k in keys]
        # 이미 찜한 것은 건너뜁니다 (같은 요청이 두 번 와도 오류 없이)
        self.db.table("user_favorites").upsert(rows, on_conflict="user_id,item_key", ignore_duplicates=True).execute()

    def remove_user_favorite(self, user_id: str, key: str) -> None:
        self.db.table("user_favorites").delete().eq("user_id", user_id).eq("item_key", key).execute()

    def get_user_cart(self, user_id: str) -> dict[str, int]:
        rows = self.db.table("user_cart").select("product_id,qty").eq("user_id", user_id).order("updated_at").execute().data
        return {r["product_id"]: r["qty"] for r in rows}

    def upsert_user_cart(self, user_id: str, lines: dict[str, int]) -> None:
        now = datetime.now(timezone.utc).isoformat()
        rows = [{"user_id": user_id, "product_id": pid, "qty": qty, "updated_at": now} for pid, qty in lines.items()]
        self.db.table("user_cart").upsert(rows, on_conflict="user_id,product_id").execute()

    def remove_user_cart_item(self, user_id: str, product_id: str) -> None:
        self.db.table("user_cart").delete().eq("user_id", user_id).eq("product_id", product_id).execute()

    # ---------- 뷰티 · 스파 ----------
    def list_beauty(self, kind=None, party=None, page=1, size=20):
        query = self.db.table("wellness_beauty").select("*", count="exact")
        if kind:
            query = query.eq("kind", kind)
        if party:
            query = query.contains("party", [party])
        start = (page - 1) * size
        result = query.order("id").range(start, start + size - 1).execute()
        return result.data, result.count or 0

    # ---------- 마음 돌봄: 공공 상담센터 ----------
    def list_care_centers(self, kind=None):
        query = self.db.table("care_centers").select("*")
        if kind:
            query = query.eq("kind", kind)
        return query.order("id").execute().data

    # ---------- 웰니스 카페 · 식당 ----------
    def list_places(self, kind=None, party=None, page=1, size=20):
        query = self.db.table("wellness_places").select("*", count="exact")
        if kind:
            query = query.eq("kind", kind)
        if party:
            query = query.contains("party", [party])
        start = (page - 1) * size
        result = query.order("id").range(start, start + size - 1).execute()
        return result.data, result.count or 0


def get_repo():
    """DB 연결 정보가 있으면 진짜 DB, 없으면 api/data 의 샘플 파일(샘플 모드)."""
    if not settings.supabase_url or not settings.supabase_service_role_key:
        from sample_repo import SampleRepo
        return SampleRepo()
    return SupabaseRepo(get_client())
