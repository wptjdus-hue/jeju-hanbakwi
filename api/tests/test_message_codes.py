"""번역용 코드: 서버가 만드는 문장마다 코드가 함께 오고, 코드로 같은 한국어 문장을 다시 만들 수 있어야 합니다."""

from services import wellness_course, wellness_needs


def test_course_returns_codes_next_to_korean_text(client):
    course = client.post("/wellness/course", json={"energy": 1, "stress": 5, "sleep": 1, "party": "solo"}).json()
    assert course["understood_codes"] == ["course.tired", "course.stressed", "course.sleepless", "course.solo"]
    assert course["understood"] == [wellness_course.MESSAGES[c] for c in course["understood_codes"]]
    assert course["tip_codes"][0] == "tip.official"
    for step in course["steps"]:
        assert step["reason_code"] in wellness_course.MESSAGES
        assert step["reason"] == wellness_course.say(step["reason_code"], **step["reason_params"])
    assert [m["when_code"] for m in course["meals"]] == ["meal.lunch", "meal.break"]


def test_needs_returns_codes_and_intensity_as_code(client):
    result = client.post("/wellness/needs", json={"loneliness": 5, "social_energy": 4, "energy": 1}).json()
    assert result["understood_codes"] == ["needs.low_energy", "needs.lonely"]
    for pick in result["solo"] + result["together"]:
        assert pick["reason_code"] in ("pick.benefit", "pick.rating")
        assert pick["reason_params"]["intensity"] in ("static", "light", "active")   # 코드로 와야 번역 가능
        assert pick["reason"] == wellness_needs.say(pick["reason_code"], pick["reason_params"])


def test_every_message_code_is_unique_across_services():
    assert not set(wellness_course.MESSAGES) & set(wellness_needs.MESSAGES)
