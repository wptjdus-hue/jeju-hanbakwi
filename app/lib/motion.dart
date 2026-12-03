// 움직임을 줄지 말지 정하는 순수 함수 (화면 없이 테스트합니다). 웹의 web/src/lib/motion.ts 와 같습니다.
import 'dart:math' as math;

/// '내릴 때 떠오르기'를 쓸지 정합니다.
/// - 움직임 줄이기 설정을 켰으면 쓰지 않습니다.
/// - 처음부터 화면 안에 보이는 덩어리는 숨기지 않습니다. (들어오자마자 내용이 깜빡이며 사라졌다 나타나지 않게)
bool shouldReveal({required double top, required double viewportHeight, required bool reducedMotion}) {
  if (reducedMotion) return false;
  return top >= viewportHeight;
}

/// 쉼 찾기 막대가 차오르기 시작하는 때: 막대마다 0.15초씩 늦게 (웹과 같음)
Duration gaugeDelay(int index) => Duration(milliseconds: 150 * index);

/// 숨 쉬는 원의 크기: 10초 한 바퀴의 진행도 [t](0~1) → 0.72 ~ 1.
/// 0~0.4 는 커지고(4초 들이쉬기), 0.4~1 은 작아집니다(6초 내쉬기). 표지와 귤멍 모드가 같은 박자를 씁니다.
double breathScale(double t) {
  final phase = t < 0.4 ? t / 0.4 : 1 - (t - 0.4) / 0.6;
  final eased = (1 - math.cos(math.pi * phase)) / 2; // 부드럽게 (ease-in-out)
  return 0.72 + 0.28 * eased;
}
