// 커서 페이지네이션의 '더 보기': 받은 쪽을 앞 목록 뒤에 잇습니다. (화면 없이 테스트하려고 순수 함수로 뺌)

export type CursorPage<T> = { items: T[]; next_cursor: number | null };

/** 앞 목록 + 새 쪽. 같은 id 가 두 번 오면(빠르게 두 번 누름 등) 한 번만 남깁니다. */
export function appendPage<T extends { id: number }>(prev: T[], page: CursorPage<T>): T[] {
  const seen = new Set(prev.map((item) => item.id));
  return [...prev, ...page.items.filter((item) => !seen.has(item.id))];
}
