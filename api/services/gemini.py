"""Gemini 에게 한 번 묻기 (google 의 REST 주소를 httpx 로 직접 부릅니다 → 새 패키지가 필요 없습니다).

키는 요청 머리(x-goog-api-key)로만 보내고, 기록하거나 저장하지 않습니다.
"""

import httpx

from config import settings

TIMEOUT_S = 20  # 배포 서버의 응답 시간 제한 안에 끝나도록


class GeminiKeyError(Exception):
    """키가 틀렸거나 권한이 없음 (사용자 키라면 '키를 확인해 주세요')"""


class GeminiUnavailable(Exception):
    """Gemini 에 닿지 못했거나 오류 (잠시 뒤 다시)"""


def ask_gemini(api_key: str, system: str, contents: list[dict], *, temperature: float = 0.6, max_tokens: int = 800) -> tuple[str, int]:
    """(답 글, 쓴 토큰 수). contents 는 [{"role": "user"|"model", "parts": [{"text": ...}]}, ...]
    관리자 AI 처럼 정확해야 하고 답이 긴 곳은 temperature 를 낮추고 max_tokens 를 늘려 부릅니다."""
    url = f"https://generativelanguage.googleapis.com/v1beta/models/{settings.gemini_model}:generateContent"
    body = {
        "system_instruction": {"parts": [{"text": system}]},
        "contents": contents,
        "generationConfig": {"temperature": temperature, "maxOutputTokens": max_tokens, "responseMimeType": "application/json"},
    }
    for _attempt in range(2):  # 503(요청이 몰려 잠깐 바쁨)은 자주 오고 금방 풀려서 한 번 더 묻습니다
        try:
            response = httpx.post(url, json=body, headers={"x-goog-api-key": api_key}, timeout=TIMEOUT_S)
        except httpx.HTTPError as error:
            raise GeminiUnavailable(str(error)) from error
        if response.status_code != 503:
            break
    # 키 문제: 401 · 403, 또는 400 인데 오류 글에 'API key' 가 들어 있을 때 (틀린 키는 400 으로 오기도 합니다)
    key_problem = response.status_code in (401, 403) or (response.status_code == 400 and "API key" in response.text)
    if key_problem:
        raise GeminiKeyError(response.status_code)
    if response.status_code != 200:
        raise GeminiUnavailable(f"HTTP {response.status_code}")
    data = response.json()
    try:
        text = data["candidates"][0]["content"]["parts"][0]["text"]
    except (KeyError, IndexError, TypeError) as error:
        raise GeminiUnavailable("빈 답") from error
    tokens = int((data.get("usageMetadata") or {}).get("totalTokenCount") or 0)
    return text, tokens
