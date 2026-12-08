"""관리자 AI: 글 → 변경안(검사) → 적용. 진짜 Gemini 대신 정해진 답을 돌려주는 가짜를 끼웁니다."""

import json

import pytest

import main
from config import settings
from deps import get_chat_asker
from services.gemini import GeminiKeyError, GeminiUnavailable

ADMIN = {"X-Admin-Token": "test-admin-key"}


@pytest.fixture(autouse=True)
def keys(monkeypatch):
    monkeypatch.setattr(settings, "admin_token", "test-admin-key")
    monkeypatch.setattr(settings, "gemini_api_key", "server-key")


@pytest.fixture
def ai(client):
    """ai.answer 에 넣은 값을 AI 답으로 돌려주고, 받은 질문은 ai.calls 에 남깁니다."""
    class FakeAi:
        answer: object = {"summary": "", "actions": []}
        calls: list = []

        def __call__(self, key, system, contents, **options):
            self.calls.append({"key": key, "system": system, "contents": contents, **options})
            if isinstance(self.answer, Exception):
                raise self.answer
            return (self.answer if isinstance(self.answer, str) else json.dumps(self.answer, ensure_ascii=False)), 10

    fake = FakeAi()
    fake.calls = []
    main.app.dependency_overrides[get_chat_asker] = lambda: fake
    return fake


def plan(client, message="정리해줘"):
    return client.post("/admin/ai/plan", json={"message": message}, headers=ADMIN)


def test_ai_sees_catalog_and_message_with_low_temperature(client, ai, repo):
    plan(client, "제주 당근주스 15000원 추가해줘")
    call = ai.calls[0]
    assert call["key"] == "server-key"
    assert f"#{repo.products[0]['id']} | {repo.products[0]['title']}" in call["system"]
    assert call["contents"][0]["parts"][0]["text"] == "제주 당근주스 15000원 추가해줘"
    assert call["temperature"] < 0.5 and call["max_tokens"] >= 2000


def test_plan_keeps_only_valid_actions_and_saves_nothing(client, ai, repo):
    first = repo.products[0]
    before = [dict(p) for p in repo.products]
    ai.answer = {
        "summary": "당근주스를 만들고 첫 제품 가격을 고쳐요.",
        "actions": [
            {"op": "create", "id": None, "product": {"kind": "tea", "title": "제주 당근주스", "price": 15000, "benefits": ["활력"]}, "reason": "요청"},
            {"op": "update", "id": first["id"], "product": {"price": 9900}, "reason": "가격"},
            {"op": "update", "id": 9999, "product": {"price": 1}},            # 없는 번호 → 버림
            {"op": "delete", "id": first["id"]},                             # 같은 제품 두 번 → 버림
            {"op": "create", "product": {"kind": "wine", "title": "와인"}},   # 규칙 밖 종류 → 버림
            {"op": "create", "product": {"kind": "tea", "title": "효과 틀림", "benefits": ["다이어트"]}},  # 규칙 밖 효과 → 버림
            {"op": "update", "id": repo.products[1]["id"], "product": {}},   # 바뀐 것 없음 → 버림
            {"op": "rename", "id": first["id"]},                             # 모르는 일 → 버림
        ],
    }
    body = plan(client).json()
    assert body["summary"] == "당근주스를 만들고 첫 제품 가격을 고쳐요."
    assert [(a["op"], a["id"]) for a in body["actions"]] == [("create", None), ("update", first["id"])]
    update = body["actions"][1]["product"]
    assert update["price"] == 9900 and update["title"] == first["title"]  # 안 바꾼 칸은 지금 값 그대로
    assert repo.products == before  # plan 은 저장하지 않음


def test_null_text_fields_from_ai_are_treated_as_not_given(client, ai, repo):
    # 실제 Gemini 가 보낸 답: 소개 · 쓰는 법을 null 로 → 버리지 말고 빈 글자 / 지금 값으로
    first = repo.products[0]
    ai.answer = {"actions": [
        {"op": "create", "product": {"kind": "care", "title": "제주 한라봉 비누", "overview": None, "how_to": None,
                                     "benefits": ["기분 전환"], "price": 8000, "brand": None}},
        {"op": "update", "id": first["id"], "product": {"overview": None, "price": None}},
    ]}
    created, updated = plan(client).json()["actions"]
    assert created["product"]["overview"] == "" and created["product"]["price"] == 8000
    assert updated["product"]["overview"] == first["overview"]  # null 글 칸은 안 바꿈
    assert updated["product"]["price"] is None                  # 가격 null 은 '가격 모름'


def test_single_benefit_as_text_becomes_list(client, ai):
    ai.answer = {"actions": [{"op": "create", "product": {"kind": "care", "title": "비누", "benefits": "기분 전환"}}]}
    assert plan(client).json()["actions"][0]["product"]["benefits"] == ["기분 전환"]


def test_gemini_busy_503_is_asked_once_more(monkeypatch):
    import httpx
    from services import gemini
    answers = [httpx.Response(503, text="busy"),
               httpx.Response(200, json={"candidates": [{"content": {"parts": [{"text": "{}"}]}}]})]
    monkeypatch.setattr(gemini.httpx, "post", lambda *a, **k: answers.pop(0))
    assert gemini.ask_gemini("k", "s", [])[0] == "{}"
    monkeypatch.setattr(gemini.httpx, "post", lambda *a, **k: httpx.Response(503, text="busy"))
    with pytest.raises(GeminiUnavailable):
        gemini.ask_gemini("k", "s", [])


def test_plan_caps_at_ten_actions(client, ai):
    ai.answer = {"actions": [{"op": "create", "product": {"kind": "tea", "title": f"차{i}"}} for i in range(15)]}
    assert len(plan(client).json()["actions"]) == 10


def test_plan_with_nothing_to_do(client, ai):
    ai.answer = {"summary": "", "actions": []}
    assert plan(client).json() == {"summary": "바꿀 것이 없어요.", "actions": []}


def test_ai_answer_inside_extra_text_is_still_read(client, ai):
    ai.answer = '알겠어요!\n{"summary": "ok", "actions": []}\n끝'
    assert plan(client).json()["summary"] == "ok"


@pytest.mark.parametrize("answer, status, code", [
    ("JSON 아님", 502, "ai_error"),
    (GeminiUnavailable("down"), 502, "ai_error"),
    (GeminiKeyError(403), 503, "server_key_error"),
])
def test_ai_failures_become_clear_errors(client, ai, answer, status, code):
    ai.answer = answer
    response = plan(client)
    assert response.status_code == status and response.json()["detail"]["code"] == code


def test_no_server_gemini_key(client, ai, monkeypatch):
    monkeypatch.setattr(settings, "gemini_api_key", "")
    response = plan(client)
    assert response.status_code == 503 and response.json()["detail"]["code"] == "no_server_key"
    assert ai.calls == []


def test_ai_needs_admin_key_and_message(client, ai):
    assert client.post("/admin/ai/plan", json={"message": "정리"}).status_code == 401
    assert client.post("/admin/ai/apply", json={"actions": []}, headers={"X-Admin-Token": "wrong"}).status_code == 401
    assert client.post("/admin/ai/plan", json={"message": ""}, headers=ADMIN).status_code == 422
    assert client.post("/admin/ai/plan", json={"message": "가" * 501}, headers=ADMIN).status_code == 422
    assert ai.calls == []


def test_apply_plan_end_to_end(client, ai, repo):
    first, second = repo.products[0], repo.products[1]
    ai.answer = {"actions": [
        {"op": "create", "product": {"kind": "tea", "title": "제주 당근주스", "price": 15000}},
        {"op": "update", "id": first["id"], "product": {"price": 9900}},
        {"op": "delete", "id": second["id"]},
    ]}
    actions = plan(client).json()["actions"]
    result = client.post("/admin/ai/apply", json={"actions": actions}, headers=ADMIN)
    assert result.json() == {"created": 1, "updated": 1, "deleted": 1, "skipped": 0}
    ids = {p["id"]: p for p in repo.products}
    assert ids[first["id"]]["price"] == 9900 and second["id"] not in ids
    made = next(p for p in repo.products if p["title"] == "제주 당근주스")
    assert made["source_id"].startswith("ADM-")


def test_apply_skips_products_deleted_meanwhile_and_rechecks_rules(client, ai, repo):
    gone = {"op": "delete", "id": 9999, "title": "없음", "product": None}
    assert client.post("/admin/ai/apply", json={"actions": [gone]}, headers=ADMIN).json()["skipped"] == 1
    bad = {"op": "create", "product": {"kind": "wine", "title": "와인"}}
    assert client.post("/admin/ai/apply", json={"actions": [bad]}, headers=ADMIN).status_code == 422
    assert client.post("/admin/ai/apply", json={"actions": []}, headers=ADMIN).status_code == 422
