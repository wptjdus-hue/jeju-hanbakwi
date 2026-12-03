import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../sound.dart';
import 'safe_notifier.dart';

/// 소리를 되풀이해 트는 일. 시험에서는 소리 없는 가짜로 바꿉니다.
abstract class LoopPlayer {
  Future<void> playLoop(Uint8List wav, double volume);
  Future<void> setVolume(double volume);
  Future<void> stop();
  void dispose();
}

/// 실제 기기에서 소리를 내는 플레이어 (audioplayers)
/// 처음 틀 때 만듭니다 → 소리를 한 번도 안 튼 사람(과 시험)에게는 오디오 장치를 열지 않습니다.
class AudioLoopPlayer implements LoopPlayer {
  AudioPlayer? _created;
  AudioPlayer get _player => _created ??= AudioPlayer();

  @override
  Future<void> playLoop(Uint8List wav, double volume) async {
    await _player.stop();
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.play(BytesSource(wav, mimeType: 'audio/wav'), volume: volume);
  }

  @override
  Future<void> setVolume(double volume) async => _created?.setVolume(volume);

  @override
  Future<void> stop() async => _created?.stop();

  @override
  void dispose() => _created?.dispose();
}

/// 제주 소리: 무엇을 틀고 있는지 · 소리 크기. 만든 소리는 기억해 두어 다시 누를 때 바로 틉니다.
class SoundController extends ChangeNotifier with SafeNotifier {
  SoundController({LoopPlayer? player}) : _player = player ?? AudioLoopPlayer();

  final LoopPlayer _player;
  final _made = <SoundKind, Uint8List>{};

  SoundKind? playing;
  double volume = 1.0; // 앱 안의 소리 크기는 가장 크게 시작 (실제로 들리는 크기는 휴대폰의 미디어 볼륨이 정합니다)
  bool failed = false; // 이 기기에서 소리를 내지 못함

  /// [kind] 를 틉니다. 이미 그 소리면 끕니다. null 이면 끕니다.
  Future<void> choose(SoundKind? kind) async {
    if (kind == null || kind == playing) return off();
    playing = kind;
    failed = false;
    notifyListeners();
    try {
      // 소리 만들기는 잠깐(0.1~0.3초) 걸리므로 처음 한 번만
      final wav = _made[kind] ??= toWav(makeLoop(kind));
      await _player.playLoop(wav, volume);
    } catch (_) {
      if (playing == kind) playing = null;
      failed = true;
    }
    notifyListeners();
  }

  Future<void> off() async {
    playing = null;
    notifyListeners();
    try {
      await _player.stop();
    } catch (_) {}
  }

  void setVolume(double value) {
    volume = value;
    notifyListeners();
    _player.setVolume(value).catchError((Object _) {});
  }

  @override
  void dispose() {
    _player.stop().catchError((Object _) {});
    _player.dispose();
    super.dispose();
  }
}
