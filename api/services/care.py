"""마음 돌봄: 공공 상담 전화 + 제주 공공 상담센터를 한 번에 묶어 돌려줍니다.

센터는 DB(repo.list_care_centers)에서, 확인한 날 · 출처는 원본 자료(api/data/care_centers.json)에서 가져옵니다.
출처를 함께 보여 줘야 사용자가 "어디서 확인한 정보인지" 알 수 있습니다.
"""

import json
from functools import lru_cache
from pathlib import Path

from constants import CARE_HOTLINES, CARE_NOTICE

DATA_FILE = Path(__file__).parent.parent / "data" / "care_centers.json"


@lru_cache
def care_meta() -> dict:
    data = json.loads(DATA_FILE.read_text(encoding="utf-8"))
    return {"verified_on": data["verified_on"], "sources": data["sources"]}


def build_care(centers: list[dict]) -> dict:
    return {"hotlines": CARE_HOTLINES, "centers": centers, "notice": CARE_NOTICE, **care_meta()}
