"""관리자 주소: 제품 만들기 · 고치기 · 지우기. 모두 X-Admin-Token 머리글이 맞아야 합니다(deps.require_admin).

  GET    /admin/check            관리자 키 확인
  POST   /admin/products         제품 만들기
  PUT    /admin/products/{id}    제품 고치기
  DELETE /admin/products/{id}    제품 지우기
  (읽기 · 검색은 GET /wellness/products?q=... 를 함께 씁니다)
"""

from fastapi import APIRouter, Depends, HTTPException, Response

from deps import require_admin
from repo import get_repo
from schemas import ProductInput, WellnessProduct
from services import admin_products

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
