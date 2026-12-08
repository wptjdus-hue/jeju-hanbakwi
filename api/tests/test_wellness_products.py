"""집에서 이어 가는 웰니스 제품: 목록 · 거르기 · 쉼 찾기 결과의 제품 추천."""

from types import SimpleNamespace

from sample_repo import SampleRepo
from services.wellness_products import recommend_products, wanted_benefits

BASE = dict(energy=3, tension=3, sleep=3, stress=3, mood=2, interest=2, social_energy=3, loneliness=2)


def state(**changes):
    return SimpleNamespace(**{**BASE, **changes})


def test_products_list_and_filters(client):
    body = client.get("/wellness/products", params={"limit": 50}).json()
    assert len(body["items"]) == 14 and body["next_cursor"] is None
    sleep = client.get("/wellness/products", params={"benefit": "수면"}).json()
    assert sleep["items"] and all("수면" in p["benefits"] for p in sleep["items"])
    tea = client.get("/wellness/products", params={"kind": "tea"}).json()
    assert {p["kind"] for p in tea["items"]} == {"tea"}
    assert client.get("/wellness/products", params={"kind": "wine"}).status_code == 422
    assert client.get("/wellness/products", params={"benefit": "다이어트"}).status_code == 422


def test_products_route_does_not_clash_with_program_id(client):
    assert client.get("/wellness/products").status_code == 200
    assert client.get("/wellness/1").json()["source_id"] == "JW001"
    assert client.get("/wellness/stays/1").status_code == 200


def test_needs_result_has_four_products_of_different_kinds(client):
    result = client.post("/wellness/needs", json=BASE).json()
    products = [p["product"] for p in result["products"]]
    assert len(products) == 4
    assert len({p["kind"] for p in products}) == 4
    assert all(p["reason_code"].startswith("product.") for p in result["products"])


def test_sleepless_and_tense_get_sleep_and_relax_products():
    repo = SampleRepo()
    picks = recommend_products(repo.products, state(sleep=1, tension=5, energy=1), "body")
    benefits = [b for p in picks for b in p["product"]["benefits"]]
    assert benefits.count("수면") >= 2 and "몸 이완" in benefits
    assert all(p["product"]["social"] != "together" for p in picks)


def test_lonely_person_gets_a_together_product_first():
    picks = recommend_products(SampleRepo().products, state(loneliness=5, social_energy=4), "connect")
    assert picks[0]["product"]["social"] == "together"
    assert picks[0]["reason_code"] == "product.together"


def test_wanted_benefits_put_condition_first():
    assert wanted_benefits(state(sleep=1), "balanced")[0] == "수면"
    assert wanted_benefits(state(mood=5), "sunlight")[0] == "기분 전환"
