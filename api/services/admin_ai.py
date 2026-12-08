"""관리자: AI(Gemini)에게 제품 정리를 시키기. (주소: routers/admin.py 의 /admin/ai/...)

하는 일
  1) plan: 지금 제품 목록을 짧게 정리해 관리자의 글과 함께 AI 에게 주고, 변경안(JSON)을 받습니다.
  2) AI 답을 검사합니다: 없는 제품 번호 · 규칙(ProductInput)에 맞지 않는 값은 버리고, 10개까지만. → 저장하지 않음
  3) apply: 관리자가 미리 보고 '적용'한 변경안만 admin_products 로 실제 반영합니다.

왜 두 단계인가: AI 는 말을 잘못 알아들을 수 있습니다. 바꾸는 일은 AI 가 하고, 사람은 마지막에 승인만 합니다.
"""

from pydantic import ValidationError

from constants import BENEFITS
from schemas import MAX_AI_ACTIONS, ProductInput
from services import admin_products
from services.chat import extract_json

KIND_IDS = "tea · aroma · bath · sleep · move · care · mind · together"
INPUT_FIELDS = list(ProductInput.model_fields)
NULLABLE_FIELDS = {"price", "brand", "buy_url", "image_url"}


def catalog(products: list[dict]) -> str:
    """AI 에게 보여 줄 제품 목록 (한 줄에 하나, 번호를 꼭 붙임 → 고치기 · 지우기는 이 번호로만)"""
    lines = []
    for p in products:
        price = "가격 모름" if p.get("price") is None else f"{p['price']}원"
        benefits = ",".join(p.get("benefits") or [])
        lines.append(f"#{p['id']} | {p['title']} | {p['kind']} | {price} | 효과:{benefits} | 업체:{p.get('brand') or '-'}")
    return "\n".join(lines) or "(제품 없음)"


def system_prompt(products: list[dict]) -> str:
    return f"""너는 제주 웰니스 쇼핑몰 '귤멍'의 제품 관리 도우미야. 관리자의 요청을 제품 변경안(JSON)으로 바꿔.

[지금 제품 목록]
{catalog(products)}

[규칙]
- 반드시 아래 모양의 JSON 하나로만 답해. 다른 글은 쓰지 마.
  {{"summary": "한국어 한두 문장 요약", "actions": [{{"op": "create|update|delete", "id": 번호 또는 null, "title": "제품 이름", "product": {{...}} 또는 null, "reason": "한국어 짧은 이유"}}]}}
- update · delete 는 위 목록에 있는 번호(id)만 써. 목록에 없는 제품은 고치거나 지우지 마.
- create 는 id 를 null 로. 관리자가 말하지 않은 제품을 지어내지 마.
- product 칸: kind({KIND_IDS} 중 하나), title(80자까지), overview, how_to, benefits({", ".join(BENEFITS)} 중에서만),
  price(원, 정수, 모르면 null), brand, buy_url, image_url(모르면 null). update 는 바꾸려는 칸만 넣어도 돼.
- delete 는 관리자가 지우라고 분명히 말했을 때만. product 는 null.
- 변경은 {MAX_AI_ACTIONS}개까지. 할 일이 없거나 요청을 알 수 없으면 actions 를 빈 배열로 하고 summary 에 까닭을 써.
- 가격 · 업체처럼 모르는 사실은 지어내지 말고 null 로 둬."""


def to_contents(message: str) -> list[dict]:
    return [{"role": "user", "parts": [{"text": message}]}]


def _current_input(product: dict) -> dict:
    """지금 제품에서 ProductInput 칸만 (update 는 이 값 위에 AI 가 바꾼 칸을 덮음)"""
    return {k: product.get(k) for k in INPUT_FIELDS if k in product}


def _valid_product(data) -> dict | None:
    try:
        return ProductInput.model_validate(data).model_dump()
    except ValidationError:
        return None


def build_plan(data: dict, products: list[dict]) -> dict:
    """AI 답 검사: 규칙에 맞는 변경만, 같은 제품은 한 번, 10개까지"""
    by_id = {p["id"]: p for p in products}
    actions, touched = [], set()
    for raw in data.get("actions") or []:
        if len(actions) >= MAX_AI_ACTIONS:
            break
        if not isinstance(raw, dict):
            continue
        op, reason = raw.get("op"), str(raw.get("reason") or "")[:200]
        changes = raw.get("product") if isinstance(raw.get("product"), dict) else {}
        # AI 는 모르는 글 칸(소개 · 쓰는 법 등)을 null 로 보내곤 함 → '안 줌'으로 보고 기본값 · 지금 값을 씀.
        # 가격 · 업체 · 주소는 null 이 '모름'이라는 뜻이라 그대로 둡니다.
        changes = {k: v for k, v in changes.items() if v is not None or k in NULLABLE_FIELDS}
        if isinstance(changes.get("benefits"), str):  # 효과 하나를 목록 대신 글자로 보낼 때
            changes["benefits"] = [changes["benefits"]]
        if op == "create":
            product = _valid_product(changes)
            if product:
                actions.append({"op": "create", "id": None, "title": product["title"], "product": product, "reason": reason})
            continue
        try:
            pid = int(raw.get("id"))
        except (TypeError, ValueError):
            continue
        current = by_id.get(pid)
        if current is None or pid in touched or op not in ("update", "delete"):
            continue  # 없는 번호(AI 가 지어냄) · 같은 제품 두 번 · 모르는 일은 버림
        if op == "update":
            product = _valid_product({**_current_input(current), **changes})
            if product is None or product == _valid_product(_current_input(current)):
                continue  # 규칙에 안 맞거나 바뀐 것이 없음
            actions.append({"op": "update", "id": pid, "title": product["title"], "product": product, "reason": reason})
        else:
            actions.append({"op": "delete", "id": pid, "title": current["title"], "product": None, "reason": reason})
        touched.add(pid)
    summary = str(data.get("summary") or "").strip()[:300] or ("바꿀 것이 없어요." if not actions else "변경안을 만들었어요.")
    return {"summary": summary, "actions": actions}


def apply_plan(repo, actions) -> dict:
    """미리 본 변경안 적용. 그 사이 지워진 제품은 건너뜁니다(skipped)."""
    result = {"created": 0, "updated": 0, "deleted": 0, "skipped": 0}
    for a in actions:
        if a.op == "create" and a.product:
            admin_products.create_product(repo, a.product)
            result["created"] += 1
        elif a.op == "update" and a.id is not None and a.product and admin_products.update_product(repo, a.id, a.product):
            result["updated"] += 1
        elif a.op == "delete" and a.id is not None and admin_products.delete_product(repo, a.id):
            result["deleted"] += 1
        else:
            result["skipped"] += 1
    return result
