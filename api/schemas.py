"""주고받는 자료의 모양. docs/api.md 와 같아야 합니다."""

from typing import Literal

from pydantic import BaseModel, Field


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
    price: int = 0
    rating: float | None = None
    seasons: list[str] = []
    tel: str = ""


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
    price_per_night: int = 0
    rating: float | None = None
    amenities: list[str] = []
    program_ids: list[str] = []   # 함께 운영하는 프로그램의 source_id
    tel: str = ""


class WellnessStayList(BaseModel):
    items: list[WellnessStay]
    total: int
    page: int
    size: int


class WellnessStayDetail(WellnessStay):
    programs: list[WellnessProgram] = []   # program_ids 를 실제 프로그램으로 풀어 둔 것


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
    notice: str


# ---------- 나만의 웰니스 코스 ----------
WellnessCategoryId = Literal["forest", "sea", "oreum", "tea"]
Season = Literal["봄", "여름", "가을", "겨울"]


class WellnessCourseRequest(BaseModel):
    """오늘의 컨디션(1~5)과 선호도. 컨디션만 넣어도 코스가 나옵니다."""
    energy: int = Field(default=3, ge=1, le=5, description="활력. 1 = 많이 지침, 5 = 활기참")
    stress: int = Field(default=3, ge=1, le=5, description="스트레스. 1 = 편안함, 5 = 매우 높음")
    sleep: int = Field(default=3, ge=1, le=5, description="어젯밤 잠. 1 = 거의 못 잠, 5 = 푹 잠")
    mobility: Literal["easy", "normal"] = Field(default="normal", description="easy = 걷기 부담 적게")
    prefer: list[WellnessCategoryId] = Field(default=[], description="좋아하는 분류")
    avoid: list[WellnessCategoryId] = Field(default=[], description="빼고 싶은 분류")
    season: Season | None = None
    length: Literal["half", "day", "long"] = Field(default="day", description="half 2곳 · day 3곳 · long 4곳(1박 포함 가능)")
    budget: int | None = Field(default=None, ge=0, description="1인 총예산(원). 없으면 제한 없음")


class WellnessCourseStep(BaseModel):
    order: int
    slot: Literal["아침", "낮", "저녁"]
    move_km: float                 # 앞 장소에서 직선거리
    reason: str                    # 이 사람에게 고른 이유
    program: WellnessProgram


class WellnessCourse(BaseModel):
    understood: list[str]          # 컨디션을 이렇게 이해했어요
    steps: list[WellnessCourseStep]
    total_price: int
    total_move_km: float
    tips: list[str]
    notice: str
