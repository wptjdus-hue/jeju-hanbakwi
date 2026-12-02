"""마음 돌봄 주소. 누구나 볼 수 있습니다.

  GET /care?kind=mental   공공 상담 전화 + 제주 공공 상담센터 (kind 는 없어도 됨)
"""

from fastapi import APIRouter, Depends, Query

from repo import get_repo
from schemas import CareInfo, CareKind
from services.care import build_care

router = APIRouter(prefix="/care", tags=["마음 돌봄"])


@router.get("", response_model=CareInfo)
def care(
    kind: CareKind | None = Query(default=None, description="mental 정신건강 · addiction 중독 · youth 청소년"),
    repo=Depends(get_repo),
):
    return build_care(repo.list_care_centers(kind=kind))
