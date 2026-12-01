"""컨디션에 맞춰 집에서 이어 가는 웰니스 제품 고르기 (규칙 방식). DB 를 부르지 않는 순수한 계산만 둡니다.

  1) 원하는 효과 정하기  쉼 유형이 원하는 효과 + 지금 컨디션에서 더할 효과
                         (잠이 얕으면 '수면', 몸이 굳으면 '몸 이완', 생각이 많으면 '마음 안정', 기분이 가라앉으면 '기분 전환')
  2) 점수            맞는 효과마다 점수 + 평점. 지쳐 있으면 몸을 쓰는 도구(가벼운 동적)는 조금 뒤로
  3) 고르기          점수 높은 순으로, 같은 종류(차 · 향 · 입욕 ...)는 겹치지 않게 4개.
                     외로움이 크고 사람을 만나고 싶다면 '함께 하는' 제품을 하나 꼭 넣습니다.

제품 추천은 생활 속 작은 쉼을 돕는 제안일 뿐, 의약품이 아니며 효과를 보장하지 않습니다.
"""

from services.wellness_needs import TYPES

PER_PICK = 4

MESSAGES = {
    "product.benefit": "'{benefit}'에 도움이 되는 집에서의 작은 쉼이에요.",
    "product.together": "가족 · 친구와 함께 마음을 나누기 좋아요.",
    "product.rating": "평점 {rating}점으로 많이 찾는 제품이에요.",
}


def wanted_benefits(r, type_id: str) -> list[str]:
    """유형이 원하는 효과 + 컨디션에서 더할 효과. 앞에 있을수록 중요합니다."""
    wanted: list[str] = []

    def add(b: str):
        if b not in wanted:
            wanted.append(b)

    if r.sleep <= 2:
        add("수면")
    if r.tension >= 4:
        add("몸 이완")
    if r.stress >= 4:
        add("마음 안정")
    if r.mood >= 4 or r.interest >= 4:
        add("기분 전환")
    if r.loneliness >= 4 and r.social_energy >= 3:
        add("관계·소속감")
    for b in TYPES[type_id][3]:
        add(b)
    return wanted


def score(product: dict, r, wanted: list[str]) -> tuple[float, tuple[str, dict]]:
    benefits = product.get("benefits") or []
    matched = [b for b in wanted if b in benefits]
    points = float(product.get("rating") or 0)
    # 앞쪽(더 중요한) 효과일수록 점수를 더 줍니다: 3, 2.5, 2, ...
    points += sum(max(3 - 0.5 * wanted.index(b), 1) for b in matched)
    if r.energy <= 2 and product.get("intensity") == "light":
        points -= 1.5
    if product.get("social") == "together" and not (r.loneliness >= 4 and r.social_energy >= 3):
        points -= 2                       # 함께 하는 제품은 연결이 필요할 때 주로

    if product.get("social") == "together" and "관계·소속감" in matched:
        return points, ("product.together", {})
    if matched:
        # 이유에는 그 제품의 대표 효과(제품에 먼저 적힌 것) 가운데 원하는 것을 씁니다 → 제품마다 이유가 덜 겹칩니다.
        own = next(b for b in benefits if b in wanted)
        return points, ("product.benefit", {"benefit": own})
    return points, ("product.rating", {"rating": str(product.get("rating"))})


def say(code: str, params: dict) -> str:
    return MESSAGES[code].format(**params)


def recommend_products(products: list[dict], r, type_id: str) -> list[dict]:
    wanted = wanted_benefits(r, type_id)
    ranked = sorted(((p, *score(p, r, wanted)) for p in products), key=lambda x: (-x[1], x[0]["id"]))

    picks: list[tuple[dict, tuple[str, dict]]] = []
    need_together = r.loneliness >= 4 and r.social_energy >= 3
    if need_together:
        together = next((x for x in ranked if x[0].get("social") == "together"), None)
        if together:
            picks.append((together[0], together[2]))

    for p, _, reason in ranked:
        if len(picks) >= PER_PICK:
            break
        if any(p["id"] == q["id"] or p["kind"] == q["kind"] for q, _ in picks):
            continue                       # 같은 제품 · 같은 종류는 겹치지 않게
        picks.append((p, reason))

    return [{"product": p, "reason": say(*reason), "reason_code": reason[0], "reason_params": reason[1]} for p, reason in picks]
