import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../effects.dart';
import '../sound.dart';
import 'safe_notifier.dart';

/// 효과음을 트는 일. 시험에서는 소리 없는 가짜로 바꿉니다.
abstract class EffectPlayer {
  /// 짧은 소리 한 번
  Future<void> playOnce(Uint8List wav);
  void dispose();
}

/// 실제 기기에서 소리를 내는 플레이어 (제주 소리와 같은 audioplayers).
/// 귤을 빠르게 문지르면 소리가 겹치므로 한 번 소리는 3개를 돌려 씁니다. 처음 틀 때 만듭니다.
class AudioEffectPlayer implements EffectPlayer {
  final _once = <AudioPlayer>[];
  var _next = 0;

  @override
  Future<void> playOnce(Uint8List wav) async {
    if (_once.length < 3) _once.add(AudioPlayer()..setReleaseMode(ReleaseMode.stop));
    final player = _once[_next++ % _once.length];
    await player.stop();
    await player.play(BytesSource(wav, mimeType: 'audio/wav'));
  }

  @override
  void dispose() {
    for (final p in _once) {
      p.dispose();
    }
  }
}

/// 귤 까기 효과음 (웹 hooks/useEffectSound): '사각' · '쪽' 소리와 켜기 · 끄기 스위치.
/// 숨 고르기 소리도 있었지만 사용자가 빼 달라고 해서(2026-12-08) 지웠습니다.
/// 소리를 못 내는 기기여도 귤 까기는 그대로 되도록 오류는 모두 삼킵니다.
class EffectsController extends ChangeNotifier with SafeNotifier {
  EffectsController({EffectPlayer? player}) : _player = player ?? AudioEffectPlayer();

  final EffectPlayer _player;
  final _peel = <PeelKind, List<Uint8List>>{};
  var _turn = 0;

  bool on = true;

  /// 효과음 켜고 끄기
  void toggle() {
    on = !on;
    notifyListeners();
  }

  /// 껍질 · 알맹이 소리 한 번. 같은 소리만 되풀이되지 않게 3가지를 만들어 두고 돌려 씁니다
  void peel(PeelKind kind) {
    if (!on) return;
    final list = _peel[kind] ??= [for (var i = 0; i < 3; i++) toWav(makePeelSound(kind))];
    _safe(() => _player.playOnce(list[_turn++ % list.length]));
  }

  void _safe(Future<void> Function() call) {
    try {
      call().catchError((Object _) {});
    } catch (_) {}
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
