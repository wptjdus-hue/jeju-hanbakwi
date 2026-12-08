"""로그인한 사람의 찜 · 장바구니 (/me). 로그인 확인(get_current_user)은 가짜 사용자로 바꿔 끼웁니다."""

import httpx
import pytest

import main
from config import settings
from deps import get_current_user
from schemas import MAX_CART_LINES, MAX_FAVORITES, User
from services import auth

ALICE = User(id="00000000-0000-0000-0000-00000000000a", email="alice@example.com")
BOB = User(id="00000000-0000-0000-0000-00000000000b", email="bob@example.com")


def login_as(user: User):
    main.app.dependency_overrides[get_current_user] = lambda: user


@pytest.fixture
def alice(client):
    login_as(ALICE)
    return client


# ---------- 문지기 ----------

def test_sample_mode_login_is_off(client):
    # 테스트는 Supabase 주소를 비워 둡니다(conftest) → 로그인 기능 꺼짐
    assert client.get("/me").status_code == 503


@pytest.fixture
def with_supabase(monkeypatch):
    monkeypatch.setattr(settings, "supabase_url", "https://example.supabase.co")
    monkeypatch.setattr(settings, "supabase_service_role_key", "test-key")


def test_no_token_is_401(client, with_supabase):
    assert client.get("/me/saves").status_code == 401
    assert client.get("/me/saves", headers={"Authorization": "Basic abc"}).status_code == 401


def test_bad_token_is_401(client, with_supabase, monkeypatch):
    monkeypatch.setattr(auth, "verify_token", lambda token: None)
    assert client.get("/me", headers={"Authorization": "Bearer nope"}).status_code == 401


def test_good_token_gives_user_from_supabase(client, with_supabase, monkeypatch):
    seen = []
    monkeypatch.setattr(auth, "verify_token", lambda token: seen.append(token) or ALICE)
    res = client.get("/me", headers={"Authorization": "Bearer good-token"})
    assert res.status_code == 200
    assert res.json() == {"id": ALICE.id, "email": ALICE.email}
    assert seen == ["good-token"]


def test_supabase_down_is_503(client, with_supabase, monkeypatch):
    def down(token):
        raise auth.AuthUnavailable()
    monkeypatch.setattr(auth, "verify_token", down)
    assert client.get("/me", headers={"Authorization": "Bearer t"}).status_code == 503


def test_verify_token_reads_supabase_answer(with_supabase, monkeypatch):
    class FakeHttp:
        def __init__(self, status, body=None):
            self.status, self.body = status, body or {}

        def get(self, url, headers):
            assert url == "https://example.supabase.co/auth/v1/user"
            assert headers["Authorization"] == "Bearer t"
            return httpx.Response(self.status, json=self.body)

    monkeypatch.setattr(auth, "_http", FakeHttp(200, {"id": "u1", "email": "a@b.c"}))
    assert auth.verify_token("t") == User(id="u1", email="a@b.c")
    monkeypatch.setattr(auth, "_http", FakeHttp(401))
    assert auth.verify_token("t") is None
    monkeypatch.setattr(auth, "_http", FakeHttp(503))
    with pytest.raises(auth.AuthUnavailable):
        auth.verify_token("t")


# ---------- 찜 ----------

def test_empty_saves(alice):
    assert alice.get("/me/saves").json() == {"favorites": [], "cart": {}}


def test_add_and_remove_favorite(alice):
    assert alice.put("/me/favorites/stay:3").status_code == 204
    assert alice.put("/me/favorites/place:KT2862094").status_code == 204
    assert alice.put("/me/favorites/stay:3").status_code == 204   # 두 번 찜해도 한 번
    assert alice.get("/me/saves").json()["favorites"] == ["stay:3", "place:KT2862094"]
    assert alice.delete("/me/favorites/stay:3").status_code == 204
    assert alice.delete("/me/favorites/stay:3").status_code == 204  # 없어도 204
    assert alice.get("/me/saves").json()["favorites"] == ["place:KT2862094"]


def test_favorite_key_shape_is_checked(alice):
    assert alice.put("/me/favorites/hotel:1").status_code == 422
    assert alice.put("/me/favorites/stay:").status_code == 422
    assert alice.put("/me/favorites/stay:" + "x" * 65).status_code == 422


def test_favorite_key_may_contain_slash(alice):
    assert alice.put("/me/favorites/spot:a%2Fb").status_code == 204
    assert alice.get("/me/saves").json()["favorites"] == ["spot:a/b"]


def test_users_do_not_see_each_other(client):
    login_as(ALICE)
    client.put("/me/favorites/stay:1")
    client.put("/me/cart/P-1", json={"qty": 2})
    login_as(BOB)
    assert client.get("/me/saves").json() == {"favorites": [], "cart": {}}
    client.delete("/me/favorites/stay:1")          # 밥이 지워도
    client.put("/me/cart/P-1", json={"qty": 0})
    login_as(ALICE)
    assert client.get("/me/saves").json() == {"favorites": ["stay:1"], "cart": {"P-1": 2}}  # 앨리스 것은 그대로


def test_favorite_limit(alice, repo):
    repo.user_favorites[ALICE.id] = [f"stay:{i}" for i in range(MAX_FAVORITES)]
    assert alice.put("/me/favorites/stay:0").status_code == 204   # 이미 있는 것은 괜찮음
    assert alice.put("/me/favorites/stay:new").status_code == 400


# ---------- 장바구니 ----------

def test_cart_qty(alice):
    assert alice.put("/me/cart/JP-001", json={"qty": 2}).json() == {"product_id": "JP-001", "qty": 2}
    alice.put("/me/cart/JP-002", json={"qty": 1})
    alice.put("/me/cart/JP-001", json={"qty": 5})
    assert alice.get("/me/saves").json()["cart"] == {"JP-001": 5, "JP-002": 1}
    assert alice.put("/me/cart/JP-001", json={"qty": 0}).json() == {"product_id": "JP-001", "qty": 0}
    assert alice.get("/me/saves").json()["cart"] == {"JP-002": 1}


def test_cart_qty_range(alice):
    assert alice.put("/me/cart/JP-001", json={"qty": 100}).status_code == 422
    assert alice.put("/me/cart/JP-001", json={"qty": -1}).status_code == 422


def test_cart_line_limit(alice, repo):
    repo.user_cart[ALICE.id] = {f"P-{i}": 1 for i in range(MAX_CART_LINES)}
    assert alice.put("/me/cart/P-0", json={"qty": 3}).status_code == 200   # 있던 줄 수량 바꾸기는 괜찮음
    assert alice.put("/me/cart/P-new", json={"qty": 1}).status_code == 400


# ---------- 합치기 ----------

def test_merge_browser_saves(alice):
    alice.put("/me/favorites/stay:1")
    alice.put("/me/cart/A", json={"qty": 3})
    body = {"favorites": ["program:2", "stay:1"], "cart": {"A": 1, "B": 2}}
    res = alice.post("/me/saves/merge", json=body)
    assert res.status_code == 200
    expected = {"favorites": ["stay:1", "program:2"], "cart": {"A": 3, "B": 2}}  # 계정 것이 앞, 수량은 큰 쪽
    assert res.json() == expected
    assert alice.post("/me/saves/merge", json=body).json() == expected   # 두 번 보내도 같음
    assert alice.get("/me/saves").json() == expected


def test_merge_rejects_bad_shape(alice):
    assert alice.post("/me/saves/merge", json={"favorites": ["nope"]}).status_code == 422
    assert alice.post("/me/saves/merge", json={"cart": {"A": 0}}).status_code == 422
    assert alice.get("/me/saves").json() == {"favorites": [], "cart": {}}   # 하나라도 틀리면 아무것도 저장 안 함


def test_merge_over_limit_saves_nothing(alice, repo):
    repo.user_favorites[ALICE.id] = [f"stay:{i}" for i in range(MAX_FAVORITES)]
    res = alice.post("/me/saves/merge", json={"favorites": ["program:1"], "cart": {"A": 1}})
    assert res.status_code == 400
    assert alice.get("/me/saves").json()["cart"] == {}
