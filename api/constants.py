"""화면과 서버가 함께 쓰는 선택지.

내 주제로 바꿀 때 가장 먼저 고치는 파일입니다.
"""

THEMES = ["바다", "오름", "숲", "폭포", "박물관", "체험", "카페", "시장", "역사", "아이와", "사진", "드라이브"]

AREAS = ["제주시", "서귀포시", "동부", "서부"]

CATEGORIES = ["관광지", "문화시설", "축제", "레포츠", "쇼핑", "음식점"]

# ---------- 내 주제: 제주 웰니스 ----------
# 과제 소개 영상의 조건(대상 한 사람 · 제주 이야기 · 공식 출처)에 맞춰 적은 내 주제 요약
WELLNESS_TOPIC = {
    "title": "제주 웰니스 체험 프로그램, 치유 관광",
    "question": "지친 여행자가 제주의 숲 · 바다 · 오름 · 차밭에서 몸과 마음을 치유하는 체험을 미리 보고 고를 수 있게 하려면?",
    "target": "바쁜 일상에 지쳐 제주에서 치유하며 쉬어 가고 싶은 2030 여행자",
    "scope": "제주 웰니스 체험 프로그램(숲 명상 · 해변 요가 · 오름 트레킹 · 다도 · 온천)과 치유 관광지",
    "story": "삼나무 숲 · 해녀의 바다 · 오름의 바람 · 녹차밭 — 제주 자연이 그대로 쉼이 되는 곳",
    "official": "https://www.data.go.kr/data/15144030/openapi.do",
}

WELLNESS_CATEGORIES = [
    {"id": "forest", "label": "숲"},
    {"id": "sea", "label": "바다"},
    {"id": "oreum", "label": "오름"},
    {"id": "tea", "label": "차·온천·스파"},
]

SEASONS = ["봄", "여름", "가을", "겨울"]

# 누구와 가는지: 혼자 · 단체. 프로그램 · 숙소 · 카페/식당마다 맞는 쪽을 party 칸에 적어 둡니다.
PARTIES = [{"id": "solo", "label": "혼자"}, {"id": "group", "label": "단체"}]

PLACE_KINDS = [{"id": "cafe", "label": "카페"}, {"id": "restaurant", "label": "식당"}]

# 프로그램 성격: 몸을 얼마나 쓰는지 · 사람과 어울리는지 · 무엇에 좋은지 ("나에게 필요한 쉼 찾기"에 씁니다)
INTENSITIES = [
    {"id": "static", "label": "정적"},
    {"id": "light", "label": "가벼운 동적"},
    {"id": "active", "label": "동적"},
]
SOCIALS = [
    {"id": "solo", "label": "혼자 하는"},
    {"id": "together", "label": "함께 하는"},
    {"id": "both", "label": "혼자도 함께도"},
]
BENEFITS = ["마음 안정", "수면", "몸 이완", "활력", "기분 전환", "관계·소속감"]
ALL_SEASONS = "사계절"   # 이 값이 붙은 프로그램은 어느 계절로 걸러도 나옵니다

# 세 기업이 공통으로 요구한 표시
WELLNESS_NOTICE = "학습용 결과물입니다(공식 안내 아님). 프로그램 · 가격 · 평점은 샘플 더미 데이터입니다."

# ---------- 마음 돌봄 (GET /care) ----------
# 공공 상담 전화. 화면은 code 로 번역 문구를 찾습니다. hours 는 공식 안내에서 확인한 것만 적고, 모르면 None.
CARE_HOTLINES = [
    {"code": "emergency", "number": "119", "label": "생명이 위급할 때", "hours": "24시간"},
    {"code": "suicide", "number": "109", "label": "자살예방 상담전화", "hours": "24시간"},
    {"code": "crisis", "number": "1577-0199", "label": "정신건강 위기상담", "hours": "24시간"},
    {"code": "youth", "number": "1388", "label": "청소년 상담", "hours": None},
]
CARE_KINDS = ["mental", "addiction", "youth"]  # 정신건강복지센터 · 중독관리통합지원센터 · 청소년상담복지센터
CARE_NOTICE = "이 서비스는 진단을 하지 않아요. 아래는 공공 상담 안내이며, 주소 · 운영 시간은 바뀔 수 있으니 방문 전에 전화로 확인하세요."

# ---------- 뷰티 · 스파 (GET /wellness/beauty) ----------
BEAUTY_KINDS = [{"id": "massage", "label": "마사지"}, {"id": "esthetic", "label": "에스테틱"}, {"id": "skincare", "label": "피부 관리"}]
