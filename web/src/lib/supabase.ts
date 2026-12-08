// Supabase 는 "구글 로그인"에만 씁니다. 찜 · 장바구니 같은 데이터는 전부 API 서버(lib/api.ts)를 거칩니다.
// 여기 두 값은 공개해도 되는 값(Project URL · anon 공개 키)입니다. 비밀 키(service_role)는 절대 넣지 않습니다.
import { createClient, type SupabaseClient } from "@supabase/supabase-js";

const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const anonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

/** 설정 값이 둘 다 있으면 true. 없으면 로그인 버튼만 숨고 사이트는 그대로(브라우저 저장) 동작합니다. */
export const supabaseConfigured = Boolean(url && anonKey);

let client: SupabaseClient | null = null;

/** 브라우저에서만 부르세요. 설정이 비어 있으면 null. */
export function getSupabase(): SupabaseClient | null {
  if (!url || !anonKey) return null;
  if (!client) client = createClient(url, anonKey);
  return client;
}
