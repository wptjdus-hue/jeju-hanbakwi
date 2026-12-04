"""뷰티 · 스파 (GET /wellness/beauty): 목록 · 종류 · 혼자/단체 거르기."""


def test_beauty_list_and_filters(client):
    body = client.get("/wellness/beauty").json()
    assert body["total"] == 10
    spa = client.get("/wellness/beauty", params={"kind": "spa"}).json()["items"]
    assert spa and {b["kind"] for b in spa} == {"spa"}
    assert client.get("/wellness/beauty", params={"kind": "stay"}).status_code == 200
    assert client.get("/wellness/beauty", params={"kind": "massage"}).status_code == 422   # 예전 종류는 없음
    group = client.get("/wellness/beauty", params={"party": "group"}).json()["items"]
    assert group and all("group" in b["party"] for b in group)
    assert client.get("/wellness/beauty", params={"kind": "surgery"}).status_code == 422


def test_beauty_route_does_not_clash_with_program_id(client):
    assert client.get("/wellness/beauty").status_code == 200
    assert client.get("/wellness/1").json()["source_id"] == "JW001"


def test_beauty_items_have_price_photo_and_location(client):
    for b in client.get("/wellness/beauty", params={"size": 50}).json()["items"]:
        assert b["price"] > 0 and b["image_url"].startswith("https://")
        assert 33.1 < b["lat"] < 33.6 and 126.1 < b["lng"] < 127.0, b["source_id"]
