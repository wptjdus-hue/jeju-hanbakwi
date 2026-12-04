"""한국관광공사 TourAPI 한 건 → 귤멍의 웰니스 프로그램 · 숙소 · 카페/식당 한 건.

원본에는 이름 · 주소 · 좌표 · 사진 · 소개 · 운영 시간 · 분류 번호(lclsSystm3)만 있습니다.
여기서 귤멍에 필요한 값(숲 · 바다 · 오름 · 차·온천·스파 분류, 몸 쓰는 정도, 좋은 효과)을 규칙으로 붙입니다.
요금 · 평점은 공식 숫자가 없으므로 지어내지 않고 None(모름)으로 둡니다.

규칙이 틀린 곳을 찾으면 규칙을 복잡하게 만들지 말고 CORRECTIONS 표에 한 줄 더합니다.
이 파일은 인터넷을 부르지 않는 순수한 함수만 둡니다. (부르는 쪽: tools/fetch_real_wellness.py)
"""

import html
import re

CATEGORY_LABEL = {"forest": "숲", "sea": "바다", "oreum": "오름", "tea": "차·온천·스파"}

# 분류마다 정해 둔 성격. 실제 데이터에는 이런 값이 없어 귤멍 기준으로 붙입니다.
#   program: 카드의 부제, intensity: 몸 쓰는 정도, benefits: 좋은 효과, level: 걷기 부담
PROFILE = {
    "forest": {"program": "숲길 산책 · 숲 쉼", "intensity": "light", "benefits": ["마음 안정", "수면"], "level": "쉬움"},
    "sea": {"program": "바닷가 산책 · 파도 소리 쉼", "intensity": "light", "benefits": ["기분 전환", "마음 안정"], "level": "쉬움"},
    "oreum": {"program": "오름 오르기 · 바람 쉼", "intensity": "active", "benefits": ["활력", "기분 전환"], "level": "보통"},
    "tea": {"program": "온천 · 차 · 몸 풀기", "intensity": "static", "benefits": ["몸 이완", "수면"], "level": "쉬움"},
}

# 국문 관광정보의 분류 번호(lclsSystm3) → 귤멍 분류. 여기 없는 번호는 이름 낱말로만 고릅니다.
LCLS_CATEGORY = {
    "NA010200": "forest",  # 숲
    "NA040600": "forest",  # 자연휴양림
    "NA040700": "forest",  # 수목원 · 정원
    "NA040500": "forest",  # 생태관광지
    "NA020900": "sea",     # 해변 · 해수욕장
    "NA020800": "sea",     # 해안절경
    "NA010100": "oreum",   # 산 · 고개 · 오름 · 봉우리 (이름에 '오름'이 있어야 고름)
}

# 이름에 이 낱말이 있으면 그 분류. 위에서부터 먼저 맞는 것.
NAME_WORDS = [
    ("tea", ("온천", "스파", "족욕", "해수랜드", "찜질", "다원", "녹차", "티뮤지엄", "차밭")),
    ("forest", ("곶자왈", "휴양림", "치유의 숲", "숲길", "비자림", "수목원")),
    ("oreum", ("오름",)),
    ("sea", ("해수욕장", "해변", "해안", "올레")),
]

# 규칙이 틀린 곳을 바로잡는 표: 이름 → 고칠 값. (category · skip 등)
CORRECTIONS: dict[str, dict] = {
    "제원하늘농원": {"category": "forest"},  # 웰니스 농원(숲 · 자연 체험). 이름에 분류 낱말이 없음
    "석예원 본초 족욕 성산점": {"category": "tea"},
    "하도리 철새도래지": {"category": "sea"},  # '생태관광지' 번호라 숲으로 잡힘. 바닷가 철새 도래지
}

# 웰니스관광정보의 테마 번호 → 분류 (모르는 번호는 이름 낱말로)
WELLNESS_THEME_CATEGORY = {
    "EX050100": "tea",     # 온천 · 사우나 · 스파
    "EX050200": "tea",     # 찜질방
    "EX050500": "tea",     # 뷰티 · 스파
    "EX050600": "forest",  # 숲 치유
}

STAY_TYPE = {
    "AC010100": "호텔", "AC020100": "콘도", "VE050200": "리조트", "AC030100": "펜션",
    "AC030300": "농어촌민박", "AC060200": "게스트하우스", "AC060100": "유스호스텔", "AC040100": "모텔",
}

# 숙소의 부대시설 표시(0/1) → 보여 줄 이름
STAY_FACILITIES = {"sauna": "사우나", "publicbath": "대욕장", "fitness": "피트니스", "beauty": "뷰티 · 스파",
                   "bicycle": "자전거 대여", "barbecue": "바비큐", "campfire": "캠프파이어"}

# 몸과 마음에 좋은 음식 · 차 낱말 (카페 · 식당 고르기와 태그에 씀)
FOOD_WORDS = ("녹차", "말차", "허브", "홍차", "다원", "보리", "채식", "비건", "죽", "보말", "해초", "전복",
              "메밀", "두부", "산채", "건강", "약초", "한방", "쑥", "귤")


def clean(text: str | None) -> str:
    """HTML 태그 · 엔티티를 지우고 공백을 정리합니다. <br> 은 줄바꿈으로."""
    if not text:
        return ""
    text = re.sub(r"<br\s*/?>", "\n", text, flags=re.I)
    text = html.unescape(re.sub(r"<[^>]+>", "", text))
    lines = [re.sub(r"[ \t]+", " ", line).strip() for line in text.splitlines()]
    return "\n".join(line for line in lines if line)


def homepage_url(raw: str | None) -> str | None:
    """원본 homepage 는 '<a href="http://...">...</a>' 모양일 때가 많아 첫 http(s) 주소만 꺼냅니다."""
    if not raw:
        return None
    m = re.search(r"https?://[^\s\"'<>]+", html.unescape(raw))
    return m.group(0) if m else None


def short(text: str, limit: int = 400) -> str:
    """소개 글이 너무 길면 문장 끝에서 자릅니다."""
    if len(text) <= limit:
        return text
    cut = text[:limit]
    end = max(cut.rfind(". "), cut.rfind("다."), cut.rfind("요."))
    return (cut[: end + 2] if end > limit // 2 else cut).strip() + ("" if end > limit // 2 else "…")


def credit(cpyrht: str | None) -> str:
    # Type1: 출처 표시, Type3: 출처 표시 + 변경 금지. 어느 쪽이든 화면에 이 글자를 보여 줍니다.
    return f"한국관광공사 ({cpyrht})" if cpyrht else "한국관광공사"


def tidy_hours(text: str) -> str:
    """원본 운영 시간은 '- 하절기 08:00~16:00- 동절기 …※ 예약' 처럼 목록이 한 줄로 붙어 옵니다.
    [계절] 머리 · '- ' 항목 · ※ 안내를 각각 한 줄로 나눕니다. ('10:00 - 18:00' 처럼 숫자 사이 '-' 는 그대로)"""
    text = re.sub(r"(?<=\S)\s*(※|\[)", "\n\\1", text)      # ※ 안내 · [머리] 앞에서 줄바꿈
    text = re.sub(r"\]\s*-?\s*", "] ", text)                # '[3월~9월]- 09:00' → '[3월~9월] 09:00'
    text = re.sub(r"\s*-\s+(?=[^\d\s])", "\n", text)        # '16:00- 동절기' → 줄바꿈
    text = re.sub(r"(?<=\d)-\s+(?=\d)", "\n", text)         # '19:00- 09:00' 처럼 숫자끼리 붙은 항목
    lines = [re.sub(r"^-\s*", "", line).strip() for line in text.splitlines()]
    return "\n".join(line for line in lines if line)


def hours_text(*parts: tuple[str, str | None]) -> str:
    """('', '09:00~18:00'), ('쉬는 날', '월요일') → 두 줄. 빈 값은 뺍니다."""
    lines = []
    for label, value in parts:
        value = tidy_hours(clean(value))
        if value:
            lines.append(f"{label}: {value}" if label else value)
    return "\n".join(lines)


def classify(title: str, lcls: str = "", theme: str = "") -> str | None:
    """귤멍 분류(forest · sea · oreum · tea). 쉼과 상관없는 곳이면 None."""
    fixed = CORRECTIONS.get(title, {}).get("category")
    if fixed:
        return fixed
    if theme in WELLNESS_THEME_CATEGORY:
        return WELLNESS_THEME_CATEGORY[theme]
    for category, words in NAME_WORDS:
        if any(w in title for w in words):
            return category
    category = LCLS_CATEGORY.get(lcls)
    if category == "oreum" and "오름" not in title:
        return None   # 산 · 봉우리 가운데 '오름'만 (한라산 등반 같은 큰 산행은 쉼과 거리가 멀어서)
    return category


def _num(value) -> float | None:
    try:
        number = float(value)
    except (TypeError, ValueError):
        return None
    return round(number, 6) if number else None


def _address(row: dict) -> str:
    return " ".join(x for x in (row.get("addr1") or row.get("baseAddr"), row.get("addr2") or row.get("detailAddr")) if x).strip()


def to_program(row: dict, detail: dict, intro: dict, category: str, source: str = "KT") -> dict:
    """관광지(또는 웰니스 관광지) 한 건 → 웰니스 프로그램.

    row: 목록 한 건, detail: 공통 정보(소개 · 홈페이지), intro: 소개 정보(운영 시간 · 쉬는 날 · 문의)
    """
    profile = PROFILE[category]
    content_id = row.get("contentid") or row.get("contentId")
    return {
        "source_id": f"{source}{content_id}",
        "category": category,
        "category_label": CATEGORY_LABEL[category],
        "title": clean(row.get("title")),
        "program": profile["program"],
        "address": _address(row),
        "lat": _num(row.get("mapy") or row.get("mapY")),
        "lng": _num(row.get("mapx") or row.get("mapX")),
        "image_url": row.get("firstimage") or row.get("orgImage") or detail.get("firstimage") or None,
        "image_credit": credit(row.get("cpyrhtDivCd") or detail.get("cpyrhtDivCd")),
        "overview": short(clean(detail.get("overview"))),
        "duration": "",          # 공식 정보 없음
        "level": profile["level"],
        "price": None,           # 공식 숫자 없음 → 화면은 '요금 현장 확인'
        "rating": None,
        "seasons": ["사계절"],
        "party": ["solo", "group"],
        "intensity": profile["intensity"],
        "social": "both",
        "benefits": list(profile["benefits"]),
        "tel": clean(row.get("tel") or detail.get("tel") or intro.get("infocenter")),
        "hours": hours_text(("", intro.get("usetime")), ("쉬는 날", intro.get("restdate"))),
        "homepage": homepage_url(detail.get("homepage")),
    }


def stay_category(text: str) -> str:
    """숙소 분류: 소개 · 이름에 많이 나온 쪽. 아무것도 없으면 바다(제주 숙소 대부분이 해안가)."""
    counts = {
        "tea": sum(text.count(w) for w in ("스파", "온천", "사우나", "족욕")),
        "forest": sum(text.count(w) for w in ("숲", "포레스트", "곶자왈", "정원")),
        "oreum": sum(text.count(w) for w in ("오름", "한라산")),
        "sea": sum(text.count(w) for w in ("바다", "오션", "해변", "비치", "해안")),
    }
    best = max(counts, key=lambda k: counts[k])
    return best if counts[best] else "sea"


def to_stay(row: dict, detail: dict, intro: dict) -> dict:
    title, overview = clean(row.get("title")), clean(detail.get("overview"))
    category = CORRECTIONS.get(title, {}).get("category") or stay_category(title + " " + overview)
    amenities = [name for key, name in STAY_FACILITIES.items() if str(intro.get(key, "0")) == "1"]
    checkin, checkout = clean(intro.get("checkintime")), clean(intro.get("checkouttime"))
    return {
        "source_id": f"KT{row['contentid']}",
        "category": category,
        "category_label": CATEGORY_LABEL[category],
        "stay_type": STAY_TYPE.get(row.get("lclsSystm3", ""), "숙소"),
        "title": title,
        "address": _address(row),
        "lat": _num(row.get("mapy")),
        "lng": _num(row.get("mapx")),
        "image_url": row.get("firstimage") or None,
        "image_credit": credit(row.get("cpyrhtDivCd")),
        "overview": short(overview),
        "price_per_night": None,
        "rating": None,
        "amenities": amenities,
        "program_ids": [],       # 가까운 프로그램은 도구가 좌표로 채웁니다
        "party": ["solo", "group"],
        "tel": clean(row.get("tel") or intro.get("infocenterlodging")),
        "hours": " · ".join(x for x in (f"체크인 {checkin}" if checkin else "", f"체크아웃 {checkout}" if checkout else "") if x),
        "homepage": homepage_url(detail.get("homepage")) or homepage_url(intro.get("reservationurl")),
    }


# 카페 · 식당 분류: 음식 낱말로 먼저 (보말 · 전복은 바다, 차 · 귤은 차). 없으면 도구가 가장 가까운 프로그램의 분류로
FOOD_CATEGORY = [
    ("sea", ("보말", "전복", "해초", "해물", "성게", "해녀", "오션")),
    ("tea", ("다원", "녹차", "말차", "홍차", "티", "귤", "허브")),  # "차" 한 글자는 "차롱" 같은 이름에도 걸려 뺌
]


def food_category(text: str) -> str | None:
    for category, words in FOOD_CATEGORY:
        if any(w in text for w in words):
            return category
    return None


def food_tags(text: str) -> list[str]:
    return [w for w in FOOD_WORDS if w in text][:3]


def to_place(row: dict, detail: dict, intro: dict, category: str) -> dict:
    title = clean(row.get("title"))
    is_cafe = row.get("lclsSystm3", "").startswith("FD05")
    menu = " · ".join(x for x in (clean(intro.get("firstmenu")), clean(intro.get("treatmenu"))) if x)
    return {
        "source_id": f"KT{row['contentid']}",
        "kind": "cafe" if is_cafe else "restaurant",
        "kind_label": "카페" if is_cafe else "식당",
        "category": category,
        "category_label": CATEGORY_LABEL[category],
        "title": title,
        "menu": short(menu, 80),
        "address": _address(row),
        "lat": _num(row.get("mapy")),
        "lng": _num(row.get("mapx")),
        "image_url": row.get("firstimage") or None,
        "image_credit": credit(row.get("cpyrhtDivCd")),
        "overview": short(clean(detail.get("overview"))),
        "avg_price": None,
        "rating": None,
        "party": ["solo", "group"],
        "group_note": "",
        "tags": food_tags(title + " " + menu),
        "tel": clean(row.get("tel") or intro.get("infocenterfood")),
        "hours": hours_text(("", intro.get("opentimefood")), ("쉬는 날", intro.get("restdatefood"))),
        "homepage": homepage_url(detail.get("homepage")),
    }


# ---------- 뷰티 · 스파 (온천 · 스파 · 스파 숙소) ----------
# 웰니스관광정보 테마 → 보여 줄 대표 관리 이름
SPA_MENU = {"EX050100": "온천 · 사우나 · 스파", "EX050200": "해수 사우나 · 찜질", "EX050500": "온천 · 스파",
            "EX050600": "족욕 · 몸 풀기"}
SPA_WORDS = ("탄산온천", "온천", "노천탕", "해수", "사우나", "찜질", "족욕", "스파", "자쿠지", "풀빌라", "수영장")


def spa_tags(text: str) -> list[str]:
    tags = [w for w in SPA_WORDS if w in text]
    return [t for t in tags if not any(t != o and t in o for o in tags)][:3]   # '온천' 은 '탄산온천' 이 있으면 빼기


def to_beauty(row: dict, detail: dict, intro: dict, kind: str) -> dict:
    """온천 · 스파(spa, 웰니스관광정보 · 관광지) 또는 스파 숙소(stay, 국문 숙박) 한 건 → 뷰티 · 스파."""
    is_stay = kind == "stay"
    title = clean(row.get("title"))
    overview = clean(detail.get("overview"))
    if is_stay:
        base = to_stay(row, detail, intro)   # 주소 · 좌표 · 체크인 시간 · 홈페이지 다듬기를 숙소와 같게
        category, menu, hours, homepage, tel = base["category"], "스파 · 객실 휴식", base["hours"], base["homepage"], base["tel"]
    else:
        category = "tea"
        menu = SPA_MENU.get(row.get("wellnessThemaCd", ""), "온천 · 스파")
        hours = hours_text(("", intro.get("usetime")), ("쉬는 날", intro.get("restdate")))
        homepage = homepage_url(detail.get("homepage"))
        tel = clean(row.get("tel") or detail.get("tel") or intro.get("infocenter"))
    content_id = row.get("contentid") or row.get("contentId")
    return {
        "source_id": f"KT{content_id}",
        "kind": kind,
        "kind_label": "스파 숙소" if is_stay else "온천·스파",
        "category": category,
        "category_label": CATEGORY_LABEL[category],
        "title": title,
        "menu": menu,
        "duration": "",
        "address": _address(row),
        "lat": _num(row.get("mapy") or row.get("mapY")),
        "lng": _num(row.get("mapx") or row.get("mapX")),
        "image_url": row.get("firstimage") or row.get("orgImage") or detail.get("firstimage") or None,
        "image_credit": credit(row.get("cpyrhtDivCd") or detail.get("cpyrhtDivCd")),
        "overview": short(overview),
        "price": None,
        "rating": None,
        "party": ["solo", "group"],
        "group_note": "",
        "tags": spa_tags(title + " " + overview),
        "tel": tel,
        "hours": hours,
        "homepage": homepage,
    }
