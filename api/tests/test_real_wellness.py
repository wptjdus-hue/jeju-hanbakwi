"""한국관광공사 데이터 → 귤멍 모양 (transform.py) 과 가져오기 도구(tools/fetch_real_wellness.py).

인터넷을 부르지 않습니다. TourAPI 대신 정해 둔 답을 돌려주는 가짜 함수를 넣습니다.
"""

import json
from pathlib import Path

from sample_repo import SampleRepo, wellness_file
from schemas import WellnessBeauty, WellnessPlace, WellnessProgram, WellnessStay
from tools import fetch_real_wellness as tool
from transform import classify, clean, food_category, credit, homepage_url, hours_text, short, to_program


real_products_path = Path(__file__).parent.parent / "data" / "real" / "wellness_products.json"


# ---------- transform: 글자 다듬기 ----------
def test_clean_removes_tags_and_keeps_lines():
    assert clean("09:00~18:00<br>쉬는 날 &amp; 공휴일") == "09:00~18:00\n쉬는 날 & 공휴일"
    assert clean(None) == ""


def test_homepage_url_from_html_link():
    assert homepage_url('<a href="http://www.visitjeju.net/" target="_blank">비짓제주</a>') == "http://www.visitjeju.net/"
    assert homepage_url("javascript:alert(1)") is None
    assert homepage_url("") is None


def test_short_cuts_at_sentence_end():
    text = "가나다라마바사입니다. " * 50
    assert len(short(text)) <= 400
    assert short(text).endswith("다.")
    assert short("짧은 글") == "짧은 글"


def test_hours_and_credit():
    assert hours_text(("", "09:00~18:00"), ("쉬는 날", "월요일"), ("문의", "")) == "09:00~18:00\n쉬는 날: 월요일"
    assert credit("Type3") == "한국관광공사 (Type3)"


# ---------- transform: 분류 규칙 ----------
def test_classify_by_name_code_and_theme():
    assert classify("산방산탄산온천") == "tea"
    assert classify("교래자연휴양림") == "forest"
    assert classify("새별오름", "NA010100") == "oreum"
    assert classify("한라산", "NA010100") is None          # 큰 산행은 쉼과 거리가 멀어 뺌
    assert classify("협재해수욕장", "NA020900") == "sea"
    assert classify("어느 테마파크", "VE020100") is None
    assert classify("서귀포 치유의 숲", theme="EX050600") == "forest"


def test_corrections_table_wins():
    assert classify("제원하늘농원") == "forest"
    assert classify("하도리 철새도래지", "NA040500") == "sea"


def test_food_category():
    assert food_category("중문수두리보말칼국수") == "sea"
    assert food_category("수망다원 유기농 녹차") == "tea"
    assert food_category("옛날팥죽") is None          # 도구가 가까운 프로그램 분류로 채움


def test_program_has_no_made_up_price_or_rating():
    row = {"contentid": "1", "title": "교래자연휴양림", "addr1": "제주 조천읍", "mapx": "126.6", "mapy": "33.4",
           "firstimage": "https://tong.visitkorea.or.kr/a.jpg", "cpyrhtDivCd": "Type1"}
    p = to_program(row, {"overview": "숲<br>길", "homepage": '<a href="https://a.kr">a</a>'},
                   {"usetime": "07:00~16:00", "restdate": "연중무휴"}, "forest")
    WellnessProgram(id=1, **p)                                # 서버 응답 모양에 맞음
    assert p["source_id"] == "KT1"
    assert p["price"] is None and p["rating"] is None
    assert p["image_credit"].startswith("한국관광공사")
    assert p["hours"] == "07:00~16:00\n쉬는 날: 연중무휴"
    assert p["homepage"] == "https://a.kr"
    assert p["seasons"] == ["사계절"]


# ---------- 가져오기 도구: 가짜 TourAPI ----------
def kor(cid, title, ctype, lcls, x=126.5, y=33.4, image=True):
    return {"contentid": cid, "contenttypeid": str(ctype), "title": title, "addr1": "제주특별자치도 제주시",
            "mapx": str(x), "mapy": str(y), "lclsSystm3": lcls, "modifiedtime": "20260101000000",
            "firstimage": "https://tong.visitkorea.or.kr/x.jpg" if image else "", "cpyrhtDivCd": "Type3", "tel": ""}


LISTS = {
    12: [kor("10", "새별오름", 12, "NA010100"), kor("11", "한라산", 12, "NA010100"),
         kor("12", "협재해수욕장", 12, "NA020900"), kor("13", "어느 테마파크", 12, "VE020100"),
         kor("14", "서귀포 치유의 숲", 12, "NA010200")],        # 웰니스 쪽과 같은 곳 → 한 번만
    32: [kor("20", "숲속 힐링 스테이", 32, "AC030100"), kor("21", "그냥 모텔", 32, "AC040100"),
         kor("22", "바다 스파앤풀빌라", 32, "AC030100")],
    39: [kor("30", "오설록 티하우스", 39, "FD050100"), kor("31", "보말죽집", 39, "FD010100"),
         kor("32", "그냥 고깃집", 39, "FD010100")],
}


def fake_call(log: list):
    def call(service, op, params):
        log.append((service, op))
        if op == "areaBasedList":
            return [{"contentId": "2660763", "contentTypeId": "12", "title": "서귀포 치유의 숲", "baseAddr": "서귀포시",
                     "mapX": "126.52", "mapY": "33.29", "orgImage": "https://tong.visitkorea.or.kr/w.jpg",
                     "cpyrhtDivCd": "Type1", "wellnessThemaCd": "EX050600", "tel": ""},
                    {"contentId": "128555", "contentTypeId": "12", "title": "제주 산방산탄산온천", "baseAddr": "안덕면",
                     "mapX": "126.33", "mapY": "33.23", "orgImage": "https://tong.visitkorea.or.kr/s.jpg",
                     "cpyrhtDivCd": "Type3", "wellnessThemaCd": "EX050100", "tel": ""}]
        if op == "areaBasedList2":
            return LISTS[params["contentTypeId"]] if params["pageNo"] == 1 else []
        if op.startswith("detailCommon"):
            return [{"overview": "소개 글입니다.", "homepage": '<a href="https://a.kr">a</a>'}]
        if op.startswith("detailIntro"):
            return [{"usetime": "09:00~18:00", "restdate": "월요일", "checkintime": "15:00", "sauna": "1",
                     "firstmenu": "녹차", "opentimefood": "10:00~20:00"}]
        raise AssertionError(op)

    return call


def test_fetch_picks_only_restful_places_and_matches_schemas():
    log = []
    result = tool.fetch(fake_call(log))
    programs = result["wellness_programs.json"]
    titles = [p["title"] for p in programs]
    assert titles.count("서귀포 치유의 숲") == 1                 # 겹치는 곳은 웰니스 쪽 하나만
    assert "새별오름" in titles and "협재해수욕장" in titles
    assert "한라산" not in titles and "어느 테마파크" not in titles
    for i, p in enumerate(programs, start=1):
        WellnessProgram(id=i, **p)

    stays = result["wellness_stays.json"]
    assert [s["title"] for s in stays] == ["숲속 힐링 스테이", "바다 스파앤풀빌라"]   # '그냥 모텔'은 뺌
    assert stays[0]["amenities"] == ["사우나"]
    assert stays[0]["program_ids"]                                 # 가까운 프로그램이 이어짐
    WellnessStay(id=1, **stays[0])

    places = result["wellness_places.json"]
    assert [(p["title"], p["kind"]) for p in places] == [("오설록 티하우스", "cafe"), ("보말죽집", "restaurant")]
    for i, p in enumerate(places, start=1):
        WellnessPlace(id=i, **p)


def test_write_and_sample_repo_reads_real_only_when_asked(tmp_path, monkeypatch):
    result = tool.fetch(fake_call([]))
    tool.write(result, tmp_path)
    saved = json.loads((tmp_path / "wellness_programs.json").read_text(encoding="utf-8"))
    assert "한국관광공사" in saved["notice"] and saved["items"]

    assert wellness_file("wellness_programs.json", "sample") == "wellness_programs.json"
    assert wellness_file("wellness_products.json", "real") == "real/wellness_products.json"
    assert SampleRepo(mode="sample").wellness[0]["source_id"] == "JW001"


def test_real_seed_sql_replaces_samples_in_one_transaction():
    from tools.make_wellness_seed import build_real_sql

    data = tool.fetch(fake_call([]))
    data["wellness_products.json"] = json.loads(real_products_path.read_text(encoding="utf-8"))["items"]
    sql = build_real_sql(data, "alter table wellness_programs add column if not exists hours text;")
    assert sql.index("begin;") < sql.index("alter table") < sql.index("delete from public.wellness_programs") < sql.index("commit;")
    assert "where source = 'sample'" in sql
    assert "'tourapi'" in sql and "hours, homepage" in sql
    assert "'한국관광공사 (Type1)'" in sql
    assert sql.count("insert into") == 5


def test_tidy_hours_splits_run_together_lists():
    from transform import tidy_hours

    assert tidy_hours("- 하절기 08:00~16:00- 동절기 09:00~16:00※ 사전 예약") == "하절기 08:00~16:00\n동절기 09:00~16:00\n※ 사전 예약"
    assert tidy_hours("[3월~9월]- 09:00~19:00[10월~2월]- 09:00~18:00") == "[3월~9월] 09:00~19:00\n[10월~2월] 09:00~18:00"
    assert tidy_hours("10:00 - 18:00") == "10:00 - 18:00"        # 숫자 사이 '-' 는 그대로
    assert tidy_hours("08:00 ~ 16:00 (라스트오더 15:30)") == "08:00 ~ 16:00 (라스트오더 15:30)"


def test_fetch_beauty_is_real_spas_and_spa_stays():
    result = tool.fetch(fake_call([]))
    beauty = result["wellness_beauty.json"]
    assert [(b["title"], b["kind"]) for b in beauty] == [("제주 산방산탄산온천", "spa"), ("바다 스파앤풀빌라", "stay")]
    assert beauty[0]["menu"] == "온천 · 사우나 · 스파" and beauty[0]["price"] is None
    assert "숲속 힐링 스테이" not in [b["title"] for b in beauty]       # '스파' 없는 숙소는 뷰티에 안 넣음
    for i, b in enumerate(beauty, start=1):
        WellnessBeauty(id=i, **b)


def test_spa_tags_drop_shorter_duplicates():
    from transform import spa_tags

    assert spa_tags("산방산 탄산온천 노천탕") == ["탄산온천", "노천탕"]


# ---------- 실제 제주 제품 (이제주몰) ----------
def test_real_products_have_verifiable_fields():
    from schemas import WellnessProduct

    items = json.loads(real_products_path.read_text(encoding="utf-8"))["items"]
    assert len(items) >= 10
    ids = [i["source_id"] for i in items]
    assert len(ids) == len(set(ids))
    for i, item in enumerate(items, start=1):
        p = WellnessProduct(id=i, **{k: v for k, v in item.items() if k != "source"})
        assert p.brand and (p.price is None or p.price > 0) and p.checked_at   # 가격 모름은 null (0 으로 지어내지 않음)
        assert p.buy_url.startswith("https://") and p.buy_url.split("/")[2] in ("mall.ejeju.net", "www.29cm.co.kr", "www.foodspring.co.kr", "www.sonongroad.com", "kokohaa.kr", "www.leescent.com", "mehls.co.kr", "sehwamill.kr", "jeju-flower.kr", "www.betterthansurf.com", "smartstore.naver.com", "happybean.naver.com", "saengdr.com")
        assert p.rating is None   # 지어내지 않음
        # 사진은 판매 페이지에서 확인한 https 주소만, 출처(image_credit)와 함께
        assert (p.image_url is None) == (p.image_credit is None)
        assert p.image_url is None or p.image_url.startswith("https://")


def test_real_mode_reads_real_products_and_sample_stays_sample():
    assert SampleRepo(mode="real").products[0]["brand"]
    assert "brand" not in SampleRepo(mode="sample").products[0]


def test_real_seed_sql_product_columns_have_no_hours():
    from tools.make_wellness_seed import build_real_sql

    data = {name: [] for name, _, _ in __import__("tools.make_wellness_seed", fromlist=["x"]).REAL_TARGETS}
    data["wellness_products.json"] = json.loads(real_products_path.read_text(encoding="utf-8"))["items"]
    sql = build_real_sql(data, "-- m")
    block = sql[sql.index("insert into public.wellness_products"):]
    block = block[: block.index("updated_at = now();")]
    assert "brand, buy_url, checked_at" in block and "hours" not in block and "'ejeju'" in block


def test_real_seed_sql_deletes_products_missing_from_json():
    """합치거나 지운 제품이 DB 에 남지 않도록, json 에 없는 manual · ejeju 제품을 함께 지운다"""
    from tools.make_wellness_seed import build_real_sql

    data = {name: [] for name, _, _ in __import__("tools.make_wellness_seed", fromlist=["x"]).REAL_TARGETS}
    items = json.loads(real_products_path.read_text(encoding="utf-8"))["items"]
    data["wellness_products.json"] = items
    sql = build_real_sql(data, "-- m")
    stale = [l for l in sql.splitlines() if "source_id not in (" in l]
    assert len(stale) == 1 and "'manual', 'ejeju'" in stale[0]
    assert all(f"'{i['source_id']}'" in stale[0] for i in items)


# ---------- 사람이 확인해 더한 곳 (data/manual) ----------
manual_dir = Path(__file__).parent.parent / "data" / "manual"


def test_manual_items_are_valid_and_never_invent_missing_values():
    for name, model in (("wellness_stays.json", WellnessStay), ("wellness_beauty.json", WellnessBeauty),
                        ("wellness_programs.json", WellnessProgram), ("wellness_places.json", WellnessPlace)):
        items = json.loads((manual_dir / name).read_text(encoding="utf-8"))["items"]
        assert items
        for i, item in enumerate(items, start=1):
            m = model(id=i, **{k: v for k, v in item.items() if k != "source"})
            assert item["source"] == "manual" and item["source_id"].startswith("MN-")
            assert m.lat is None and m.lng is None   # 좌표는 공식 자료가 없어 비움 (지도 핀 · 일정 계산에서는 빠짐)


def test_with_manual_appends_once_and_survives_refetch(tmp_path):
    items = [{"source_id": "KT1"}]
    merged = tool.with_manual("wellness_stays.json", items)
    assert merged[0] == {"source_id": "KT1"} and any(i["source_id"].startswith("MN-") for i in merged[1:])
    assert tool.with_manual("wellness_stays.json", merged) == merged           # 두 번 합쳐도 그대로
    assert tool.with_manual("wellness_stays.json", items, tmp_path) == items    # 수작업 파일이 없으면 그대로
    tool.write({"wellness_stays.json": items}, tmp_path / "out", manual_dir)
    saved = json.loads((tmp_path / "out" / "wellness_stays.json").read_text(encoding="utf-8"))["items"]
    assert len(saved) == len(merged)


def test_real_mode_lists_manual_stays_and_spas():
    repo = SampleRepo(mode="real")
    assert {"MN-EGATTOC", "MN-CHUIDASUN", "MN-SURANJAE"} <= {s["source_id"] for s in repo.stays}
    assert "MN-EGATTOC-CENTER" in {p["source_id"] for p in repo.wellness}
    assert {"MN-EGATTOC-LIBRARY", "MN-MUSANG"} <= {p["source_id"] for p in repo.places}
    assert {"MN-HAEMIAN", "MN-SANBANGSAN", "MN-HAEDODI", "MN-HYATT", "MN-SEOULSAUNA"} <= {b["source_id"] for b in repo.beauty}
