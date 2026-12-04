"""지도에서 찾은 에스테틱 · 마사지 (GET /wellness/beauty/live): 카카오는 가짜로 바꿔 시험합니다. 저장하지 않습니다."""

import pytest

from config import settings
from services import kakao_local


def doc(name, address="제주특별자치도 제주시 연동 1", category="가정,생활 > 이미용 > 피부관리", **extra):
    return {"id": "1", "place_name": name, "category_name": category, "road_address_name": address,
            "address_name": address, "phone": "064-000-0000", "x": "126.5", "y": "33.5",
            "place_url": "http://place.map.kakao.com/1", **extra}


@pytest.fixture
def fake_kakao(monkeypatch):
    calls = []

    def fake(query, page, size):
        calls.append((query, page, size))
        return {"documents": [
            doc("제주 에스테틱 A"),
            doc("서울 에스테틱 B", address="서울특별시 강남구 1"),          # 제주가 아니면 뺌
            doc("제주 카페", category="음식점 > 카페"),                      # 엉뚱한 가게는 뺌
            {"id": "9", "place_name": "좌표 없음 피부관리", "category_name": "피부관리"},  # 좌표가 없으면 뺌
        ], "meta": {"is_end": False}}

    monkeypatch.setattr(kakao_local, "kakao_call", fake)
    return calls


def test_live_returns_only_jeju_beauty_places(client, fake_kakao):
    body = client.get("/wellness/beauty/live", params={"kind": "esthetic"}).json()
    assert body["available"] is True and body["has_more"] is True
    assert [p["name"] for p in body["items"]] == ["제주 에스테틱 A"]
    first = body["items"][0]
    assert first["category"] == "피부관리" and first["phone"] == "064-000-0000" and first["lat"] == 33.5
    assert fake_kakao == [("제주 에스테틱", 1, 15)]


def test_live_page_is_passed_to_kakao(client, fake_kakao):
    client.get("/wellness/beauty/live", params={"page": 2})
    assert fake_kakao == [("제주 에스테틱", 2, 15)]


def test_live_validates_inputs(client):
    assert client.get("/wellness/beauty/live", params={"kind": "surgery"}).status_code == 422
    assert client.get("/wellness/beauty/live", params={"kind": "massage"}).status_code == 422   # 마사지는 일부러 뺌
    assert client.get("/wellness/beauty/live", params={"page": 4}).status_code == 422
    assert client.get("/wellness/beauty/live", params={"page": 0}).status_code == 422


def test_live_without_key_is_not_an_error(client, monkeypatch):
    monkeypatch.setattr(settings, "kakao_rest_api_key", "")
    body = client.get("/wellness/beauty/live").json()
    assert body == {"kind": "esthetic", "page": 1, "items": [], "has_more": False, "available": False}


def test_live_kakao_failure_is_not_an_error(client, monkeypatch):
    def boom(query, page, size):
        raise kakao_local.LiveUnavailable("카카오가 403 로 답했어요")

    monkeypatch.setattr(kakao_local, "kakao_call", boom)
    assert client.get("/wellness/beauty/live").json()["available"] is False


def test_live_route_does_not_clash_with_beauty_list(client):
    assert client.get("/wellness/beauty").json()["total"] == 10


def test_error_text_never_contains_the_key(monkeypatch):
    import httpx

    monkeypatch.setattr(settings, "kakao_rest_api_key", "SECRET-KEY-VALUE")

    def raise_error(*args, **kwargs):
        raise httpx.ConnectError("boom SECRET-KEY-VALUE")

    monkeypatch.setattr(httpx, "get", raise_error)
    with pytest.raises(kakao_local.LiveUnavailable) as caught:
        kakao_local.kakao_call("제주 에스테틱", 1, 15)
    assert "SECRET-KEY-VALUE" not in str(caught.value)
