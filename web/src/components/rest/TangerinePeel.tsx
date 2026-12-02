"use client";

// 귤 까기: 껍질 8조각을 손가락(마우스)으로 문지르거나 눌러서 하나씩 벗깁니다. 다 까면 한 줄 문장.
// 이기고 지는 것 없이 손만 천천히 움직이는 놀이라 '멍'해지기 좋습니다.
// 터치로 문지를 때는 손가락이 처음 누른 조각에 붙잡히므로, 움직일 때마다 손가락 아래 조각을 직접 찾습니다(elementFromPoint).
import { useState } from "react";
import { RotateCcw } from "lucide-react";
import { nextPiece, PEEL_PIECES, pickMessage } from "@/lib/rest";
import { useI18n } from "../I18nProvider";

const SIZE = 240;
const C = SIZE / 2; // 가운데
const R = 96; // 귤 반지름

/** n 번째 조각(부채꼴)의 SVG 경로와, 벗겨져 날아갈 방향 */
function wedge(n: number) {
  const step = (Math.PI * 2) / PEEL_PIECES;
  const a0 = n * step - Math.PI / 2;
  const a1 = a0 + step;
  const p = (a: number) => `${C + R * Math.cos(a)} ${C + R * Math.sin(a)}`;
  const mid = (a0 + a1) / 2;
  return { d: `M ${C} ${C} L ${p(a0)} A ${R} ${R} 0 0 1 ${p(a1)} Z`, dx: Math.cos(mid) * 60, dy: Math.sin(mid) * 60, turn: n % 2 ? 25 : -25 };
}
const WEDGES = Array.from({ length: PEEL_PIECES }, (_, n) => wedge(n));

export function TangerinePeel() {
  const { t } = useI18n();
  const [peeled, setPeeled] = useState<boolean[]>(() => Array(PEEL_PIECES).fill(false));
  const [round, setRound] = useState(0);
  const [pressing, setPressing] = useState(false);

  const done = peeled.filter(Boolean).length;
  const finished = done === PEEL_PIECES;

  function peel(n: number) {
    setPeeled((prev) => (prev[n] ? prev : prev.map((v, i) => (i === n ? true : v))));
  }

  function peelAt(x: number, y: number) {
    const el = document.elementFromPoint(x, y);
    const n = el instanceof SVGElement ? el.dataset.piece : undefined;
    if (n !== undefined) peel(Number(n));
  }

  function again() {
    setPeeled(Array(PEEL_PIECES).fill(false));
    setRound((r) => r + 1);
  }

  return (
    <div className="flex flex-col items-center gap-4">
      <svg
        viewBox={`0 0 ${SIZE} ${SIZE}`}
        className="w-60 max-w-full touch-none select-none sm:w-72"
        role="img"
        aria-label={`${t("rest.peel.title")} — ${t("rest.peel.progress", { done, total: PEEL_PIECES })}`}
        onPointerDown={(e) => {
          setPressing(true);
          peelAt(e.clientX, e.clientY);
        }}
        onPointerMove={(e) => {
          // 마우스는 그냥 올리기만 해도, 터치 · 펜은 누른 채로 문지를 때 벗겨집니다
          if (pressing || e.pointerType === "mouse") peelAt(e.clientX, e.clientY);
        }}
        onPointerUp={() => setPressing(false)}
        onPointerLeave={() => setPressing(false)}
      >
        {/* 알맹이: 껍질 아래에 미리 그려 둡니다 */}
        <circle cx={C} cy={C} r={R - 4} fill="#f8b65c" />
        {WEDGES.map((w, n) => (
          <path key={`seg-${n}`} d={w.d} fill="none" stroke="#fde3b8" strokeWidth={3} />
        ))}
        <circle cx={C} cy={C} r={10} fill="#fde3b8" />

        {/* 껍질 8조각 */}
        {WEDGES.map((w, n) => (
          <path
            key={n}
            data-piece={n}
            d={w.d}
            fill={n % 2 ? "#ec7f22" : "#f08a2c"}
            stroke="#e57519"
            strokeWidth={1}
            className="peel-piece"
            style={
              peeled[n]
                ? { transform: `translate(${w.dx}px, ${w.dy}px) rotate(${w.turn}deg)`, opacity: 0, pointerEvents: "none" }
                : undefined
            }
          />
        ))}

        {/* 꼭지와 잎 (다 까기 전까지) */}
        {!finished && (
          <g aria-hidden="true">
            <circle cx={C} cy={C - R + 6} r={5} fill="#4d7c3a" />
            <ellipse cx={C + 16} cy={C - R - 2} rx={16} ry={7} fill="#5f9446" transform={`rotate(-20 ${C + 16} ${C - R - 2})`} />
          </g>
        )}
      </svg>

      <p className="text-sm text-muted" aria-live="polite">
        {finished ? "" : t("rest.peel.progress", { done, total: PEEL_PIECES })}
      </p>

      {finished ? (
        <div className="rest-message space-y-3 text-center" aria-live="polite">
          <p className="text-xl font-bold text-ink">{t(pickMessage(round))}</p>
          <button type="button" onClick={again} className="inline-flex items-center gap-1.5 rounded-pill bg-primary px-5 py-2.5 text-sm font-semibold text-white hover:bg-primary-dark">
            <RotateCcw size={16} aria-hidden="true" />
            {t("rest.peel.again")}
          </button>
        </div>
      ) : (
        // 키보드 · 화면 읽기 프로그램 사용자는 이 버튼으로 한 조각씩
        <button
          type="button"
          onClick={() => {
            const n = nextPiece(peeled);
            if (n >= 0) peel(n);
          }}
          className="rounded-pill border border-line px-4 py-2 text-sm font-semibold text-secondary hover:bg-sand"
        >
          {t("rest.peel.one")}
        </button>
      )}
    </div>
  );
}
