"""마음 돌봄 (GET /care): 공공 상담 전화 · 제주 공공 상담센터."""

import json
import re
from pathlib import Path

DATA = json.loads((Path(__file__).parent.parent / "data" / "care_centers.json").read_text(encoding="utf-8"))


def test_care_returns_hotlines_centers_and_notice(client):
    body = client.get("/care").json()
    # 긴급 전화는 늘 같은 순서로 4개 (119 가 맨 앞)
    assert [h["number"] for h in body["hotlines"]] == ["119", "109", "1577-0199", "1388"]
    assert body["centers"] and len(body["centers"]) == len(DATA["items"])
    assert "진단" in body["notice"]
    assert body["verified_on"] == DATA["verified_on"]
    assert all(s.startswith("https://") for s in body["sources"])


def test_care_filter_by_kind(client):
    for kind in ["mental", "addiction", "youth"]:
        centers = client.get("/care", params={"kind": kind}).json()["centers"]
        assert centers and {c["kind"] for c in centers} == {kind}
    assert client.get("/care", params={"kind": "private"}).status_code == 422


def test_care_centers_data_is_complete_and_honest():
    """전화번호는 모두 있고, 좌표는 둘 다 있거나 둘 다 없음(한쪽만 있는 반쪽 좌표 금지), 좌표는 제주 안."""
    for c in DATA["items"]:
        assert re.fullmatch(r"\d{2,4}-\d{3,4}-\d{4}", c["tel"]), c["source_id"]
        assert (c["lat"] is None) == (c["lng"] is None), c["source_id"]
        if c["lat"] is not None:
            assert 33.1 < c["lat"] < 33.6 and 126.1 < c["lng"] < 127.0, c["source_id"]
        assert c["kind"] in {"mental", "addiction", "youth"}
