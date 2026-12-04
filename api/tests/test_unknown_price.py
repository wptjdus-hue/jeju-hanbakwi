"""실제 데이터(한국관광공사)처럼 요금 · 평점을 모르는(None) 프로그램도 잘 다루는지."""

from sample_repo import SampleRepo
from schemas import NeedsRequest, WellnessCourseRequest
from services.chat import _won, catalog
from services.wellness_course import make_course
from services.wellness_needs import score as needs_score
from services.wellness_needs import pick_type


def unknown_programs():
    # 요금 · 평점을 지운 프로그램: 실제 데이터와 같은 모양
    return [{**p, "price": None, "rating": None} for p in SampleRepo().wellness]


def test_won_says_unknown_not_free():
    assert _won(None) == "요금 모름"
    assert _won(0) == "0원"
    assert _won(15000) == "15000원"


def test_catalog_with_unknown_prices_does_not_crash():
    stays = [{**s, "price_per_night": None} for s in SampleRepo().stays]
    text, _ = catalog(unknown_programs()[:2], stays[:1], [], [])
    assert "요금 모름" in text
    assert "None" not in text


def test_course_counts_unknown_prices_and_keeps_budget():
    result = make_course(unknown_programs(), WellnessCourseRequest(budget=0))
    assert result["steps"], "요금을 모르는 곳은 예산 때문에 빠지지 않아야 합니다"
    assert result["total_price"] == 0
    assert result["price_unknown"] == len(result["steps"])
    for step in result["steps"]:
        assert "None" not in step["reason"]


def test_needs_reason_without_rating_is_fit():
    r = NeedsRequest()
    program = {**unknown_programs()[0], "benefits": []}
    _, (code, params) = needs_score(program, r, pick_type(r))
    assert code == "pick.fit"
    assert "rating" not in params
