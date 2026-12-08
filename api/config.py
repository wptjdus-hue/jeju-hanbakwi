"""환경변수(.env)를 한 곳에서 읽습니다.

비밀 값은 코드에 적지 않고 api/.env 파일에 둡니다. (.env 는 git 에 올라가지 않습니다)
처음에는 .env.example 을 .env 로 복사해서 값을 채우세요.
"""

import os
from pathlib import Path

from dotenv import load_dotenv

# 어디서 실행하든 api/.env 를 읽도록 이 파일 위치를 기준으로 찾습니다.
load_dotenv(Path(__file__).parent / ".env")


def _env(name: str, default: str = "") -> str:
    # 붙여 넣거나 파이프로 넣을 때 섞이는 BOM · 따옴표까지 지웁니다.
    return os.getenv(name, default).strip().strip("﻿").strip().strip('"').strip()


class Settings:
    # Supabase (DB)
    supabase_url = _env("SUPABASE_URL").rstrip("/")
    supabase_service_role_key = _env("SUPABASE_SERVICE_ROLE_KEY")

    # 이 서버를 불러도 되는 화면 주소들(쉼표로 구분). 배포한 웹·앱 주소를 여기에 추가합니다.
    allowed_origins = [o.strip() for o in _env("ALLOWED_ORIGINS", "http://localhost:3000").split(",") if o.strip()]

    # 챗봇(Gemini). 키는 비밀 값 → api/.env 와 배포 서비스의 환경변수에만
    gemini_api_key = _env("GEMINI_API_KEY")
    gemini_model = _env("GEMINI_MODEL", "gemini-3.5-flash-lite")
    chat_free_limit = int(_env("CHAT_FREE_LIMIT", "3"))  # 서버 키로 무료로 물어볼 수 있는 횟수 (기기 · IP 마다)

    # 한국관광공사 TourAPI. 키는 비밀 값 → api/.env 에만 (tools/fetch_real_wellness.py 가 씀)
    tour_api_key = _env("TOUR_API_KEY")
    tour_api_base = _env("TOUR_API_BASE", "https://apis.data.go.kr/B551011").rstrip("/")

    # 카카오 로컬 검색(REST API 키). 비밀 값 → api/.env 와 배포 서비스의 환경변수에만 (services/kakao_local.py 가 씀)
    kakao_rest_api_key = _env("KAKAO_REST_API_KEY")

    # 관리자 키(제품 만들기 · 고치기 · 지우기). 비밀 값 → api/.env 와 배포 서비스의 환경변수에만. 비면 관리자 기능 꺼짐
    admin_token = _env("ADMIN_TOKEN")

    # DB 없이 도는 서버(샘플 모드)가 읽을 웰니스 데이터: sample · real (api/data/real)
    wellness_data = _env("WELLNESS_DATA", "sample")


settings = Settings()
