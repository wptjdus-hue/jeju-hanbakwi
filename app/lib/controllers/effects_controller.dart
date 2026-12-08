import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../effects.dart';
import '../rest.dart';
import '../sound.dart';
import 'safe_notifier.dart';

/// 효과음을 트는 일. 시험에서는 소리 없는 가짜로 바꿉니다.
abstract class EffectPlayer {
  /// 짧은 소리 한 번
  Future<void> playOnce(Uint8List wav);

  /// 숨소리처럼 되풀이하는 소리를 [from] 부터
  Future<void> playLoop(Uint8List wav, Duration from);
  Future<void> stopLoop();
  void dispose();
}

/// 실제 기기에서 소리를 내는 플레이어 (제주 소리와 같은 audioplayers).
/// 귤을 빠르게 문지르면 소리가 겹치므로 한 번 소리는 3개를 돌려 씁니다. 처음 틀 때 만듭니다.
class AudioEffectPlayer implements EffectPlayer {
  final _once = <AudioPlayer>[];
  var _next = 0;
  AudioPlayer? _loop;

  @override
  Future<void> playOnce(Uint8List wav) async {
    if (_once.length < 3) _once.add(AudioPlayer()..setReleaseMode(ReleaseMode.stop));
    final player = _once[_next++ % _once.length];
    await player.stop();
    await player.play(BytesSource(wav, mimeType: 'audio/wav'));
  }

  @override
  Future<void> playLoop(Uint8List wav, Duration from) async {
    final player = _loop ??= AudioPlayer();
    await player.stop();
    await player.setReleaseMode(ReleaseMode.loop);
    await player.play(BytesSource(wav, mimeType: 'audio/wav'), position: from);
  }

  @override
  Future<void> stopLoop() async => _loop?.stop();

  @override
  void dispose() {
    for (final p in _once) {
      p.dispose();
    }
    _loop?.dispose();
  }
}

/// 귤멍 효과음 (웹 hooks/useEffectSound): 귤 까기 '사각' · 숨 고르기 소리와 켜기 · 끄기 스위치 하나.
/// 소리를 못 내는 기기여도 귤 까기 · 숨 고르기는 그대로 되도록 오류는 모두 삼킵니다.
class EffectsController extends ChangeNotifier with SafeNotifier {
  EffectsController({EffectPlayer? player, DateTime Function()? now})
      : _player = player ?? AudioEffectPlayer(),
        _now = now ?? DateTime.now;

  final EffectPlayer _player;
  final DateTime Function() _now;
  final _peel = <PeelKind, List<Uint8List>>{};
  Uint8List? _breath;
  DateTime? _breathStart; // 숨 고르기를 시작한 때 — 다시 켤 때 박자를 맞추려고
  var _turn = 0;

  bool on = true;

  /// 효과음 켜고 끄기. 숨 고르기 중에 켜면 지금 박자부터 다시 납니다
  void toggle() {
    on = !on;
    notifyListeners();
    if (!on) {
      _safe(_player.stopLoop);
    } else if (_breathStart != null) {
      _playBreath();
    }
  }

  /// 껍질 · 알맹이 소리 한 번. 같은 소리만 되풀이되지 않게 3가지를 만들어 두고 돌려 씁니다
  void peel(PeelKind kind) {
    if (!on) return;
    final list = _peel[kind] ??= [for (var i = 0; i < 3; i++) toWav(makePeelSound(kind))];
    _safe(() => _player.playOnce(list[_turn++ % list.length]));
  }

  /// 숨 고르기 소리 시작 ([elapsed] 초가 지난 박자부터)
  void startBreath([double elapsed = 0]) {
    _breathStart = _now().subtract(Duration(milliseconds: (elapsed * 1000).round()));
    if (on) _playBreath();
  }

  void stopBreath() {
    _breathStart = null;
    _safe(_player.stopLoop);
  }

  /// 지금이 숨 한 번(10초) 안에서 몇 초째인지 (시작 전이면 null)
  Duration? get breathPosition {
    final start = _breathStart;
    if (start == null) return null;
    return Duration(milliseconds: _now().difference(start).inMilliseconds % (breathCycle * 1000));
  }

  void _playBreath() {
    final from = breathPosition ?? Duration.zero;
    _breath ??= toWav(makeBreathLoop());
    _safe(() => _player.playLoop(_breath!, from));
  }

  void _safe(Future<void> Function() call) {
    try {
      call().catchError((Object _) {});
    } catch (_) {}
  }

  @override
  void dispose() {
    _safe(_player.stopLoop);
    _player.dispose();
    super.dispose();
  }
}
