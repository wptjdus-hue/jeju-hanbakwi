// 내 주제 화면의 머리. 참고 사이트(main 브랜치)의 "기업 주제" 머리와 같은 순서입니다:
// 주제 표시 → 질문 → 학습용 표시 → 접어 둔 조건 → 화면 이름.
// "어떤 질문을, 어떤 조건 안에서 풀려는 화면인지"를 맨 위에 둡니다.
import type { WellnessTopic } from "@/lib/wellness";

const FALLBACK_NOTICE = "학습용 결과물입니다(공식 안내 아님).";

export function TopicBadge() {
  return (
    <span className="inline-flex items-center gap-1.5 text-xs font-semibold">
      <span className="rounded-pill bg-secondary px-2.5 py-0.5 text-white">내 주제</span>
      <span className="text-secondary">치유 관광</span>
    </span>
  );
}

/** 과제가 요구한 "학습용" 표시. 주제 화면이라면 어디서든 같은 모양으로 보입니다. */
export function LearningNotice({ text = FALLBACK_NOTICE }: { text?: string }) {
  return (
    <p role="note" className="inline-block rounded-pill bg-sand px-3 py-1 text-xs font-semibold text-muted ring-1 ring-line">
      {text}
    </p>
  );
}

// topic 은 서버를 못 불러왔을 때 없습니다. 그때는 질문과 조건 묶음만 빼고 그립니다.
type Props = { topic: WellnessTopic | null; notice?: string; title: string; children?: React.ReactNode };

export function TopicHeader({ topic, notice, title, children }: Props) {
  return (
    <header className="space-y-3">
      <div className="space-y-3 rounded-card border border-line bg-surface p-4">
        <TopicBadge />
        <p className="text-sm text-muted">{topic?.question ?? "제주 웰니스 체험 프로그램, 치유 관광"}</p>
        <LearningNotice text={notice} />
        {topic && <Brief topic={topic} />}
      </div>
      <div className="flex flex-wrap items-end justify-between gap-3">
        <h1 className="text-2xl font-extrabold md:text-3xl">{title}</h1>
        {children}
      </div>
    </header>
  );
}

// 내가 정한 조건. 본문을 가리지 않게 접어 두고, 눌러서 폅니다(<details> 는 자바스크립트 없이도 접고 펴집니다).
function Brief({ topic }: { topic: WellnessTopic }) {
  return (
    <details className="text-sm">
      <summary className="cursor-pointer font-semibold text-secondary">주제와 조건 보기</summary>
      <dl className="mt-3 grid gap-x-4 gap-y-1.5 sm:grid-cols-[5rem_1fr]">
        <Row label="주제" value={topic.title} />
        <Row label="대상" value={topic.target} />
        <Row label="범위" value={topic.scope} />
        <Row label="제주 이야기" value={topic.story} />
        <dt className="font-semibold">공식 출처</dt>
        <dd>
          <a href={topic.official} target="_blank" rel="noreferrer" className="text-secondary underline underline-offset-2">
            공공데이터포털 · 한국관광공사 웰니스관광정보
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
