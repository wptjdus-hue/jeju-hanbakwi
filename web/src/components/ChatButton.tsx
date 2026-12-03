"use client";

// 어느 화면에서나 오른쪽 아래에 떠 있는 '쉼 도우미' 버튼. 챗봇 화면에서는 숨깁니다.
import Link from "next/link";
import { usePathname } from "next/navigation";
import { MessageCircleHeart } from "lucide-react";
import { useI18n } from "./I18nProvider";

export function ChatButton() {
  const pathname = usePathname();
  const { t } = useI18n();
  if (pathname.startsWith("/chat")) return null;
  return (
    // 좁은 화면에서는 하단 탭(약 60px) 위에 뜨도록 bottom-20
    <Link
      href="/chat"
      aria-label={t("chat.fab")}
      className="fixed bottom-20 right-4 z-30 inline-flex items-center gap-2 rounded-pill bg-primary px-4 py-3 text-sm font-semibold text-white shadow-lg transition-colors hover:bg-primary-dark md:bottom-6"
    >
      <MessageCircleHeart size={20} aria-hidden="true" />
      <span className="hidden sm:inline">{t("tab.chat")}</span>
    </Link>
  );
}
