"""api/data/wellness_programs.json → supabase/seed_wellness.sql 을 만듭니다.

데이터를 고칠 때는 json 만 고치고 이 파일을 다시 실행하세요. (api 폴더에서)
    python tools/make_wellness_seed.py

만든 SQL 은 여러 번 실행해도 안전합니다(source_id 가 같으면 덮어씀).
"""

import json
from pathlib import Path

API_DIR = Path(__file__).parent.parent
SRC = API_DIR / "data" / "wellness_programs.json"
DST = API_DIR.parent / "supabase" / "seed_wellness.sql"

COLUMNS = ["source_id", "category", "category_label", "title", "program", "address", "lat", "lng",
           "image_url", "image_credit", "overview", "duration", "level", "price", "rating", "seasons", "tel"]


def sql_value(value) -> str:
    """파이썬 값을 SQL 글자로. 작은따옴표는 두 번 써서 안전하게 넣습니다."""
    if value is None:
        return "null"
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, (int, float)):
        return str(value)
    if isinstance(value, list):
        return "array[" + ", ".join(sql_value(v) for v in value) + "]::text[]"
    return "'" + str(value).replace("'", "''") + "'"


def build_sql(items: list[dict]) -> str:
    rows = ",\n".join("  (" + ", ".join(sql_value(item[c]) for c in COLUMNS) + ")" for item in items)
    updates = ",\n  ".join(f"{c} = excluded.{c}" for c in COLUMNS if c != "source_id")
    return (
        "-- seed_wellness.sql — 제주 웰니스 샘플 프로그램 (자동 생성: api/tools/make_wellness_seed.py)\n"
        "-- 100_wellness.sql 다음에 실행합니다. 여러 번 실행해도 안전합니다.\n"
        "-- 학습용 더미 데이터: 장소 이름 외의 프로그램 · 가격 · 평점 · 전화번호는 지어낸 값입니다.\n\n"
        f"insert into public.wellness_programs ({', '.join(COLUMNS)}) values\n{rows}\n"
        f"on conflict (source, source_id) do update set\n  {updates},\n  updated_at = now();\n"
    )


if __name__ == "__main__":
    data = json.loads(SRC.read_text(encoding="utf-8"))
    DST.write_text(build_sql(data["items"]), encoding="utf-8")
    print(f"{len(data['items'])}건 → {DST}")
