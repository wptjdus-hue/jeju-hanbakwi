// 서버(FastAPI)와 통하는 유일한 문입니다. 화면은 fetch 를 직접 부르지 않고 여기 함수만 씁니다.
// (main 브랜치의 web/src/lib/api.ts 와 같은 방식. 새 서버 주소를 쓰려면 여기에 함수를 하나 더하세요)
import { buildQuery } from "./format";
import type { BeautyKind, LivePlaceList, WellnessBeautyList } from "./beauty";
import type { CareInfo, CareKind } from "./care";
import type { ChatReply, ChatRequest, ChatUsage } from "./chat";
import type { AiAction, AiPlan, AiResult, ProductInput } from "./admin";
import type { Spot } from "./types";
import type {
  Benefit,
  ProductKind,
  WellnessProduct,
  WellnessProductList,
  Course,
  CourseRequest,
  Season,
  WellnessCategoryId,
  WellnessList,
  WellnessMeta,
  Intensity,
  NeedsRequest,
  NeedsResult,
  Party,
  PlaceKind,
  WellnessPlaceList,
  WellnessProgram,
  WellnessStayDetail,
  WellnessStayList,
} from "./wellness";

export type SpotList = { items: Spot[]; total: number; page: number; size: number };

// web/.env.local 에 NEXT_PUBLIC_API_URL 을 넣으면 그 주소를, 없으면 내 PC 의 서버를 씁니다.
export const API_URL = (process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000").replace(/\/$/, "");

/** 서버가 오류를 돌려줬을 때(또는 서버에 닿지 못했을 때) 던지는 오류. */
export class ApiError extends Error {
  status: number; // 서버에 닿지 못했으면 0
  code?: string; // 서버가 detail.code 로 알려 준 까닭 (예: 챗봇의 free_limit)
  constructor(status: number, message: string, code?: string) {
    super(message);
    this.name = "ApiError";
    this.status = status;
    this.code = code;
  }
}

type Translate = (key: "error.connect" | "error.http" | "error.unknown", params?: Record<string, string | number>) => string;

/** 화면에 보여 줄 오류 문구. t(번역 함수)를 주면 지금 언어로, 없으면 한국어로. */
export function errorMessage(error: unknown, t?: Translate): string {
  if (error instanceof ApiError) {
    if (!t) return error.message;
    return error.status === 0 ? t("error.connect") : t("error.http", { status: error.status });
  }
  return t ? t("error.unknown") : "알 수 없는 오류가 났어요. 잠시 뒤 다시 시도해 주세요.";
}

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  let response: Response;
  try {
    response = await fetch(`${API_URL}${path}`, {
      ...init,
      headers: { "Content-Type": "application/json", ...init?.headers },
    });
  } catch {
    throw new ApiError(0, "서버에 연결하지 못했어요. 백엔드(localhost:8000)가 켜져 있는지 확인해 주세요.");
  }
  if (!response.ok) {
    const detail = await response.json().then((b) => b?.detail).catch(() => null);
    const code = typeof detail?.code === "string" ? detail.code : undefined;
    throw new ApiError(response.status, `요청을 처리하지 못했어요. (오류 ${response.status})`, code);
  }
  if (response.status === 204) return undefined as T; // 지우기처럼 본문이 없는 응답
  return (await response.json()) as T;
}

/** 관광지 목록 (GET /spots). 홈의 '지금 가기 좋은 관광지' 줄에서 씁니다. */
export function listSpots(params: { size?: number } = {}): Promise<SpotList> {
  return request<SpotList>(`/spots${buildQuery(params)}`);
}

/** 주제 요약 · 분류 · 계절 · 학습용 안내 */
export function getWellnessMeta(): Promise<WellnessMeta> {
  return request<WellnessMeta>("/wellness/meta");
}

/** 웰니스 프로그램 목록. 분류 · 계절로 거를 수 있습니다(계절은 '사계절' 프로그램도 함께). */
export function listWellness(
  params: { category?: WellnessCategoryId | null; season?: Season | null; party?: Party | null; intensity?: Intensity | null } = {},
): Promise<WellnessList> {
  return request<WellnessList>(`/wellness${buildQuery({ ...params, size: 50 })}`);
}

/** 웰니스 프로그램 하나. 없는 번호면 ApiError(404) */
export function getWellness(id: number | string): Promise<WellnessProgram> {
  return request<WellnessProgram>(`/wellness/${encodeURIComponent(String(id))}`);
}

/** 웰니스 프로그램을 운영하는 숙소 목록 */
export function listStays(params: { category?: WellnessCategoryId | null; party?: Party | null } = {}): Promise<WellnessStayList> {
  return request<WellnessStayList>(`/wellness/stays${buildQuery({ ...params, size: 50 })}`);
}

/** 웰니스 카페 · 식당 목록 (kind: cafe · restaurant, party: solo · group) */
export function listPlaces(params: { kind?: PlaceKind | null; party?: Party | null } = {}): Promise<WellnessPlaceList> {
  return request<WellnessPlaceList>(`/wellness/places${buildQuery({ ...params, size: 50 })}`);
}

/** 숙소 하나 + 운영하는 프로그램. 없는 번호면 ApiError(404) */
export function getStay(id: number | string): Promise<WellnessStayDetail> {
  return request<WellnessStayDetail>(`/wellness/stays/${encodeURIComponent(String(id))}`);
}

/** 집에서 이어 가는 웰니스 제품 (효과 · 종류 · 글자 검색). 커서 페이지네이션: 앞 응답의 next_cursor 를 cursor 로 */
export function listProducts(
  params: { benefit?: Benefit | null; kind?: ProductKind | null; q?: string | null; cursor?: number | null; limit?: number } = {},
): Promise<WellnessProductList> {
  return request<WellnessProductList>(`/wellness/products${buildQuery(params)}`);
}

// ---------- 관리자 (X-Admin-Token 머리글. 키는 관리자가 화면에 넣은 값이며 코드에 적지 않습니다) ----------
const adminHeaders = (token: string) => ({ "X-Admin-Token": token });

/** 관리자 키가 맞는지 확인 (틀리면 ApiError 401, 서버에 키가 없으면 503) */
export function checkAdmin(token: string): Promise<{ ok: boolean }> {
  return request<{ ok: boolean }>("/admin/check", { headers: adminHeaders(token) });
}

/** 제품 만들기 */
export function createProduct(token: string, body: ProductInput): Promise<WellnessProduct> {
  return request<WellnessProduct>("/admin/products", { method: "POST", headers: adminHeaders(token), body: JSON.stringify(body) });
}

/** 제품 고치기 (없으면 ApiError 404) */
export function updateProduct(token: string, id: number, body: ProductInput): Promise<WellnessProduct> {
  return request<WellnessProduct>(`/admin/products/${id}`, { method: "PUT", headers: adminHeaders(token), body: JSON.stringify(body) });
}

/** AI 에게 시킬 일 → 제품 변경안 (저장 안 함). 서버에 Gemini 키가 없으면 ApiError 503(code no_server_key) */
export function planAdminAi(token: string, message: string): Promise<AiPlan> {
  return request<AiPlan>("/admin/ai/plan", { method: "POST", headers: adminHeaders(token), body: JSON.stringify({ message }) });
}

/** 미리 본 AI 변경안 적용 */
export function applyAdminAi(token: string, actions: AiAction[]): Promise<AiResult> {
  return request<AiResult>("/admin/ai/apply", { method: "POST", headers: adminHeaders(token), body: JSON.stringify({ actions }) });
}

/** 제품 지우기 (없으면 ApiError 404) */
export function deleteProduct(token: string, id: number): Promise<void> {
  return request<void>(`/admin/products/${id}`, { method: "DELETE", headers: adminHeaders(token) });
}

/** 나에게 필요한 쉼 찾기 (몸 · 마음 · 관계 → 유형 + 혼자/함께 추천 + 제품). 답변은 서버에 저장되지 않습니다. */
export function findNeeds(body: NeedsRequest): Promise<NeedsResult> {
  return request<NeedsResult>("/wellness/needs", { method: "POST", body: JSON.stringify(body) });
}

/** 컨디션 · 선호도로 나만의 웰니스 코스 */
export function makeWellnessCourse(body: CourseRequest): Promise<Course> {
  return request<Course>("/wellness/course", { method: "POST", body: JSON.stringify(body) });
}

/** 마음 돌봄: 공공 상담 전화 + 제주 공공 상담센터 (kind 로 거르기) */
export function getCare(params: { kind?: CareKind | null } = {}): Promise<CareInfo> {
  return request<CareInfo>(`/care${buildQuery(params)}`);
}

/** 뷰티 · 스파 (마사지 · 에스테틱 · 피부 관리, 종류 · 혼자/단체로 거르기) */
export function listBeauty(params: { kind?: BeautyKind | null; party?: Party | null } = {}): Promise<WellnessBeautyList> {
  return request<WellnessBeautyList>(`/wellness/beauty${buildQuery({ ...params, size: 50 })}`);
}

/** 지도(카카오맵)에서 실시간으로 찾은 제주 에스테틱 · 피부관리 (저장 안 함, 15개씩 1~3쪽) */
export function listBeautyLive(page = 1): Promise<LivePlaceList> {
  return request<LivePlaceList>(`/wellness/beauty/live${buildQuery({ page })}`);
}

// 챗봇 머리글: 기기 id(무료 횟수 세기) + 있으면 본인 Gemini 키
function chatHeaders(clientId: string, ownKey?: string | null): Record<string, string> {
  return ownKey ? { "X-Client-Id": clientId, "X-Gemini-Key": ownKey } : { "X-Client-Id": clientId };
}

/** 귤멍 쉼 도우미에게 묻기 (POST /chat) */
export function sendChat(body: ChatRequest, clientId: string, ownKey?: string | null): Promise<ChatReply> {
  return request<ChatReply>("/chat", { method: "POST", body: JSON.stringify(body), headers: chatHeaders(clientId, ownKey) });
}

/** 남은 무료 질문 수 (GET /chat/usage) */
export function getChatUsage(clientId: string): Promise<ChatUsage> {
  return request<ChatUsage>("/chat/usage", { headers: chatHeaders(clientId) });
}

// ---------- 로그인한 사람의 찜 · 장바구니 (/me) ----------
// token 은 구글 로그인으로 받은 Supabase 토큰입니다. 서버가 이 토큰으로 누구인지 확인합니다.
export type Saves = { favorites: string[]; cart: Record<string, number> };

function bearer(token: string) {
  return { Authorization: `Bearer ${token}` };
}

/** 로그인 전 브라우저에 모은 찜 · 장바구니를 계정에 합치고, 합친 결과를 받습니다 (POST /me/saves/merge). 빈 것을 보내면 불러오기와 같습니다. */
export function mergeMySaves(token: string, local: Saves): Promise<Saves> {
  return request<Saves>("/me/saves/merge", { method: "POST", headers: bearer(token), body: JSON.stringify(local) });
}

/** 찜 추가 · 빼기 (PUT · DELETE /me/favorites/{key}). key 예: "stay:3" */
export function setMyFavorite(token: string, key: string, on: boolean): Promise<void> {
  return request<void>(`/me/favorites/${encodeURIComponent(key)}`, { method: on ? "PUT" : "DELETE", headers: bearer(token) });
}

/** 장바구니 수량 정하기 (PUT /me/cart/{id}). 0 이면 뺍니다. */
export function setMyCartQty(token: string, productId: string, qty: number): Promise<{ product_id: string; qty: number }> {
  return request(`/me/cart/${encodeURIComponent(productId)}`, { method: "PUT", headers: bearer(token), body: JSON.stringify({ qty }) });
}
