"""컨디션 · 선호도로 나만의 웰니스 코스 짜기 (규칙 방식).

DB 를 부르지 않는 순수한 계산만 둡니다. 프로그램 목록은 주소(routers/wellness.py) 쪽에서 넘겨줍니다.
main 브랜치의 services/plan_rule.py 처럼 "점수 매기기 → 고르기 → 순서 정하기" 세 단계입니다.

  1) 점수  컨디션(활력 · 스트레스 · 수면)과 좋아하는 분류에 맞는 프로그램에 점수를 더합니다.
  2) 고르기 점수 높은 순으로, 같은 분류는 덜 겹치게, 앞 장소와 가까운 곳을, 예산 안에서 고릅니다.
  3) 순서  아침(일출 · 아침) → 낮 → 저녁(노을 · 온천 · 별) 순서로 줄 세웁니다.
  4) 식사  코스 장소와 가까운 웰니스 식당(점심) 하나, 카페(쉬어 가기) 하나를 붙입니다. (pick_meals)
"""

from math import asin, cos, radians, sin, sqrt

# 코스 길이 → 넣을 프로그램 수
STEPS = {"half": 2, "day": 3, "long": 4}

SLOT_ORDER = ["아침", "낮", "저녁"]
MORNING_WORDS = ("일출", "선라이즈", "아침")
EVENING_WORDS = ("선셋", "노을", "저녁", "별빛", "야간", "온천", "스파", "스톤")
CALM_WORDS = ("명상", "싱잉볼", "다도", "온천", "스파", "테라피")


def time_slot(program: dict) -> str:
    text = program["title"] + program.get("program", "")
    if any(w in text for w in MORNING_WORDS):
        return "아침"
    if any(w in text for w in EVENING_WORDS):
        return "저녁"
    return "낮"


def distance_km(a: dict, b: dict) -> float:
    """두 곳 사이 직선거리(km). 좌표가 없으면 0."""
    if None in (a.get("lat"), a.get("lng"), b.get("lat"), b.get("lng")):
        return 0.0
    lat1, lng1, lat2, lng2 = map(radians, (a["lat"], a["lng"], b["lat"], b["lng"]))
    h = sin((lat2 - lat1) / 2) ** 2 + cos(lat1) * cos(lat2) * sin((lng2 - lng1) / 2) ** 2
    return 6371 * 2 * asin(sqrt(h))


# 화면에 보여 줄 한국어 문장. 키(코드)도 함께 돌려주어, 웹이 영어 · 중국어 · 일본어로 바꿔 보여 줄 수 있게 합니다.
# {이름} 자리는 params 로 채웁니다. (웹의 번역 사전도 같은 코드 · 같은 {이름}을 씁니다)
MESSAGES = {
    "course.tired": "많이 지쳐 있어요 → 걷기 부담이 적은 쉼 위주로 골랐어요.",
    "course.energetic": "활력이 있어요 → 오름 · 바다처럼 몸을 쓰는 체험도 넣었어요.",
    "course.stressed": "스트레스가 높아요 → 숲 · 파도 소리 명상을 앞에 두었어요.",
    "course.sleepless": "잠을 잘 못 잤어요 → 이른 아침 일정은 빼고, 저녁엔 몸을 풀어 주는 곳으로.",
    "course.easy": "걷기 부담을 줄여 달라고 했어요 → '쉬움' 프로그램만 골랐어요.",
    "course.solo": "혼자 가요 → 혼자서도 편한 프로그램과 1인석 있는 식당 · 카페로 골랐어요.",
    "course.group": "단체로 가요 → 여럿이 함께 할 수 있는 프로그램과 단체석 있는 식당 · 카페로 골랐어요.",
    "course.normal": "컨디션이 무난해요 → 좋아하는 분류와 평점을 중심으로 골랐어요.",
    "reason.prefer": "좋아하는 '{category}' 분류예요.",
    "reason.gentle": "지친 몸에 부담이 적은 쉼 프로그램이에요.",
    "reason.outdoor": "활력이 있을 때 즐기기 좋은 바깥 체험이에요.",
    "reason.nature": "자연 소리에 집중하며 긴장을 푸는 데 좋아요.",
    "reason.sleep": "몸을 풀어 깊은 잠에 드는 데 도움이 되는 휴식이에요.",
    "reason.rating": "평점 {rating}점으로 만족도가 높은 프로그램이에요.",
    "reason.fit": "오늘 컨디션에 무난하게 어울리는 곳이에요.",
    "tip.official": "운영 시간 · 요금은 바뀔 수 있어요. 가기 전에 공식 안내를 꼭 확인하세요.",
    "tip.long_move": "이동 거리가 길어요. 차 없이 간다면 코스 길이를 줄여 보세요.",
    "tip.short": "조건에 맞는 프로그램이 부족해 코스가 짧아졌어요. 예산이나 피하는 분류를 조금 풀어 보세요.",
    "meal.lunch": "코스 중간에 들르기 좋은 웰니스 식당이에요.",
    "meal.break": "프로그램 사이에 쉬어 가기 좋은 웰니스 카페예요.",
}


def say(code: str, **params) -> str:
    return MESSAGES[code].format(**params)


def condition_codes(req) -> list[str]:
    """컨디션을 읽은 결과(코드). 화면 맨 위 '이렇게 이해했어요'의 재료입니다."""
    codes = []
    if req.energy <= 2:
        codes.append("course.tired")
    elif req.energy >= 4:
        codes.append("course.energetic")
    if req.stress >= 4:
        codes.append("course.stressed")
    if req.sleep <= 2:
        codes.append("course.sleepless")
    if req.mobility == "easy":
        codes.append("course.easy")
    if getattr(req, "party", None) == "solo":
        codes.append("course.solo")
    elif getattr(req, "party", None) == "group":
        codes.append("course.group")
    if not codes or all(c in ("course.solo", "course.group") for c in codes):
        codes.insert(0, "course.normal")
    return codes


def read_condition(req) -> list[str]:
    """컨디션을 사람 말로 풀어 줍니다. 화면 맨 위에 '이렇게 이해했어요'로 보여 줍니다."""
    return [say(c) for c in condition_codes(req)]


def score(program: dict, req) -> tuple[float, list[tuple[str, dict]]] | None:
    """이 사람에게 맞는 정도와 그 이유(코드, 값). 넣으면 안 되는 프로그램이면 None."""
    cat, slot = program["category"], time_slot(program)
    text = program["title"] + program.get("program", "")

    # 빼는 조건
    if cat in req.avoid:
        return None
    if req.mobility == "easy" and program["level"] != "쉬움":
        return None
    if program["duration"] == "1박" and req.length != "long":
        return None
    if req.sleep <= 2 and slot == "아침":
        return None

    points = float(program.get("rating") or 0)   # 평점이 기본 점수
    reasons: list[tuple[str, dict]] = []

    if cat in req.prefer:
        points += 3
        reasons.append(("reason.prefer", {"category": program["category_label"]}))
    if req.energy <= 2:
        points += {"tea": 2, "forest": 1, "oreum": -3}.get(cat, 0)
        if program["level"] != "쉬움":
            points -= 2
        if cat in ("tea", "forest"):
            reasons.append(("reason.gentle", {}))
    elif req.energy >= 4:
        points += {"oreum": 2, "sea": 1}.get(cat, 0)
        if cat in ("oreum", "sea"):
            reasons.append(("reason.outdoor", {}))
    if req.stress >= 4:
        points += {"forest": 2, "sea": 1}.get(cat, 0)
        if "명상" in text:
            points += 1
        if cat in ("forest", "sea") or "명상" in text:
            reasons.append(("reason.nature", {}))
    if req.sleep <= 2 and any(w in text for w in CALM_WORDS):
        points += 1.5
        reasons.append(("reason.sleep", {}))

    if not reasons:
        # 실제 데이터는 평점이 없어 '평점 None점' 이 되지 않게 다른 이유를 씁니다
        if program.get("rating") is None:
            reasons.append(("reason.fit", {}))
        else:
            reasons.append(("reason.rating", {"rating": str(program.get("rating"))}))
    return points, reasons


def make_course(programs: list[dict], req) -> dict:
    need = STEPS[req.length]
    scored = []
    for p in programs:
        result = score(p, req)
        if result:
            scored.append((p, *result))
    scored.sort(key=lambda x: (-x[1], x[0]["id"]))

    picked: list[tuple[dict, list[str]]] = []
    total = 0
    while len(picked) < need:
        best, best_points = None, None
        for p, points, reasons in scored:
            if any(p["id"] == q["id"] for q, _ in picked):
                continue
            # 요금을 모르는 곳(None)은 예산 계산에서 빼고 고를 수 있게 둡니다
            if req.budget is not None and total + (p.get("price") or 0) > req.budget:
                continue
            adjusted = points
            if any(p["category"] == q["category"] for q, _ in picked):
                adjusted -= 1.5                                 # 같은 분류는 덜 겹치게
            if picked:
                adjusted -= distance_km(picked[-1][0], p) / 15  # 15km 멀어질 때마다 1점
            if best_points is None or adjusted > best_points:
                best, best_points = (p, reasons), adjusted
        if best is None:
            break
        picked.append(best)
        total += best[0].get("price") or 0

    picked.sort(key=lambda x: SLOT_ORDER.index(time_slot(x[0])))
    steps, moved = [], 0.0
    for i, (p, reasons) in enumerate(picked):
        km = round(distance_km(picked[i - 1][0], p), 1) if i else 0.0
        moved += km
        code, params = reasons[0]
        steps.append({"order": i + 1, "slot": time_slot(p), "move_km": km, "reason": say(code, **params),
                      "reason_code": code, "reason_params": params, "program": p})

    tip_codes = ["tip.official"]
    if moved > 40:
        tip_codes.append("tip.long_move")
    if len(steps) < need:
        tip_codes.append("tip.short")

    understood_codes = condition_codes(req)
    return {
        "understood": [say(c) for c in understood_codes],
        "understood_codes": understood_codes,
        "steps": steps,
        "total_price": total,
        "price_unknown": sum(1 for s in steps if s["program"].get("price") is None),
        "total_move_km": round(moved, 1),
        "tips": [say(c) for c in tip_codes],
        "tip_codes": tip_codes,
    }


# ---------- 코스 근처 식당 · 카페 ----------
MEAL_SLOTS = [
    ("restaurant", "점심", "meal.lunch"),
    ("cafe", "쉬어 가기", "meal.break"),
]


def pick_meals(places: list[dict], course_programs: list[dict], party: str | None = None) -> list[dict]:
    """코스 장소 가운데 가장 가까운 곳 기준으로, 식당 하나 · 카페 하나를 고릅니다.

    - party 가 있으면 그 인원에 맞는 곳만 (혼자면 1인석 · 혼밥, 단체면 단체석).
    - 가까운 순, 같으면 평점 높은 순. 코스가 비어 있으면 추천하지 않습니다.
    """
    if not course_programs:
        return []
    picks = []
    for kind, when, code in MEAL_SLOTS:
        candidates = [p for p in places if p["kind"] == kind and (not party or party in p["party"])]
        if not candidates:
            continue

        def nearest_km(place):
            return min(distance_km(place, program) for program in course_programs)

        best = min(candidates, key=lambda p: (nearest_km(p), -(p.get("rating") or 0), p["id"]))
        note = f" ({best['group_note']})" if best.get("group_note") else ""
        picks.append({"when": when, "when_code": code, "reason": say(code) + note, "reason_code": code,
                      "move_km": round(nearest_km(best), 1), "place": best})
    return picks
