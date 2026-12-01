"""GET /wellness/stays — 웰니스 프로그램을 운영하는 숙소."""

from sample_repo import SampleRepo


def test_stays_list(client):
    body = client.get("/wellness/stays").json()
    assert body["total"] == 8 and len(body["items"]) == 8
    first = body["items"][0]
    assert first["title"] == "삼나무숲 웰니스 스테이"
    assert first["program_ids"] == ["JW001", "JW003"]
    assert first["image_url"].startswith("https://images.unsplash.com/")


def test_stays_filter_by_category(client):
    sea = client.get("/wellness/stays", params={"category": "sea"}).json()
    assert sea["total"] == 3
    assert {s["category"] for s in sea["items"]} == {"sea"}
    assert client.get("/wellness/stays", params={"category": "mountain"}).status_code == 422


def test_stay_detail_includes_programs(client):
    stay = client.get("/wellness/stays/1").json()
    assert [p["source_id"] for p in stay["programs"]] == ["JW001", "JW003"]
    assert stay["programs"][0]["title"] == "사려니숲길 숲 명상 걷기"
    assert client.get("/wellness/stays/999").status_code == 404


def test_stays_route_does_not_clash_with_program_id(client):
    # /wellness/stays 가 /wellness/{program_id} 로 잘못 가지 않는지
    assert client.get("/wellness/stays").status_code == 200
    assert client.get("/wellness/1").json()["source_id"] == "JW001"


def test_every_stay_program_exists():
    repo = SampleRepo()
    known = {w["source_id"] for w in repo.wellness}
    for stay in repo.stays:
        assert stay["program_ids"], stay["title"]
        assert set(stay["program_ids"]) <= known, stay["title"]
