"use client";

// 관리자: 제품 만들기 · 고치기 입력 칸. 값 검사는 lib/admin.ts 의 formToInput 이 합니다.
import { useState } from "react";
import { btnOutline, btnPrimary, card, chip, inputClass } from "@/components/ui";
import { PRODUCT_KINDS, formToInput, toggleBenefit, type ProductForm, type ProductInput } from "@/lib/admin";
import { BENEFITS } from "@/lib/wellness";

type Props = {
  initial: ProductForm;
  editing: boolean; // true 면 고치기, false 면 새로 만들기
  saving: boolean;
  onSubmit: (input: ProductInput) => void;
  onCancel: () => void;
};

export function AdminProductForm({ initial, editing, saving, onSubmit, onCancel }: Props) {
  const [form, setForm] = useState<ProductForm>(initial);
  const [error, setError] = useState<string | null>(null);
  const set = <K extends keyof ProductForm>(key: K, value: ProductForm[K]) => setForm((f) => ({ ...f, [key]: value }));

  function submit(e: React.FormEvent) {
    e.preventDefault();
    const result = formToInput(form);
    if ("error" in result) return setError(result.error);
    setError(null);
    onSubmit(result.input);
  }

  const field = (label: string, key: "title" | "brand" | "price" | "buy_url" | "image_url", placeholder = "") => (
    <label className="block space-y-1 text-sm">
      <span className="font-semibold">{label}</span>
      <input className={inputClass} value={form[key]} placeholder={placeholder} onChange={(e) => set(key, e.target.value)} />
    </label>
  );

  return (
    <form onSubmit={submit} className={`${card} space-y-4 p-5`} aria-label={editing ? "제품 고치기" : "새 제품 만들기"}>
      <h2 className="text-lg font-bold">{editing ? "제품 고치기" : "새 제품 만들기"}</h2>
      {field("제품 이름 (필수)", "title", "예: 제주 귤피차")}
      <label className="block space-y-1 text-sm">
        <span className="font-semibold">종류</span>
        <select className={inputClass} value={form.kind} onChange={(e) => set("kind", e.target.value as ProductForm["kind"])}>
          {PRODUCT_KINDS.map((k) => (
            <option key={k.id} value={k.id}>
              {k.label} ({k.id})
            </option>
          ))}
        </select>
      </label>
      <fieldset className="space-y-1 text-sm">
        <legend className="font-semibold">효과 (여러 개)</legend>
        <div className="flex flex-wrap gap-2">
          {BENEFITS.map((b) => (
            <button key={b} type="button" aria-pressed={form.benefits.includes(b)} onClick={() => set("benefits", toggleBenefit(form.benefits, b))} className={chip(form.benefits.includes(b))}>
              {b}
            </button>
          ))}
        </div>
      </fieldset>
      <label className="block space-y-1 text-sm">
        <span className="font-semibold">소개</span>
        <textarea className={`${inputClass} rounded-card`} rows={3} value={form.overview} onChange={(e) => set("overview", e.target.value)} />
      </label>
      <label className="block space-y-1 text-sm">
        <span className="font-semibold">쓰는 방법 한 줄</span>
        <input className={inputClass} value={form.how_to} onChange={(e) => set("how_to", e.target.value)} />
      </label>
      <div className="grid gap-4 sm:grid-cols-2">
        {field("가격 (원, 모르면 비움)", "price", "12000")}
        {field("판매 업체", "brand")}
      </div>
      {field("판매 페이지 주소", "buy_url", "https://")}
      <p className="text-xs text-muted">판매 페이지 링크는 귤멍이 확인한 판매처(lib/wellness.ts 의 SHOP_HOSTS) 주소일 때만 화면에 링크로 보여요.</p>
      {field("사진 주소", "image_url", "https://")}
      {error ? (
        <p role="alert" className="text-sm text-red-700">
          {error}
        </p>
      ) : null}
      <div className="flex gap-2">
        <button type="submit" disabled={saving} className={btnPrimary}>
          {saving ? "저장하는 중..." : editing ? "고친 내용 저장" : "만들기"}
        </button>
        <button type="button" onClick={onCancel} className={btnOutline}>
          취소
        </button>
      </div>
    </form>
  );
}
