"""관리자 주소: 제품 만들기 · 고치기 · 지우기. 모두 X-Admin-Token 머리글이 맞아야 합니다(deps.require_admin).

  GET    /admin/check            관리자 키 확인
  POST   /admin/products         제품 만들기
  PUT    /admin/products/{id}    제품 고치기
  DELETE /admin/products/{id}    제품 지우기
  POST   /admin/ai/plan          AI(Gemini)에게 시킬 일 → 제품 변경안 (저장 안 함)
  POST   /admin/ai/apply         미리 본 변경안을 적용
  (읽기 · 검색은 GET /wellness/products?q=... 를 함께 씁니다)
"""

from fastapi import APIRouter, Depends, HTTPException, Response

from config import settings
from deps import get_chat_asker, require_admin
from repo import get_repo
from schemas import AdminAiApply, AdminAiPlan, AdminAiRequest, AdminAiResult, ProductInput, WellnessProduct
from services import admin_ai, admin_products
from services.gemini import GeminiKeyError, GeminiUnavailable

# dependencies 에 넣으면 이 파일의 모든 주소가 관리자 확인을 먼저 거칩니다 (하나라도 빠뜨리지 않게)
router = APIRouter(prefix="/admin", tags=["관리자"], dependencies=[Depends(require_admin)])

NOT_FOUND = "제품을 찾을 수 없습니다."


@router.get("/check")
def check():
    return {"ok": True}


@router.post("/products", response_model=WellnessProduct, status_code=201)
def create_product(data: ProductInput, repo=Depends(get_repo)):
    return admin_products.create_product(repo, data)


@router.put("/products/{product_id}", response_model=WellnessProduct)
def update_product(product_id: int, data: ProductInput, repo=Depends(get_repo)):
    product = admin_products.update_product(repo, product_id, data)
    if product is None:
        raise HTTPException(status_code=404, detail=NOT_FOUND)
    return product


@router.delete("/products/{product_id}", status_code=204)
def delete_product(product_id: int, repo=Depends(get_repo)):
    if not admin_products.delete_product(repo, product_id):
        raise HTTPException(status_code=404, detail=NOT_FOUND)
    return Response(status_code=204)


def _ai_error(status: int, code: str, message: str) -> HTTPException:
    return HTTPException(status_code=status, detail={"code": code, "message": message})


@router.post("/ai/plan", response_model=AdminAiPlan)
def ai_plan(body: AdminAiRequest, repo=Depends(get_repo), ask=Depends(get_chat_asker)):
    """관리자의 글 → AI 가 만든 제품 변경안. 여기서는 아무것도 저장하지 않습니다."""
    if not settings.gemini_api_key:
        raise _ai_error(503, "no_server_key", "서버에 Gemini 키(GEMINI_API_KEY)가 없어요.")
    products, _ = repo.list_products(limit=50)
    try:
        text, _tokens = ask(settings.gemini_api_key, admin_ai.system_prompt(products), admin_ai.to_contents(body.message),
                            temperature=0.2, max_tokens=4000)
        return admin_ai.build_plan(admin_ai.extract_json(text), products)
    except GeminiKeyError:
        raise _ai_error(503, "server_key_error", "서버의 Gemini 키를 쓸 수 없어요.")
    except (GeminiUnavailable, ValueError):
        raise _ai_error(502, "ai_error", "AI 가 답하지 못했어요. 잠시 뒤 다시 시켜 주세요.")


@router.post("/ai/apply", response_model=AdminAiResult)
def ai_apply(body: AdminAiApply, repo=Depends(get_repo)):
    """미리 본 변경안 적용 (본문은 ProductInput 규칙으로 다시 검사됨)"""
    return admin_ai.apply_plan(repo, body.actions)
