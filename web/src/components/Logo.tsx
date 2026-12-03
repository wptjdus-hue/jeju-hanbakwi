"use client";

// 귤멍 로고: 멍하니 쉬는 귤(눈을 편히 감고, 볼이 발그레하고, 입은 작게 '오~').
// 모양은 app/icon.svg(브라우저 탭 아이콘) · 앱의 widgets/gyul_logo.dart 와 같습니다. 하나를 고치면 셋을 함께 고치세요.
import { useI18n } from "./I18nProvider";

/** 로고 그림만 (하단 탭 · 작은 자리) */
export function LogoMark({ size = 28, className = "" }: { size?: number; className?: string }) {
  return (
    <svg viewBox="0 0 64 64" width={size} height={size} className={className} aria-hidden="true">
      <circle cx="32" cy="37" r="24" fill="#E49A5A" />
      <ellipse cx="22.5" cy="27" rx="7" ry="4" fill="#F6CF9F" opacity="0.75" transform="rotate(-32 22.5 27)" />
      <path d="M32 14 V10" stroke="#6B4E35" strokeWidth="2.6" strokeLinecap="round" />
      <path d="M33 11 C37 3.5 47 3 51 7.5 C46.5 12.5 38.5 13.5 33 11 Z" fill="#34584A" />
      <path d="M35 10.5 C40 8.5 44.5 7.8 48.5 7.8" stroke="#8DB39F" strokeWidth="1.3" fill="none" strokeLinecap="round" />
      <path d="M20.5 37 Q24.5 40.5 28.5 37" stroke="#2A332F" strokeWidth="2.2" fill="none" strokeLinecap="round" />
      <path d="M35.5 37 Q39.5 40.5 43.5 37" stroke="#2A332F" strokeWidth="2.2" fill="none" strokeLinecap="round" />
      <ellipse cx="18.5" cy="43.5" rx="3.6" ry="2.3" fill="#D8664A" opacity="0.28" />
      <ellipse cx="45.5" cy="43.5" rx="3.6" ry="2.3" fill="#D8664A" opacity="0.28" />
      <ellipse cx="32" cy="46" rx="2.1" ry="1.7" fill="#2A332F" />
    </svg>
  );
}

/** 로고 그림 + 이름(명조체). 한국어는 '귤'(감귤색) · '멍'(숲 초록) 두 색, 다른 언어는 숲 초록 한 색 */
export function Logo() {
  const { t, lang } = useI18n();
  const name = t("brand.name");
  return (
    <span className="inline-flex items-center gap-1.5">
      <LogoMark size={30} />
      {lang === "ko" && name.length === 2 ? (
        <span className="font-serif text-[1.35rem] font-semibold tracking-tight">
          <span className="text-accent">{name[0]}</span>
          <span className="text-primary">{name[1]}</span>
        </span>
      ) : (
        <span className="font-serif text-lg font-semibold tracking-tight text-primary">{name}</span>
      )}
    </span>
  );
}
