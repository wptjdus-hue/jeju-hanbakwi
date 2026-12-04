"""한국관광공사 TourAPI 에서 제주 실제 데이터를 받아 귤멍 모양으로 바꿔 api/data/real/ 에 씁니다.

  웰니스관광정보(WellnessTursmService)  제주 웰니스 관광지 → 웰니스 프로그램
  국문 관광정보(KorService2)            관광지(숲 · 바다 · 오름 · 온천 · 차) → 웰니스 프로그램
                                         숙박 → 웰니스 숙소, 음식점(카페 · 몸에 좋은 식당) → 카페 · 식당
  뷰티 · 스파                            웰니스 온천 · 스파 · 족욕 + 이름에 '스파'가 있는 숙소

api 폴더에서 실행합니다. (TOUR_API_KEY 가 api/.env 에 있어야 합니다)
    python -m tools.fetch_real_wellness
    python -m tools.fetch_real_wellness --dry-run    파일을 쓰지 않고 몇 곳을 골랐는지만

호출 수: 목록 약 10번 + 고른 곳마다 2번(소개 · 운영 시간). 하루 한도(1,000번) 안에 듭니다.
제품은 공식 데이터가 없어 샘플 그대로 둡니다.

화면에 실제 데이터를 쓰려면 api/.env 에 WELLNESS_DATA=real (DB 없이 도는 서버),
DB 를 쓰는 서버는 tools/make_wellness_seed.py 로 시드를 만들어 넣습니다.
"""

import argparse
import json
from collections.abc import Callable
from pathlib import Path

from transform import classify, food_category, to_beauty, to_place, to_program, to_stay
from services.wellness_course import distance_km

OUT_DIR = Path(__file__).parent.parent / "data" / "real"
JEJU = "50"  # 법정동 시도 번호: 50 = 제주특별자치도

# 분류마다 넣을 관광지 수 (웰니스관광정보 6곳은 따로 모두 넣습니다)
PROGRAM_LIMIT = {"forest": 6, "sea": 6, "oreum": 6, "tea": 4}
STAY_LIMIT = 8
CAFE_LIMIT = 6
RESTAURANT_LIMIT = 6
SPA_STAY_LIMIT = 4
SPA_STAY_WORDS = ("스파",)

# 숙소 · 카페 · 식당은 너무 많아(197 · 688곳) 이름 낱말로 쉼과 어울리는 곳만 먼저 고릅니다
STAY_WORDS = ("스파", "온천", "힐링", "숲", "포레스트", "오션", "리조트", "스테이", "정원")
CAFE_WORDS = ("다원", "티", "차", "녹차", "말차", "허브", "오설록", "귤")
RESTAURANT_WORDS = ("팥죽", "전복죽", "보말죽", "죽집", "보말", "채식", "비건", "두부", "메밀", "산채", "보리", "전복", "해초", "건강", "약초")

Call = Callable[[str, str, dict], list[dict]]


def make_call(key: str, base: str = "https://apis.data.go.kr/B551011") -> Call:
    """진짜 TourAPI 를 부르는 함수. 테스트는 이 자리에 가짜 함수를 넣습니다."""
    import httpx

    def call(service: str, op: str, params: dict) -> list[dict]:
        query = {"serviceKey": key, "MobileOS": "ETC", "MobileApp": "gyulmeong", "_type": "json", **params}
        response = httpx.get(f"{base}/{service}/{op}", params=query, timeout=30)
        try:
            body = response.json()["response"]["body"]
        except Exception:
            # 키 · 승인 문제면 JSON 대신 글자가 옵니다. 키가 섞이지 않게 상태 번호만 알립니다
            raise RuntimeError(f"{service}/{op} 응답을 읽지 못했어요 (HTTP {response.status_code}). 활용 신청 · 키를 확인하세요.") from None
        items = (body.get("items") or {}).get("item") if isinstance(body.get("items"), dict) else []
        if isinstance(items, dict):
            items = [items]
        return items or []

    return call


def list_all(call: Call, content_type: int) -> list[dict]:
    rows, page = [], 1
    while True:
        items = call("KorService2", "areaBasedList2",
                     {"lDongRegnCd": JEJU, "contentTypeId": content_type, "numOfRows": 200, "pageNo": page})
        rows += items
        if len(items) < 200:
            return rows
        page += 1


def _first(items: list[dict]) -> dict:
    return items[0] if items else {}


def kor_details(call: Call, row: dict) -> tuple[dict, dict]:
    cid, ctype = row["contentid"], row["contenttypeid"]
    detail = _first(call("KorService2", "detailCommon2", {"contentId": cid}))
    intro = _first(call("KorService2", "detailIntro2", {"contentId": cid, "contentTypeId": ctype}))
    return detail, intro


def _order(rows: list[dict]) -> list[dict]:
    """사진 있는 곳 → 최근에 고친 곳(관리되는 정보) 순서. 결과가 매번 같도록 id 로 마지막 정렬."""
    return sorted(rows, key=lambda r: (not (r.get("firstimage") or r.get("orgImage")),
                                       -int(r.get("modifiedtime") or 0),
                                       str(r.get("contentid") or r.get("contentId"))))


def pick_programs(rows: list[dict], taken: set[str]) -> list[tuple[dict, str]]:
    counts = dict.fromkeys(PROGRAM_LIMIT, 0)
    picked = []
    for row in _order(rows):
        category = classify(row.get("title", ""), row.get("lclsSystm3", ""))
        if not category or row["contentid"] in taken or row.get("title") in taken:
            continue
        if counts[category] >= PROGRAM_LIMIT[category]:
            continue
        counts[category] += 1
        taken.update({row["contentid"], row.get("title", "")})
        picked.append((row, category))
    return picked


def pick_by_words(rows: list[dict], words: tuple[str, ...], limit: int, prefix: str = "") -> list[dict]:
    chosen = [r for r in _order(rows)
              if r.get("lclsSystm3", "").startswith(prefix) and r.get("firstimage")
              and any(w in r.get("title", "") for w in words)]
    return chosen[:limit]


def nearest_category(item: dict, programs: list[dict]) -> str:
    if not programs:
        return "sea"
    return min(programs, key=lambda p: distance_km(item, p))["category"]


def fetch(call: Call) -> dict[str, list[dict]]:
    # 1) 웰니스관광정보: 제주 웰니스 관광지 모두
    programs, beauty, taken = [], [], set()
    for row in call("WellnessTursmService", "areaBasedList",
                    {"langDivCd": "KOR", "lDongRegnCd": JEJU, "numOfRows": 100, "pageNo": 1}):
        cid = row["contentId"]
        detail = _first(call("WellnessTursmService", "detailCommon", {"langDivCd": "KOR", "contentId": cid}))
        intro = _first(call("WellnessTursmService", "detailIntro",
                            {"langDivCd": "KOR", "contentId": cid, "contentTypeId": row.get("contentTypeId", "12")}))
        category = classify(row["title"], theme=row.get("wellnessThemaCd", "")) or "tea"
        programs.append(to_program(row, detail, intro, category))
        taken.update({cid, row["title"]})
        if category == "tea":                      # 온천 · 스파 · 족욕은 뷰티 · 스파에도
            beauty.append(to_beauty(row, detail, intro, "spa"))

    # 2) 국문 관광정보 관광지: 숲 · 바다 · 오름 · 온천 · 차
    for row, category in pick_programs(list_all(call, 12), taken):
        detail, intro = kor_details(call, row)
        programs.append(to_program(row, detail, intro, category))

    # 3) 숙소: 쉼과 어울리는 이름 → 가까운 프로그램 2곳을 '함께 하는 프로그램'으로
    stays, lodging = [], list_all(call, 32)
    for row in pick_by_words(lodging, STAY_WORDS, STAY_LIMIT):
        detail, intro = kor_details(call, row)
        stay = to_stay(row, detail, intro)
        near = sorted(programs, key=lambda p: distance_km(stay, p))[:2]
        stay["program_ids"] = [p["source_id"] for p in near if distance_km(stay, p) <= 15]
        stays.append(stay)

    # 4) 카페 · 식당: 차 · 몸에 좋은 음식 이름. 분류는 이름 낱말, 없으면 가장 가까운 프로그램의 분류
    food = list_all(call, 39)
    places = []
    for row in (pick_by_words(food, CAFE_WORDS, CAFE_LIMIT, "FD05")
                + pick_by_words(food, RESTAURANT_WORDS, RESTAURANT_LIMIT, "FD01")):
        detail, intro = kor_details(call, row)
        place = to_place(row, detail, intro, "sea")
        category = food_category(place["title"] + " " + place["menu"]) or nearest_category(place, programs)
        place = to_place(row, detail, intro, category)
        places.append(place)

    # 5) 뷰티 · 스파: 이름에 '스파'가 있는 숙소 (한국관광공사 데이터에 마사지 · 에스테틱 가게는 없음)
    for row in pick_by_words(lodging, SPA_STAY_WORDS, SPA_STAY_LIMIT):
        detail, intro = kor_details(call, row)
        beauty.append(to_beauty(row, detail, intro, "stay"))

    return {"wellness_programs.json": programs, "wellness_stays.json": stays, "wellness_places.json": places,
            "wellness_beauty.json": beauty}


NOTICE = ("한국관광공사 TourAPI(웰니스관광정보 · 국문 관광정보)의 실제 데이터입니다. "
          "숲 · 바다 · 오름 · 차·온천·스파 분류와 몸 쓰는 정도 · 효과는 귤멍 규칙으로 붙였고, "
          "요금 · 평점은 공식 정보가 없어 비워 두었습니다. 가기 전에 공식 안내를 확인하세요.")


MANUAL_DIR = Path(__file__).parent.parent / "data" / "manual"


def with_manual(name: str, items: list[dict], manual_dir: Path = MANUAL_DIR) -> list[dict]:
    """사람이 확인해 더한 곳(data/manual)을 뒤에 붙입니다. TourAPI 를 다시 받아도 사라지지 않고,
    같은 source_id 는 한 번만 넣습니다."""
    path = manual_dir / name
    if not path.exists():
        return items
    seen = {i["source_id"] for i in items}
    extra = [i for i in json.loads(path.read_text(encoding="utf-8"))["items"] if i["source_id"] not in seen]
    return [*items, *extra]


def write(result: dict[str, list[dict]], out_dir: Path = OUT_DIR, manual_dir: Path = MANUAL_DIR) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    for name, items in result.items():
        items = with_manual(name, items, manual_dir)
        (out_dir / name).write_text(json.dumps({"notice": NOTICE, "items": items}, ensure_ascii=False, indent=2) + "\n",
                                    encoding="utf-8")


def main() -> None:
    from config import settings

    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--dry-run", action="store_true", help="파일을 쓰지 않고 고른 수만 보기")
    args = parser.parse_args()
    if not settings.tour_api_key:
        raise SystemExit("api/.env 에 TOUR_API_KEY 를 넣어 주세요.")
    result = fetch(make_call(settings.tour_api_key, settings.tour_api_base))
    for name, items in result.items():
        print(f"{name}: {len(items)}곳")
    if not args.dry_run:
        write(result)
        print(f"→ {OUT_DIR}")


if __name__ == "__main__":
    main()
