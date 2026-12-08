"""테스트용 가짜 DB. repo.SupabaseRepo 와 같은 함수를 메모리 안에서 흉내 냅니다.

관광지는 테스트 안에 직접 적은 12건을 쓰고, 웰니스(프로그램 · 숙소 · 카페/식당)는
샘플 모드(sample_repo.SampleRepo)와 같은 api/data 의 JSON 과 거르기 규칙을 그대로 물려받습니다.
"""

from sample_repo import SampleRepo


def make_spot(spot_id: int, title: str, category: str, area: str, theme_tags: list[str], indoor: bool) -> dict:
    """필드는 schemas.Spot 과 같습니다."""
    return {
        "id": spot_id,
        "title": title,
        "category": category,
        "area": area,
        "address": f"제주특별자치도 {title}",
        "lat": 33.4,
        "lng": 126.5,
        "image_url": None,
        "image_credit": None,
        "image_source_url": None,
        "overview": f"{title} 소개 글입니다.",
        "one_liner": f"{title} 한 줄 소개입니다.",
        "theme_tags": theme_tags,
        "indoor": indoor,
    }


# 테스트 안에 직접 적은 관광지 12건
SPOTS = [
    make_spot(1, "성산일출봉", "관광지", "동부", ["바다", "오름", "사진"], False),
    make_spot(2, "만장굴", "관광지", "동부", [], True),
    make_spot(3, "협재해수욕장", "관광지", "서부", ["바다", "아이와"], False),
    make_spot(4, "천지연폭포", "관광지", "서귀포시", ["숲", "폭포"], False),
    make_spot(5, "오설록 티뮤지엄", "문화시설", "서부", ["박물관", "카페"], True),
    make_spot(6, "아쿠아플라넷 제주", "문화시설", "동부", ["아이와"], True),
    make_spot(7, "국립제주박물관", "문화시설", "제주시", ["박물관", "체험", "역사", "아이와"], True),
    make_spot(8, "사려니숲길", "관광지", "동부", ["숲"], False),
    make_spot(9, "새별오름", "관광지", "서부", ["오름"], False),
    make_spot(10, "카멜리아힐", "관광지", "서부", ["사진"], False),
    make_spot(11, "동문재래시장", "쇼핑", "제주시", ["시장"], False),
    make_spot(12, "흑돼지거리", "음식점", "제주시", [], False),
]


class FakeRepo(SampleRepo):
    def __init__(self):
        super().__init__()
        # 테스트가 고쳐도 다른 테스트에 번지지 않게 복사본을 씁니다.
        self.spots = [dict(spot) for spot in SPOTS]
        self.wellness = [dict(w) for w in self.wellness]
        self.stays = [dict(s) for s in self.stays]
        self.places = [dict(p) for p in self.places]
        self.products = [dict(p) for p in self.products]
        self.user_favorites = {}  # 찜 · 장바구니도 테스트마다 새로
        self.user_cart = {}
        self.chat_usage = []  # 챗봇 무료 횟수: 테스트마다 새로 (샘플 모드는 클래스에 모아 둠)
