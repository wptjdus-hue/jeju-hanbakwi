"""관리자 제품 CRUD · 제품 목록 검색 · 커서 페이지네이션."""

import pytest

from config import settings
from repo import clean_search, cursor_page

ADMIN = {"X-Admin-Token": "test-admin-key"}
NEW = {"kind": "tea", "title": "제주 귤피차", "benefits": ["마음 안정"], "price": 12000}


@pytest.fixture(autouse=True)
def admin_key(monkeypatch):
    monkeypatch.setattr(settings, "admin_token", "test-admin-key")


def all_products(client, **params):
    """next_cursor 를 따라가며 끝까지 받아 옵니다 (화면의 '더 보기'와 같은 순서)."""
    items, cursor = [], None
    while True:
        body = client.get("/wellness/products", params={**params, **({"cursor": cursor} if cursor else {})}).json()
        items += body["items"]
        cursor = body["next_cursor"]
        if cursor is None:
            return items


# ---------- 커서 페이지네이션 ----------
def test_cursor_pages_do_not_overlap_and_cover_all(client):
    first = client.get("/wellness/products", params={"limit": 5}).json()
    assert len(first["items"]) == 5 and first["next_cursor"] == first["items"][-1]["id"]
    second = client.get("/wellness/products", params={"limit": 5, "cursor": first["next_cursor"]}).json()
    assert second["items"][0]["id"] > first["next_cursor"]
    ids = [p["id"] for p in all_products(client, limit=4)]
    assert ids == sorted(set(ids)) and len(ids) == 14


def test_cursor_stays_correct_after_delete(client):
    """offset 이었다면 앞쪽 제품을 지운 뒤 다음 쪽에서 하나를 건너뛰었을 상황"""
    first = client.get("/wellness/products", params={"limit": 5}).json()
    client.delete(f"/admin/products/{first['items'][0]['id']}", headers=ADMIN)
    second = client.get("/wellness/products", params={"limit": 5, "cursor": first["next_cursor"]}).json()
    assert second["items"][0]["id"] == first["next_cursor"] + 1


def test_cursor_and_limit_are_checked(client):
    assert client.get("/wellness/products", params={"limit": 51}).status_code == 422
    assert client.get("/wellness/products", params={"cursor": 0}).status_code == 422


def test_cursor_page_helper():
    rows = [{"id": i} for i in range(1, 5)]
    assert cursor_page(rows, 3) == (rows[:3], 3)
    assert cursor_page(rows, 4) == (rows, None)


# ---------- 검색 ----------
def test_search_by_word_with_filters(client, repo):
    word = repo.products[0]["title"][:2]
    found = all_products(client, q=word)
    assert found and all(word in p["title"] + p["overview"] + (p.get("brand") or "") for p in found)
    assert client.get("/wellness/products", params={"q": "없는제품이름xyz"}).json() == {"items": [], "next_cursor": None, "limit": 20}
    assert client.get("/wellness/products", params={"q": "a" * 51}).status_code == 422


def test_search_strips_postgrest_characters():
    assert clean_search("귤,id.gt.0)(%*") == "귤id.gt.0"
    assert clean_search(None) == ""


# ---------- 관리자 확인 ----------
def test_admin_needs_right_key(client):
    assert client.get("/admin/check").status_code == 401
    assert client.get("/admin/check", headers={"X-Admin-Token": "wrong"}).status_code == 401
    assert client.post("/admin/products", json=NEW).status_code == 401
    assert client.get("/admin/check", headers=ADMIN).json() == {"ok": True}


def test_admin_off_without_server_key(client, monkeypatch):
    monkeypatch.setattr(settings, "admin_token", "")
    assert client.get("/admin/check", headers=ADMIN).status_code == 503


# ---------- 만들기 · 고치기 · 지우기 ----------
def test_admin_create_update_delete(client):
    created = client.post("/admin/products", json=NEW, headers=ADMIN)
    assert created.status_code == 201
    product = created.json()
    assert product["source_id"].startswith("ADM-") and product["checked_at"]
    assert any(p["id"] == product["id"] for p in all_products(client, q="귤피차"))

    changed = client.put(f"/admin/products/{product['id']}", json={**NEW, "title": "제주 귤피차 큰 병", "price": None}, headers=ADMIN)
    assert changed.status_code == 200 and changed.json()["title"] == "제주 귤피차 큰 병" and changed.json()["price"] is None

    assert client.delete(f"/admin/products/{product['id']}", headers=ADMIN).status_code == 204
    assert not any(p["id"] == product["id"] for p in all_products(client))


def test_admin_missing_product_is_404(client):
    assert client.put("/admin/products/9999", json=NEW, headers=ADMIN).status_code == 404
    assert client.delete("/admin/products/9999", headers=ADMIN).status_code == 404


@pytest.mark.parametrize("bad", [
    {"title": ""},
    {"kind": "wine"},
    {"benefits": ["다이어트"]},
    {"price": -1},
    {"buy_url": "javascript:alert(1)"},
])
def test_admin_rejects_bad_input(client, bad):
    assert client.post("/admin/products", json={**NEW, **bad}, headers=ADMIN).status_code == 422


def test_sample_mode_remembers_while_server_runs():
    """DB 없이 도는 서버는 요청마다 저장소를 새로 만들지만, 고친 제품은 서버가 켜져 있는 동안 남아야 합니다."""
    from sample_repo import SampleRepo
    made = SampleRepo().create_product({**NEW, "source_id": "ADM-test"})
    try:
        assert any(p["id"] == made["id"] for p in SampleRepo().products)
    finally:
        assert SampleRepo().delete_product(made["id"])
    assert not any(p["id"] == made["id"] for p in SampleRepo().products)
