"""챗봇 주소: 귤멍 쉼 도우미.

  POST /chat         질문 → 답 + DB 에서 고른 추천(최대 3) / 위기 표현이면 바로 상담 안내
  GET  /chat/usage   이 기기 · IP 의 무료 사용 횟수

머리글
  X-Client-Id   (필수) 브라우저 · 앱이 처음 만든 무작위 id. 무료 횟수를 세는 데 씁니다.
  X-Gemini-Key  (선택) 본인 Gemini 키. 있으면 무료 횟수와 상관없이 그 키로 묻고, 키는 저장하지 않습니다.

무분별한 호출 막기
  - 서버 키 무료: 기기 또는 IP 마다 CHAT_FREE_LIMIT(기본 3)번. 넘으면 429 free_limit
  - 모든 요청: 같은 IP 에서 1분에 10번까지 (넘으면 429 too_fast)
  - 질문 500자 · 이전 대화 6개까지 (넘으면 422)
"""

import hashlib
import re
import time
from collections import defaultdict, deque

from fastapi import APIRouter, Depends, Header, HTTPException, Request

from config import settings
from deps import get_chat_asker
from repo import get_repo
from schemas import ChatRequest, ChatResponse, ChatUsage
from services.chat import build_reply, catalog, crisis_reply, extract_json, is_crisis, system_prompt, to_contents
from services.gemini import GeminiKeyError, GeminiUnavailable

router = APIRouter(prefix="/chat", tags=["챗봇"])

CLIENT_ID = re.compile(r"^[A-Za-z0-9-]{8,64}$")
BURST_LIMIT, BURST_WINDOW_S = 10, 60
_recent: dict[str, deque] = defaultdict(deque)  # IP 해시 → 최근 요청 시각들 (서버가 켜져 있는 동안)


def _ip_hash(request: Request) -> str:
    forwarded = request.headers.get("x-forwarded-for", "")
    ip = forwarded.split(",")[0].strip() or (request.client.host if request.client else "unknown")
    return hashlib.sha256(f"gyulmeong:{ip}".encode()).hexdigest()[:32]


def _client(client_id: str | None) -> str:
    if not client_id or not CLIENT_ID.match(client_id):
        raise HTTPException(status_code=400, detail={"code": "no_client", "message": "X-Client-Id 머리글이 필요합니다."})
    return client_id


def _too_fast(ip_hash: str) -> bool:
    now, recent = time.monotonic(), _recent[ip_hash]
    while recent and now - recent[0] > BURST_WINDOW_S:
        recent.popleft()
    if len(recent) >= BURST_LIMIT:
        return True
    recent.append(now)
    return False


def _usage(repo, client_id, ip_hash, own_key=False) -> dict:
    used = repo.count_free_chats(client_id, ip_hash)
    limit = settings.chat_free_limit
    return {"free_limit": limit, "used": used, "remaining": max(0, limit - used), "own_key": own_key}


@router.get("/usage", response_model=ChatUsage)
def chat_usage(request: Request, x_client_id: str | None = Header(default=None), repo=Depends(get_repo)):
    return _usage(repo, _client(x_client_id), _ip_hash(request))


@router.post("", response_model=ChatResponse)
def chat(
    body: ChatRequest,
    request: Request,
    x_client_id: str | None = Header(default=None),
    x_gemini_key: str | None = Header(default=None),
    repo=Depends(get_repo),
    ask=Depends(get_chat_asker),
):
    client_id, ip_hash = _client(x_client_id), _ip_hash(request)
    if _too_fast(ip_hash):
        raise HTTPException(status_code=429, detail={"code": "too_fast", "message": "잠시 뒤에 다시 물어봐 주세요."})

    # 1) 위기 표현: AI 없이 바로 상담 안내 (무료 횟수도 쓰지 않음)
    if is_crisis(body.message):
        return {**crisis_reply(body.lang), "usage": _usage(repo, client_id, ip_hash)}

    # 2) 어떤 키로 물을지: 본인 키가 있으면 그 키, 없으면 서버 키(무료 횟수 안에서만)
    own_key = (x_gemini_key or "").strip()
    if own_key:
        key, key_source = own_key, "user"
    else:
        if not settings.gemini_api_key:
            raise HTTPException(status_code=503, detail={"code": "no_server_key", "message": "지금은 챗봇을 쓸 수 없어요. 본인 키를 넣어 주세요."})
        if repo.count_free_chats(client_id, ip_hash) >= settings.chat_free_limit:
            raise HTTPException(status_code=429, detail={"code": "free_limit", "message": "무료 질문을 모두 썼어요. 본인 Gemini 키를 넣으면 계속 쓸 수 있어요."})
        key, key_source = settings.gemini_api_key, "server"

    # 3) DB 목록을 함께 주고 묻기 → DB 에 있는 것만 남기기
    programs, _ = repo.list_wellness(size=50)
    stays, _ = repo.list_stays(size=50)
    places, _ = repo.list_places(size=50)
    beauty, _ = repo.list_beauty(size=50)
    text_list, index = catalog(programs, stays, places, beauty)
    try:
        text, tokens = ask(key, system_prompt(text_list, body.lang), to_contents([h.model_dump() for h in body.history], body.message))
        reply = build_reply(extract_json(text), index)
    except GeminiKeyError:
        if key_source == "user":
            raise HTTPException(status_code=400, detail={"code": "bad_key", "message": "넣은 Gemini 키를 쓸 수 없어요. 키를 확인해 주세요."})
        raise HTTPException(status_code=503, detail={"code": "server_key_error", "message": "지금은 챗봇을 쓸 수 없어요."})
    except (GeminiUnavailable, ValueError):
        raise HTTPException(status_code=502, detail={"code": "ai_error", "message": "답을 만들지 못했어요. 잠시 뒤 다시 물어봐 주세요."})

    repo.add_chat_usage(client_id, ip_hash, key_source, tokens)
    return {**reply, "usage": _usage(repo, client_id, ip_hash, own_key=key_source == "user")}
