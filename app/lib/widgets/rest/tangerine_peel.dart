import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/effects_controller.dart';
import '../../effects.dart';
import '../../i18n/i18n.dart';
import '../../rest.dart';
import '../../theme.dart';
import 'effect_toggle.dart';

/// 귤 까기 (웹 TangerinePeel): 껍질 8조각을 손가락으로 문지르거나 눌러서 하나씩 벗기고,
/// 다 까면 알맹이 8조각을 하나씩 떼어 냅니다. 알맹이까지 다 떼면 한 줄 문장.
/// 앱에서는 한 조각 벗길 때마다 살짝 진동해 손끝으로도 '까는' 느낌이 납니다.
/// [effects] 가 있으면 껍질은 '사각', 알맹이는 '쪽' 소리도 납니다 (없으면 소리 없이).
class TangerinePeel extends StatefulWidget {
  const TangerinePeel({super.key, this.effects});
  final EffectsController? effects;

  @override
  State<TangerinePeel> createState() => _TangerinePeelState();
}

class _TangerinePeelState extends State<TangerinePeel> {
  static const _size = 240.0;
  static const _radius = 96.0;

  var _peeled = List.filled(peelPieces, false);
  var _taken = List.filled(peelPieces, false); // 떼어 낸 알맹이
  var _round = 0;
  PeelStage? _downStage; // 손가락을 댄 때의 단계: 껍질을 다 깐 손길이 그대로 알맹이까지 떼지 않게

  PeelStage get _stage => peelStage(_peeled, _taken);
  bool get _finished => _stage == PeelStage.done;

  /// 지금 단계에 맞게 n 번째 껍질을 벗기거나 알맹이를 뗍니다.
  void _touch(int n) {
    final stage = _stage;
    if (stage == PeelStage.done) return;
    final segments = stage == PeelStage.segments;
    final list = segments ? _taken : _peeled;
    if (list[n]) return;
    final next = [for (var i = 0; i < peelPieces; i++) i == n || list[i]];
    setState(() => segments ? _taken = next : _peeled = next);
    widget.effects?.peel(segments ? PeelKind.segment : PeelKind.peel);
    // 껍질을 다 깐 순간 · 알맹이를 다 뗀 순간은 조금 더 크게 진동
    if (_stage != stage) {
      HapticFeedback.mediumImpact();
    } else {
      segments ? HapticFeedback.selectionClick() : HapticFeedback.lightImpact();
    }
  }

  void _touchAt(Offset local) {
    if (_stage != _downStage) return; // 다음 단계는 손을 뗐다가 다시 대면 시작
    final n = pieceAt(local - const Offset(_size / 2, _size / 2), _radius);
    if (n != null) _touch(n);
  }

  void _again() => setState(() {
        _peeled = List.filled(peelPieces, false);
        _taken = List.filled(peelPieces, false);
        _round++;
      });

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final segments = _stage == PeelStage.segments;
    final done = (segments ? _taken : _peeled).where((p) => p).length;
    final progress = s.t(segments ? 'rest.seg.progress' : 'rest.peel.progress', {'done': done, 'total': peelPieces});
    return Column(
      children: [
        Semantics(
          label: '${s.t('rest.peel.title')} — $progress',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanDown: (d) {
              _downStage = _stage;
              _touchAt(d.localPosition);
            },
            onPanStart: (d) => _touchAt(d.localPosition),
            onPanUpdate: (d) => _touchAt(d.localPosition),
            child: SizedBox(
              width: _size,
              height: _size,
              child: Stack(
                children: [
                  // 알맹이 8조각: 껍질을 다 까면 살짝 벌어지고, 떼면 바깥으로 빠지며 사라집니다
                  for (var n = 0; n < peelPieces; n++)
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: _taken[n] ? 1 : 0),
                        duration: Duration(milliseconds: reduced ? 200 : 600),
                        curve: Curves.easeOut,
                        builder: (context, t, _) => CustomPaint(
                          painter: _SegmentPainter(n, t, _size / 2, _radius, open: _stage != PeelStage.peel, move: !reduced),
                        ),
                      ),
                    ),
                  for (var n = 0; n < peelPieces; n++)
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: _peeled[n] ? 1 : 0),
                        duration: Duration(milliseconds: reduced ? 200 : 700),
                        curve: Curves.ease,
                        builder: (context, t, _) =>
                            CustomPaint(painter: _PeelPainter(n, t, _size / 2, _radius, move: !reduced)),
                      ),
                    ),
                  if (!_finished) const Positioned.fill(child: CustomPaint(painter: _LeafPainter(_size / 2, _radius))),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_finished) ...[
          TweenAnimationBuilder<double>(
            key: ValueKey(_round),
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: reduced ? 0 : 800),
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child),
            ),
            child: Text(
              s.t(pickMessage(_round)),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: _again, icon: const Icon(Icons.replay, size: 18), label: Text(s.t('rest.peel.again'))),
        ] else ...[
          // 폭을 260 으로 묶어 두 줄로: 한 줄로 길게 펴지면 휴대폰에서 오른쪽 아래 '쉼 도우미' 버튼에 끝 글자가 가립니다
          if (segments)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: Text(s.t('rest.seg.hint'),
                  textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.accent)),
            ),
          Text(progress, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 8),
          // 화면 읽기 프로그램 · 문지르기 어려운 사람은 이 버튼으로 한 조각씩
          OutlinedButton(
            onPressed: () {
              final n = nextPiece(segments ? _taken : _peeled);
              if (n >= 0) _touch(n);
            },
            child: Text(s.t(segments ? 'rest.seg.one' : 'rest.peel.one')),
          ),
        ],
        if (widget.effects != null) EffectToggle(controller: widget.effects!),
      ],
    );
  }
}

/// n 번째 조각(부채꼴). 12시에서 시작해 시계 방향 (rest.dart 의 pieceAt 과 같은 순서)
Path _wedge(int n, double c, double r) {
  const step = math.pi * 2 / peelPieces;
  final a0 = n * step - math.pi / 2;
  return Path()
    ..moveTo(c, c)
    ..arcTo(Rect.fromCircle(center: Offset(c, c), radius: r), a0, step, false)
    ..close();
}

/// 알맹이 한 조각 (껍질 아래에 미리 그려 둠). [open] 이면 조각 사이가 살짝 벌어져 뗄 수 있어 보이고,
/// t 가 0 → 1 이 되면 바깥으로 80px 빠지며 작아지고 사라집니다.
class _SegmentPainter extends CustomPainter {
  const _SegmentPainter(this.n, this.t, this.c, this.r, {required this.open, required this.move});
  final int n;
  final double t, c, r;
  final bool open, move;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    const step = math.pi * 2 / peelPieces;
    final mid = n * step - math.pi / 2 + step / 2;
    final out = (open ? 5 : 0) + (move ? 80 * t : 0);
    canvas.save();
    canvas.translate(math.cos(mid) * out, math.sin(mid) * out);
    if (move && t > 0) {
      // 조각 한가운데를 중심으로 작아짐
      final center = Offset(c + r / 2 * math.cos(mid), c + r / 2 * math.sin(mid));
      canvas.translate(center.dx, center.dy);
      canvas.scale(1 - 0.4 * t);
      canvas.translate(-center.dx, -center.dy);
    }
    final path = _wedge(n, c, r - 4);
    final alpha = 1 - t;
    canvas.drawPath(path, Paint()..color = TangerineColors.flesh.withValues(alpha: alpha));
    canvas.drawPath(
      path,
      Paint()
        ..color = TangerineColors.fleshLine.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SegmentPainter old) => old.t != t || old.open != open || old.move != move;
}

/// 껍질 한 조각. t 가 0 → 1 이 되면 바깥으로 날아가며(60px · 25도) 사라집니다.
class _PeelPainter extends CustomPainter {
  const _PeelPainter(this.n, this.t, this.c, this.r, {required this.move});
  final int n;
  final double t, c, r;
  final bool move;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    const step = math.pi * 2 / peelPieces;
    final mid = n * step - math.pi / 2 + step / 2;
    final center = Offset(c + r / 2 * math.cos(mid), c + r / 2 * math.sin(mid)); // 조각 한가운데쯤
    canvas.save();
    if (move) {
      canvas.translate(math.cos(mid) * 60 * t, math.sin(mid) * 60 * t);
      canvas.translate(center.dx, center.dy);
      canvas.rotate((n.isOdd ? 25 : -25) * math.pi / 180 * t);
      canvas.translate(-center.dx, -center.dy);
    }
    final path = _wedge(n, c, r);
    final alpha = 1 - t;
    canvas.drawPath(path, Paint()..color = (n.isOdd ? TangerineColors.peelAlt : TangerineColors.peel).withValues(alpha: alpha));
    canvas.drawPath(
      path,
      Paint()
        ..color = TangerineColors.peelLine.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PeelPainter old) => old.t != t || old.move != move;
}

/// 꼭지와 잎 (다 까기 전까지)
class _LeafPainter extends CustomPainter {
  const _LeafPainter(this.c, this.r);
  final double c, r;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(Offset(c, c - r + 6), 5, Paint()..color = TangerineColors.stem);
    canvas.save();
    canvas.translate(c + 16, c - r - 2);
    canvas.rotate(-20 * math.pi / 180);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 32, height: 14), Paint()..color = TangerineColors.leaf);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LeafPainter old) => false;
}
