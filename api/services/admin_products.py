"""관리자의 제품 만들기 · 고치기 · 지우기. (주소: routers/admin.py)

여기서 정하는 것: 관리자가 보내지 않는 칸(출처 · source_id · 확인한 날)을 서버가 채웁니다.
DB 는 repo 의 함수로만 다룹니다.
"""

from datetime import date
from uuid import uuid4

from schemas import ProductInput


def _today() -> str:
    # 관리자가 가격 · 이름을 직접 넣은 날을 '확인한 날'로 적습니다
    return date.today().isoformat()


def create_product(repo, data: ProductInput) -> dict:
    # source 는 관리자가 만든 제품을 시드 · 실제 데이터와 구별하려고, source_id 는 (source, source_id) 가 겹치지 않게 무작위로
    row = {**data.model_dump(), "source": "admin", "source_id": f"ADM-{uuid4().hex[:8]}", "checked_at": _today()}
    return repo.create_product(row)


def update_product(repo, product_id: int, data: ProductInput) -> dict | None:
    return repo.update_product(product_id, {**data.model_dump(), "checked_at": _today()})


def delete_product(repo, product_id: int) -> bool:
    return repo.delete_product(product_id)
