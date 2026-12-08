// 제주 소리: 녹음 파일 없이 앱이 소리를 직접 만듭니다 → 저작권 걱정 없고 파일도 필요 없습니다. (웹 lib/sound.ts 와 같은 방법)
//   시냇물(wave) 작은 물거품 '보글' 수십 개가 끊임없이(많아졌다 적어졌다) + 아주 옅은 '졸졸' 소리
//   숲(wind)     나뭇잎 스치는 '사락사락'(바람이 불었다 잦아듦) + 이따금 새소리('짹짹' · '삐-요')
//   빗소리(rain) 고르게 내리는 옅은 '쏴-' + 작은 빗방울 '톡톡'(1초에 70개쯤) + 이따금 가까운 '톡'
//               (사용자: '물방울'(0.55~1.1초마다 똑)을 잔잔한 빗소리로 바꿔 달라고 함 → 2026-12-08)
// 잡음을 거른 '쏴아' 소리는 바람처럼 들려서, 물 소리는 물거품 · 물방울 소리를 하나하나 만들어 쌓습니다.
// 종류 이름(wave · wind · rain)은 그대로 두고, 화면 이름만 사전에서 바꿉니다.
// 휴대폰 스피커는 아주 낮은 소리를 거의 못 내서, 모두 들리는 높이(140Hz 이상)로 만듭니다.
// 한 바퀴(시냇물 12초 · 숲 14초 · 빗소리 12초)를 미리 만들어 WAV 로 되풀이해 틉니다.
// 모두 순수 함수라 test/care_rest_test.dart 에서 시험합니다. 트는 일은 controllers/sound_controller.dart.
import 'dart:math' as math;
import 'dart:typed_data';

enum SoundKind { wave, wind, rain }

/// 한 바퀴 길이(초). 새소리 · 물거품 · 물방울은 이 안에서만 나서 이음매에 걸리지 않습니다.
int loopSeconds(SoundKind kind) => switch (kind) {
      SoundKind.wave => 12,
      SoundKind.wind => 14,
      SoundKind.rain => 12,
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

/// 걸러 낸 잡음 한 바퀴 (평균 크기 1). 끝 0.5초를 처음과 겹쳐 섞어 되풀이할 때 '딱' 소리가 나지 않게 합니다.
Float64List _noiseBed(int n, int sampleRate, double low, double high, math.Random rnd) {
  final fade = sampleRate ~/ 2;
  final f = biquad(
    biquad(whiteNoise(n + fade, rnd), type: FilterType.lowpass, freq: low, sampleRate: sampleRate),
    type: FilterType.highpass,
    freq: high,
    sampleRate: sampleRate,
  );
  final out = f.sublist(0, n);
  for (var i = 0; i < fade; i++) {
    final t = i / fade;
    out[i] = f[i] * t + f[n + i] * (1 - t);
  }
  return _scaleRms(out, 1);
}

/// min~max 사이를 천천히 오가는 값 (약 [every] 표본마다 새 값, 부드럽게 이음). 끝이 처음과 이어집니다.
Float64List smoothNoise(int n, double every, double min, double max, math.Random rnd) {
  final m = math.max(1, (n / every).round());
  final points = [for (var k = 0; k < m; k++) min + (max - min) * rnd.nextDouble()];
  final out = Float64List(n);
  for (var i = 0; i < n; i++) {
    final pos = i / n * m;
    final k = pos.floor();
    final t = (1 - math.cos(math.pi * (pos - k))) / 2;
    out[i] = points[k % m] * (1 - t) + points[(k + 1) % m] * t;
  }
  return out;
}

/// 휘는 높이의 짧은 소리를 [out] 의 [at] 초에 더합니다 (새소리 · 물방울). [decay] 면 '똑' 하고 빨리 사라짐
void addTone(Float64List out, int sampleRate, double at, double seconds, double from, double to, double gain, {bool decay = false}) {
  final start = (at * sampleRate).floor();
  final len = (seconds * sampleRate).floor();
  var phase = 0.0;
  for (var i = 0; i < len && start + i < out.length; i++) {
    final t = i / len;
    phase += 2 * math.pi * (from + (to - from) * t) / sampleRate;
    final env = decay ? math.exp(-t * 6) * math.min(1, i / (sampleRate * 0.002)) : math.pow(math.sin(math.pi * t), 2);
    out[start + i] += math.sin(phase) * env * gain;
  }
}

/// 새소리 한 마디: '짹짹'(짧게 여러 번) 또는 '삐-요'(두 음 휘파람). 끝나는 시각(초)을 돌려줍니다
double _birdPhrase(Float64List out, int sampleRate, double at, math.Random rnd) {
  if (rnd.nextDouble() < 0.6) {
    final count = 2 + rnd.nextInt(4);
    final base = 3000 + rnd.nextDouble() * 1200;
    var t = at;
    for (var k = 0; k < count; k++) {
      final len = 0.07 + rnd.nextDouble() * 0.05;
      addTone(out, sampleRate, t, len, base, base + 600 + rnd.nextDouble() * 500, 1.1);
      t += len + 0.06 + rnd.nextDouble() * 0.08;
    }
    return t;
  }
  final low = 2400 + rnd.nextDouble() * 500;
  addTone(out, sampleRate, at, 0.28, low + 150, low, 1);
  addTone(out, sampleRate, at + 0.33, 0.32, low * 1.3, low * 1.26, 1);
  return at + 0.65;
}

/// 물거품 하나 '보글': 높이가 빠르게 올라가며 사라지는 짧은 소리. 작은 거품일수록 높고 짧고 작게
void _bubble(Float64List out, int sampleRate, double at, math.Random rnd) {
  final size = rnd.nextDouble(); // 0 작은 거품 ~ 1 큰 거품
  final pitch = 2200 - size * 1500; // 700~2200Hz
  addTone(out, sampleRate, at, 0.025 + size * 0.05, pitch, pitch * 1.9, 0.25 + size * 0.45, decay: true);
}

/// 물방울 하나 '똑' 을 [out] 의 [at] 초에 더합니다 (웹 addDrop 과 같음).
/// 진짜 물방울은 물에 닿는 순간 작은 공기 방울이 울리며 높이가 '뾰-옥' 하고 빠르게 올라가고 0.05초 안에 사라집니다.
/// 처음엔 0.12초 동안 길게 끌어 '삐요' 처럼 들려서, 아주 짧게 · 높이는 위로 휘게 바꿨습니다.
///   ① 닿는 순간의 짧은 '틱'(잡음 2ms)  ② [pitch] → [pitch]×2.5 로 올라가며 빨리 사라지는 맑은 소리
void addDrop(Float64List out, int sampleRate, double at, double pitch, double gain, math.Random rnd) {
  final start = (at * sampleRate).floor();
  final len = (0.09 * sampleRate).floor();
  final tick = (0.002 * sampleRate).floor();
  var phase = 0.0;
  for (var i = 0; i < len && start + i < out.length; i++) {
    final sec = i / sampleRate;
    phase += 2 * math.pi * pitch * math.pow(2.5, i / len) / sampleRate;
    final env = math.min(1.0, i / (sampleRate * 0.0008)) * math.exp(-sec / 0.022);
    var v = math.sin(phase) * env;
    if (i < tick) v += (rnd.nextDouble() * 2 - 1) * 0.25 * (1 - i / tick);
    out[start + i] += v * gain;
  }
}

/// 크기 맞추기: 평균 크기를 [target] 에 맞추되, 가장 큰 값이 [peak] 를 넘지 않게 (드문드문 나는 소리가 찢어지지 않게)
Float64List fitLevel(Float64List x, double target, {double peak = 0.9}) {
  var sum = 0.0, max = 0.0;
  for (final v in x) {
    sum += v * v;
    max = math.max(max, v.abs());
  }
  final rms = math.sqrt(sum / math.max(1, x.length));
  if (rms == 0) return x;
  final k = math.min(target / rms, peak / max);
  return Float64List.fromList([for (final v in x) v * k]);
}

Float64List _scaleRms(Float64List x, double target) {
  var sum = 0.0;
  for (final v in x) {
    sum += v * v;
  }
  final rms = math.sqrt(sum / math.max(1, x.length));
  if (rms == 0) return x;
  return Float64List.fromList([for (final v in x) v * target / rms]);
}

/// 한 바퀴 소리 (-1 ~ 1). 웹 makeLoop 와 같은 만들기, 크기만 휴대폰에 맞게 더 크게(loudness).
Float64List makeLoop(SoundKind kind, {int sampleRate = 22050, math.Random? random}) {
  final rnd = random ?? math.Random();
  final seconds = loopSeconds(kind);
  final n = seconds * sampleRate;
  switch (kind) {
    case SoundKind.rain:
      // 잔잔한 빗소리: 밝게 거른 옅은 '쏴-'(4초쯤마다 아주 조금 세졌다 약해짐) 위에
      // 작은 빗방울 '톡'(addDrop 을 높고 아주 작게) 1초에 70개쯤, 그중 5% 는 가까이 떨어지는 조금 큰 '톡'
      final hiss = _noiseBed(n, sampleRate, 6000, 800, rnd);
      final swell = smoothNoise(n, sampleRate * 4.0, 0.8, 1, rnd);
      final out = Float64List.fromList([for (var i = 0; i < n; i++) hiss[i] * swell[i] * 0.1]);
      var t = rnd.nextDouble() * 0.02;
      while (t < seconds - 0.12) {
        final near = rnd.nextDouble() < 0.05;
        final pitch = near ? 1300 + rnd.nextDouble() * 500 : 2000 + rnd.nextDouble() * 1600;
        addDrop(out, sampleRate, t, pitch, near ? 0.16 + rnd.nextDouble() * 0.06 : 0.04 + rnd.nextDouble() * 0.08, rnd);
        t += -math.log(1 - rnd.nextDouble() * 0.999) / 70;
      }
      return fitLevel(out, 0.42);
    case SoundKind.wind:
      // 나뭇잎: 높은 '사락' 소리를 바람(2초쯤마다 세기가 바뀜) · 잎 떨림(1/15초쯤)으로 흔듦
      final leaves = _noiseBed(n, sampleRate, 6000, 1500, rnd);
      final gust = smoothNoise(n, sampleRate * 2.0, 0.2, 1, rnd);
      final flutter = smoothNoise(n, sampleRate / 15, 0.5, 1, rnd);
      final out = Float64List.fromList([for (var i = 0; i < n; i++) leaves[i] * gust[i] * flutter[i] * 0.6]);
      // 새소리: 한 바퀴 안에서만 (끝을 넘지 않아 이음매에 걸리지 않음)
      var t = 0.8 + rnd.nextDouble() * 1.5;
      while (t < seconds - 1.5) {
        t = _birdPhrase(out, sampleRate, t, rnd) + 1.8 + rnd.nextDouble() * 2.5;
      }
      return loudness(out);
    case SoundKind.wave:
      // 시냇물: 옅은 '졸졸' 위로 물거품이 1초에 15~45개 (물살이 0.7초쯤마다 세졌다 약해짐)
      final trickle = _noiseBed(n, sampleRate, 7000, 1800, rnd);
      final flow = smoothNoise(n, sampleRate * 0.7, 0.35, 1, rnd);
      final out = Float64List.fromList([for (var i = 0; i < n; i++) trickle[i] * flow[i] * 0.05]);
      var t = rnd.nextDouble() * 0.05;
      while (t < seconds - 0.1) {
        _bubble(out, sampleRate, t, rnd);
        final rate = 15 + 30 * flow[(t * sampleRate).floor()];
        t += -math.log(1 - rnd.nextDouble() * 0.999) / rate; // 고르지 않게(자연스럽게) 다음 거품
      }
      return fitLevel(out, 0.42);
  }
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
