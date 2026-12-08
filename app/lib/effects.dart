// 귤멍 모드 효과음: 귤 까기 '사각' · 숨 고르기 '스-으 · 후-우'. (제주 소리 · 빗소리는 sound.dart)
// 녹음 파일 없이 계산으로 만듭니다 → 저작권 걱정 없고 내려받을 파일도 없습니다. 웹 lib/effects.ts 와 같은 방법.
// 모두 순수 함수라 test/care_rest_test.dart 에서 시험합니다. 트는 일은 controllers/effects_controller.dart.
import 'dart:math' as math;
import 'dart:typed_data';

import 'rest.dart';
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

/// 숨소리 높이 (Hz): 들숨 끝에 가장 높고, 날숨 끝에 가장 낮음. 아주 조금만(미 → 라) 움직여 잔잔하게
const breathLow = 165.0;
const breathHigh = 220.0;

/// 숨 한 번(10초) 안에서 [t] 초일 때 소리 높이와 크기 (rest.dart 의 박자: 4초 들이쉬고 6초 내쉬기).
/// 들이쉬는 동안 높이 · 크기가 천천히 올라가고, 내쉬는 동안 천천히 내려갑니다.
/// 처음과 끝은 크기 0 이라 한 바퀴를 되풀이해도 이음매에서 '딱' 소리가 나지 않습니다.
({double pitch, double level}) breathCurve(double t) {
  final s = ((t % breathCycle) + breathCycle) % breathCycle;
  double ease(double u) => (1 - math.cos(math.pi * u)) / 2; // 0 → 1 을 부드럽게
  final e = s < breathIn ? ease(s / breathIn) : 1 - ease((s - breathIn) / (breathCycle - breathIn));
  return (pitch: breathLow + (breathHigh - breathLow) * e, level: e);
}

/// 숨 고르기 한 바퀴(10초) 소리 (-1 ~ 1). 숨 박자에 맞춰 되풀이해 틉니다. (웹 makeBreathLoop 와 같음)
/// 처음엔 '삐-' 하는 음이 커서 또렷했는데, 사용자가 더 잔잔하게 해 달라고 해서(2026-12-08) 바람 같은 숨결이 중심이 되게 바꿈:
///   숨결 — 들이쉴수록 밝은 '스-'(300~1600Hz), 내쉴수록 어두운 '후-'(150~500Hz) 로 천천히 바뀜
///   음   — 아주 옅은 낮은 사인파 하나 (배경처럼)
///   크기 — 곡선을 1.5 제곱해 시작 · 끝이 더 살며시. 휴대폰 스피커는 작게 들려 웹(0.07)보다 조금 크게
Float64List makeBreathLoop({int sampleRate = 22050, math.Random? random, double target = 0.12}) {
  final rnd = random ?? math.Random();
  final n = breathCycle * sampleRate;
  final white = whiteNoise(n, rnd);
  Float64List band(double low, double high) => fitLevel(
        biquad(biquad(white, type: FilterType.lowpass, freq: low, sampleRate: sampleRate),
            type: FilterType.highpass, freq: high, sampleRate: sampleRate),
        1,
        peak: 100, // 평균 크기만 1 로 (최고 크기 제한 없이)
      );
  final dark = band(500, 150);
  final bright = band(1600, 300);
  final out = Float64List(n);
  var phase = 0.0;
  for (var i = 0; i < n; i++) {
    final c = breathCurve(i / sampleRate);
    phase += 2 * math.pi * c.pitch / sampleRate;
    final air = dark[i] * (1 - c.level) + bright[i] * c.level;
    out[i] = (air * 0.7 + math.sin(phase) * 0.3) * math.pow(c.level, 1.5);
  }
  return fitLevel(out, target);
}
