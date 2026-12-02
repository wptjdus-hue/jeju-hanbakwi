// 화면이 바뀔 때마다 새로 그려지는 틀(Next.js 의 template). 새 화면이 살며시 나타나게 합니다.
// layout 과 달리 주소가 바뀔 때마다 다시 만들어지므로, 그때마다 globals.css 의 .page-enter 움직임이 한 번 돕니다.
export default function Template({ children }: { children: React.ReactNode }) {
  return <div className="page-enter">{children}</div>;
}
