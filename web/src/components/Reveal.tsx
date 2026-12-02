"use client";

// 내릴 때 떠오르기: 화면 아래에 있던 덩어리가 보이기 시작하면 살며시 올라옵니다.
// 상태(useState) 대신 class 만 바꿉니다 → 다시 그리지 않아 가볍고, 자바스크립트가 늦게 돌아도 내용은 처음부터 보입니다.
// 처음부터 보이는 곳 · 움직임 줄이기 설정 · 아주 오래된 브라우저에서는 아무것도 하지 않습니다(lib/motion.ts).
import { useEffect, useRef } from "react";
import { shouldReveal } from "@/lib/motion";

export function Reveal({ children, className = "" }: { children: React.ReactNode; className?: string }) {
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const el = ref.current;
    if (!el || typeof IntersectionObserver === "undefined") return;
    const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (!shouldReveal({ top: el.getBoundingClientRect().top, viewportHeight: window.innerHeight, reducedMotion })) return;

    el.classList.add("reveal-hidden");
    const observer = new IntersectionObserver(
      ([entry]) => {
        if (!entry.isIntersecting) return;
        el.classList.replace("reveal-hidden", "reveal-shown");
        observer.disconnect(); // 한 번 떠오르면 끝
      },
      { rootMargin: "0px 0px -8% 0px" },
    );
    observer.observe(el);
    return () => observer.disconnect();
  }, []);

  return (
    <div ref={ref} className={className}>
      {children}
    </div>
  );
}
