"""샘플 모드: DB 연결 정보가 없으면 api/data 의 JSON 으로 동작합니다. (인터넷 배포용)"""

from fastapi.testclient import TestClient

import main
from repo import get_repo
from sample_repo import SampleRepo


def sample_client():
    # conftest 의 client 와 달리 가짜 DB 를 끼우지 않습니다 → 진짜 get_repo 가 고른 저장소로 동작
    main.app.dependency_overrides.clear()
    return TestClient(main.app)


def test_without_db_keys_uses_sample_repo():
    assert isinstance(get_repo(), SampleRepo)   # conftest 가 키를 비워 둡니다


def test_sample_mode_serves_spots_and_wellness():
    client = sample_client()
    assert client.get("/spots").json()["total"] == 12
    assert client.get("/spots/1").json()["title"] == "성산일출봉"
    wellness = client.get("/wellness").json()
    assert wellness["total"] == 20
    assert client.get("/wellness", params={"category": "sea"}).json()["total"] == 6
    assert client.get("/wellness/9").json()["title"] == "함덕 해변 선셋 요가"
    assert client.get("/wellness/999").status_code == 404


def test_cors_allows_local_and_my_vercel_web_only():
    client = sample_client()

    def allowed(origin):
        r = client.options("/wellness", headers={"Origin": origin, "Access-Control-Request-Method": "GET"})
        return r.headers.get("access-control-allow-origin") == origin

    assert allowed("http://localhost:3000")
    assert allowed("https://jeju-hanbakwi-wellness.vercel.app")
    assert allowed("https://jeju-hanbakwi-wellness-njd8ypv8b-myjeju.vercel.app")
    assert not allowed("https://evil.example.com")
    assert not allowed("https://jeju-hanbakwi-wellness.vercel.app.evil.com")


def test_sample_mode_makes_course():
    course = sample_client().post("/wellness/course", json={"energy": 1, "sleep": 1}).json()
    assert len(course["steps"]) == 3
