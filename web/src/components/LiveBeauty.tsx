"use client";

// 지도에서 찾은 근처 에스테틱 · 피부관리: 카카오맵을 요청마다 실시간으로 찾은 결과입니다.
// 카카오 약관상 서버도 이 화면도 저장하지 않습니다(새로고침하면 다시 찾음). 사진 · 요금은 없고 카카오맵 링크로 안내합니다.
import { useEffect, useState } from "react";
import { MapPin, Phone, Sparkles } from "lucide-react";
import { errorMessage, listBeautyLive } from "@/lib/api";
import { mergePlaces, safeKakaoUrl, type LivePlace } from "@/lib/beauty";
import { useI18n } from "./I18nProvider";
import { Loading } from "./States";

type State = { items: LivePlace[]; page: number; hasMore: boolean; available: boolean; error?: unknown; more?: boolean };

export function LiveBeauty() {
  const { t } = useI18n();
  const [state, setState] = useState<State | null>(null);

  // 처음 한 번만 첫 쪽을 찾습니다
  useEffect(() => {
    let alive = true;
    listBeautyLive(1)
      .then((r) => alive && setState({ items: r.items, page: 1, hasMore: r.has_more, available: r.available }))
      .catch((e) => alive && setState({ items: [], page: 1, hasMore: false, available: true, error: e ?? new Error() }));
    return () => {
      alive = false;
    };
  }, []);

  function more() {
    if (!state) return;
    const next = state.page + 1;
    setState({ ...state, more: true });
    listBeautyLive(next)
      .then((r) => setState((s) => s && { ...s, items: mergePlaces(s.items, r.items), page: next, hasMore: r.has_more, more: false }))
      .catch((e) => setState((s) => s && { ...s, more: false, error: e ?? new Error() }));
  }

  return (
    <section className="space-y-3 border-t border-line pt-6" aria-labelledby="live-title">
      <div className="space-y-1">
        <h2 id="live-title" className="flex items-center gap-2 text-xl font-bold">
          <Sparkles size={18} className="text-plum" aria-hidden="true" />
          {t("live.title")}
        </h2>
        <p className="text-sm text-muted">{t("live.lead")}</p>
      </div>

      {!state ? (
        <Loading text={t("live.loading")} />
      ) : !state.available ? (
        <p role="status" className="rounded-card border border-line bg-sand p-4 text-sm text-muted">{t("live.unavailable")}</p>
      ) : state.error && state.items.length === 0 ? (
        <p role="alert" className="rounded-card border border-red-200 bg-red-50 p-4 text-sm text-red-700">{errorMessage(state.error, t)}</p>
      ) : state.items.length === 0 ? (
        <p className="text-sm text-muted">{t("live.empty")}</p>
      ) : (
        <>
          <ul className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3">
            {state.items.map((p) => {
              const url = safeKakaoUrl(p.url);
              return (
                <li key={p.place_id} className="space-y-1.5 rounded-card border border-line bg-surface p-4">
                  <span className="inline-block rounded-pill bg-plum/10 px-2.5 py-0.5 text-xs font-semibold text-plum">{p.category || t("live.kind")}</span>
                  <h3 className="font-bold">{p.name}</h3>
                  <p className="flex items-start gap-1 text-sm text-muted">
                    <MapPin size={14} className="mt-0.5 shrink-0" aria-hidden="true" />
                    {p.address}
                  </p>
                  <div className="flex flex-wrap items-center gap-x-4 gap-y-1 pt-1 text-sm">
                    {p.phone && (
                      <a href={`tel:${p.phone.replace(/[^0-9+]/g, "")}`} className="inline-flex items-center gap-1 font-semibold text-secondary hover:underline">
                        <Phone size={13} aria-hidden="true" />
                        {p.phone}
                      </a>
                    )}
                    {url && (
                      <a href={url} target="_blank" rel="noreferrer" className="font-semibold text-secondary hover:underline">
                        {t("live.open")}
                      </a>
                    )}
                  </div>
                </li>
              );
            })}
          </ul>
          {state.error && <p role="alert" className="text-sm text-red-700">{errorMessage(state.error, t)}</p>}
          {state.hasMore && (
            <button
              type="button"
              onClick={more}
              disabled={state.more}
              className="rounded-pill border border-line bg-surface px-4 py-2 text-sm font-semibold hover:bg-sand disabled:opacity-50"
            >
              {state.more ? t("live.loading") : t("live.more")}
            </button>
          )}
        </>
      )}
      <p className="text-xs text-muted">{t("live.credit")}</p>
    </section>
  );
}
