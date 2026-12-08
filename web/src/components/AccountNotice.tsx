"use client";

// 계정 저장에 문제가 있을 때만 머리글 아래에 한 줄로 알립니다.
//  - 합치기 실패(서버 꺼짐 등): 지금은 브라우저에 저장 중 + 다시 시도
//  - 하나 저장 실패: 화면은 되돌렸다고 알림 + 닫기
import { X } from "lucide-react";
import { dismissSaveFailed, useAccountSaves } from "@/hooks/useAccountSaves";
import { useAuth } from "./AuthProvider";
import { useI18n } from "./I18nProvider";

export function AccountNotice() {
  const { t } = useI18n();
  const { retrySync } = useAuth();
  const { status, saveFailed } = useAccountSaves();
  if (status !== "error" && !saveFailed) return null;

  return (
    <div role="status" className="border-b border-line bg-accent/10">
      <div className="mx-auto flex max-w-6xl items-center justify-between gap-3 px-4 py-2 text-sm text-ink">
        <span>{t(status === "error" ? "auth.sync_failed" : "auth.save_failed")}</span>
        {status === "error" ? (
          <button type="button" onClick={retrySync} className="shrink-0 font-semibold text-secondary hover:underline">
            {t("auth.retry")}
          </button>
        ) : (
          <button type="button" onClick={dismissSaveFailed} aria-label={t("auth.close")} className="shrink-0 text-muted">
            <X size={16} aria-hidden="true" />
          </button>
        )}
      </div>
    </div>
  );
}
