"use client";

// 관리자 화면: 관리자 키 넣기 → AI 에게 시키기(변경안 미리보기 → 적용) · 제품 검색 · 목록(커서 '더 보기') → 만들기 · 고치기 · 지우기.
// 관리자만 쓰는 화면이라 한국어로만 보여 줍니다.
import { useState } from "react";
import { AlertCircle, LogOut, Plus, Search } from "lucide-react";
import { AdminAiPanel } from "@/components/AdminAiPanel";
import { AdminProductForm } from "@/components/AdminProductForm";
import { Empty, Loading } from "@/components/States";
import { btnOutline, btnPrimary, card, inputClass } from "@/components/ui";
import { useAdmin } from "@/hooks/useAdmin";
import { useProductPages } from "@/hooks/useProductPages";
import { EMPTY_FORM, PRODUCT_KINDS, adminErrorMessage, productToForm, type ProductForm, type ProductInput } from "@/lib/admin";
import { formatPrice } from "@/lib/i18n";
import type { WellnessProduct } from "@/lib/wellness";

export default function AdminPage() {
  const admin = useAdmin();
  return admin.token ? <ProductAdmin admin={admin} /> : <AdminLogin onLogin={admin.login} />;
}

function AdminLogin({ onLogin }: { onLogin: (token: string) => Promise<void> }) {
  const [value, setValue] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setBusy(true);
    setError(null);
    try {
      await onLogin(value.trim());
    } catch (err) {
      setError(adminErrorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  return (
    <form onSubmit={submit} className={`${card} mx-auto max-w-md space-y-4 p-6`}>
      <h1 className="text-xl font-bold">관리자 · 제품 관리</h1>
      <p className="text-sm text-muted">서버의 api/.env 에 적은 관리자 키(ADMIN_TOKEN)를 넣어 주세요. 이 탭을 닫으면 잊어요.</p>
      <input type="password" autoComplete="off" className={inputClass} value={value} onChange={(e) => setValue(e.target.value)} placeholder="관리자 키" aria-label="관리자 키" />
      {error ? (
        <p role="alert" className="text-sm text-red-700">
          {error}
        </p>
      ) : null}
      <button type="submit" disabled={busy || !value.trim()} className={btnPrimary}>
        {busy ? "확인하는 중..." : "들어가기"}
      </button>
    </form>
  );
}

type Editing = { id?: number; form: ProductForm } | null;
const kindLabel = (id: string) => PRODUCT_KINDS.find((k) => k.id === id)?.label ?? id;

function ProductAdmin({ admin }: { admin: ReturnType<typeof useAdmin> }) {
  const [typed, setTyped] = useState("");
  const [q, setQ] = useState("");
  const pages = useProductPages({ q }, 20);
  const [editing, setEditing] = useState<Editing>(null);
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState<{ ok: boolean; text: string } | null>(null);

  async function save(input: ProductInput) {
    setSaving(true);
    try {
      const saved = await admin.save(input, editing?.id);
      setMessage({ ok: true, text: `'${saved.title}' 을(를) ${editing?.id ? "고쳤어요" : "만들었어요"}.` });
      setEditing(null);
      pages.reload();
    } catch (err) {
      setMessage({ ok: false, text: adminErrorMessage(err) });
    } finally {
      setSaving(false);
    }
  }

  async function remove(product: WellnessProduct) {
    if (!window.confirm(`'${product.title}' 을(를) 지울까요? 되돌릴 수 없어요.`)) return;
    try {
      await admin.remove(product.id);
      setMessage({ ok: true, text: `'${product.title}' 을(를) 지웠어요.` });
      pages.reload();
    } catch (err) {
      setMessage({ ok: false, text: adminErrorMessage(err) });
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="text-2xl font-extrabold">관리자 · 제품 관리</h1>
        <div className="flex gap-2">
          <button type="button" className={btnPrimary} onClick={() => setEditing({ form: EMPTY_FORM })}>
            <Plus size={16} aria-hidden="true" /> 새 제품
          </button>
          <button type="button" className={btnOutline} onClick={admin.logout}>
            <LogOut size={16} aria-hidden="true" /> 나가기
          </button>
        </div>
      </div>

      {message ? (
        <p role="status" className={`rounded-card border p-3 text-sm ${message.ok ? "border-line bg-sand" : "border-red-200 bg-red-50 text-red-700"}`}>
          {message.text}
        </p>
      ) : null}

      {editing ? (
        <AdminProductForm
          key={editing.id ?? "new"}
          initial={editing.form}
          editing={editing.id !== undefined}
          saving={saving}
          onSubmit={save}
          onCancel={() => setEditing(null)}
        />
      ) : null}

      {admin.token ? <AdminAiPanel token={admin.token} products={pages.items} onApplied={pages.reload} /> : null}

      <form
        role="search"
        className="flex gap-2"
        onSubmit={(e) => {
          e.preventDefault();
          setQ(typed.trim());
        }}
      >
        <input className={inputClass} value={typed} onChange={(e) => setTyped(e.target.value)} placeholder="이름 · 소개 · 업체로 찾기" aria-label="제품 검색" maxLength={50} />
        <button type="submit" className={`${btnOutline} shrink-0`}>
          <Search size={16} aria-hidden="true" /> 찾기
        </button>
      </form>

      {pages.loading ? (
        <Loading text="제품을 불러오는 중이에요..." />
      ) : pages.error ? (
        <p role="alert" className="flex items-start gap-2 rounded-card border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <AlertCircle size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
          {adminErrorMessage(pages.error)}
        </p>
      ) : !pages.items.length ? (
        <Empty title={q ? `'${q}' 에 맞는 제품이 없어요` : "제품이 아직 없어요"} hint="다른 글자로 찾거나 새 제품을 만들어 보세요." />
      ) : (
        <>
          <p className="text-sm text-muted">{q ? `'${q}' 검색 결과 · ` : ""}{pages.items.length}개 보는 중</p>
          <ul className={`${card} divide-y divide-line`}>
            {pages.items.map((p) => (
              <li key={p.id} className="flex flex-wrap items-center gap-3 p-4">
                <div className="min-w-0 flex-1">
                  <p className="font-semibold">
                    <span className="mr-2 text-xs text-muted">#{p.id}</span>
                    {p.title}
                  </p>
                  <p className="text-xs text-muted">
                    {kindLabel(p.kind)} · {p.price === null ? "가격 모름" : formatPrice("ko", p.price)}
                    {p.brand ? ` · ${p.brand}` : ""}
                  </p>
                </div>
                <button type="button" className={btnOutline} onClick={() => setEditing({ id: p.id, form: productToForm(p) })}>
                  고치기
                </button>
                <button type="button" className={`${btnOutline} text-red-700`} onClick={() => remove(p)}>
                  지우기
                </button>
              </li>
            ))}
          </ul>
          {pages.moreError ? <p role="alert" className="text-center text-sm text-red-700">{adminErrorMessage(pages.moreError)}</p> : null}
          {pages.hasMore ? (
            <div className="flex justify-center">
              <button type="button" onClick={pages.loadMore} disabled={pages.loadingMore} className={btnOutline}>
                {pages.loadingMore ? "불러오는 중..." : "더 보기"}
              </button>
            </div>
          ) : null}
        </>
      )}
    </div>
  );
}
