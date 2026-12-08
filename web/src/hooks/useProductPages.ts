"use client";

// 제품 목록 · 검색을 커서 페이지네이션으로 불러옵니다. 거르기 값이 바뀌면 처음부터, '더 보기'는 next_cursor 로 이어서.
// 제품 화면(/products)과 관리자 화면(/admin)이 함께 씁니다.
import { useCallback, useEffect, useState } from "react";
import { listProducts } from "@/lib/api";
import { appendPage } from "@/lib/cursor";
import type { Benefit, WellnessProduct } from "@/lib/wellness";

export type ProductFilters = { benefit?: Benefit | null; q?: string | null };

type State = {
  key: string; // 어떤 거르기 값의 결과인지 (늦게 온 앞 요청의 답을 버리려고)
  items: WellnessProduct[];
  nextCursor: number | null;
  error?: unknown;
  moreError?: unknown;
};

export function useProductPages(filters: ProductFilters, limit = 20) {
  const key = JSON.stringify([filters.benefit ?? "", filters.q ?? "", limit]);
  const [state, setState] = useState<State | null>(null);
  const [loadingMore, setLoadingMore] = useState(false);
  const [version, setVersion] = useState(0); // reload() 할 때마다 1씩 → 처음 쪽을 다시 불러옴

  useEffect(() => {
    let alive = true;
    const [benefit, q] = JSON.parse(key) as [Benefit | "", string, number];
    listProducts({ benefit: benefit || null, q: q || null, limit })
      .then((page) => alive && setState({ key, items: page.items, nextCursor: page.next_cursor }))
      .catch((e) => alive && setState({ key, items: [], nextCursor: null, error: e ?? new Error() }));
    return () => {
      alive = false;
    };
  }, [key, limit, version]);

  const current = state?.key === key ? state : null;

  const loadMore = useCallback(async () => {
    if (!current || current.nextCursor === null || loadingMore) return;
    setLoadingMore(true);
    try {
      const page = await listProducts({ benefit: filters.benefit, q: filters.q || null, cursor: current.nextCursor, limit });
      setState((s) => (s && s.key === key ? { ...s, items: appendPage(s.items, page), nextCursor: page.next_cursor, moreError: undefined } : s));
    } catch (e) {
      setState((s) => (s && s.key === key ? { ...s, moreError: e ?? new Error() } : s));
    } finally {
      setLoadingMore(false);
    }
  }, [current, filters.benefit, filters.q, key, limit, loadingMore]);

  const reload = useCallback(() => setVersion((v) => v + 1), []);

  return {
    loading: current === null,
    items: current?.items ?? [],
    hasMore: current?.nextCursor != null,
    error: current?.error,
    moreError: current?.moreError,
    loadingMore,
    loadMore,
    reload,
  };
}
