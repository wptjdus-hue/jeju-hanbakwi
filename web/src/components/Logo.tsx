"use client";

// 귤멍 로고: 속을 비운 귤 한 알(주황 선) + 위에 붙은 가는 꼭지와 초록 잎 한 장 + 영어 이름 'Gyulmeong'.
// 모양은 app/icon.svg(브라우저 탭 아이콘) · 앱의 widgets/gyul_logo.dart 와 같습니다. 하나를 고치면 셋을 함께 고치세요.

/** 로고에 쓰는 영어 이름 (언어를 바꿔도 로고는 그대로) */
export const LOGO_WORDMARK = "Gyulmeong";

/** 로고 그림만 (하단 탭 · 작은 자리) */
export function LogoMark({ size = 28, className = "" }: { size?: number; className?: string }) {
  return (
    <svg viewBox="0 0 64 64" width={size} height={size} className={className} aria-hidden="true">
      {/* 속을 비운 귤: 주황 선 하나로 */}
      <path
        d="M31 22 C41.5 21.2 50.6 28.2 50.4 39.6 C50.2 50.8 42.2 59.2 31.8 59.4 C20.6 59.6 12 51.6 12.2 40.2 C12.4 28.6 20.2 22.6 31 22 Z"
        fill="none"
        stroke="#F4A126"
        strokeWidth="3.4"
        strokeLinejoin="round"
      />
      {/* 위에 붙은 가는 꼭지 · 초록 잎 · 잎맥 */}
      <path d="M31.2 22.4 C31 18.4 29.9 15.4 27.4 12.6" stroke="#4A6B57" strokeWidth="1.9" fill="none" strokeLinecap="round" />
      <path d="M28.6 13.8 C32.6 8.6 39.6 6.6 46.4 7.6 C44 13.6 36.6 17.2 28.6 13.8 Z" fill="#5E8B70" />
      <path d="M30.4 13.4 C35 11.4 40 9.6 44.8 8.4" stroke="#4A6B57" strokeWidth="0.7" fill="none" strokeLinecap="round" opacity="0.55" />
    </svg>
  );
}

/** 로고 그림 + 영어 이름(명조체) */
export function Logo() {
  return (
    <span className="inline-flex items-center gap-1.5">
      <LogoMark size={30} />
      <span className="font-serif text-[1.3rem] font-semibold tracking-tight text-primary">{LOGO_WORDMARK}</span>
    </span>
  );
}
