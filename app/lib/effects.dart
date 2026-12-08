// 귤멍 모드 효과음: 귤 까기 '사각'. (제주 소리 · 빗소리는 sound.dart)
// 숨 고르기 소리도 있었지만 사용자가 빼 달라고 해서(2026-12-08) 지웠습니다.
// 녹음 파일 없이 계산으로 만듭니다 → 저작권 걱정 없고 내려받을 파일도 없습니다. 웹 lib/effects.ts 와 같은 방법.
// 모두 순수 함수라 test/care_rest_test.dart 에서 시험합니다. 트는 일은 controllers/effects_controller.dart.
import 'dart:math' as math;
import 'dart:typed_data';

import 'sound.dart';

/// peel: 껍질 벗기기, segment: 알맹이 떼기
enum PeelKind { peel, segment }

/// 귤 까는 소리 한 번 (-1 ~ 1).
/// 껍질이 찢어질 때는 아주 짧은 '틱' 소리(잡음 2~4ms)가 수십 개 빠르게 이어져 '사가각' 하고 들립니다.
///   peel    0.22초, 높고 바삭하게(1.8~7kHz), 1초에 400번쯤
///   segment 0.14초, 낮고 부드럽게(0.5~2.5kHz) + 끝에 알맹이가 떨어지는 작은 '쪽'
Float64List makePeelSound(PeelKind kind, {int sampleRate = 22050, math.Random? random}) {
  final rnd = random ?? math.Random();
  final peel = kind == PeelKind.peel;
  final seconds = peel ? 0.22 : 0.14;
  final n = (seconds * sampleRate).floor();
  final raw = Float64List(n);
  final rate = peel ? 400 : 160;
  for (var t = rnd.nextDouble() * 0.005; t < seconds; t += -math.log(1 - rnd.nextDouble() * 0.999) / rate) {
    // 찢어지는 힘: 처음엔 약하다가 가운데에서 가장 세고 끝에서 사라짐
    final shape = math.pow(math.sin(math.pi * t / seconds), 0.8);
    final gain = shape * (0.3 + 0.7 * rnd.nextDouble());
    final start = (t * sampleRate).floor();
    final len = math.max(2, ((0.002 + rnd.nextDouble() * 0.002) * sampleRate).floor());
    for (var i = 0; i < len && start + i < n; i++) {
      raw[start + i] += (rnd.nextDouble() * 2 - 1) * gain * math.exp(-4 * i / len);
    }
  }
  final out = biquad(
    biquad(raw, type: FilterType.lowpass, freq: peel ? 7000 : 2500, sampleRate: sampleRate),
    type: FilterType.highpass,
    freq: peel ? 1800 : 500,
    sampleRate: sampleRate,
  );
  if (!peel) {
    // 알맹이가 떨어지는 '쪽': 낮게 내려가며 빨리 사라지는 소리
    final at = (n * 0.6).floor();
    var phase = 0.0;
    for (var i = 0; at + i < n; i++) {
      final sec = i / sampleRate;
      phase += 2 * math.pi * (380 - 1500 * sec) / sampleRate;
      out[at + i] += math.sin(phase) * math.exp(-sec / 0.015) * 0.5;
    }
  }
  return fitLevel(out, 0.3);
}
