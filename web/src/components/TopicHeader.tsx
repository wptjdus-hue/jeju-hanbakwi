"use client";

// 내 주제 화면의 머리. 참고 사이트(main 브랜치)의 "기업 주제" 머리와 같은 순서입니다:
// 주제 표시 → 질문 → 학습용 표시 → 접어 둔 조건 → 화면 이름.
// 주제 글은 서버(/wellness/meta)에도 있지만, 언어를 바꿀 수 있도록 화면 사전(topic.*)으로 보여 줍니다.
// 서버에서는 공식 출처 주소만 받아 씁니다.
import type { WellnessTopic } from "@/lib/wellness";
import { useI18n } from "./I18nProvider";

export function TopicBadge() {
  const { t } = useI18n();
  return (
    <span className="inline-flex items-center gap-1.5 text-xs font-semibold">
      <span className="rounded-pill bg-secondary px-2.5 py-0.5 text-white">{t("topic.badge")}</span>
      <span className="text-secondary">{t("topic.field")}</span>
    </span>
  );
}

/** 과제가 요구한 "학습용" 표시. 주제 화면이라면 어디서든 같은 모양으로 보입니다. */
export function LearningNotice({ text }: { text?: string }) {
  const { t } = useI18n();
  return (
    <p role="note" className="inline-block rounded-pill bg-sand px-3 py-1 text-xs font-semibold text-muted ring-1 ring-line">
      {text ?? t("common.notice")}
    </p>
  );
}

// topic 은 서버를 못 불러왔을 때 없습니다. 그때는 조건 묶음만 빼고 그립니다.
type Props = { topic: WellnessTopic | null; notice?: string; title: string; children?: React.ReactNode };

export function TopicHeader({ topic, notice, title, children }: Props) {
  const { t } = useI18n();
  return (
    <header className="space-y-3">
      <div className="space-y-3 rounded-card border border-line bg-surface p-4">
        <TopicBadge />
        <p className="text-sm text-muted">{t("topic.question")}</p>
        <LearningNotice text={notice} />
        {topic && <Brief official={topic.official} />}
      </div>
      <div className="flex flex-wrap items-end justify-between gap-3">
        <h1 className="text-2xl font-extrabold md:text-3xl">{title}</h1>
        {children}
      </div>
    </header>
  );
}

// 내가 정한 조건. 본문을 가리지 않게 접어 두고, 눌러서 폅니다(<details> 는 자바스크립트 없이도 접고 펴집니다).
function Brief({ official }: { official: string }) {
  const { t } = useI18n();
  return (
    <details className="text-sm">
      <summary className="cursor-pointer font-semibold text-secondary">{t("topic.show_brief")}</summary>
      <dl className="mt-3 grid gap-x-4 gap-y-1.5 sm:grid-cols-[6rem_1fr]">
        <Row label={t("topic.row_topic")} value={t("topic.title")} />
        <Row label={t("topic.row_target")} value={t("topic.target")} />
        <Row label={t("topic.row_scope")} value={t("topic.scope")} />
        <Row label={t("topic.row_story")} value={t("topic.story")} />
        <dt className="font-semibold">{t("topic.row_official")}</dt>
        <dd>
          <a href={official} target="_blank" rel="noreferrer" className="text-secondary underline underline-offset-2">
            {t("topic.official_link")}
          </a>
        </dd>
      </dl>
    </details>
  );
}

function Row({ label, value }: { label: string; value: string }) {
  return (
    <>
      <dt className="font-semibold">{label}</dt>
      <dd className="text-muted">{value}</dd>
    </>
  );
}
