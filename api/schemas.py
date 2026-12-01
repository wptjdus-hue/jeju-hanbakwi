"""주고받는 자료의 모양. docs/api.md 와 같아야 합니다."""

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
