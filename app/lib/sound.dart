// 제주 소리: 녹음 파일 없이 앱이 소리를 직접 만듭니다 → 저작권 걱정 없고 파일도 필요 없습니다. (웹 lib/sound.ts 와 같은 방법)
//   파도   하얀 잡음 → 120~1100Hz 만 남김 → 8초마다 커졌다 작아짐(밀려왔다 빠지는 느낌)
//   숲 바람 하얀 잡음 → 300~1600Hz 만 남김 → 14초마다 천천히 세졌다 약해짐
//   빗소리 하얀 잡음 → 1200~9000Hz 만 남겨 고르게 '쏴아'
// 휴대폰 · 노트북 스피커는 아주 낮은 소리를 거의 못 냅니다. 처음엔 파도를 아주 낮은 소리로 만들어 거의 들리지 않았고,
// 웹(d6eff2f)과 같이 들리는 높이로 옮겼습니다.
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

/// 소리 거르개 종류 (웹 BiquadFilter 의 type)
enum FilterType { lowpass, highpass, bandpass }

/// 소리 거르개 (웹 BiquadFilter 와 같은 계산). lowpass: [freq] 아래만, highpass: 위만, bandpass: 둘레만 통과
Float64List biquad(Float64List x, {required FilterType type, required double freq, double q = 0.707, required int sampleRate}) {
  // 표본 빠르기의 절반(나이퀴스트)을 넘는 소리는 만들 수 없으므로 그 아래로 (넘으면 계산이 터집니다)
  final f = math.min(freq, sampleRate * 0.45);
  final w0 = 2 * math.pi * f / sampleRate;
  final alpha = math.sin(w0) / (2 * q);
  final cosw = math.cos(w0);
  final (b0, b1, b2) = switch (type) {
    FilterType.lowpass => ((1 - cosw) / 2, 1 - cosw, (1 - cosw) / 2),
    FilterType.highpass => ((1 + cosw) / 2, -(1 + cosw), (1 + cosw) / 2),
    FilterType.bandpass => (alpha, 0.0, -alpha),
  };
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
  // 남길 높이와 커졌다 작아지는 정도 (웹 sound.ts 의 shape 와 같은 값)
  final (low, high, base, depth) = switch (kind) {
    SoundKind.wave => (1100.0, 120.0, 1.1, 0.8), // 밀려왔다 빠지는 '쏴아'
    SoundKind.wind => (1600.0, 300.0, 0.9, 0.55), // 나뭇잎 사이 바람
    SoundKind.rain => (9000.0, 1200.0, 0.45, 0.0), // 고르게 내리는 비
  };
  final white = whiteNoise(n + fade, rnd);
  final filtered = biquad(
    biquad(white, type: FilterType.lowpass, freq: low, sampleRate: sampleRate),
    type: FilterType.highpass,
    freq: high,
    sampleRate: sampleRate,
  );
  // 이음매: 마지막 fade 만큼을 처음 fade 만큼과 겹쳐 섞습니다.
  final out = Float64List(n);
  for (var i = 0; i < n; i++) {
    out[i] = filtered[i];
  }
  for (var i = 0; i < fade; i++) {
    final t = i / fade;
    out[i] = filtered[i] * t + filtered[n + i] * (1 - t);
  }
  // 크기: 비는 고르게, 파도 · 바람은 한 바퀴에 한 번 커졌다 작아짐 (base ± depth)
  for (var i = 0; i < n; i++) {
    out[i] *= base + depth * math.sin(2 * math.pi * i / n);
  }
  return loudness(out);
}

/// 소리를 듣기 좋은 크기로: 평균 크기(RMS)를 [target] 에 맞추고, 튀는 부분은 부드럽게 눌러(tanh) -1 ~ 1 안에 둡니다.
/// 잡음은 가끔 튀는 값이 커서, 가장 큰 값에 맞추면(normalize) 전체가 너무 작게 들립니다.
// 휴대폰 스피커는 노트북보다 작게 들려, 웹(평균 0.17~0.24)보다 크게 0.42 로 맞춥니다. 튀는 부분은 tanh 가 눌러 찢어지지 않습니다.
Float64List loudness(Float64List x, {double target = 0.42}) {
  var sum = 0.0;
  for (final v in x) {
    sum += v * v;
  }
  final rms = math.sqrt(sum / math.max(1, x.length));
  if (rms == 0) return x;
  final k = target / rms;
  return Float64List.fromList([for (final v in x) _tanh(v * k)]);
}

double _tanh(double v) {
  final e = math.exp(2 * v);
  return (e - 1) / (e + 1);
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
