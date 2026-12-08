// 마음 돌봄 · 귤멍 모드 화면 시험: 가짜 서버로 앱을 띄워 웹과 같은 흐름이 되는지 봅니다.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/controllers/effects_controller.dart';
import 'package:jeju_hanbakwi/controllers/sound_controller.dart';
import 'package:jeju_hanbakwi/controllers/wellness_map_controller.dart';
import 'package:jeju_hanbakwi/effects.dart';
import 'package:jeju_hanbakwi/widgets/rest/tangerine_peel.dart';
import 'package:jeju_hanbakwi/map_points.dart';
import 'package:jeju_hanbakwi/sound.dart';

import 'support.dart';

/// 소리를 내지 않고 무엇을 부탁받았는지만 적어 두는 플레이어
class FakeLoopPlayer implements LoopPlayer {
  final calls = <String>[];
  Uint8List? lastWav;
  bool broken = false;

  @override
  Future<void> playLoop(Uint8List wav, double volume) async {
    if (broken) throw Exception('소리 장치 없음');
    lastWav = wav;
    calls.add('play $volume');
  }

  @override
  Future<void> setVolume(double volume) async => calls.add('volume $volume');

  @override
  Future<void> stop() async => calls.add('stop');

  @override
  void dispose() => calls.add('dispose');
}

/// 효과음도 소리 없이 무엇을 부탁받았는지만 적음
class FakeEffectPlayer implements EffectPlayer {
  final calls = <String>[];
  bool broken = false;

  @override
  Future<void> playOnce(Uint8List wav) async {
    if (broken) throw Exception('소리 장치 없음');
    calls.add('once ${wav.length}');
  }

  @override
  Future<void> playLoop(Uint8List wav, Duration from) async {
    if (broken) throw Exception('소리 장치 없음');
    calls.add('loop ${from.inSeconds}');
  }

  @override
  Future<void> stopLoop() async => calls.add('stop');

  @override
  void dispose() => calls.add('dispose');
}

/// 귤 까기의 귤 그림 (문지르는 곳)
Finder fruitOf(WidgetTester tester) =>
    find.descendant(of: find.byType(TangerinePeel), matching: find.byType(GestureDetector)).first;

void main() {
  late FakeServer server;
  setUp(() => server = FakeServer());

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
    await settle(tester);
  }

  Future<void> openCare(WidgetTester tester) async {
    await tester.tap(find.byTooltip('마음이 힘들 때'));
    await settle(tester);
  }

  group('마음 돌봄', () {
    testWidgets('위쪽 막대의 버튼으로 열면 긴급 전화와 제주 상담센터가 보인다', (tester) async {
      await pumpApp(tester, server);
      await openCare(tester);
      expect(find.text('지금 바로 이야기하고 싶다면'), findsOneWidget);
      for (final n in ['119', '109', '1577-0199', '1388']) {
        expect(find.text(n), findsOneWidget);
      }
      await tester.scrollUntilVisible(find.text('064-717-3000'), 300, scrollable: find.byType(Scrollable).last);
      expect(find.text('제주특별자치도 광역정신건강복지센터'), findsOneWidget);
      // 주소를 확인하지 못한 센터는 전화로 확인하라는 안내
      expect(find.text('주소는 전화로 확인해 주세요'), findsOneWidget);
    });

    testWidgets('종류 칩으로 거르기', (tester) async {
      await pumpApp(tester, server);
      await openCare(tester);
      final chip = find.widgetWithText(ChoiceChip, '청소년');
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await settle(tester);
      expect(find.text('제주특별자치도 광역정신건강복지센터'), findsNothing);
      expect(find.text('제주특별자치도 청소년상담복지센터'), findsOneWidget);
    });

    testWidgets('서버가 꺼져 있어도 긴급 전화는 보이고, 센터 자리에는 오류 안내', (tester) async {
      server.down = true;
      await pumpApp(tester, server);
      await openCare(tester);
      expect(find.text('119'), findsOneWidget);
      expect(find.text('1577-0199'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('다시 시도').last, 300, scrollable: find.byType(Scrollable).last);
      expect(find.textContaining('서버에 연결하지 못했어요'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('쉼 찾기 결과의 상담 안내에서 상담센터 화면으로', (tester) async {
      server.overrides['/wellness/needs'] = (200, needsJson(care: true));
      await pumpApp(tester, server);
      await tapTab(tester, '쉼 찾기');
      final submit = find.text('나에게 필요한 쉼 찾기');
      await tester.ensureVisible(submit);
      await settle(tester);
      await tester.tap(submit);
      await settle(tester);
      final link = find.text('제주의 공공 상담센터 보기 →');
      await tester.ensureVisible(link);
      await settle(tester);
      await tester.tap(link);
      await settle(tester);
      expect(find.text('지금 바로 이야기하고 싶다면'), findsOneWidget);
    });

    test('지도: 상담센터는 받아 오지만 처음에는 꺼 둔다 (좌표 있는 곳만 핀)', () async {
      final map = WellnessMapController(server.api);
      await map.load();
      expect(map.care.length, 2);
      expect(map.shown.contains(MapKind.care), isFalse);
      expect(map.allPoints((k, id, t) => t).where((p) => p.kind == MapKind.care).length, 1);
      map.toggle(MapKind.care);
      expect(map.shown.contains(MapKind.care), isTrue);
    });
  });

  group('귤멍 모드', () {
    testWidgets('하단 탭 귤멍: 껍질 8조각 → 알맹이 8조각을 떼면 한 줄 문장과 하나 더 까기', (tester) async {
      await pumpApp(tester, server);
      await tapTab(tester, '귤멍');
      expect(find.text('0 / 8 조각'), findsOneWidget);
      final one = find.text('한 조각 까기');
      await tester.ensureVisible(one);
      for (var i = 0; i < 8; i++) {
        await tester.tap(one);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await settle(tester);
      // 껍질을 다 까면 알맹이 떼기
      expect(find.text('껍질을 다 깠어요. 이제 알맹이를 하나씩 떼어 보세요.'), findsOneWidget);
      // 안내 문구가 오른쪽 아래 떠 있는 버튼까지 길게 펴지지 않음
      expect(tester.getSize(find.text('껍질을 다 깠어요. 이제 알맹이를 하나씩 떼어 보세요.')).width, lessThanOrEqualTo(260));
      expect(find.text('알맹이 0 / 8'), findsOneWidget);
      final seg = find.text('알맹이 하나 떼기');
      for (var i = 0; i < 8; i++) {
        await tester.tap(seg);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await settle(tester);
      expect(find.text('오늘은 여기까지 잘 왔어요.'), findsOneWidget);
      await tester.tap(find.text('하나 더 까기'));
      await settle(tester);
      expect(find.text('0 / 8 조각'), findsOneWidget);
    });

    testWidgets('귤을 손가락으로 문지르면 조각이 벗겨진다', (tester) async {
      await pumpApp(tester, server);
      await tapTab(tester, '귤멍');
      // 귤 그림(손가락을 대는 곳)의 가운데. 카드 전체 가운데는 아래 효과음 버튼 때문에 귤과 어긋남
      final center = tester.getCenter(fruitOf(tester));
      // 가운데에서 오른쪽 위로 반 바퀴 문지르기
      final gesture = await tester.startGesture(center + const Offset(10, -70));
      for (final o in [const Offset(60, -40), const Offset(70, 10), const Offset(40, 60)]) {
        await gesture.moveTo(center + o);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await settle(tester);
      expect(find.text('0 / 8 조각'), findsNothing);
      expect(find.text('4 / 8 조각'), findsOneWidget);
    });

    testWidgets('껍질을 다 깐 손길은 알맹이를 떼지 않고, 다시 눌러야 알맹이가 떨어진다', (tester) async {
      await pumpApp(tester, server);
      await tapTab(tester, '귤멍');
      final one = find.text('한 조각 까기');
      await tester.ensureVisible(one);
      for (var i = 0; i < 7; i++) {
        await tester.tap(one);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.ensureVisible(fruitOf(tester));
      await settle(tester);
      final center = tester.getCenter(fruitOf(tester));
      // 남은 마지막 껍질(11시 쪽)에서 시작해 귤 위를 문지름
      final gesture = await tester.startGesture(center + const Offset(-30, -70));
      for (final o in [const Offset(-70, -30), const Offset(-70, 30), const Offset(0, 70)]) {
        await gesture.moveTo(center + o);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await settle(tester);
      expect(find.text('알맹이 0 / 8'), findsOneWidget);
      // 새로 누르면 그 알맹이를 뗌
      await tester.tapAt(center + const Offset(0, 70));
      await settle(tester);
      expect(find.text('알맹이 1 / 8'), findsOneWidget);
    });

    testWidgets('숨 고르기 1분: 시작하면 들이쉬고 → 1분 뒤 끝났다는 말', (tester) async {
      await pumpApp(tester, server);
      await tapTab(tester, '귤멍');
      final one = find.widgetWithText(ChoiceChip, '1분');
      await tester.ensureVisible(one);
      await settle(tester);
      await tester.tap(one);
      await tester.pump();
      expect(find.text('1:00'), findsOneWidget);
      await tester.tap(find.text('시작'));
      await tester.pump(); // 시계가 이 화면부터 0초
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('들이쉬고'), findsWidgets);
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('내쉬고'), findsWidgets);
      expect(find.text('남은 시간 0:55'), findsOneWidget);
      await tester.pump(const Duration(seconds: 55));
      await tester.pump();
      expect(find.text('1분 동안 쉬었어요. 잘했어요.'), findsOneWidget);
      expect(find.text('시작'), findsOneWidget);
    });
  });

  group('제주 소리 (소리 없는 가짜 플레이어)', () {
    test('고르면 만든 WAV 를 되풀이해 틀고, 같은 것을 다시 누르면 끈다', () async {
      final player = FakeLoopPlayer();
      final sound = SoundController(player: player);
      await sound.choose(SoundKind.rain);
      expect(sound.playing, SoundKind.rain);
      expect(String.fromCharCodes(player.lastWav!.sublist(0, 4)), 'RIFF');
      expect(player.calls, ['play 1.0']);
      sound.setVolume(0.7);
      await sound.choose(SoundKind.rain);
      expect(sound.playing, isNull);
      expect(player.calls, ['play 1.0', 'volume 0.7', 'stop']);
      sound.dispose();
      expect(player.calls.last, 'dispose');
    });

    test('소리를 못 내는 기기면 앱이 멈추지 않고 안내', () async {
      final sound = SoundController(player: FakeLoopPlayer()..broken = true);
      await sound.choose(SoundKind.wave);
      expect(sound.playing, isNull);
      expect(sound.failed, isTrue);
    });
  });

  group('귤멍 효과음 (소리 없는 가짜 플레이어)', () {
    test('귤 까기 소리: 껍질 · 알맹이마다 한 번, 끄면 나지 않음', () {
      final player = FakeEffectPlayer();
      final fx = EffectsController(player: player);
      fx.peel(PeelKind.peel);
      fx.peel(PeelKind.segment);
      expect(player.calls.length, 2);
      expect(player.calls.every((c) => c.startsWith('once ')), isTrue);
      fx.toggle();
      expect(fx.on, isFalse);
      fx.peel(PeelKind.peel);
      expect(player.calls.length, 3); // 끌 때 숨소리 멈춤(stop)만 더해짐
      expect(player.calls.last, 'stop');
      fx.dispose();
      expect(player.calls.last, 'dispose');
    });

    test('숨 고르기 소리: 시작 · 그만하기, 도중에 끄고 켜면 지금 박자부터', () {
      var now = DateTime(2026, 12, 8, 10);
      final player = FakeEffectPlayer();
      final fx = EffectsController(player: player, now: () => now);
      fx.startBreath();
      expect(player.calls, ['loop 0']);
      now = now.add(const Duration(seconds: 13));
      expect(fx.breathPosition, const Duration(seconds: 3)); // 10초 한 바퀴 안에서 3초째
      fx.toggle(); // 끄기
      fx.toggle(); // 다시 켜기
      expect(player.calls, ['loop 0', 'stop', 'loop 3']);
      fx.stopBreath();
      expect(fx.breathPosition, isNull);
      fx.toggle();
      fx.toggle(); // 숨 고르기 중이 아니면 켜도 숨소리는 안 남
      expect(player.calls.where((c) => c.startsWith('loop')).length, 2);
    });

    test('소리를 못 내는 기기여도 멈추지 않음', () {
      final fx = EffectsController(player: FakeEffectPlayer()..broken = true);
      fx.peel(PeelKind.peel);
      fx.startBreath();
      fx.stopBreath();
      expect(fx.on, isTrue);
    });

    testWidgets('귤 까기 · 숨 고르기마다 효과음 스위치가 있고, 하나를 끄면 둘 다 꺼짐', (tester) async {
      await pumpApp(tester, server);
      await tapTab(tester, '귤멍');
      expect(find.text('효과음 켜짐'), findsNWidgets(2));
      // 아래 탭 막대에 가리지 않게 화면 가운데로
      Scrollable.ensureVisible(tester.element(find.text('효과음 켜짐').first), alignment: 0.5);
      await settle(tester);
      await tester.tap(find.text('효과음 켜짐').first);
      await tester.pump();
      expect(find.text('효과음 꺼짐'), findsNWidgets(2));
      expect(find.text('효과음 켜짐'), findsNothing);
    });
  });
}
