"""귤멍 쉼 도우미(챗봇): 컨디션 · 기분을 들으면 우리 DB 에 있는 웰니스만 골라 추천합니다.

하는 일
  1) 위기 표현(죽고 싶다 등)이면 AI 를 부르지 않고 바로 공공 상담 전화를 알려 줍니다.
  2) 아니면 DB 의 프로그램 · 숙소 · 카페/식당 · 뷰티 목록을 짧게 정리해 AI 에게 함께 주고, JSON 으로 답을 받습니다.
  3) AI 가 고른 것 가운데 DB 에 실제로 있는 것만 남깁니다(지어낸 장소는 버림, 최대 3개).
"""

import json
import re

from constants import CARE_HOTLINES

MAX_PICKS = 3

# 위기 표현: 여기에 걸리면 AI 를 부르지 않습니다 (안전이 먼저)
CRISIS = re.compile(
    r"죽고\s*싶|자살|자해|극단적|살기\s*싫|사라지고\s*싶|목숨|suicid|kill\s*myself|end\s*my\s*life|想死|自杀|自殺|死にたい|消えたい",
    re.IGNORECASE,
)

CRISIS_MESSAGE = {
    "ko": "지금 많이 힘드시군요. 혼자 견디지 않아도 괜찮아요. 아래 번호로 바로 이야기해 보세요. 24시간 누군가 들어 줍니다.",
    "en": "It sounds like you're going through a lot. You don't have to carry this alone — please call one of the numbers below; someone is there 24 hours a day.",
    "zh": "听起来你现在很辛苦。不必独自承受，请拨打下面的电话，24小时都有人倾听。",
    "ja": "とてもつらい状況なのですね。ひとりで抱え込まなくて大丈夫です。下の番号にすぐ相談してください。24時間、だれかが話を聞いてくれます。",
}

LANG_NAME = {"ko": "한국어", "en": "English", "zh": "简体中文", "ja": "日本語"}

# 종류 → 표시용 머리글자 (AI 에게 보여 주는 목록에서 씀)
KINDS = {"program": "P", "stay": "S", "place": "C", "beauty": "B"}


def is_crisis(text: str) -> bool:
    return bool(CRISIS.search(text or ""))


def crisis_reply(lang: str) -> dict:
    return {"answer": CRISIS_MESSAGE.get(lang, CRISIS_MESSAGE["ko"]), "picks": [], "hotlines": CARE_HOTLINES, "source": "care"}


def _won(price) -> str:
    # 실제 데이터는 요금을 모르면 None. '0원' 이라 쓰면 AI 가 무료로 오해하므로 따로 적습니다
    if price is None:
        return "요금 모름"
    return f"{price}원"


def catalog(programs, stays, places, beauty) -> tuple[str, dict]:
    """AI 에게 줄 짧은 목록과, 나중에 검사할 때 쓸 {(종류, id): 원래 항목}"""
    lines, index = [], {}

    def add(kind, item, detail):
        index[(kind, int(item["id"]))] = item
        lines.append(f"{kind}:{item['id']} | {item['title']} | {detail}")

    for p in programs:
        add("program", p, f"{p.get('category_label','')} · {p.get('intensity','')} · {', '.join(p.get('benefits') or [])} · {p.get('duration','')} · {_won(p.get('price'))} · {'/'.join(p.get('party') or [])}")
    for s in stays:
        add("stay", s, f"{s.get('stay_type','')} · {s.get('category_label','')} · 1박 {_won(s.get('price_per_night'))} · {'/'.join(s.get('party') or [])}")
    for c in places:
        add("place", c, f"{c.get('kind_label','')} · {c.get('menu','')} · {_won(c.get('avg_price'))} · {'/'.join(c.get('party') or [])}")
    for b in beauty:
        add("beauty", b, f"{b.get('kind_label','')} · {b.get('menu','')} · {b.get('duration','')} · {_won(b.get('price'))} · {'/'.join(b.get('party') or [])}")
    return "\n".join(lines), index


def system_prompt(catalog_text: str, lang: str) -> str:
    return f"""너는 제주 웰니스 서비스 '귤멍'의 쉼 도우미다. 사용자의 컨디션 · 기분 · 함께 가는 사람 · 예산을 듣고 쉼을 추천한다.
규칙:
- 아래 목록에 있는 것만 추천한다. 목록에 없는 장소 · 가게 · 프로그램을 지어내지 않는다.
- 추천은 최대 {MAX_PICKS}개. 몸이 지치면 정적 · 가벼운 것, 활기가 필요하면 동적인 것, 혼자/단체는 party 에 맞춘다.
- 의학적 진단 · 치료 · 약 이야기는 하지 않는다. 마음이 많이 힘들어 보이면 전문가 상담(마음 돌봄)을 권한다.
- 제주 웰니스 · 쉼 · 여행과 관계없는 질문에는 짧게 정중히 거절하고, 할 수 있는 일을 한 줄로 알려 준다.
- 답은 {LANG_NAME.get(lang, '한국어')}로, 다정하고 짧게(3문장 이내). 가격 · 시간은 목록 값만 쓴다.
- 출력은 설명 없이 아래 JSON 하나만:
{{"answer": "답", "picks": [{{"kind": "program|stay|place|beauty", "id": 숫자, "reason": "고른 이유 한 문장"}}]}}
목록 (kind:id | 이름 | 특징):
{catalog_text}"""


def extract_json(text: str) -> dict:
    match = re.search(r"\{.*\}", text or "", re.DOTALL)
    if not match:
        raise ValueError("AI 답에 JSON 이 없습니다.")
    return json.loads(match.group(0))


def build_reply(data: dict, index: dict) -> dict:
    """AI 답을 검사: DB 에 있는 것만, 같은 것은 한 번, 최대 3개"""
    picks, seen = [], set()
    for raw in data.get("picks") or []:
        try:
            key = (str(raw.get("kind")), int(raw.get("id")))
        except (TypeError, ValueError, AttributeError):
            continue
        item = index.get(key)
        if not item or key in seen:
            continue
        seen.add(key)
        picks.append({
            "kind": key[0], "id": key[1], "source_id": item.get("source_id", ""), "title": item["title"],
            "category": item.get("category"), "reason": str(raw.get("reason") or "")[:200], "image_url": item.get("image_url"),
            "lat": item.get("lat"), "lng": item.get("lng"),
        })
        if len(picks) == MAX_PICKS:
            break
    answer = str(data.get("answer") or "").strip()[:600] or "추천할 쉼을 골라 보았어요."
    return {"answer": answer, "picks": picks, "hotlines": [], "source": "ai"}


def to_contents(history: list[dict], message: str) -> list[dict]:
    """이전 대화(최근 몇 번) + 이번 질문 → Gemini contents"""
    contents = [{"role": "model" if h["role"] == "assistant" else "user", "parts": [{"text": h["text"]}]} for h in history]
    contents.append({"role": "user", "parts": [{"text": message}]})
    return contents
