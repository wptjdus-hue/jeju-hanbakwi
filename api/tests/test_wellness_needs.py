"""POST /wellness/needs — 나에게 필요한 쉼 찾기, 그리고 정적 / 동적 거르기."""

from types import SimpleNamespace

from sample_repo import SampleRepo
from services.wellness_needs import pick_type

BASE = dict(energy=3, tension=3, sleep=3, stress=3, mood=2, interest=2, social_energy=3, loneliness=2)


def needs(client, **changes):
    response = client.post("/wellness/needs", json={**BASE, **changes})
    assert response.status_code == 200, response.text
    return response.json()


def state(**changes):
    return SimpleNamespace(**{**BASE, **changes})


def test_every_program_has_intensity_social_benefits():
    for p in SampleRepo().wellness:
        assert p["intensity"] in {"static", "light", "active"}, p["title"]
        assert p["social"] in {"solo", "together", "both"}, p["title"]
        assert p["benefits"], p["title"]


def test_intensity_filter_and_meta(client):
    meta = client.get("/wellness/meta").json()
    assert [i["label"] for i in meta["intensities"]] == ["정적", "가벼운 동적", "동적"]
    total = 0
    for intensity in ("static", "light", "active"):
        body = client.get("/wellness", params={"intensity": intensity}).json()
        assert body["total"] > 0 and {p["intensity"] for p in body["items"]} == {intensity}
        total += body["total"]
    assert total == 20
    assert client.get("/wellness", params={"intensity": "extreme"}).status_code == 422


def test_types_follow_priority():
    assert pick_type(state(loneliness=5, social_energy=4)) == "connect"
    assert pick_type(state(mood=4)) == "sunlight"
    assert pick_type(state(energy=5, stress=5)) == "release"
    assert pick_type(state(tension=5)) == "body"
    assert pick_type(state(sleep=1)) == "body"
    assert pick_type(state(stress=5)) == "calm"
    assert pick_type(state(social_energy=1)) == "calm"
    assert pick_type(state()) == "balanced"
    # 외로움이 커도 지금 혼자 있고 싶다면 '연결'을 밀어붙이지 않습니다.
    assert pick_type(state(loneliness=5, social_energy=1)) == "calm"


def test_result_splits_solo_and_together(client):
    result = needs(client)
    assert len(result["solo"]) == 3 and len(result["together"]) == 3
    assert all(p["program"]["social"] in {"solo", "both"} for p in result["solo"])
    assert all(p["program"]["social"] in {"together", "both"} for p in result["together"])
    ids = [p["program"]["id"] for p in result["solo"] + result["together"]]
    assert len(ids) == len(set(ids))          # 두 칸에 같은 프로그램이 겹치지 않음
    assert [g["label"] for g in result["gauges"]] == ["몸의 여유", "마음의 여유", "연결이 필요한 정도"]
    assert all(0 <= g["value"] <= 100 for g in result["gauges"])
    assert "진단이 아닙니다" in result["notice"]


def test_tired_and_sleepless_gets_static_rest(client):
    result = needs(client, energy=1, tension=5, sleep=1)
    assert result["type"]["id"] == "body"
    picks = [p["program"] for p in result["solo"] + result["together"]]
    assert all(p["intensity"] != "active" for p in picks)
    assert sum("몸 이완" in p["benefits"] or "수면" in p["benefits"] for p in picks) >= 3


def test_lonely_person_gets_together_programs(client):
    result = needs(client, loneliness=5, social_energy=4)
    assert result["type"]["id"] == "connect"
    together = [p["program"] for p in result["together"]]
    assert sum(p["social"] == "together" for p in together) >= 2
    assert any("관계·소속감" in p["benefits"] for p in together)


def test_low_mood_starts_with_gentle_walks_not_workouts(client):
    result = needs(client, mood=5, interest=4)
    assert result["type"]["id"] == "sunlight"
    assert result["solo"][0]["program"]["intensity"] == "light"
    assert sum(p["program"]["intensity"] == "active" for p in result["solo"]) <= 1


def test_body_type_fills_together_column_with_relaxing_programs(client):
    together = [p["program"] for p in needs(client, energy=1, tension=5, sleep=1)["together"]]
    assert all(p["intensity"] != "active" for p in together)
    assert any("몸 이완" in p["benefits"] for p in together)


def test_care_message_only_when_mood_and_interest_are_very_low(client):
    assert needs(client)["care"] is None
    assert needs(client, mood=4, interest=4)["care"] is None
    care = needs(client, mood=5, interest=5)["care"]
    assert care and any("1577-0199" in c for c in care["contacts"])


def test_course_hint_can_be_sent_to_course(client):
    hint = needs(client, stress=5)["course_hint"]
    assert hint["stress"] == 5 and 1 <= len(hint["prefer"]) <= 2
    assert client.post("/wellness/course", json=hint).status_code == 200


def test_bad_answers_are_rejected(client):
    assert client.post("/wellness/needs", json={**BASE, "mood": 6}).status_code == 422
    assert client.post("/wellness/needs", json={**BASE, "loneliness": 0}).status_code == 422
