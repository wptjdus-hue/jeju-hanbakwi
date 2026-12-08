"use client";

// 관리자 AI: 글로 시키기 → 변경안 미리보기(고를 수 있음) → 적용. 서버 주소는 lib/api.ts 로만 부릅니다.
import { useCallback, useState } from "react";
import { applyAdminAi, planAdminAi } from "@/lib/api";
import type { AiPlan, AiResult } from "@/lib/admin";

export function useAdminAi(token: string | null) {
  const [plan, setPlan] = useState<AiPlan | null>(null);
  const [chosen, setChosen] = useState<boolean[]>([]); // 변경안마다 적용할지 (처음엔 모두 켬)
  const [busy, setBusy] = useState<"plan" | "apply" | null>(null);
  const [error, setError] = useState<unknown>(null);
  const [result, setResult] = useState<AiResult | null>(null);

  /** AI 에게 시키기: 변경안만 받고 아무것도 저장하지 않습니다 */
  const ask = useCallback(
    async (message: string) => {
      if (!token || !message.trim()) return;
      setBusy("plan");
      setError(null);
      setResult(null);
      try {
        const next = await planAdminAi(token, message.trim());
        setPlan(next);
        setChosen(next.actions.map(() => true));
      } catch (e) {
        setPlan(null);
        setError(e ?? new Error());
      } finally {
        setBusy(null);
      }
    },
    [token],
  );

  const toggle = useCallback((index: number) => setChosen((c) => c.map((v, i) => (i === index ? !v : v))), []);

  /** 고른 변경안만 적용. 끝나면 결과를 남기고 미리보기를 닫습니다 */
  const apply = useCallback(async () => {
    if (!token || !plan) return null;
    const actions = plan.actions.filter((_, i) => chosen[i]);
    if (!actions.length) return null;
    setBusy("apply");
    setError(null);
    try {
      const done = await applyAdminAi(token, actions);
      setResult(done);
      setPlan(null);
      return done;
    } catch (e) {
      setError(e ?? new Error());
      return null;
    } finally {
      setBusy(null);
    }
  }, [token, plan, chosen]);

  const cancel = useCallback(() => setPlan(null), []);

  return { plan, chosen, busy, error, result, ask, toggle, apply, cancel };
}
