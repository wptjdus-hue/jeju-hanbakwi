"""로그인한 사람의 주소: 내 정보, 찜, 장바구니. (일은 services/user_saves.py)

  GET    /me                        내 정보
  GET    /me/saves                  찜 + 장바구니
  POST   /me/saves/merge            로그인 전 브라우저에 모은 것 합치기
  PUT    /me/favorites/{key}        찜 추가 (key 예: stay:3)
  DELETE /me/favorites/{key}        찜 빼기
  PUT    /me/cart/{product_id}      장바구니 수량 (0 이면 빼기)

get_current_user 가 토큰으로 확인해 준 user.id 만 씁니다. 화면이 보낸 사용자 ID 는 받지 않습니다.
"""

from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, Path, Response

from deps import get_current_user
from repo import get_repo
from schemas import FAVORITE_KEY_PATTERN, MAX_CART_LINES, MAX_FAVORITES, CartQty, Saves, SavesMerge, User
from services import user_saves

router = APIRouter(prefix="/me", tags=["내 정보"])

TOO_MANY = f"찜은 {MAX_FAVORITES}개, 장바구니는 {MAX_CART_LINES}줄까지 저장할 수 있어요."
# key · product_id 에 / 가 섞여도 받도록 :path. 모양은 Path(pattern=...) 로 검사합니다.
FavKey = Annotated[str, Path(pattern=FAVORITE_KEY_PATTERN)]
ProductId = Annotated[str, Path(min_length=1, max_length=64)]


@router.get("", response_model=User)
def me(user: User = Depends(get_current_user)):
    return user


@router.get("/saves", response_model=Saves)
def get_saves(user: User = Depends(get_current_user), repo=Depends(get_repo)):
    return user_saves.get_saves(repo, user.id)


@router.post("/saves/merge", response_model=Saves)
def merge_saves(data: SavesMerge, user: User = Depends(get_current_user), repo=Depends(get_repo)):
    try:
        return user_saves.merge(repo, user.id, data)
    except user_saves.TooMany:
        raise HTTPException(status_code=400, detail=TOO_MANY) from None


@router.put("/favorites/{key:path}", status_code=204)
def add_favorite(key: FavKey, user: User = Depends(get_current_user), repo=Depends(get_repo)):
    try:
        user_saves.add_favorite(repo, user.id, key)
    except user_saves.TooMany:
        raise HTTPException(status_code=400, detail=TOO_MANY) from None
    return Response(status_code=204)


@router.delete("/favorites/{key:path}", status_code=204)
def remove_favorite(key: FavKey, user: User = Depends(get_current_user), repo=Depends(get_repo)):
    user_saves.remove_favorite(repo, user.id, key)
    return Response(status_code=204)


@router.put("/cart/{product_id:path}")
def set_cart_qty(product_id: ProductId, data: CartQty, user: User = Depends(get_current_user), repo=Depends(get_repo)):
    try:
        return user_saves.set_cart_qty(repo, user.id, product_id, data.qty)
    except user_saves.TooMany:
        raise HTTPException(status_code=400, detail=TOO_MANY) from None
