"use client";

// 로그인 상태(토큰 · 이메일)를 화면 전체에 나눠 주고, 구글 로그인 · 로그아웃을 실행합니다.
// Supabase 는 로그인에만 씁니다. 로그인하면 브라우저의 찜 · 장바구니를 계정에 합치고(useAccountSaves), 로그아웃하면 브라우저 저장으로 돌아갑니다.
import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from "react";
import type { Session } from "@supabase/supabase-js";
import { startAccount, stopAccount } from "@/hooks/useAccountSaves";
import { clearLocalCart, localCart } from "@/hooks/useCart";
import { clearLocalFavorites, localFavorites } from "@/hooks/useFavorites";
import { getSupabase, supabaseConfigured } from "@/lib/supabase";

type AuthState = {
  /** Supabase 설정 값이 있는지 (없으면 로그인 버튼을 숨깁니다) */
  configured: boolean;
  /** 처음 열 때 로그인 여부를 확인하는 중 */
  loading: boolean;
  email: string | null;
  signedIn: boolean;
  signInWithGoogle: () => Promise<void>;
  signOut: () => Promise<void>;
  /** 계정 합치기에 실패했을 때 다시 시도 */
  retrySync: () => void;
};

const AuthContext = createContext<AuthState | null>(null);

function sync(token: string, userId: string) {
  void startAccount(token, userId, { favorites: localFavorites(), cart: localCart() }, () => {
    clearLocalFavorites();
    clearLocalCart();
  });
}

export function AuthProvider({ children }: { children: ReactNode }) {
  const [session, setSession] = useState<Session | null>(null);
  // 설정이 없으면 확인할 로그인도 없으므로 처음부터 loading=false
  const [loading, setLoading] = useState(supabaseConfigured);

  useEffect(() => {
    const supabase = getSupabase();
    if (!supabase) return;
    // 처음 열 때의 로그인(구글에서 돌아온 직후 주소의 토큰도 여기서 처리됩니다)
    supabase.auth
      .getSession()
      .then(({ data }) => setSession(data.session))
      .catch(() => setSession(null))
      .finally(() => setLoading(false));
    // 로그인 · 로그아웃 · 토큰 자동 갱신이 일어날 때마다 알려 줍니다
    const { data } = supabase.auth.onAuthStateChange((_event, next) => setSession(next));
    return () => data.subscription.unsubscribe();
  }, []);

  const token = session?.access_token ?? null;
  const userId = session?.user.id ?? null;

  // 로그인되면 계정에 합치고, 로그아웃되면 브라우저 저장으로
  useEffect(() => {
    if (token && userId) sync(token, userId);
    else if (!loading) stopAccount();
  }, [token, userId, loading]);

  const signInWithGoogle = useCallback(async () => {
    const supabase = getSupabase();
    if (!supabase) return;
    // 로그인을 마치면 지금 보던 화면으로 돌아옵니다. 이 주소는 Supabase 의 Redirect URLs 에 등록돼 있어야 합니다.
    await supabase.auth.signInWithOAuth({ provider: "google", options: { redirectTo: window.location.href.split("#")[0] } });
  }, []);

  const signOut = useCallback(async () => {
    const supabase = getSupabase();
    if (!supabase) return;
    const { error } = await supabase.auth.signOut();
    // Supabase 에 닿지 못하면 이 기기의 로그인 정보만이라도 지워, 로그아웃을 눌렀는데 계속 로그인돼 있는 일이 없게 합니다
    if (error) await supabase.auth.signOut({ scope: "local" });
  }, []);

  const retrySync = useCallback(() => {
    if (token && userId) sync(token, userId);
  }, [token, userId]);

  const value = useMemo<AuthState>(
    () => ({
      configured: supabaseConfigured,
      loading,
      email: session?.user.email ?? null,
      signedIn: Boolean(session),
      signInWithGoogle,
      signOut,
      retrySync,
    }),
    [loading, session, signInWithGoogle, signOut, retrySync],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthState {
  const value = useContext(AuthContext);
  if (!value) throw new Error("useAuth 는 AuthProvider 안에서만 쓸 수 있어요.");
  return value;
}
