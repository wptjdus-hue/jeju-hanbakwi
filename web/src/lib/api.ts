// 서버(FastAPI)와 통하는 유일한 문입니다. 화면은 fetch 를 직접 부르지 않고 여기 함수만 씁니다.
// (main 브랜치의 web/src/lib/api.ts 와 같은 방식. 새 서버 주소를 쓰려면 여기에 함수를 하나 더하세요)
import type { Course, CourseRequest, WellnessMeta } from "./wellness";

// web/.env.local 에 NEXT_PUBLIC_API_URL 을 넣으면 그 주소를, 없으면 내 PC 의 서버를 씁니다.
export const API_URL = (process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000").replace(/\/$/, "");

/** 서버가 오류를 돌려줬을 때(또는 서버에 닿지 못했을 때) 던지는 오류. */
export class ApiError extends Error {
  status: number; // 서버에 닿지 못했으면 0
  constructor(status: number, message: string) {
    super(message);
    this.name = "ApiError";
    this.status = status;
  }
}

/** 화면에 보여 줄 오류 문구 */
export function errorMessage(error: unknown): string {
  if (error instanceof ApiError) return error.message;
  return "알 수 없는 오류가 났어요. 잠시 뒤 다시 시도해 주세요.";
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
    throw new ApiError(response.status, `요청을 처리하지 못했어요. (오류 ${response.status})`);
  }
  return (await response.json()) as T;
}

/** 주제 요약 · 분류 · 계절 · 학습용 안내 */
export function getWellnessMeta(): Promise<WellnessMeta> {
  return request<WellnessMeta>("/wellness/meta");
}

/** 컨디션 · 선호도로 나만의 웰니스 코스 */
export function makeWellnessCourse(body: CourseRequest): Promise<Course> {
  return request<Course>("/wellness/course", { method: "POST", body: JSON.stringify(body) });
}
