"""웰니스 카페 · 식당, 그리고 혼자(solo) / 단체(group) 거르기."""

from sample_repo import SampleRepo
from services.wellness_course import pick_meals


def test_meta_has_parties_and_place_kinds(client):
    meta = client.get("/wellness/meta").json()
    assert meta["parties"] == [{"id": "solo", "label": "혼자"}, {"id": "group", "label": "단체"}]
    assert [k["id"] for k in meta["place_kinds"]] == ["cafe", "restaurant"]


def test_places_list_and_kind_filter(client):
    body = client.get("/wellness/places").json()
    assert body["total"] == 10
    cafes = client.get("/wellness/places", params={"kind": "cafe"}).json()
    restaurants = client.get("/wellness/places", params={"kind": "restaurant"}).json()
    assert cafes["total"] == 5 and restaurants["total"] == 5
    assert {p["kind_label"] for p in cafes["items"]} == {"카페"}
    assert client.get("/wellness/places", params={"kind": "bar"}).status_code == 422


def test_party_filter_on_every_list(client):
    for path in ("/wellness", "/wellness/stays", "/wellness/places"):
        everyone = client.get(path).json()["total"]
        solo = client.get(path, params={"party": "solo"}).json()
        group = client.get(path, params={"party": "group"}).json()
        assert all("solo" in x["party"] for x in solo["items"]), path
        assert all("group" in x["party"] for x in group["items"]), path
        assert 0 < solo["total"] < everyone and 0 < group["total"] < everyone, path
    assert client.get("/wellness", params={"party": "family"}).status_code == 422


def test_course_respects_party_and_suggests_meals(client):
    for party in ("solo", "group"):
        course = client.post("/wellness/course", json={"party": party}).json()
        assert course["steps"], party
        assert all(party in s["program"]["party"] for s in course["steps"]), party
        kinds = [m["place"]["kind"] for m in course["meals"]]
        assert kinds == ["restaurant", "cafe"], party
        assert all(party in m["place"]["party"] for m in course["meals"]), party
        assert any(("혼자" if party == "solo" else "단체") in note for note in course["understood"])


def test_course_without_party_still_suggests_meals(client):
    course = client.post("/wellness/course", json={}).json()
    assert len(course["meals"]) == 2
    assert all(m["move_km"] >= 0 for m in course["meals"])


def test_pick_meals_chooses_nearest_and_handles_empty():
    repo = SampleRepo()
    seongsan = next(w for w in repo.wellness if w["source_id"] == "JW011")   # 성산 일출 명상
    meals = pick_meals(repo.places, [seongsan])
    assert meals[0]["place"]["title"] == "성산 포케 & 샐러드"   # 성산에서 가장 가까운 식당
    assert pick_meals(repo.places, []) == []
    assert pick_meals([], [seongsan]) == []
