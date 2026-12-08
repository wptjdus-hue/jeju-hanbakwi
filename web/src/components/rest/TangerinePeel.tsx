"use client";

// 귤 까기: 껍질 8조각을 손가락(마우스)으로 문지르거나 눌러서 하나씩 벗기고, 다 까면 알맹이 8조각을 하나씩 뗍니다.
// 알맹이까지 다 떼면 한 줄 문장 (앱 tangerine_peel.dart 와 같은 흐름).
// 이기고 지는 것 없이 손만 천천히 움직이는 놀이라 '멍'해지기 좋습니다.
// 한 조각 벗길 때마다 '사각' 하는 껍질 소리, 알맹이를 뗄 때는 부드러운 '쪽' 소리 (hooks/useEffectSound).
// 터치로 문지를 때는 손가락이 처음 누른 조각에 붙잡히므로, 움직일 때마다 손가락 아래 조각을 직접 찾습니다(elementFromPoint).
import { useRef, useState } from "react";
import { RotateCcw } from "lucide-react";
import { nextPiece, PEEL_PIECES, peelStage, pickMessage, type PeelStage } from "@/lib/rest";
import { playPeel, unlockEffects } from "@/hooks/useEffectSound";
import { useI18n } from "../I18nProvider";
import { EffectToggle } from "./EffectToggle";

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
  const r = R - 4; // 알맹이는 껍질보다 조금 작게
  const q = (a: number) => `${C + r * Math.cos(a)} ${C + r * Math.sin(a)}`;
  return {
    d: `M ${C} ${C} L ${p(a0)} A ${R} ${R} 0 0 1 ${p(a1)} Z`,
    seg: `M ${C} ${C} L ${q(a0)} A ${r} ${r} 0 0 1 ${q(a1)} Z`,
    dx: Math.cos(mid) * 60,
    dy: Math.sin(mid) * 60,
    turn: n % 2 ? 25 : -25,
    ux: Math.cos(mid), // 조각이 바깥으로 빠지는 방향
    uy: Math.sin(mid),
  };
}
const WEDGES = Array.from({ length: PEEL_PIECES }, (_, n) => wedge(n));

export function TangerinePeel() {
  const { t } = useI18n();
  const [peeled, setPeeled] = useState<boolean[]>(() => Array(PEEL_PIECES).fill(false));
  const [taken, setTaken] = useState<boolean[]>(() => Array(PEEL_PIECES).fill(false)); // 떼어 낸 알맹이
  const [round, setRound] = useState(0);
  const [pressing, setPressing] = useState(false);
  // 손을 대거나(마우스는 올리기 시작한) 때의 단계: 껍질을 다 깐 손길이 그대로 알맹이까지 떼지 않게,
  // 다음 단계는 손을 뗐다가(마우스는 귤 밖으로 나갔다가) 다시 대면 시작합니다.
  const startStage = useRef<PeelStage>("peel");

  const stage = peelStage(peeled, taken);
  const segments = stage === "segments";
  const finished = stage === "done";
  const done = (segments ? taken : peeled).filter(Boolean).length;
  const progress = t(segments ? "rest.seg.progress" : "rest.peel.progress", { done, total: PEEL_PIECES });

  /** 지금 단계에 맞게 n 번째 껍질을 벗기거나 알맹이를 뗍니다. */
  function touch(n: number) {
    const set = segments ? setTaken : setPeeled;
    if (!(segments ? taken : peeled)[n]) playPeel(segments ? "segment" : "peel");
    set((prev) => (prev[n] ? prev : prev.map((v, i) => (i === n ? true : v))));
  }

  function touchAt(x: number, y: number) {
    if (stage !== startStage.current || finished) return;
    const el = document.elementFromPoint(x, y);
    if (!(el instanceof SVGElement)) return;
    const n = segments ? el.dataset.seg : el.dataset.piece;
    if (n !== undefined) touch(Number(n));
  }

  function again() {
    setPeeled(Array(PEEL_PIECES).fill(false));
    setTaken(Array(PEEL_PIECES).fill(false));
    startStage.current = "peel";
    setRound((r) => r + 1);
  }

  return (
    <div className="flex flex-col items-center gap-4">
      <svg
        viewBox={`0 0 ${SIZE} ${SIZE}`}
        className="w-60 max-w-full touch-none select-none sm:w-72"
        role="img"
        aria-label={`${t("rest.peel.title")} — ${progress}`}
        onPointerEnter={() => {
          startStage.current = stage;
        }}
        onPointerDown={(e) => {
          unlockEffects();
          setPressing(true);
          startStage.current = stage;
          touchAt(e.clientX, e.clientY);
        }}
        onPointerMove={(e) => {
          // 마우스는 그냥 올리기만 해도, 터치 · 펜은 누른 채로 문지를 때 벗겨집니다
          if (pressing || e.pointerType === "mouse") touchAt(e.clientX, e.clientY);
        }}
        onPointerUp={() => setPressing(false)}
        onPointerLeave={() => setPressing(false)}
      >
        {/* 알맹이 8조각: 껍질 아래에 미리 그려 둡니다. 껍질을 다 까면 살짝 벌어지고, 떼면 바깥으로 빠지며 사라집니다 */}
        {WEDGES.map((w, n) => {
          const out = taken[n] ? 85 : stage === "peel" ? 0 : 5;
          return (
            <path
              key={`seg-${n}`}
              data-seg={n}
              d={w.seg}
              fill="#f8b65c"
              stroke="#fde3b8"
              strokeWidth={3}
              strokeLinejoin="round"
              className="seg-piece"
              style={{
                transform: `translate(${w.ux * out}px, ${w.uy * out}px) scale(${taken[n] ? 0.6 : 1})`,
                ...(taken[n] ? { opacity: 0, pointerEvents: "none" as const } : {}),
              }}
            />
          );
        })}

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

      <EffectToggle />
      {segments && <p className="text-center text-sm font-bold text-accent-dark">{t("rest.seg.hint")}</p>}
      <p className="text-sm text-muted" aria-live="polite">
        {finished ? "" : progress}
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
            unlockEffects();
            const n = nextPiece(segments ? taken : peeled);
            if (n >= 0) touch(n);
          }}
          className="rounded-pill border border-line px-4 py-2 text-sm font-semibold text-secondary hover:bg-sand"
        >
          {t(segments ? "rest.seg.one" : "rest.peel.one")}
        </button>
      )}
    </div>
  );
}
