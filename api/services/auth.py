"""로그인 확인: 화면이 보낸 Supabase 토큰이 누구 것인지 Supabase 에 묻습니다. (문지기: deps.get_current_user)

화면(웹 · 앱)은 구글 로그인으로 받은 토큰을 `Authorization: Bearer <토큰>` 으로 보냅니다.
화면이 보낸 사용자 ID 를 믿지 않고, Supabase 가 "이 토큰 주인은 누구"라고 알려 준 값만 씁니다.
"""

import httpx

from config import settings
from schemas import User

# 연결은 한 번만 만들어 계속 씁니다. 부를 때마다 새로 만들면 매번 연결 · 보안 설정 시간이 더 걸립니다.
_http = httpx.Client(timeout=5)


class AuthUnavailable(Exception):
    """Supabase 에 닿지 못했을 때. (토큰이 틀린 것과 구별해 503 으로 알립니다)"""


def verify_token(token: str) -> User | None:
    """토큰이 맞으면 그 사람, 틀리거나 만료됐으면 None."""
    try:
        response = _http.get(
            f"{settings.supabase_url}/auth/v1/user",
            headers={"apikey": settings.supabase_service_role_key, "Authorization": f"Bearer {token}"},
        )
    except httpx.HTTPError as error:
        raise AuthUnavailable() from error
    if response.status_code >= 500:
        raise AuthUnavailable()
    if response.status_code != 200:
        return None
    data = response.json()
    if not data.get("id"):
        return None
    return User(id=data["id"], email=data.get("email"))
