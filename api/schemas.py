"""주고받는 자료의 모양. docs/api.md 와 같아야 합니다."""

from typing import Annotated, Literal

from pydantic import BaseModel, Field, StringConstraints


class Spot(BaseModel):
    id: int
    title: str
    category: str
    area: str
    address: str = ""
    lat: float | None = None
    lng: float | None = None
    image_url: str | None = None
    image_credit: str | None = None       # 사진 출처 표시 (저작자 · 라이선스)
    image_source_url: str | None = None   # 사진 원본 설명 쪽 주소
    overview: str = ""
    one_liner: str = ""
    theme_tags: list[str] = []
    indoor: bool = False


class SpotList(BaseModel):
    items: list[Spot]
    total: int
    page: int
    size: int


class Meta(BaseModel):
    themes: list[str]
    areas: list[str]
    categories: list[str]


# ---------- 내 주제: 제주 웰니스 ----------

class WellnessProgram(BaseModel):
    id: int
    source_id: str
    category: str                 # forest · sea · oreum · tea
    category_label: str           # 숲 · 바다 · 오름 · 차·온천·스파
    title: str
    program: str = ""
    address: str = ""
    lat: float | None = None
    lng: float | None = None
    image_url: str | None = None
    image_credit: str | None = None
    overview: str = ""
    duration: str = ""
    level: str = ""
    price: int | None = None      # 원. 모르면 None (0 은 '무료')
    rating: float | None = None
    seasons: list[str] = []
    party: list[str] = ["solo", "group"]   # solo 혼자 · group 단체 (누구와 여행 가는지)
    intensity: str = "light"               # static 정적 · light 가벼운 동적 · active 동적
    social: str = "both"                   # solo 혼자 하는 · together 함께 하는 · both 둘 다 (프로그램 안에서 어울리는지)
    benefits: list[str] = []               # 마음 안정 · 수면 · 몸 이완 · 활력 · 기분 전환 · 관계·소속감
    tel: str = ""
    hours: str = ""                        # 운영 시간 · 쉬는 날 (실제 데이터)
    homepage: str | None = None


class WellnessList(BaseModel):
    items: list[WellnessProgram]
    total: int
    page: int
    size: int


class WellnessStay(BaseModel):
    """웰니스 프로그램을 운영하는 숙소"""
    id: int
    source_id: str
    category: str                 # 대표 분류: forest · sea · oreum · tea
    category_label: str
    stay_type: str = ""           # 리조트 · 호텔 · 펜션 · 게스트하우스 · 리트릿 · 민박 ...
    title: str
    address: str = ""
    lat: float | None = None
    lng: float | None = None
    image_url: str | None = None
    image_credit: str | None = None
    overview: str = ""
    price_per_night: int | None = None   # 모르면 None
    rating: float | None = None
    amenities: list[str] = []
    program_ids: list[str] = []   # 함께 운영하는 프로그램의 source_id
    party: list[str] = ["solo", "group"]
    tel: str = ""
    hours: str = ""
    homepage: str | None = None


class WellnessStayList(BaseModel):
    items: list[WellnessStay]
    total: int
    page: int
    size: int


class WellnessStayDetail(WellnessStay):
    programs: list[WellnessProgram] = []   # program_ids 를 실제 프로그램으로 풀어 둔 것


class WellnessPlace(BaseModel):
    """웰니스 카페 · 식당"""
    id: int
    source_id: str
    kind: str                     # cafe · restaurant
    kind_label: str               # 카페 · 식당
    category: str
    category_label: str
    title: str
    menu: str = ""                # 대표 메뉴
    address: str = ""
    lat: float | None = None
    lng: float | None = None
    image_url: str | None = None
    image_credit: str | None = None
    overview: str = ""
    avg_price: int | None = None  # 1인 평균(원), 모르면 None
    rating: float | None = None
    party: list[str] = ["solo", "group"]
    group_note: str = ""          # 예: 단체석 40석 · 예약 가능
    tags: list[str] = []
    tel: str = ""
    hours: str = ""
    homepage: str | None = None


class WellnessPlaceList(BaseModel):
    items: list[WellnessPlace]
    total: int
    page: int
    size: int


class WellnessCategory(BaseModel):
    id: str
    label: str


class WellnessTopic(BaseModel):
    title: str
    question: str
    target: str
    scope: str
    story: str
    official: str                 # 공식 출처(공공데이터포털 웰니스관광정보)


class WellnessMeta(BaseModel):
    topic: WellnessTopic
    categories: list[WellnessCategory]
    seasons: list[str]
    parties: list[WellnessCategory]       # 혼자 · 단체
    place_kinds: list[WellnessCategory]   # 카페 · 식당
    intensities: list[WellnessCategory]   # 정적 · 가벼운 동적 · 동적
    socials: list[WellnessCategory]       # 혼자 하는 · 함께 하는 · 혼자도 함께도
    notice: str


# ---------- 나만의 웰니스 코스 ----------
WellnessCategoryId = Literal["forest", "sea", "oreum", "tea"]
Season = Literal["봄", "여름", "가을", "겨울"]
Party = Literal["solo", "group"]
PlaceKind = Literal["cafe", "restaurant"]


class WellnessCourseRequest(BaseModel):
    """오늘의 컨디션(1~5)과 선호도. 컨디션만 넣어도 코스가 나옵니다."""
    energy: int = Field(default=3, ge=1, le=5, description="활력. 1 = 많이 지침, 5 = 활기참")
    stress: int = Field(default=3, ge=1, le=5, description="스트레스. 1 = 편안함, 5 = 매우 높음")
    sleep: int = Field(default=3, ge=1, le=5, description="어젯밤 잠. 1 = 거의 못 잠, 5 = 푹 잠")
    mobility: Literal["easy", "normal"] = Field(default="normal", description="easy = 걷기 부담 적게")
    prefer: list[WellnessCategoryId] = Field(default=[], description="좋아하는 분류")
    avoid: list[WellnessCategoryId] = Field(default=[], description="빼고 싶은 분류")
    season: Season | None = None
    party: Party | None = Field(default=None, description="solo 혼자 · group 단체. 없으면 둘 다")
    length: Literal["half", "day", "long"] = Field(default="day", description="half 2곳 · day 3곳 · long 4곳(1박 포함 가능)")
    budget: int | None = Field(default=None, ge=0, description="1인 총예산(원). 없으면 제한 없음")


class WellnessCourseStep(BaseModel):
    order: int
    slot: Literal["아침", "낮", "저녁"]
    move_km: float                 # 앞 장소에서 직선거리
    reason: str                    # 이 사람에게 고른 이유 (한국어)
    reason_code: str = ""          # 번역용 코드 (예: reason.prefer)
    reason_params: dict[str, str] = {}
    program: WellnessProgram


class WellnessMealPick(BaseModel):
    when: str                      # 예: "점심", "쉬어 가기"
    when_code: str = ""            # meal.lunch · meal.break (번역용)
    reason: str
    reason_code: str = ""
    move_km: float                 # 가장 가까운 코스 장소에서 직선거리
    place: WellnessPlace


class WellnessCourse(BaseModel):
    understood: list[str]          # 컨디션을 이렇게 이해했어요 (한국어)
    understood_codes: list[str] = []   # 번역용 코드
    steps: list[WellnessCourseStep]
    meals: list[WellnessMealPick] = []   # 코스 근처 웰니스 식당 · 카페
    total_price: int
    price_unknown: int = 0         # 요금을 모르는 곳의 수 (total_price 에 빠짐)
    total_move_km: float
    tips: list[str]
    tip_codes: list[str] = []
    notice: str


# ---------- 나에게 필요한 쉼 찾기 ----------
Intensity = Literal["static", "light", "active"]


def _scale(description: str):
    return Field(default=3, ge=1, le=5, description=description)


class NeedsRequest(BaseModel):
    """몸 · 마음 · 관계 상태 체크(각 1~5). 답변은 저장하지 않고 추천 계산에만 씁니다."""
    energy: int = _scale("몸의 에너지. 1 바닥 ~ 5 넘침")
    tension: int = _scale("몸의 긴장 · 뻐근함. 1 없음 ~ 5 심함")
    sleep: int = _scale("요즘 잠. 1 거의 못 잠 ~ 5 푹 잠")
    stress: int = _scale("스트레스 · 생각 많음. 1 편안 ~ 5 매우 높음")
    mood: int = _scale("기분이 가라앉거나 무기력함. 1 전혀 ~ 5 매우 그렇다")
    interest: int = _scale("좋아하던 일에도 흥미가 줄었음. 1 전혀 ~ 5 매우 그렇다")
    social_energy: int = _scale("사람을 만나고 싶은 정도. 1 혼자 있고 싶다 ~ 5 어울리고 싶다")
    loneliness: int = _scale("요즘 외로움. 1 전혀 ~ 5 매우 그렇다")
    season: Season | None = None


class NeedsType(BaseModel):
    id: str
    emoji: str
    title: str
    description: str


class NeedsGauge(BaseModel):
    label: str
    value: int                # 0 ~ 100
    hint: str


class NeedsPick(BaseModel):
    reason: str
    reason_code: str = ""          # 번역용 코드 (pick.benefit · pick.rating)
    reason_params: dict[str, str] = {}
    program: WellnessProgram


class NeedsCare(BaseModel):
    message: str
    contacts: list[str]


class NeedsCourseHint(BaseModel):
    """'이 결과로 하루 코스 만들기'에 넘길 값 (POST /wellness/course 의 일부)"""
    energy: int
    stress: int
    sleep: int
    prefer: list[WellnessCategoryId]


class NeedsResult(BaseModel):
    type: NeedsType
    understood: list[str]
    understood_codes: list[str] = []   # 번역용 코드
    gauges: list[NeedsGauge]
    solo: list[NeedsPick]          # 혼자 하는 쉼
    together: list[NeedsPick]      # 함께 하는 쉼
    products: list["ProductPick"] = []   # 집에서 이어 가는 웰니스 제품
    care: NeedsCare | None = None  # 기분 · 흥미 점수가 모두 높을 때만
    course_hint: NeedsCourseHint
    notice: str


# ---------- 집에서 이어 가는 웰니스 제품 ----------
class WellnessProduct(BaseModel):
    id: int
    source_id: str
    kind: str                     # tea · aroma · bath · sleep · move · care · mind · together
    title: str
    overview: str = ""
    how_to: str = ""              # 쓰는 방법 한 줄
    benefits: list[str] = []
    intensity: str = "static"
    social: str = "solo"
    price: int | None = 0         # None = 가격 모름(판매 페이지를 읽지 못한 제품)
    rating: float | None = None
    image_url: str | None = None
    image_credit: str | None = None
    brand: str | None = None      # 판매 업체 (실제 제품)
    buy_url: str | None = None    # 공식몰 상세 페이지 (결제는 그곳에서)
    checked_at: str | None = None  # 가격 · 이름을 확인한 날


class WellnessProductList(BaseModel):
    """커서 페이지네이션: next_cursor 를 다음 요청의 cursor 로 넘깁니다. None 이면 마지막 쪽."""
    items: list[WellnessProduct]
    next_cursor: int | None
    limit: int


class ProductPick(BaseModel):
    reason: str                   # 한국어
    reason_code: str = ""         # 번역용 코드 (product.benefit · product.together · product.rating)
    reason_params: dict[str, str] = {}
    product: WellnessProduct


# NeedsResult 가 뒤에 정의된 ProductPick 을 가리키므로, 다 정의한 뒤 한 번 더 맞춰 둡니다.
NeedsResult.model_rebuild()


ProductKind = Literal["tea", "aroma", "bath", "sleep", "move", "care", "mind", "together"]
Benefit = Literal["마음 안정", "수면", "몸 이완", "활력", "기분 전환", "관계·소속감"]


# 관리자가 만들고 고칠 때 보내는 제품 (POST · PUT /admin/products). id · source_id 는 서버가 정합니다.
URL_PATTERN = r"^https?://"


class ProductInput(BaseModel):
    kind: ProductKind
    title: str = Field(min_length=1, max_length=80)
    overview: str = Field(default="", max_length=500)
    how_to: str = Field(default="", max_length=200)
    benefits: list[Benefit] = Field(default=[], max_length=6)
    intensity: Literal["static", "light", "active"] = "static"
    social: Literal["solo", "together", "both"] = "solo"
    price: int | None = Field(default=0, ge=0, le=10_000_000)
    brand: str | None = Field(default=None, max_length=60)
    buy_url: str | None = Field(default=None, max_length=500, pattern=URL_PATTERN)
    image_url: str | None = Field(default=None, max_length=500, pattern=URL_PATTERN)


# ---------- 관리자: AI 에게 시키기 (POST /admin/ai/plan · /admin/ai/apply) ----------
MAX_AI_ACTIONS = 10  # 한 번에 너무 많이 바꾸지 않게


class AdminAiRequest(BaseModel):
    message: str = Field(min_length=1, max_length=500)


class AiAction(BaseModel):
    op: Literal["create", "update", "delete"]
    id: int | None = None          # update · delete 의 제품 번호 (create 는 None)
    title: str = ""                # 화면에 보여 줄 이름 (지울 때는 지금 이름)
    product: ProductInput | None = None  # create · update 의 바뀐 뒤 전체 값 (delete 는 None)
    reason: str = Field(default="", max_length=200)


class AdminAiPlan(BaseModel):
    summary: str
    actions: list[AiAction]


class AdminAiApply(BaseModel):
    actions: list[AiAction] = Field(min_length=1, max_length=MAX_AI_ACTIONS)


class AdminAiResult(BaseModel):
    created: int
    updated: int
    deleted: int
    skipped: int


# ---------- 마음 돌봄 (GET /care) ----------
CareKind = Literal["mental", "addiction", "youth"]


class CareHotline(BaseModel):
    code: str                      # emergency · suicide · crisis · youth (화면 번역용)
    number: str
    label: str
    hours: str | None = None       # 확인하지 못했으면 None


class CareCenter(BaseModel):
    id: int
    source_id: str
    kind: str                      # mental · addiction · youth
    title: str
    address: str | None = None     # 확인하지 못했으면 None (지어내지 않음)
    lat: float | None = None
    lng: float | None = None
    tel: str
    homepage: str | None = None
    note: str | None = None


class CareInfo(BaseModel):
    hotlines: list[CareHotline]
    centers: list[CareCenter]
    notice: str
    verified_on: str               # 공식 자료에서 확인한 날 (예: 2026-12-02)
    sources: list[str]


# ---------- 뷰티 · 스파 (GET /wellness/beauty) ----------
BeautyKind = Literal["spa", "stay"]


class WellnessBeauty(BaseModel):
    """뷰티 · 스파 (온천 · 스파 · 스파 숙소)"""
    id: int
    source_id: str
    kind: str                      # spa 온천·스파 · stay 스파 숙소
    kind_label: str
    category: str                  # forest · sea · oreum · tea
    category_label: str
    title: str
    menu: str = ""                 # 대표 관리
    duration: str = ""             # 예: 60분
    address: str = ""
    lat: float | None = None
    lng: float | None = None
    image_url: str | None = None
    image_credit: str | None = None
    overview: str = ""
    price: int | None = None       # 대표 관리 1인(원), 모르면 None
    rating: float | None = None
    party: list[str] = []
    group_note: str = ""
    tags: list[str] = []
    tel: str = ""
    hours: str = ""
    homepage: str | None = None


class WellnessBeautyList(BaseModel):
    items: list[WellnessBeauty]
    total: int
    page: int
    size: int


LiveKind = Literal["esthetic"]


class LivePlace(BaseModel):
    """카카오맵에서 실시간으로 찾은 업체 한 곳 (저장하지 않는 값)"""

    place_id: str
    name: str
    category: str
    address: str
    phone: str | None = None
    lat: float
    lng: float
    url: str | None = None


class LivePlaceList(BaseModel):
    kind: LiveKind
    page: int
    items: list[LivePlace]
    has_more: bool
    available: bool = True  # 카카오에 못 닿으면 false (items 는 빈 목록)


# ---------- 챗봇 (POST /chat) ----------
class ChatTurn(BaseModel):
    role: Literal["user", "assistant"]
    text: str = Field(max_length=600)


class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=500)
    history: list[ChatTurn] = Field(default=[], max_length=6)   # 최근 대화 몇 번만 (토큰 아끼기)
    lang: Literal["ko", "en", "zh", "ja"] = "ko"


class ChatPick(BaseModel):
    kind: str                      # program · stay · place · beauty
    id: int
    source_id: str = ""
    title: str
    category: str | None = None    # 웰니스 분류(forest · sea ...). 화면이 '이대로 하루 코스 만들기'에 씀
    reason: str = ""
    image_url: str | None = None
    lat: float | None = None
    lng: float | None = None


class ChatUsage(BaseModel):
    free_limit: int
    used: int
    remaining: int
    own_key: bool = False          # 이번 요청에 본인 키를 썼는지


class ChatResponse(BaseModel):
    answer: str
    picks: list[ChatPick] = []
    hotlines: list[CareHotline] = []   # 위기 표현일 때만
    source: Literal["ai", "care"]      # ai = AI 답, care = AI 없이 바로 상담 안내
    usage: ChatUsage


# ---------- 로그인한 사람: 찜 · 장바구니 (routers/me.py) ----------
# 찜 key 는 "종류:id" (화면의 브라우저 저장과 같은 모양). 종류는 web/src/lib/favorites.ts 의 FAVORITE_KINDS 와 같습니다.
FAVORITE_KEY_PATTERN = r"^(program|stay|place|beauty|spot):.{1,64}$"
MAX_FAVORITES = 300     # 한 사람당 찜 개수 상한 (끝없이 쌓아 DB 를 채우지 못하게)
MAX_CART_LINES = 100    # 한 사람당 장바구니 줄 수 상한
MAX_QTY = 99            # 한 제품 수량 상한 (web/src/lib/cart.ts 의 MAX_QTY 와 같음)


class User(BaseModel):
    """토큰을 Supabase 에 확인받아 얻은 사람. 화면이 보낸 사용자 ID 는 쓰지 않습니다."""
    id: str
    email: str | None = None


class Saves(BaseModel):
    favorites: list[str] = []           # 먼저 찜한 것이 앞
    cart: dict[str, int] = {}           # 제품 source_id → 수량


FavoriteKey = Annotated[str, StringConstraints(pattern=FAVORITE_KEY_PATTERN)]
ProductId = Annotated[str, StringConstraints(min_length=1, max_length=64)]


class SavesMerge(BaseModel):
    """로그인 전 브라우저에 모은 것. 모양이 틀린 칸이 하나라도 있으면 422."""
    favorites: list[FavoriteKey] = Field(default=[], max_length=MAX_FAVORITES)
    cart: dict[ProductId, Annotated[int, Field(ge=1, le=MAX_QTY)]] = Field(default={}, max_length=MAX_CART_LINES)


class CartQty(BaseModel):
    qty: int = Field(ge=0, le=MAX_QTY)  # 0 이면 장바구니에서 뺌
