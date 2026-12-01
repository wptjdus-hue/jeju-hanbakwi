"""내 주제(제주 웰니스) 주소와 시드 SQL 만들기."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent / "tools"))

from make_wellness_seed import build_sql, sql_value  # noqa: E402


def test_wellness_meta(client):
    meta = client.get("/wellness/meta").json()
    assert meta["topic"]["title"] == "제주 웰니스 체험 프로그램, 치유 관광"
    assert meta["topic"]["official"].startswith("https://www.data.go.kr/")
    assert [c["id"] for c in meta["categories"]] == ["forest", "sea", "oreum", "tea"]
    assert meta["seasons"] == ["봄", "여름", "가을", "겨울"]
    assert "학습용" in meta["notice"]


def test_wellness_list_has_20_programs(client):
    body = client.get("/wellness").json()
    assert body["total"] == 20 and len(body["items"]) == 20
    first = body["items"][0]
    assert first["title"] == "사려니숲길 숲 명상 걷기"
    assert first["image_url"].startswith("https://images.unsplash.com/")


def test_wellness_filter_by_category(client):
    body = client.get("/wellness", params={"category": "sea"}).json()
    assert body["total"] == 6
    assert {w["category"] for w in body["items"]} == {"sea"}


def test_wellness_season_includes_all_year(client):
    winter = client.get("/wellness", params={"season": "겨울"}).json()["items"]
    assert winter
    assert all("겨울" in w["seasons"] or "사계절" in w["seasons"] for w in winter)
    assert any("사계절" in w["seasons"] for w in winter)


def test_wellness_bad_query_is_rejected(client):
    assert client.get("/wellness", params={"category": "mountain"}).status_code == 422
    assert client.get("/wellness", params={"season": "장마"}).status_code == 422
    assert client.get("/wellness", params={"size": 51}).status_code == 422


def test_wellness_detail_and_404(client):
    assert client.get("/wellness/9").json()["title"] == "함덕 해변 선셋 요가"
    assert client.get("/wellness/999").status_code == 404


def test_seed_sql_escapes_quotes_and_arrays():
    assert sql_value("제주's") == "'제주''s'"
    assert sql_value(["봄", "여름"]) == "array['봄', '여름']::text[]"
    sql = build_sql([{c: "x" for c in ["source_id", "category", "category_label", "title", "program", "address",
                                       "image_url", "image_credit", "overview", "duration", "level", "tel"]}
                     | {"lat": 33.4, "lng": 126.5, "price": 1000, "rating": 4.5, "seasons": ["봄"], "party": ["solo"]}])
    assert "on conflict (source, source_id) do update" in sql
