"""보안 머리글 (OWASP A05): 모든 응답에 붙고, 로그인 · 관리자 응답은 저장하지 않는다."""

from fastapi.testclient import TestClient

from main import app

client = TestClient(app)


def test_모든_응답에_보안_머리글():
    r = client.get("/health")
    assert r.headers["X-Content-Type-Options"] == "nosniff"
    assert r.headers["X-Frame-Options"] == "DENY"
    assert r.headers["Referrer-Policy"] == "no-referrer"
    assert "no-store" not in r.headers.get("Cache-Control", "")


def test_로그인_관리자_응답은_저장하지_않음():
    # 토큰 · 키가 없어 401 이어도 머리글은 붙어야 합니다
    for path in ["/me/saves", "/admin/check"]:
        r = client.get(path)
        assert r.status_code in (401, 503)
        assert r.headers["Cache-Control"] == "no-store"
        assert r.headers["X-Frame-Options"] == "DENY"
