"""나에게 필요한 쉼 찾기 (규칙 방식). DB 를 부르지 않는 순수한 계산만 둡니다.

  1) 상태 읽기  몸(에너지 · 긴장 · 수면) · 마음(스트레스 · 기분 · 흥미) · 관계(사람 만나고 싶은 정도 · 외로움)
  2) 유형 정하기  6가지 가운데 하나 — 아래 TYPES 의 순서대로 먼저 맞는 것
  3) 추천  유형이 원하는 효과(benefits) · 몸 쓰는 정도(intensity)에 맞는 프로그램을
           [혼자 하는 쉼] · [함께 하는 쉼] 두 칸으로 3개씩
  4) 돌봄 안내  기분 · 흥미 점수가 둘 다 매우 높으면, 전문가 상담 안내를 맨 위에 띄웁니다

이 결과는 여행 추천을 위한 자기 점검일 뿐 의학적 진단이 아닙니다. 답변은 저장하지 않습니다.
"""

INTENSITY_LABEL = {"static": "정적", "light": "가벼운 동적", "active": "동적"}

# id, emoji, 제목, 설명, 원하는 효과, 몸 쓰는 정도(앞일수록 좋음)
TYPES = {
    "connect": ("🤝", "따뜻한 연결이 필요해요", "혼자 버티느라 지쳤을 수 있어요. 부담 없는 만남과 이야기가 마음을 데워 줄 거예요.",
                ["관계·소속감", "기분 전환"], ["light", "static", "active"]),
    "sunlight": ("🌤", "햇빛과 걷기가 필요해요", "기분이 가라앉을 때는 거창한 일보다 햇빛 아래 천천히 걷는 것이 도움이 돼요.",
                 ["기분 전환", "활력"], ["light", "active", "static"]),
    "release": ("⛰", "에너지를 쓰며 털어 내요", "에너지는 있는데 머리가 복잡해요. 몸을 움직여 생각을 비워 보세요.",
                ["활력", "기분 전환"], ["active", "light", "static"]),
    "body": ("♨️", "몸을 풀어 줄 때예요", "몸이 굳고 잠이 얕아요. 따뜻하게 풀고 깊이 쉬는 시간이 먼저예요.",
             ["몸 이완", "수면"], ["static", "light", "active"]),
    "calm": ("🌲", "고요한 쉼이 필요해요", "생각이 많고 사람에게 지쳤어요. 조용한 자연 속에서 나에게 집중해 보세요.",
             ["마음 안정", "수면"], ["static", "light", "active"]),
    "balanced": ("🌿", "균형 잡힌 하루가 좋아요", "몸도 마음도 무난해요. 정적인 쉼과 가벼운 활동을 섞어 하루를 채워 보세요.",
                 ["마음 안정", "기분 전환", "활력"], ["light", "static", "active"]),
}

CARE = {
    "message": "요즘 마음이 많이 무겁게 느껴진다면, 여행과 함께 전문가와 이야기해 보는 것도 좋아요. 힘든 마음이 오래 이어지면 혼자 견디지 마세요.",
    "contacts": ["정신건강 위기상담 1577-0199 (24시간)", "자살예방 상담전화 109 (24시간)"],
}

NOTICE = "이 결과는 여행 추천을 위한 자기 점검이며 의학적 진단이 아닙니다. 답변은 저장하지 않습니다."

PER_COLUMN = 3


def pick_type(r) -> str:
    """먼저 맞는 유형 하나. 순서가 곧 우선순위입니다 (마음 · 관계 신호를 몸 신호보다 먼저 봅니다)."""
    if r.loneliness >= 4 and r.social_energy >= 3:
        return "connect"
    if r.mood >= 4 or r.interest >= 4:
        return "sunlight"
    if r.energy >= 4 and r.stress >= 4:
        return "release"
    if r.tension >= 4 or r.sleep <= 2:
        return "body"
    if r.stress >= 4 or r.social_energy <= 2:
        return "calm"
    return "balanced"


def gauges(r) -> list[dict]:
    """0~100 막대 세 개. 높을수록 '여유가 있다 / 연결이 필요하다'."""
    def pct(x: float) -> int:
        return round((x - 1) / 4 * 100)

    body = (r.energy + (6 - r.tension) + r.sleep) / 3
    mind = ((6 - r.stress) + (6 - r.mood) + (6 - r.interest)) / 3
    connect = (r.loneliness + r.social_energy) / 2
    return [
        {"label": "몸의 여유", "value": pct(body), "hint": "에너지 · 긴장 · 수면"},
        {"label": "마음의 여유", "value": pct(mind), "hint": "스트레스 · 기분 · 흥미"},
        {"label": "연결이 필요한 정도", "value": pct(connect), "hint": "만나고 싶은 마음 · 외로움"},
    ]


# 한국어 문장과 코드. 웹은 코드로 영어 · 중국어 · 일본어 문장을 찾아 보여 줍니다.
MESSAGES = {
    "needs.low_energy": "몸의 에너지가 낮아요 → 땀나는 활동보다 정적 · 가벼운 활동을 앞에 두었어요.",
    "needs.tension": "몸이 많이 굳어 있어요 → 온천 · 스파처럼 몸을 푸는 쉼을 넣었어요.",
    "needs.sleep": "잠이 얕아요 → 수면에 도움이 되는 이완 프로그램을 골랐어요.",
    "needs.stress": "생각이 많아요 → 자연 소리에 집중하는 명상을 넣었어요.",
    "needs.mood": "기분이 가라앉아 있어요 → 햇빛 아래 천천히 움직이는 활동을 넣었어요.",
    "needs.lonely": "외로움이 느껴져요 → 사람과 부담 없이 어울리는 '함께 하는 쉼'을 꼭 넣었어요.",
    "needs.alone": "지금은 혼자 있고 싶어요 → '혼자 하는 쉼'을 먼저 보세요.",
    "needs.balanced": "몸과 마음이 무난해요 → 정적인 쉼과 가벼운 활동을 고루 골랐어요.",
    "pick.benefit": "'{benefit}'에 좋은 {intensity} 프로그램이에요.",
    "pick.rating": "평점 {rating}점의 {intensity} 프로그램이에요.",
    "pick.fit": "지금 상태에 무리 없는 {intensity} 쉼이에요.",
}


def understood_codes(r) -> list[str]:
    codes = []
    if r.energy <= 2:
        codes.append("needs.low_energy")
    if r.tension >= 4:
        codes.append("needs.tension")
    if r.sleep <= 2:
        codes.append("needs.sleep")
    if r.stress >= 4:
        codes.append("needs.stress")
    if r.mood >= 4 or r.interest >= 4:
        codes.append("needs.mood")
    if r.loneliness >= 4:
        codes.append("needs.lonely")
    if r.social_energy <= 2:
        codes.append("needs.alone")
    return codes or ["needs.balanced"]


def understood(r, type_id: str) -> list[str]:
    return [MESSAGES[c] for c in understood_codes(r)]


def score(program: dict, r, type_id: str) -> tuple[float, tuple[str, dict]]:
    """유형에 맞는 정도와 고른 이유(코드, 값)."""
    wanted, order = TYPES[type_id][3], TYPES[type_id][4]
    benefits = program.get("benefits") or []
    intensity = program.get("intensity", "light")
    matched = [b for b in wanted if b in benefits]

    points = float(program.get("rating") or 0)
    points += 2.5 * len(matched)
    points += {0: 2, 1: 1, 2: -1}[order.index(intensity)] if intensity in order else 0
    if r.energy <= 2 and intensity == "active":
        points -= 4                       # 지쳤을 때 땀나는 활동은 뒤로
    if type_id == "sunlight" and intensity == "active":
        points -= 2.5                     # 무기력할 때는 땀나는 활동보다 가볍게 걷는 것부터
    if r.sleep <= 2 and "수면" in benefits:
        points += 1
    if r.tension >= 4 and "몸 이완" in benefits:
        points += 1

    # 값에는 화면이 다시 번역할 수 있도록 '코드'를 넣습니다: benefit 은 효과 이름, intensity 는 static · light · active.
    if matched:
        return points, ("pick.benefit", {"benefit": matched[0], "intensity": intensity})
    if program.get("rating") is None:   # 실제 데이터는 평점이 없음
        return points, ("pick.fit", {"intensity": intensity})
    return points, ("pick.rating", {"rating": str(program.get("rating")), "intensity": intensity})


def say(code: str, params: dict) -> str:
    """한국어 문장. intensity 코드는 한국어 이름으로 바꿔 넣습니다."""
    shown = {**params}
    if "intensity" in shown:
        shown["intensity"] = INTENSITY_LABEL.get(shown["intensity"], shown["intensity"])
    return MESSAGES[code].format(**shown)


def recommend(programs: list[dict], r) -> dict:
    type_id = pick_type(r)
    emoji, title, description, _, _ = TYPES[type_id]

    ranked = sorted(((p, *score(p, r, type_id)) for p in programs), key=lambda x: (-x[1], x[0]["id"]))

    def take(socials: tuple[str, ...], used: set) -> list[dict]:
        # 그 칸에 들어갈 수 있는 것(solo/together + both) 가운데 유형에 잘 맞는 순서로.
        # 칸 성격과 정확히 같은 것(solo 칸의 solo)에는 1.5점만 더해, 더 잘 맞는 'both' 가 밀리지 않게 합니다.
        candidates = [
            (p, points + (1.5 if p.get("social") == socials[0] else 0), reason)
            for p, points, reason in ranked
            if p.get("social") in socials and p["id"] not in used
        ]
        candidates.sort(key=lambda x: (-x[1], x[0]["id"]))
        picks = candidates[:PER_COLUMN]
        used.update(p["id"] for p, _, _ in picks)
        return [{"program": p, "reason": say(*reason), "reason_code": reason[0], "reason_params": reason[1]}
                for p, _, reason in picks]

    used: set = set()
    solo = take(("solo", "both"), used)
    together = take(("together", "both"), used)

    # 코스 만들기로 넘길 값: 추천에 많이 나온 분류를 '좋아요'로
    counts: dict[str, int] = {}
    for pick in solo + together:
        counts[pick["program"]["category"]] = counts.get(pick["program"]["category"], 0) + 1
    prefer = [c for c, _ in sorted(counts.items(), key=lambda kv: -kv[1])][:2]

    return {
        "type": {"id": type_id, "emoji": emoji, "title": title, "description": description},
        "understood": understood(r, type_id),
        "understood_codes": understood_codes(r),
        "gauges": gauges(r),
        "solo": solo,
        "together": together,
        "care": CARE if (r.mood >= 5 and r.interest >= 4) or (r.mood >= 4 and r.interest >= 5) else None,
        "course_hint": {"energy": r.energy, "stress": r.stress, "sleep": r.sleep, "prefer": prefer},
        "notice": NOTICE,
    }
