"use client";

// 귤멍 로고: 붓으로 한 번에 그은 귤 테두리(꼭지에서 가늘게 시작해 굵어졌다 가늘게 끝남) + 붓끝 꼭지 + 초록 잎 + 영어 이름 'Gyulmeong'.
// 모양은 app/icon.svg(브라우저 탭 아이콘) · 앱의 widgets/gyul_logo.dart 와 같습니다. 하나를 고치면 셋을 함께 고치세요.
// 붓 자국 좌표는 손으로 그리지 않고 계산해 만들었습니다(가운데 굵고 끝은 가늘게, 반지름이 조금씩 흔들리게).
import { useId } from "react";

/** 로고에 쓰는 영어 이름 (언어를 바꿔도 로고는 그대로) */
export const LOGO_WORDMARK = "Gyulmeong";

const RING = "M33.56 22.26 L35.11 22.45 L36.59 22.94 L38.03 23.52 L39.44 24.16 L40.84 24.85 L42.22 25.60 L43.57 26.46 L44.83 27.45 L45.97 28.59 L46.98 29.86 L47.84 31.23 L48.59 32.67 L49.26 34.15 L49.89 35.67 L50.49 37.24 L51.03 38.87 L51.46 40.56 L51.70 42.31 L51.68 44.08 L51.37 45.83 L50.77 47.50 L49.92 49.06 L48.89 50.48 L47.75 51.80 L46.56 53.02 L45.34 54.19 L44.11 55.32 L42.83 56.39 L41.49 57.39 L40.06 58.28 L38.55 59.03 L36.97 59.62 L35.34 60.06 L33.68 60.39 L32.00 60.62 L30.29 60.77 L28.56 60.83 L26.81 60.77 L25.07 60.53 L23.35 60.08 L21.72 59.40 L20.19 58.50 L18.79 57.41 L17.51 56.21 L16.32 54.92 L15.21 53.59 L14.15 52.23 L13.16 50.80 L12.27 49.30 L11.54 47.71 L11.03 46.04 L10.78 44.31 L10.78 42.57 L11.00 40.85 L11.38 39.19 L11.83 37.58 L12.31 36.01 L12.79 34.46 L13.28 32.92 L13.83 31.37 L14.50 29.85 L15.32 28.40 L16.32 27.05 L17.50 25.85 L18.81 24.80 L20.22 23.90 L21.70 23.14 L23.23 22.49 L24.80 21.97 L26.41 21.60 L28.04 21.45 L29.69 21.74 L29.74 22.54 L28.31 23.21 L26.95 23.83 L25.66 24.53 L24.43 25.27 L23.26 26.04 L22.11 26.81 L21.01 27.63 L19.97 28.53 L19.04 29.54 L18.25 30.66 L17.65 31.88 L17.22 33.17 L16.94 34.48 L16.76 35.78 L16.62 37.05 L16.49 38.29 L16.35 39.52 L16.24 40.76 L16.18 42.01 L16.23 43.28 L16.41 44.55 L16.73 45.79 L17.17 47.00 L17.71 48.17 L18.33 49.31 L19.02 50.43 L19.79 51.52 L20.66 52.53 L21.66 53.44 L22.78 54.18 L24.02 54.71 L25.33 55.01 L26.67 55.11 L27.99 55.07 L29.27 54.95 L30.50 54.83 L31.70 54.74 L32.91 54.70 L34.14 54.66 L35.39 54.57 L36.65 54.36 L37.87 53.98 L39.03 53.43 L40.10 52.72 L41.08 51.90 L42.00 51.00 L42.88 50.06 L43.74 49.09 L44.57 48.07 L45.36 46.99 L46.04 45.83 L46.58 44.58 L46.94 43.26 L47.10 41.91 L47.09 40.55 L46.94 39.20 L46.69 37.87 L46.39 36.57 L46.02 35.28 L45.58 34.01 L45.04 32.77 L44.36 31.60 L43.55 30.52 L42.61 29.55 L41.58 28.69 L40.49 27.90 L39.40 27.15 L38.29 26.39 L37.18 25.59 L36.01 24.77 L34.77 23.95 L33.45 23.05 Z";
const STEM = "M32.40 23.10 L31.88 19.30 L30.47 15.96 L27.85 12.83 L27.35 13.17 L29.13 16.64 L29.92 19.70 L30.00 23.30 Z";

/** 로고 그림만 (하단 탭 · 작은 자리) */
export function LogoMark({ size = 28, className = "" }: { size?: number; className?: string }) {
  // 한 화면에 로고가 여러 개라 붓 결(필터) 이름이 겹치지 않게
  const id = useId().replace(/:/g, "");
  const brush = `brush-${id}`;
  const soft = `soft-${id}`;
  return (
    <svg viewBox="0 0 64 64" width={size} height={size} className={className} aria-hidden="true">
      <defs>
        {/* 붓 가장자리를 살짝 거칠게 + 마른 붓의 결 */}
        <filter id={brush} x="-10%" y="-10%" width="120%" height="120%">
          <feTurbulence type="fractalNoise" baseFrequency="0.9" numOctaves={2} seed={3} result="rough" />
          <feDisplacementMap in="SourceGraphic" in2="rough" scale={1.3} xChannelSelector="R" yChannelSelector="G" result="edge" />
          <feTurbulence type="fractalNoise" baseFrequency="0.6 1.8" numOctaves={1} seed={9} result="streak" />
          <feColorMatrix in="streak" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 -1.6 1.75" result="dry" />
          <feComposite in="edge" in2="dry" operator="in" />
        </filter>
        <filter id={soft}>
          <feTurbulence type="fractalNoise" baseFrequency="1.1" numOctaves={2} seed={5} result="r" />
          <feDisplacementMap in="SourceGraphic" in2="r" scale={1} xChannelSelector="R" yChannelSelector="G" />
        </filter>
      </defs>
      <path d={RING} fill="#F4A126" filter={`url(#${brush})`} />
      <path d={STEM} fill="#4A6B57" filter={`url(#${soft})`} />
      <path d="M28.6 13.8 C32.6 8.6 39.6 6.6 46.4 7.6 C44 13.6 36.6 17.2 28.6 13.8 Z" fill="#5E8B70" filter={`url(#${soft})`} />
      <path d="M30.4 13.4 C35 11.4 40 9.6 44.8 8.4" stroke="#4A6B57" strokeWidth="0.7" fill="none" strokeLinecap="round" opacity="0.55" />
    </svg>
  );
}

/** 로고 그림 + 영어 이름(명조체) */
export function Logo() {
  return (
    <span className="inline-flex items-center gap-1.5">
      <LogoMark size={30} />
      <span className="font-serif text-[0.95rem] font-semibold tracking-tight text-primary">{LOGO_WORDMARK}</span>
    </span>
  );
}
