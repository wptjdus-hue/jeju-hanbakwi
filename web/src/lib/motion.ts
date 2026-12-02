// 움직임을 줄지 말지 정하는 순수 함수 (화면 없이 테스트합니다).

/**
 * '내릴 때 떠오르기'를 쓸지 정합니다.
 * - 움직임 줄이기 설정을 켰으면 쓰지 않습니다.
 * - 처음부터 화면 안에 보이는 덩어리는 숨기지 않습니다. (들어오자마자 내용이 깜빡이며 사라졌다 나타나지 않게)
 */
export function shouldReveal({ top, viewportHeight, reducedMotion }: { top: number; viewportHeight: number; reducedMotion: boolean }): boolean {
  if (reducedMotion) return false;
  return top >= viewportHeight;
}
