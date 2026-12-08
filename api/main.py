"""서버의 시작점. 앱을 만들고, 주소 묶음(라우터)을 끼웁니다.

실행:  uvicorn main:app --reload        (api 폴더에서)
확인:  http://localhost:8000/docs       (주소를 직접 눌러 볼 수 있는 화면)

구조 (자세한 설명은 docs/architecture.md)
  routers/   주소 — 요청을 받아 넘기고 결과를 돌려주기만 합니다
  repo.py    DB — 다른 파일은 DB 를 직접 만지지 않고 여기 함수만 부릅니다
  deps.py    주소들이 함께 쓰는 "주입할 것"
"""

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware

from config import settings
from routers import admin, care, chat, me, spots, system, wellness

app = FastAPI(title="제주 한 바퀴 API", version="1.1.0")

# 다른 주소의 화면(웹·앱)이 이 서버를 부를 수 있게 허락합니다.
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.allowed_origins,
    # 개발 중에는 localhost 의 어떤 포트든 허용 (Flutter 웹은 실행할 때마다 포트가 바뀝니다)
    # + Vercel 에 올린 내 웹(jeju-hanbakwi-wellness.vercel.app 과 그 미리보기 주소)
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1)(:\d+)?|https://jeju-hanbakwi-wellness(-[a-z0-9-]+)?\.vercel\.app",
    allow_methods=["*"],
    allow_headers=["*"],
)

# 모든 응답에 붙이는 보안 머리글 (OWASP A05 점검에서 빠져 있던 것).
# 서버는 JSON 만 돌려주므로 iframe · 파일 종류 짐작 · 캐시에 남기기를 모두 막아도 됩니다.
SECURITY_HEADERS = {
    "X-Content-Type-Options": "nosniff",
    "X-Frame-Options": "DENY",
    "Referrer-Policy": "no-referrer",
}


@app.middleware("http")
async def add_security_headers(request: Request, call_next):
    response = await call_next(request)
    for key, value in SECURITY_HEADERS.items():
        response.headers.setdefault(key, value)
    # 로그인 · 관리자 응답(찜 · 장바구니 · 제품 관리)은 브라우저 · 중간 서버에 저장하지 않게
    if request.url.path.startswith(("/me", "/admin")):
        response.headers["Cache-Control"] = "no-store"
    return response

# 주소 묶음을 끼웁니다. 새 주소 묶음을 만들면 여기에 한 줄 더합니다.
app.include_router(system.router)   # /health
app.include_router(spots.router)    # /meta, /spots
app.include_router(wellness.router) # /wellness — 내 주제(제주 웰니스)
app.include_router(care.router)     # /care — 마음 돌봄(공공 상담 전화 · 상담센터)
app.include_router(chat.router)     # /chat — 귤멍 쉼 도우미(챗봇)
app.include_router(admin.router)    # /admin — 관리자: 제품 만들기 · 고치기 · 지우기
app.include_router(me.router)       # /me — 로그인한 사람의 찜 · 장바구니
