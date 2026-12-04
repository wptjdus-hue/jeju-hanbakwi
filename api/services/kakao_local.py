"""카카오맵(로컬 API)에서 제주의 에스테틱 · 마사지를 실시간으로 찾아 옵니다. (GET /wellness/beauty/live)

카카오 약관상 검색 결과를 DB · 파일에 저장해 두면 안 되므로(캐시 포함), 요청이 올 때마다 카카오에 물어보고
받은 것은 그대로 돌려주기만 합니다. 어디에도 저장하지 않습니다. 그래서 이 파일에는 DB 코드가 없습니다.
"""

import httpx

from config import settings

SEARCH_URL = "https://dapi.kakao.com/v2/local/search/keyword.json"
PAGE_SIZE = 15  # 카카오가 한 번에 주는 최대 개수
MAX_PAGE = 3    # 카카오가 보여 주는 한계(45건)

# 종류 → 검색어 · 이름 · 분류에 이 낱말이 하나라도 있어야 보여 줌 (엉뚱한 가게 걸러내기)
# 마사지 · 체형관리는 카카오 분류가 넓어 성격이 불분명한 업소가 섞여 들어와서, 에스테틱 · 피부관리만 둡니다.
LIVE_KINDS = {
    "esthetic": {"label": "에스테틱 · 피부관리", "query": "제주 에스테틱", "words": ("에스테틱", "피부관리", "피부")},
}


class LiveUnavailable(Exception):
    """키가 없거나 카카오가 응답하지 않을 때. 화면은 '지금은 불러오지 못했어요' 로 보여 줍니다."""


def kakao_call(query: str, page: int, size: int) -> dict:
    """카카오 키워드 검색 한 번. 키는 오류 글에 넣지 않습니다."""
    key = settings.kakao_rest_api_key
    if not key:
        raise LiveUnavailable("KAKAO_REST_API_KEY 가 없어요")
    try:
        response = httpx.get(
            SEARCH_URL,
            params={"query": query, "page": page, "size": size},
            headers={"Authorization": f"KakaoAK {key}"},
            timeout=8,
        )
    except httpx.HTTPError as error:
        raise LiveUnavailable(f"카카오에 닿지 못했어요 ({type(error).__name__})") from None
    if response.status_code != 200:
        raise LiveUnavailable(f"카카오가 {response.status_code} 로 답했어요")
    return response.json()


def _to_place(doc: dict) -> dict | None:
    try:
        lat, lng = float(doc["y"]), float(doc["x"])
    except (KeyError, ValueError):
        return None
    return {
        "place_id": str(doc.get("id", "")),
        "name": doc.get("place_name", ""),
        "category": (doc.get("category_name") or "").split(">")[-1].strip(),
        "address": doc.get("road_address_name") or doc.get("address_name") or "",
        "phone": doc.get("phone") or None,
        "lat": lat,
        "lng": lng,
        "url": doc.get("place_url") or None,
    }


def search_live(kind: str, page: int = 1, call=None) -> dict:
    """[kind] 종류의 제주 업체를 [page] 쪽(15개씩)으로. [call] 은 시험에서 가짜로 바꿉니다."""
    spec = LIVE_KINDS[kind]
    data = (call or kakao_call)(spec["query"], page, PAGE_SIZE)
    items = []
    for doc in data.get("documents", []):
        place = _to_place(doc)
        if place is None or not place["address"].startswith("제주"):
            continue
        text = f'{place["name"]} {doc.get("category_name", "")}'
        if any(word in text for word in spec["words"]):
            items.append(place)
    meta = data.get("meta", {})
    return {
        "kind": kind,
        "page": page,
        "items": items,
        "has_more": not meta.get("is_end", True) and page < MAX_PAGE,
    }
