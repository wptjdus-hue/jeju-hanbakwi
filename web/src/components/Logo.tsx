"use client";

// 귤멍 로고: 손으로 그린 듯한 귤 한 알 (살짝 찌그러진 몸통 · 가는 꼭지 · 잎 한 장 · 고운 종이 결) + 영어 이름 'Gyulmeong'.
// 모양은 app/icon.svg(브라우저 탭 아이콘) · 앱의 widgets/gyul_logo.dart 와 같습니다. 하나를 고치면 셋을 함께 고치세요.
import { useId } from "react";

/** 로고에 쓰는 영어 이름 (언어를 바꿔도 로고는 그대로) */
export const LOGO_WORDMARK = "Gyulmeong";

/** 로고 그림만 (하단 탭 · 작은 자리) */
export function LogoMark({ size = 28, className = "" }: { size?: number; className?: string }) {
  // 한 화면에 로고가 여러 개라 종이 결(필터) 이름이 겹치지 않게
  const grain = `grain-${useId().replace(/:/g, "")}`;
  return (
    <svg viewBox="0 0 64 64" width={size} height={size} className={className} aria-hidden="true">
      <defs>
        <filter id={grain} x="0" y="0" width="100%" height="100%">
          <feTurbulence type="fractalNoise" baseFrequency="2.4" numOctaves={2} seed={7} result="n" />
          <feColorMatrix in="n" type="matrix" values="0 0 0 0 1  0 0 0 0 0.9  0 0 0 0 0.7  0 0 0 0.35 -0.12" result="dots" />
          <feComposite in="dots" in2="SourceGraphic" operator="in" result="speck" />
          <feMerge>
            <feMergeNode in="SourceGraphic" />
            <feMergeNode in="speck" />
          </feMerge>
        </filter>
      </defs>
      <path
        d="M31 22 C41.5 21.2 50.6 28.2 50.4 39.6 C50.2 50.8 42.2 59.2 31.8 59.4 C20.6 59.6 12 51.6 12.2 40.2 C12.4 28.6 20.2 22.6 31 22 Z"
        fill="#F4A126"
        filter={`url(#${grain})`}
      />
      <path d="M31.2 23 C31 18.4 29.9 15.4 27.4 12.6" stroke="#4A6B57" strokeWidth="1.7" fill="none" strokeLinecap="round" />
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
