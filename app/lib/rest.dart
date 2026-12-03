// 귤멍 모드의 계산 (화면 없이 테스트합니다). 웹 web/src/lib/rest.ts 와 같은 규칙입니다.
import 'dart:math' as math;
import 'dart:ui' show Offset;

/// 귤 껍질 조각 수
const peelPieces = 8;

/// 다 깐 뒤 보여 줄 한 줄 (사전의 rest.msg.1 ~ rest.msg.6)
const restMessages = ['rest.msg.1', 'rest.msg.2', 'rest.msg.3', 'rest.msg.4', 'rest.msg.5', 'rest.msg.6'];

/// n 번째로 다 깠을 때의 문장 키 (계속 돌아가며)
String pickMessage(int round) => restMessages[round % restMessages.length];

/// 아직 안 깐 조각 중 가장 앞 번호. 다 깠으면 -1 ('한 조각 까기' · '알맹이 하나 떼기' 버튼용)
int nextPiece(List<bool> peeled) => peeled.indexWhere((p) => !p);

/// 귤 까기 단계: 껍질 까기 → 알맹이 떼기(껍질과 같은 8조각) → 다 뗌(한 줄 문장)
enum PeelStage { peel, segments, done }

PeelStage peelStage(List<bool> peeled, List<bool> taken) {
  if (peeled.contains(false)) return PeelStage.peel;
  if (taken.contains(false)) return PeelStage.segments;
  return PeelStage.done;
}

/// 손가락이 닿은 곳(귤 가운데가 0,0)의 조각 번호. 귤 밖이면 null.
/// 조각 0 은 12시 방향에서 시작해 시계 방향으로 돕니다(웹의 부채꼴 순서와 같음).
int? pieceAt(Offset fromCenter, double radius) {
  if (fromCenter.distance > radius) return null;
  // 12시를 0 으로, 시계 방향으로 0 ~ 2π
  var angle = math.atan2(fromCenter.dy, fromCenter.dx) + math.pi / 2;
  if (angle < 0) angle += math.pi * 2;
  return (angle / (math.pi * 2 / peelPieces)).floor() % peelPieces;
}

/// 초 → "m:ss"
String formatTime(num seconds) {
  final s = math.max(0, seconds.ceil());
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// 숨 고르기 박자: 10초 한 번에 4초 들이쉬고 6초 내쉬기 (표지의 숨 쉬는 원과 같은 박자)
const breathCycle = 10;
const breathIn = 4;

/// 지금이 들이쉴 때인지
bool isInhale(double elapsedSeconds) => elapsedSeconds % breathCycle < breathIn;

/// 타이머에서 고를 수 있는 길이(분)
const breathMinutes = [1, 3, 5];
