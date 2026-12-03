import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../i18n/i18n.dart';
import '../../rest.dart';
import '../../theme.dart';

/// 귤 까기 (웹 TangerinePeel): 껍질 8조각을 손가락으로 문지르거나 눌러서 하나씩 벗깁니다. 다 까면 한 줄 문장.
/// 앱에서는 한 조각 벗길 때마다 살짝 진동해 손끝으로도 '까는' 느낌이 납니다.
class TangerinePeel extends StatefulWidget {
  const TangerinePeel({super.key});

  @override
  State<TangerinePeel> createState() => _TangerinePeelState();
}

class _TangerinePeelState extends State<TangerinePeel> {
  static const _size = 240.0;
  static const _radius = 96.0;

  var _peeled = List.filled(peelPieces, false);
  var _round = 0;

  int get _done => _peeled.where((p) => p).length;
  bool get _finished => _done == peelPieces;

  void _peel(int n) {
    if (_peeled[n]) return;
    setState(() => _peeled = [for (var i = 0; i < peelPieces; i++) i == n || _peeled[i]]);
    _finished ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
  }

  void _peelAt(Offset local) {
    final n = pieceAt(local - const Offset(_size / 2, _size / 2), _radius);
    if (n != null) _peel(n);
  }

  void _again() => setState(() {
        _peeled = List.filled(peelPieces, false);
        _round++;
      });

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final progress = s.t('rest.peel.progress', {'done': _done, 'total': peelPieces});
    return Column(
      children: [
        Semantics(
          label: '${s.t('rest.peel.title')} — $progress',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanDown: (d) => _peelAt(d.localPosition),
            onPanStart: (d) => _peelAt(d.localPosition),
            onPanUpdate: (d) => _peelAt(d.localPosition),
            child: SizedBox(
              width: _size,
              height: _size,
              child: Stack(
                children: [
                  const Positioned.fill(child: CustomPaint(painter: _FleshPainter(_size / 2, _radius))),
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
          Text(progress, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 8),
          // 화면 읽기 프로그램 · 문지르기 어려운 사람은 이 버튼으로 한 조각씩
          OutlinedButton(
            onPressed: () {
              final n = nextPiece(_peeled);
              if (n >= 0) _peel(n);
            },
            child: Text(s.t('rest.peel.one')),
          ),
        ],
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

/// 알맹이: 껍질 아래에 미리 그려 둡니다
class _FleshPainter extends CustomPainter {
  const _FleshPainter(this.c, this.r);
  final double c, r;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(Offset(c, c), r - 4, Paint()..color = TangerineColors.flesh);
    final line = Paint()
      ..color = TangerineColors.fleshLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (var n = 0; n < peelPieces; n++) {
      canvas.drawPath(_wedge(n, c, r - 4), line);
    }
    canvas.drawCircle(Offset(c, c), 10, Paint()..color = TangerineColors.fleshLine);
  }

  @override
  bool shouldRepaint(_FleshPainter old) => false;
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
