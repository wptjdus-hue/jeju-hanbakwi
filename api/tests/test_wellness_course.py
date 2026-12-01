"""POST /wellness/course — 컨디션 · 선호도로 나만의 웰니스 코스."""

SLOT_ORDER = ["아침", "낮", "저녁"]


def course(client, **body):
    response = client.post("/wellness/course", json=body)
    assert response.status_code == 200, response.text
    return response.json()


def categories(result):
    return [s["program"]["category"] for s in result["steps"]]


def test_default_course_has_three_steps_in_time_order(client):
    result = course(client)
    assert len(result["steps"]) == 3
    slots = [s["slot"] for s in result["steps"]]
    assert slots == sorted(slots, key=SLOT_ORDER.index)
    assert [s["order"] for s in result["steps"]] == [1, 2, 3]
    assert result["steps"][0]["move_km"] == 0
    assert result["total_price"] == sum(s["program"]["price"] for s in result["steps"])
    assert "학습용" in result["notice"]


def test_tired_and_sleepless_gets_gentle_course(client):
    result = course(client, energy=1, stress=4, sleep=1)
    assert "oreum" not in categories(result)                       # 지치면 오름은 뒤로
    assert all(s["slot"] != "아침" for s in result["steps"])         # 잠을 못 자면 이른 아침 빼기
    assert any("지쳐" in note for note in result["understood"])
    assert any("잠" in note for note in result["understood"])


def test_energetic_person_who_likes_oreum_gets_oreum(client):
    result = course(client, energy=5, prefer=["oreum"])
    assert "oreum" in categories(result)


def test_easy_mobility_keeps_only_easy_programs(client):
    result = course(client, mobility="easy", length="long")
    assert result["steps"]
    assert all(s["program"]["level"] == "쉬움" for s in result["steps"])


def test_avoid_and_budget_are_respected(client):
    result = course(client, avoid=["tea"], budget=50000)
    assert "tea" not in categories(result)
    assert result["total_price"] <= 50000


def test_course_spreads_categories(client):
    result = course(client, length="day")
    assert len(set(categories(result))) >= 2


def test_length_and_overnight(client):
    assert len(course(client, length="half")["steps"]) == 2
    day = course(client, length="day", energy=5, prefer=["oreum"])
    assert all(s["program"]["duration"] != "1박" for s in day["steps"])


def test_too_tight_budget_shortens_course_with_tip(client):
    result = course(client, budget=20000, length="long")
    assert len(result["steps"]) < 4
    assert any("부족" in tip for tip in result["tips"])


def test_bad_condition_values_are_rejected(client):
    assert client.post("/wellness/course", json={"energy": 6}).status_code == 422
    assert client.post("/wellness/course", json={"prefer": ["mountain"]}).status_code == 422
    assert client.post("/wellness/course", json={"length": "week"}).status_code == 422
