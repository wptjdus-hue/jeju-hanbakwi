"""챗봇 (POST /chat): 가짜 AI 로 규칙만 시험합니다 (진짜 Gemini 는 부르지 않음)."""

import json

import pytest

import main
from config import settings
from deps import get_chat_asker
from routers import chat as chat_router
from services.gemini import GeminiKeyError

HEAD = {"X-Client-Id": "test-client-0001"}


class FakeAsker:
    def __init__(self, answer=None, error=None):
        self.calls, self.answer, self.error = [], answer, error

    def __call__(self, key, system, contents):
        self.calls.append({"key": key, "system": system, "contents": contents})
        if self.error:
            raise self.error
        return self.answer, 42


GOOD = json.dumps({"answer": "따뜻한 쉼을 골랐어요.", "picks": [
    {"kind": "program", "id": 1, "reason": "숲 걷기 명상"},
    {"kind": "beauty", "id": 1, "reason": "핫스톤"},
    {"kind": "stay", "id": 999, "reason": "없는 숙소"},       # 지어낸 것 → 버림
    {"kind": "program", "id": 1, "reason": "같은 것 다시"},  # 중복 → 버림
    {"kind": "place", "id": 1, "reason": "허브티"},
    {"kind": "stay", "id": 1, "reason": "네 번째는 버림"},
]}, ensure_ascii=False)


@pytest.fixture
def asker(monkeypatch):
    fake = FakeAsker(GOOD)
    main.app.dependency_overrides[get_chat_asker] = lambda: fake
    monkeypatch.setattr(settings, "gemini_api_key", "server-key")
    monkeypatch.setattr(settings, "chat_free_limit", 3)
    chat_router._recent.clear()
    yield fake
    main.app.dependency_overrides.pop(get_chat_asker, None)


def ask(client, message="어깨가 뭉쳤어요", headers=HEAD, **extra):
    return client.post("/chat", json={"message": message, **extra}, headers=headers)


def test_answer_keeps_only_real_items_max_three(client, asker):
    body = ask(client).json()
    assert body["source"] == "ai"
    assert [(p["kind"], p["id"]) for p in body["picks"]] == [("program", 1), ("beauty", 1), ("place", 1)]
    assert body["picks"][0]["title"] == "사려니숲길 숲 명상 걷기"
    # 웰니스 분류도 함께 (화면의 '이대로 하루 코스 만들기'에 씀)
    assert body["picks"][0]["category"] == "forest"
    assert all(p["category"] for p in body["picks"])
    # AI 에게 우리 DB 목록을 함께 줬다
    assert "program:1 | 사려니숲길 숲 명상 걷기" in asker.calls[0]["system"]
    assert asker.calls[0]["key"] == "server-key"


def test_three_free_then_limit_then_own_key(client, asker):
    for i in range(3):
        assert ask(client).json()["usage"]["remaining"] == 2 - i
    r = ask(client)
    assert r.status_code == 429 and r.json()["detail"]["code"] == "free_limit"
    # 다른 기기 id 라도 같은 IP 면 막힘 (브라우저를 지워도 다시 무료가 되지 않게)
    assert ask(client, headers={"X-Client-Id": "another-client-01"}).status_code == 429
    # 본인 키를 넣으면 계속 (그 키로 묻고, 무료 횟수는 늘지 않음)
    r = ask(client, headers={**HEAD, "X-Gemini-Key": "my-own-key"})
    assert r.status_code == 200 and r.json()["usage"]["own_key"] is True
    assert asker.calls[-1]["key"] == "my-own-key"
    assert client.get("/chat/usage", headers=HEAD).json() == {"free_limit": 3, "used": 3, "remaining": 0, "own_key": False}


def test_crisis_goes_straight_to_hotlines_without_ai(client, asker):
    body = ask(client, message="요즘 너무 힘들어서 죽고 싶어요").json()
    assert body["source"] == "care" and body["picks"] == []
    assert [h["number"] for h in body["hotlines"]][:2] == ["119", "109"]
    assert asker.calls == []                       # AI 를 부르지 않음
    assert body["usage"]["used"] == 0              # 무료 횟수도 쓰지 않음
    assert ask(client, message="I want to kill myself", lang="en").json()["source"] == "care"


def test_bad_own_key_and_missing_header_and_limits(client, asker):
    asker.error = GeminiKeyError(400)
    r = ask(client, headers={**HEAD, "X-Gemini-Key": "wrong"})
    assert r.status_code == 400 and r.json()["detail"]["code"] == "bad_key"
    assert ask(client, headers={}).status_code == 400                       # X-Client-Id 없음
    assert ask(client, message="가" * 501).status_code == 422               # 질문이 너무 김
    assert client.post("/chat", json={"message": "안녕", "history": [{"role": "user", "text": "a"}] * 7}, headers=HEAD).status_code == 422


def test_too_fast_and_no_server_key(client, asker, monkeypatch):
    asker.answer = json.dumps({"answer": "네", "picks": []})
    own = {**HEAD, "X-Gemini-Key": "k"}
    assert all(ask(client, headers=own).status_code == 200 for _ in range(10))
    r = ask(client, headers=own)
    assert r.status_code == 429 and r.json()["detail"]["code"] == "too_fast"
    chat_router._recent.clear()
    monkeypatch.setattr(settings, "gemini_api_key", "")
    assert ask(client).json()["detail"]["code"] == "no_server_key"


def test_history_is_sent_as_conversation(client, asker):
    ask(client, history=[{"role": "user", "text": "혼자 가요"}, {"role": "assistant", "text": "좋아요"}])
    roles = [c["role"] for c in asker.calls[0]["contents"]]
    assert roles == ["user", "model", "user"]
