"""api/data 의 웰니스 JSON → supabase 시드 SQL 을 만듭니다.

  wellness_programs.json → supabase/seed_wellness.sql        (웰니스 프로그램)
  wellness_stays.json    → supabase/seed_wellness_stays.sql  (웰니스 숙소)
  wellness_places.json   → supabase/seed_wellness_places.sql (웰니스 카페 · 식당)
  care_centers.json      → supabase/seed_care_centers.sql    (마음 돌봄: 공공 상담센터 — 더미가 아니라 확인한 실제 정보)

party(혼자 · 단체) 칸은 102, intensity · social · benefits 칸은 103 에서 생기므로, 시드는 모두 103 다음에 실행합니다.

데이터를 고칠 때는 json 만 고치고 이 파일을 다시 실행하세요. (api 폴더에서)
    python tools/make_wellness_seed.py

만든 SQL 은 여러 번 실행해도 안전합니다(source_id 가 같으면 덮어씀).
"""

import json
from pathlib import Path

API_DIR = Path(__file__).parent.parent
SUPABASE_DIR = API_DIR.parent / "supabase"

COLUMNS = ["source_id", "category", "category_label", "title", "program", "address", "lat", "lng",
           "image_url", "image_credit", "overview", "duration", "level", "price", "rating", "seasons", "party",
           "intensity", "social", "benefits", "tel"]

STAY_COLUMNS = ["source_id", "category", "category_label", "stay_type", "title", "address", "lat", "lng",
                "image_url", "image_credit", "overview", "price_per_night", "rating", "amenities", "program_ids",
                "party", "tel"]

PRODUCT_COLUMNS = ["source_id", "kind", "title", "overview", "how_to", "benefits", "intensity", "social",
                   "price", "rating", "image_url", "image_credit"]

BEAUTY_COLUMNS = ["source_id", "kind", "kind_label", "category", "category_label", "title", "menu", "duration",
                  "address", "lat", "lng", "image_url", "image_credit", "overview", "price", "rating", "party",
                  "group_note", "tags", "tel"]

CARE_COLUMNS = ["source_id", "kind", "title", "address", "lat", "lng", "tel", "homepage", "note"]

PLACE_COLUMNS = ["source_id", "kind", "kind_label", "category", "category_label", "title", "menu", "address", "lat", "lng",
                 "image_url", "image_credit", "overview", "avg_price", "rating", "party", "group_note", "tags", "tel"]

# (원본 json, 만들 sql, 테이블, 칸, 머리말 설명, 먼저 실행할 마이그레이션)
TARGETS = [
    ("wellness_programs.json", "seed_wellness.sql", "wellness_programs", COLUMNS, "제주 웰니스 샘플 프로그램", "103_wellness_needs.sql"),
    ("wellness_stays.json", "seed_wellness_stays.sql", "wellness_stays", STAY_COLUMNS, "웰니스 프로그램을 운영하는 샘플 숙소", "102_wellness_places_party.sql"),
    ("wellness_places.json", "seed_wellness_places.sql", "wellness_places", PLACE_COLUMNS, "웰니스 카페 · 식당 샘플", "102_wellness_places_party.sql"),
    ("wellness_products.json", "seed_wellness_products.sql", "wellness_products", PRODUCT_COLUMNS, "집에서 쓰는 웰니스 제품 샘플", "104_wellness_products.sql"),
    ("wellness_beauty.json", "seed_wellness_beauty.sql", "wellness_beauty", BEAUTY_COLUMNS, "뷰티 · 스파 샘플(마사지 · 에스테틱 · 피부 관리)", "107_wellness_beauty.sql"),
    ("care_centers.json", "seed_care_centers.sql", "care_centers", CARE_COLUMNS, "마음 돌봄: 제주 공공 상담센터", "106_care_centers.sql"),
]

# 더미가 아닌, 공식 자료에서 확인한 실제 정보 (머리말에 "지어낸 값"이라고 적지 않습니다)
REAL_DATA = {"care_centers.json"}


def sql_value(value) -> str:
    """파이썬 값을 SQL 글자로. 작은따옴표는 두 번 써서 안전하게 넣습니다."""
    if value is None:
        return "null"
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, (int, float)):
        return str(value)
    if isinstance(value, list):
        if not value:
            return "'{}'::text[]"
        return "array[" + ", ".join(sql_value(v) for v in value) + "]::text[]"
    return "'" + str(value).replace("'", "''") + "'"


def build_sql(items: list[dict], table: str = "wellness_programs", columns: list[str] = COLUMNS,
              title: str = "제주 웰니스 샘플 프로그램", after: str = "100_wellness.sql", out_name: str = "seed_wellness.sql",
              real: bool = False) -> str:
    rows = ",\n".join("  (" + ", ".join(sql_value(item[c]) for c in columns) + ")" for item in items)
    updates = ",\n  ".join(f"{c} = excluded.{c}" for c in columns if c != "source_id")
    return (
        f"-- {out_name} — {title} (자동 생성: api/tools/make_wellness_seed.py)\n"
        f"-- {after} 다음에 실행합니다. 여러 번 실행해도 안전합니다.\n"
        + ("-- 공식 자료에서 확인한 실제 정보입니다. 출처 · 확인한 날은 api/data 의 json 에 있습니다.\n\n" if real
           else "-- 학습용 더미 데이터입니다(이름 · 가격 · 평점 · 전화번호 등은 지어낸 값).\n\n")
        + f"insert into public.{table} ({', '.join(columns)}) values\n{rows}\n"
        f"on conflict (source, source_id) do update set\n  {updates},\n  updated_at = now();\n"
    )


if __name__ == "__main__":
    for src, dst, table, columns, title, after in TARGETS:
        items = json.loads((API_DIR / "data" / src).read_text(encoding="utf-8"))["items"]
        (SUPABASE_DIR / dst).write_text(build_sql(items, table, columns, title, after, dst, real=src in REAL_DATA), encoding="utf-8")
        print(f"{len(items)}건 → supabase/{dst}")
