"""주소(라우터)들이 함께 쓰는 "주입할 것"들. (의존성 주입)

FastAPI 의 Depends(...) 에 넣는 함수입니다. 주소는 "무엇이 필요한지"만 적고,
실제로 무엇을 줄지는 여기서 정합니다. 그래서 테스트에서는 가짜로 바꿔 끼울 수 있습니다.

  DB  → repo.get_repo
  관리자 확인 → require_admin
  로그인 확인 → get_current_user (테스트에서는 가짜 사용자로 바꿔 끼웁니다)

앞으로 주소들이 함께 쓸 것이 생기면 여기에 함수를 더합니다.
"""

import hmac

from fastapi import Header, HTTPException

from config import settings
from schemas import User


def require_admin(x_admin_token: str | None = Header(default=None)) -> None:
    """관리자 주소 앞에서 X-Admin-Token 머리글을 api/.env 의 ADMIN_TOKEN 과 비교합니다.
    이 브랜치는 로그인을 뺐으므로, 관리자만 아는 키 하나로 확인합니다.
    compare_digest 를 쓰는 까닭: 글자를 앞에서부터 비교하다 멈추면 걸린 시간으로 키를 짐작할 수 있어서."""
    if not settings.admin_token:
        raise HTTPException(status_code=503, detail="관리자 기능이 꺼져 있어요. (ADMIN_TOKEN)")
    if not x_admin_token or not hmac.compare_digest(x_admin_token.encode(), settings.admin_token.encode()):
        raise HTTPException(status_code=401, detail="관리자 키가 맞지 않아요.")


def get_chat_asker():
    """챗봇이 AI 에게 묻는 함수. 테스트에서는 가짜로 바꿔 끼웁니다."""
    from services.gemini import ask_gemini
    return ask_gemini


def get_current_user(authorization: str | None = Header(default=None)) -> User:
    """로그인이 필요한 주소에 붙이는 문지기. `Authorization: Bearer <Supabase 토큰>` 을 Supabase 에 확인받습니다.
    서버에 DB(Supabase)가 없으면(샘플 모드) 확인할 곳이 없으니 503 — 화면은 브라우저 저장으로 계속 씁니다."""
    from services.auth import AuthUnavailable, verify_token

    if not settings.supabase_url or not settings.supabase_service_role_key:
        raise HTTPException(status_code=503, detail="로그인 기능이 꺼져 있어요. (서버에 Supabase 연결 없음)")
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(status_code=401, detail="로그인이 필요합니다.")
    try:
        user = verify_token(authorization[7:].strip())
    except AuthUnavailable:
        raise HTTPException(status_code=503, detail="로그인을 확인할 수 없어요. 잠시 뒤 다시 시도해 주세요.") from None
    if user is None:
        raise HTTPException(status_code=401, detail="로그인 정보가 올바르지 않거나 만료되었습니다.")
    return user
