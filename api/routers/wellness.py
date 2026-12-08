"""내 주제 주소: 제주 웰니스 체험 프로그램, 치유 관광. 선택지, 목록(거르기 · 쪽 나눔), 상세. 누구나 볼 수 있습니다.

  GET /wellness/meta                         주제 요약 · 분류 · 계절 · 학습용 안내 글
  GET /wellness?category=sea&season=여름      목록 (category, season 은 없어도 됨)
  GET /wellness/{id}                         한 프로그램
  GET /wellness/stays?category=sea           웰니스 프로그램을 운영하는 숙소 목록
  GET /wellness/stays/{id}                   숙소 하나 + 운영하는 프로그램
  GET /wellness/places?kind=cafe&party=solo  웰니스 카페 · 식당 목록
  (목록 세 곳 모두 party=solo|group 으로 혼자 · 단체에 맞는 것만 거를 수 있습니다)
  POST /wellness/needs                      나에게 필요한 쉼 찾기 (몸 · 마음 · 관계 → 유형 + 혼자/함께 추천 + 집에서 쓰는 제품, 저장 안 함)
  GET /wellness/products?benefit=수면&q=귤&cursor=20&limit=20   집에서 이어 가는 웰니스 제품 · 검색 (커서 페이지네이션)
  POST /wellness/course                     컨디션 · 선호도로 나만의 웰니스 코스 (일은 services/wellness_course.py)
  GET /wellness/beauty?kind=spa&party=solo       뷰티 · 스파 (온천·스파 · 스파 숙소)
  GET /wellness/beauty/live?kind=esthetic&page=1 지도에서 찾은 제주 에스테틱 · 피부관리 (카카오맵 실시간 검색, 저장 안 함)
"""

from fastapi import APIRouter, Depends, HTTPException, Query

from constants import (
    INTENSITIES,
    PARTIES,
    PLACE_KINDS,
    SEASONS,
    SOCIALS,
    WELLNESS_CATEGORIES,
    WELLNESS_NOTICE,
    WELLNESS_TOPIC,
)
from repo import get_repo
from schemas import (
    BeautyKind,
    LiveKind,
    LivePlaceList,
    WellnessBeautyList,
    Benefit,
    Intensity,
    ProductKind,
    WellnessProductList,
    NeedsRequest,
    NeedsResult,
    Party,
    PlaceKind,
    Season,
    WellnessPlaceList,
    WellnessCategoryId as Category,
    WellnessCourse,
    WellnessCourseRequest,
    WellnessList,
    WellnessMeta,
    WellnessProgram,
    WellnessStayDetail,
    WellnessStayList,
)
from services.kakao_local import MAX_PAGE, LiveUnavailable, search_live
from services.wellness_course import make_course, pick_meals
from services.wellness_needs import recommend
from services.wellness_products import recommend_products

router = APIRouter(prefix="/wellness", tags=["제주 웰니스 체험 프로그램, 치유 관광"])


@router.get("/meta", response_model=WellnessMeta)
def wellness_meta():
    return {"topic": WELLNESS_TOPIC, "categories": WELLNESS_CATEGORIES, "seasons": SEASONS,
            "parties": PARTIES, "place_kinds": PLACE_KINDS, "intensities": INTENSITIES, "socials": SOCIALS,
            "notice": WELLNESS_NOTICE}


PARTY_QUERY = Query(default=None, description="solo 혼자 · group 단체")


@router.get("", response_model=WellnessList)
def list_wellness(
    category: Category | None = Query(default=None, description="forest · sea · oreum · tea"),
    season: Season | None = Query(default=None, description="봄 · 여름 · 가을 · 겨울 ('사계절' 프로그램도 함께 나옴)"),
    party: Party | None = PARTY_QUERY,
    intensity: Intensity | None = Query(default=None, description="static 정적 · light 가벼운 동적 · active 동적"),
    page: int = Query(default=1, ge=1),
    size: int = Query(default=20, ge=1, le=50),
    repo=Depends(get_repo),
):
    items, total = repo.list_wellness(category=category, season=season, party=party, intensity=intensity, page=page, size=size)
    return {"items": items, "total": total, "page": page, "size": size}


# 주의: /stays · /places 는 /{program_id} 보다 먼저 적어야 합니다. 뒤에 두면 글자를 프로그램 번호로 읽으려다 422 가 납니다.
@router.get("/stays", response_model=WellnessStayList)
def list_stays(
    category: Category | None = Query(default=None, description="대표 분류: forest · sea · oreum · tea"),
    party: Party | None = PARTY_QUERY,
    page: int = Query(default=1, ge=1),
    size: int = Query(default=20, ge=1, le=50),
    repo=Depends(get_repo),
):
    """웰니스 프로그램을 운영하는 숙소 목록"""
    items, total = repo.list_stays(category=category, party=party, page=page, size=size)
    return {"items": items, "total": total, "page": page, "size": size}


@router.get("/places", response_model=WellnessPlaceList)
def list_places(
    kind: PlaceKind | None = Query(default=None, description="cafe 카페 · restaurant 식당"),
    party: Party | None = PARTY_QUERY,
    page: int = Query(default=1, ge=1),
    size: int = Query(default=20, ge=1, le=50),
    repo=Depends(get_repo),
):
    """웰니스 카페 · 식당 목록"""
    items, total = repo.list_places(kind=kind, party=party, page=page, size=size)
    return {"items": items, "total": total, "page": page, "size": size}


@router.get("/stays/{stay_id}", response_model=WellnessStayDetail)
def get_stay(stay_id: int, repo=Depends(get_repo)):
    """숙소 하나와, 그 숙소가 운영하는 웰니스 프로그램"""
    stay = repo.get_stay(stay_id)
    if stay is None:
        raise HTTPException(status_code=404, detail="숙소를 찾을 수 없습니다.")
    return {**stay, "programs": repo.list_wellness_by_source_ids(stay["program_ids"])}


# {program_id:int} — 숫자만 받습니다. 그래야 /products · /stays 같은 글자 주소가 등록 순서와 상관없이 제 주소로 갑니다.
@router.get("/{program_id:int}", response_model=WellnessProgram)
def get_wellness(program_id: int, repo=Depends(get_repo)):
    program = repo.get_wellness(program_id)
    if program is None:
        raise HTTPException(status_code=404, detail="웰니스 프로그램을 찾을 수 없습니다.")
    return program


@router.post("/needs", response_model=NeedsResult)
def wellness_needs(request: NeedsRequest, repo=Depends(get_repo)):
    """나에게 필요한 쉼 찾기: 몸 · 마음 · 관계 상태 체크 → 유형 + [혼자 하는 쉼] · [함께 하는 쉼] 추천.

    답변은 저장하지 않고 추천 계산에만 씁니다. 여행 추천용 자기 점검이며 의학적 진단이 아닙니다.
    """
    programs, _ = repo.list_wellness(season=request.season, size=50)
    result = recommend(programs, request)
    products, _ = repo.list_products(limit=50)
    return {**result, "products": recommend_products(products, request, result["type"]["id"])}


@router.get("/products", response_model=WellnessProductList)
def list_products(
    kind: ProductKind | None = Query(default=None, description="tea · aroma · bath · sleep · move · care · mind · together"),
    benefit: Benefit | None = Query(default=None, description="마음 안정 · 수면 · 몸 이완 · 활력 · 기분 전환 · 관계·소속감"),
    q: str | None = Query(default=None, min_length=1, max_length=50, description="이름 · 소개 · 업체에서 찾을 글자"),
    cursor: int | None = Query(default=None, ge=1, description="앞 응답의 next_cursor (처음에는 비움)"),
    limit: int = Query(default=20, ge=1, le=50),
    repo=Depends(get_repo),
):
    """집에서 이어 가는 웰니스 제품 · 검색. 커서 페이지네이션: next_cursor 를 다음 cursor 로 넘깁니다."""
    items, next_cursor = repo.list_products(kind=kind, benefit=benefit, q=q, cursor=cursor, limit=limit)
    return {"items": items, "next_cursor": next_cursor, "limit": limit}


@router.get("/beauty", response_model=WellnessBeautyList)
def list_beauty(
    kind: BeautyKind | None = Query(default=None, description="spa 온천·스파 · stay 스파 숙소"),
    party: Party | None = PARTY_QUERY,
    page: int = Query(default=1, ge=1),
    size: int = Query(default=20, ge=1, le=50),
    repo=Depends(get_repo),
):
    """뷰티 · 스파: 온천 · 스파 · 스파 숙소 (의료 시술 아님)"""
    items, total = repo.list_beauty(kind=kind, party=party, page=page, size=size)
    return {"items": items, "total": total, "page": page, "size": size}


@router.get("/beauty/live", response_model=LivePlaceList)
def list_beauty_live(
    kind: LiveKind = Query(default="esthetic", description="esthetic 에스테틱 · 피부관리"),
    page: int = Query(default=1, ge=1, le=MAX_PAGE),
):
    """카카오맵에서 실시간으로 찾은 제주 에스테틱 · 피부관리. 약관상 저장하지 않고 요청마다 카카오에 물어봅니다.
    키가 없거나 카카오가 막히면 오류 대신 available=false 와 빈 목록을 돌려줍니다(화면이 죽지 않게)."""
    try:
        return {**search_live(kind, page), "available": True}
    except LiveUnavailable:
        return {"kind": kind, "page": page, "items": [], "has_more": False, "available": False}


@router.post("/course", response_model=WellnessCourse)
def wellness_course(request: WellnessCourseRequest, repo=Depends(get_repo)):
    """오늘 컨디션(활력 · 스트레스 · 수면)과 선호도(분류 · 계절 · 혼자/단체 · 예산 · 길이)로 하루 코스를 짜고,
    코스 근처의 웰니스 식당 · 카페도 함께 추천합니다."""
    programs, _ = repo.list_wellness(season=request.season, party=request.party, size=50)
    course = make_course(programs, request)
    places, _ = repo.list_places(party=request.party, size=50)
    meals = pick_meals(places, [step["program"] for step in course["steps"]], request.party)
    return {**course, "meals": meals, "notice": WELLNESS_NOTICE}
