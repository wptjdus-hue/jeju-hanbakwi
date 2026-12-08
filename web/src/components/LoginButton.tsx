"use client";

// 오른쪽 위 로그인 버튼. 로그인 전: 구글로 로그인 / 로그인 후: 이메일 첫 글자 동그라미 → 누르면 이메일 · 로그아웃.
// Supabase 설정 값이 없으면(로컬 연습 등) 아무것도 그리지 않습니다 — 찜 · 장바구니는 브라우저에 저장됩니다.
import { LogIn, LogOut } from "lucide-react";
import { useAuth } from "./AuthProvider";
import { useI18n } from "./I18nProvider";

export function LoginButton() {
  const { t } = useI18n();
  const { configured, loading, email, signedIn, signInWithGoogle, signOut } = useAuth();
  if (!configured) return null;
  if (loading) return <span className="inline-block h-9 w-9" aria-hidden="true" />;

  if (!signedIn) {
    return (
      <button
        type="button"
        onClick={() => void signInWithGoogle()}
        title={t("auth.login_google")}
        aria-label={t("auth.login_google")}
        className="inline-flex h-9 items-center gap-1 rounded-pill px-2.5 text-sm font-semibold text-ink transition-colors hover:bg-sand"
      >
        <LogIn size={17} aria-hidden="true" />
        <span className="hidden sm:inline">{t("auth.login")}</span>
      </button>
    );
  }

  return (
    // details: 상태 없이 열고 닫히는 기본 요소
    <details className="relative">
      <summary
        aria-label={t("auth.account")}
        title={email ?? t("auth.account")}
        className="flex h-9 w-9 cursor-pointer list-none items-center justify-center rounded-full bg-primary text-sm font-bold uppercase text-white [&::-webkit-details-marker]:hidden"
      >
        {(email ?? "?").slice(0, 1)}
      </summary>
      <div className="absolute right-0 top-11 z-50 w-60 space-y-2 rounded-card border border-line bg-surface p-3 text-sm shadow-lg">
        <p className="break-all text-muted">{t("auth.signed_in_as", { email: email ?? "" })}</p>
        <button
          type="button"
          onClick={() => void signOut()}
          className="inline-flex w-full items-center justify-center gap-1.5 rounded-pill border border-line py-2 font-semibold text-ink hover:bg-sand"
        >
          <LogOut size={15} aria-hidden="true" />
          {t("auth.logout")}
        </button>
      </div>
    </details>
  );
}
