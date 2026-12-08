// 마음 돌봄 · 귤멍 모드 · 제주 소리의 순수 함수 시험 (웹 care.test.ts · rest.test.ts 와 같은 경우들)
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/effects.dart';
import 'package:jeju_hanbakwi/models/care.dart';
import 'package:jeju_hanbakwi/motion.dart';
import 'package:jeju_hanbakwi/rest.dart';
import 'package:jeju_hanbakwi/sound.dart';

import 'support.dart';

void main() {
  group('마음 돌봄', () {
    test('서버 응답을 읽는다 (주소 · 좌표가 없는 센터도)', () {
      final info = CareInfo.fromJson(careJson());
      expect(info.hotlines.map((h) => h.number), ['119', '109', '1577-0199', '1388']);
      expect(info.centers[1].address, isNull);
      expect(info.centers[1].lat, isNull);
      expect(info.verifiedOn, '2026-12-02');
    });

    test('전화 주소는 숫자만 남긴다', () {
      expect(telUri('064-717-3000'), 'tel:0647173000');
      expect(telUri('1577-0199'), 'tel:15770199');
    });

    test('종류로 거르기 (null 이면 전부)', () {
      final centers = CareInfo.fromJson(careJson()).centers;
      expect(filterCenters(centers, null).length, 2);
      expect(filterCenters(centers, 'youth').single.sourceId, 'C002');
      expect(filterCenters(centers, 'addiction'), isEmpty);
    });

    test('서버가 꺼졌을 때 보여 줄 긴급 전화가 서버 목록(api/constants.py)과 같다', () {
      final py = File('../api/constants.py').readAsStringSync();
      for (final h in fallbackHotlines) {
        expect(py, contains('"code": "${h.code}", "number": "${h.number}"'));
      }
      expect(RegExp(r'"code": "').allMatches(py.substring(py.indexOf('CARE_HOTLINES'), py.indexOf('CARE_KINDS'))).length,
          fallbackHotlines.length);
    });
  });

  group('귤멍 모드', () {
    test('다 깐 뒤 문장은 6개를 돌아가며', () {
      expect(pickMessage(0), 'rest.msg.1');
      expect(pickMessage(5), 'rest.msg.6');
      expect(pickMessage(6), 'rest.msg.1');
    });

    test('아직 안 깐 가장 앞 조각, 다 깠으면 -1', () {
      expect(nextPiece([true, false, false]), 1);
      expect(nextPiece(List.filled(peelPieces, true)), -1);
    });

    test('귤 까기 단계: 껍질 → 알맹이 → 다 뗌', () {
      final none = List.filled(peelPieces, false);
      final all = List.filled(peelPieces, true);
      expect(peelStage([true, ...none.skip(1)], none), PeelStage.peel);
      expect(peelStage(all, none), PeelStage.segments);
      expect(peelStage(all, [true, ...none.skip(1)]), PeelStage.segments);
      expect(peelStage(all, all), PeelStage.done);
    });

    test('손가락 위치 → 조각 번호 (12시부터 시계 방향, 귤 밖은 없음)', () {
      expect(pieceAt(const Offset(5, -80), 96), 0); // 12시 바로 오른쪽
      expect(pieceAt(const Offset(80, 5), 96), 2); // 3시 바로 아래
      expect(pieceAt(const Offset(-5, 80), 96), 4); // 6시 바로 왼쪽
      expect(pieceAt(const Offset(-5, -80), 96), 7); // 12시 바로 왼쪽
      expect(pieceAt(const Offset(100, 0), 96), isNull);
    });

    test('남은 시간 글자', () {
      expect(formatTime(180), '3:00');
      expect(formatTime(59.2), '1:00');
      expect(formatTime(-3), '0:00');
    });

    test('4초 들이쉬고 6초 내쉬기, 원은 4초에 가장 크다', () {
      expect(isInhale(0), isTrue);
      expect(isInhale(3.9), isTrue);
      expect(isInhale(4), isFalse);
      expect(isInhale(13), isTrue);
      expect(breathScale(0.4), closeTo(1, 1e-9));
      expect(breathScale(0), closeTo(0.72, 1e-9));
    });
  });

  group('제주 소리', () {
    test('한 바퀴 길이와 크기: 가장 큰 소리는 충분히 크고 -1 ~ 1 을 넘지 않는다, 숲은 평균도 크게', () {
      for (final kind in SoundKind.values) {
        final loop = makeLoop(kind, sampleRate: 8000, random: math.Random(2));
        expect(loop.length, loopSeconds(kind) * 8000);
        expect(loop.every((v) => v.abs() < 1), isTrue);
        expect(loop.map((v) => v.abs()).reduce(math.max), greaterThan(0.8), reason: '$kind');
      }
      final wind = makeLoop(SoundKind.wind, sampleRate: 8000, random: math.Random(2));
      final rms = math.sqrt(wind.map((v) => v * v).reduce((a, b) => a + b) / wind.length);
      expect(rms, greaterThan(0.33)); // 휴대폰 스피커에서도 들리게 웹보다 크게 (부드럽게 눌러 약 0.35)
    });

    test('되풀이할 때 이음매가 튀지 않는다 (끝 → 처음 차이가 평소 이웃 차이 수준)', () {
      final loop = makeLoop(SoundKind.wave, sampleRate: 8000, random: math.Random(3));
      var maxStep = 0.0;
      for (var i = 1; i < loop.length; i++) {
        maxStep = math.max(maxStep, (loop[i] - loop[i - 1]).abs());
      }
      expect((loop.first - loop.last).abs(), lessThanOrEqualTo(maxStep));
    });

    double rmsOf(Float64List x, int from, int to) {
      var s = 0.0;
      for (var i = from; i < to; i++) {
        s += x[i] * x[i];
      }
      return math.sqrt(s / (to - from));
    }

    test('시냇물 · 빗소리는 끊이지 않고(0.25초마다 소리가 있음), 빗소리는 잔잔하다 (웹과 같음)', () {
      List<double> parts(Float64List x, double seconds) {
        final len = (seconds * 8000).floor();
        return [for (var k = 0; k < x.length ~/ len; k++) rmsOf(x, k * len, (k + 1) * len)];
      }

      expect(parts(makeLoop(SoundKind.wave, sampleRate: 8000, random: math.Random(4)), 0.25).reduce(math.min), greaterThan(0.02));
      final rain = parts(makeLoop(SoundKind.rain, sampleRate: 8000, random: math.Random(4)), 0.25);
      expect(rain.reduce(math.min), greaterThan(0.02));
      // 0.25초 조각들의 크기가 고름: 가장 큰 조각도 평균의 2배를 넘지 않음
      expect(rain.reduce(math.max), lessThan(rain.reduce((a, b) => a + b) / rain.length * 2));
    });

    test('새소리 · 물방울(addTone)은 정한 자리에만, 천천히 오가는 값은 범위 안 · 끝이 처음과 이어짐', () {
      final out = Float64List(8000);
      addTone(out, 8000, 0.5, 0.1, 3000, 3500, 1);
      expect(out.sublist(0, 4000).every((v) => v == 0), isTrue);
      expect(rmsOf(out, 4000, 4800), greaterThan(0.2));
      expect(out.sublist(4800).every((v) => v == 0), isTrue);

      final s = smoothNoise(1000, 100, 0.2, 1, math.Random(5));
      expect(s.every((v) => v >= 0.2 - 1e-9 && v <= 1 + 1e-9), isTrue);
      expect((s.first - s.last).abs(), lessThan(0.05));
    });

    test('WAV 머리글: RIFF · 16비트 모노 · 길이', () {
      final wav = toWav(Float64List.fromList([0, 1, -1]), sampleRate: 8000);
      final b = ByteData.sublistView(wav);
      expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
      expect(b.getUint16(22, Endian.little), 1);
      expect(b.getUint32(24, Endian.little), 8000);
      expect(b.getUint32(40, Endian.little), 6);
      expect(b.getInt16(46, Endian.little), 32767);
      expect(wav.length, 44 + 6);
    });
  });

  group('물방울 · 귤 까기 · 숨 고르기 소리 (웹 effects.test.ts 와 같은 경우)', () {
    double rmsOf(Float64List x, int from, int to) {
      var s = 0.0;
      for (var i = from; i < to; i++) {
        s += x[i] * x[i];
      }
      return math.sqrt(s / math.max(1, to - from));
    }

    int crossings(Float64List x, [int from = 0, int? to]) {
      var c = 0;
      for (var i = from + 1; i < (to ?? x.length); i++) {
        if (x[i].sign != x[i - 1].sign) c++;
      }
      return c;
    }

    test("물방울 '똑'(addDrop): 0.1초 안에 사라지고, 높이가 위로 휨", () {
      const sr = 48000;
      final out = Float64List(sr ~/ 2);
      addDrop(out, sr, 0.1, 800, 1, math.Random(5));
      expect(out.sublist(0, 4800).every((v) => v == 0), isTrue);
      expect(out.sublist(4800 + (0.09 * sr).floor()).every((v) => v == 0), isTrue);
      const s = 4800 + 200; // 처음 2ms '틱' 은 빼고
      expect(crossings(out, s + 1200, s + 2400), greaterThan(crossings(out, s, s + 1200) * 1.15));
      expect(rmsOf(out, s + 1500, s + 2400), lessThan(rmsOf(out, s, s + 600) * 0.6));
    });

    test('귤 까기: 껍질 0.22초 · 알맹이 0.14초, -1 ~ 1 안, 껍질이 더 높고 바삭함', () {
      final peel = makePeelSound(PeelKind.peel, sampleRate: 22050, random: math.Random(3));
      final seg = makePeelSound(PeelKind.segment, sampleRate: 22050, random: math.Random(3));
      expect(peel.length, (0.22 * 22050).floor());
      expect(seg.length, (0.14 * 22050).floor());
      for (final x in [peel, seg]) {
        expect(rmsOf(x, 0, x.length), greaterThan(0.1));
        expect(x.every((v) => v.abs() <= 1), isTrue);
      }
      expect(crossings(peel) / peel.length, greaterThan(crossings(seg) / seg.length * 1.5));
    });

    test('숨 고르기: 들이쉬는 4초 동안 올라가고, 내쉬는 6초 동안 내려감', () {
      expect(breathCurve(0).pitch, breathLow);
      expect(breathCurve(0).level, 0);
      expect(breathCurve(2).pitch, greaterThan(breathCurve(1).pitch));
      expect(breathCurve(3).level, greaterThan(breathCurve(1).level));
      expect(breathCurve(4).pitch, closeTo(breathHigh, 1e-9));
      expect(breathCurve(4).level, closeTo(1, 1e-9));
      expect(breathCurve(6).pitch, lessThan(breathCurve(5).pitch));
      expect(breathCurve(9).level, lessThan(breathCurve(7).level));
      expect(breathCurve(10), breathCurve(0));
    });

    test('숨 고르기 한 바퀴 10초: 처음 · 끝이 조용하고 숨 끝(4초)에 가장 큼', () {
      const sr = 8000;
      final loop = makeBreathLoop(sampleRate: sr, random: math.Random(4));
      expect(loop.length, 10 * sr);
      expect(loop.every((v) => v.abs() <= 1), isTrue);
      expect(loop.first.abs(), lessThan(0.01));
      expect(loop.last.abs(), lessThan(0.01));
      double at(double sec) => rmsOf(loop, ((sec - 0.2) * sr).floor(), ((sec + 0.2) * sr).floor());
      expect(at(4), greaterThan(at(1) * 2));
      expect(at(4), greaterThan(at(9) * 2));
    });
  });
}
