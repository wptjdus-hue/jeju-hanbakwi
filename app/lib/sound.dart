// 제주 소리: 녹음 파일 없이 앱이 소리를 직접 만듭니다 → 저작권 걱정 없고 파일도 필요 없습니다. (웹 lib/sound.ts 와 같은 방법)
//   파도   갈색 잡음(낮은 소리) → 낮은 소리만 통과 → 8초마다 커졌다 작아짐(밀려왔다 빠지는 느낌)
//   숲 바람 하얀 잡음 → 가운데 소리만 통과 → 14초마다 천천히 세졌다 약해짐
//   빗소리 하얀 잡음 → 너무 낮고 높은 소리를 걸러 '쏴아' 하게
// 웹은 브라우저가 실시간으로 섞지만, 앱은 한 바퀴(파도 8초 · 바람 14초 · 비 4초)를 미리 만들어 WAV 로 되풀이해 틉니다.
// 모두 순수 함수라 test/care_rest_test.dart 에서 시험합니다. 트는 일은 controllers/sound_controller.dart.
import 'dart:math' as math;
import 'dart:typed_data';

enum SoundKind { wave, wind, rain }

/// 한 바퀴 길이(초): 떨림(LFO) 한 번이 딱 들어가야 이음매 없이 되풀이됩니다.
int loopSeconds(SoundKind kind) => switch (kind) {
      SoundKind.wave => 8,
      SoundKind.wind => 14,
      SoundKind.rain => 4,
    };

/// -1 ~ 1 사이의 하얀 잡음
Float64List whiteNoise(int length, math.Random random) {
  final out = Float64List(length);
  for (var i = 0; i < length; i++) {
    out[i] = random.nextDouble() * 2 - 1;
  }
  return out;
}

/// 하얀 잡음을 조금씩 쌓아 만든 갈색 잡음 (낮고 부드러운 소리). 크기는 -1 ~ 1 안 (웹과 같은 식)
Float64List brownNoise(Float64List white) {
  final out = Float64List(white.length);
  var last = 0.0;
  for (var i = 0; i < white.length; i++) {
    last = (last + 0.02 * white[i]) / 1.02;
    out[i] = (last * 3.5).clamp(-1.0, 1.0);
  }
  return out;
}

/// 소리 거르개 (웹 BiquadFilter 와 같은 계산). lowpass: [freq] 아래만, bandpass: [freq] 둘레만 통과
Float64List biquad(Float64List x, {required bool lowpass, required double freq, required double q, required int sampleRate}) {
  // 표본 빠르기의 절반(나이퀴스트)을 넘는 소리는 만들 수 없으므로 그 아래로 (넘으면 계산이 터집니다)
  final f = math.min(freq, sampleRate * 0.45);
  final w0 = 2 * math.pi * f / sampleRate;
  final alpha = math.sin(w0) / (2 * q);
  final cosw = math.cos(w0);
  final double b0, b1, b2;
  if (lowpass) {
    b0 = (1 - cosw) / 2;
    b1 = 1 - cosw;
    b2 = (1 - cosw) / 2;
  } else {
    b0 = alpha;
    b1 = 0;
    b2 = -alpha;
  }
  final a0 = 1 + alpha, a1 = -2 * cosw, a2 = 1 - alpha;
  final out = Float64List(x.length);
  var x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0;
  for (var i = 0; i < x.length; i++) {
    final y = (b0 * x[i] + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2) / a0;
    x2 = x1;
    x1 = x[i];
    y2 = y1;
    y1 = y;
    out[i] = y;
  }
  return out;
}

/// 한 바퀴 소리 만들기. 끝부분을 처음과 겹쳐 섞어(0.5초) 되풀이할 때 '딱' 소리가 나지 않게 합니다.
Float64List makeLoop(SoundKind kind, {int sampleRate = 22050, math.Random? random}) {
  final rnd = random ?? math.Random();
  final n = loopSeconds(kind) * sampleRate;
  final fade = sampleRate ~/ 2;
  final white = whiteNoise(n + fade, rnd);
  final filtered = switch (kind) {
    SoundKind.wave => biquad(brownNoise(white), lowpass: true, freq: 600, q: 0.707, sampleRate: sampleRate),
    SoundKind.wind => biquad(white, lowpass: false, freq: 500, q: 0.7, sampleRate: sampleRate),
    SoundKind.rain => biquad(white, lowpass: false, freq: 2500, q: 0.4, sampleRate: sampleRate),
  };
  // 이음매: 마지막 fade 만큼을 처음 fade 만큼과 겹쳐 섞습니다.
  final out = Float64List(n);
  for (var i = 0; i < n; i++) {
    out[i] = filtered[i];
  }
  for (var i = 0; i < fade; i++) {
    final t = i / fade;
    out[i] = filtered[i] * t + filtered[n + i] * (1 - t);
  }
  // 크기: 비는 그대로 작게, 파도 · 바람은 한 바퀴에 한 번 커졌다 작아짐 (0.55 ± 0.4)
  for (var i = 0; i < n; i++) {
    final swell = kind == SoundKind.rain ? 0.35 : 0.55 + 0.4 * math.sin(2 * math.pi * i / n);
    out[i] *= swell;
  }
  return normalize(out, peak: 0.8);
}

/// 가장 큰 소리가 [peak] 가 되도록 키우거나 줄입니다 (거르개를 지나면 소리 크기가 들쭉날쭉해서).
Float64List normalize(Float64List x, {double peak = 0.8}) {
  var max = 0.0;
  for (final v in x) {
    max = math.max(max, v.abs());
  }
  if (max == 0) return x;
  final k = peak / max;
  return Float64List.fromList([for (final v in x) v * k]);
}

/// -1 ~ 1 소리 → 16비트 모노 WAV 파일 바이트
Uint8List toWav(Float64List samples, {int sampleRate = 22050}) {
  final dataBytes = samples.length * 2;
  final b = ByteData(44 + dataBytes);
  void ascii(int at, String s) {
    for (var i = 0; i < s.length; i++) {
      b.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  b.setUint32(4, 36 + dataBytes, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  b.setUint32(16, 16, Endian.little); // fmt 크기
  b.setUint16(20, 1, Endian.little); // PCM
  b.setUint16(22, 1, Endian.little); // 모노
  b.setUint32(24, sampleRate, Endian.little);
  b.setUint32(28, sampleRate * 2, Endian.little); // 1초 바이트 수
  b.setUint16(32, 2, Endian.little); // 한 표본 바이트 수
  b.setUint16(34, 16, Endian.little); // 16비트
  ascii(36, 'data');
  b.setUint32(40, dataBytes, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    b.setInt16(44 + i * 2, (samples[i].clamp(-1.0, 1.0) * 32767).round(), Endian.little);
  }
  return b.buffer.asUint8List();
}
