// 귤멍 로고: 손으로 그린 듯한 귤 한 알 (살짝 찌그러진 몸통 · 가는 꼭지 · 잎 한 장 · 고운 종이 결) + 영어 이름 'Gyulmeong'.
// 웹의 web/src/app/icon.svg · components/Logo.tsx 와 같은 모양을 패키지 없이 CustomPainter 로 그립니다.
// (SVG 를 그리려면 패키지를 더해야 해서, 좌표 64×64 를 그대로 옮겨 그렸습니다. 하나를 고치면 셋을 함께 고치세요)
// 웹의 종이 결(SVG 필터)은 Flutter 에 없어서, 같은 자리에 늘 같은 작은 밝은 점들을 찍어 비슷한 느낌을 냅니다.

import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

/// 로고에 쓰는 영어 이름 (언어를 바꿔도 로고는 그대로)
const logoWordmark = 'Gyulmeong';

/// 로고 그림만 (하단 탭 · 작은 자리)
class GyulLogo extends StatelessWidget {
  const GyulLogo({super.key, this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: CustomPaint(size: Size.square(size), painter: const _GyulPainter()));
}

/// 로고 그림 + 영어 이름(명조체) — 웹 머리글과 같음
class GyulWordmark extends StatelessWidget {
  const GyulWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontFamily: AppText.serif,
      fontFamilyFallback: AppText.serifFallback,
      fontWeight: FontWeight.w600,
      fontSize: 21,
      letterSpacing: -0.3,
      color: AppColors.primary,
    );
    return Semantics(
      label: logoWordmark,
      // 좁은 휴대폰 막대에서는 잘리지 않고 조금 작아지게
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const GyulLogo(size: 30),
        const SizedBox(width: 6),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: ExcludeSemantics(child: Text(logoWordmark, style: style)),
          ),
        ),
      ]),
    );
  }
}

class _GyulPainter extends CustomPainter {
  const _GyulPainter();

  // 종이 결: 늘 같은 자리에 찍히도록 고정된 씨앗으로 만든 작은 점들 (몸통 좌표 기준)
  static final List<Offset> _specks = () {
    final r = Random(7);
    return [for (var i = 0; i < 140; i++) Offset(12 + r.nextDouble() * 39, 21 + r.nextDouble() * 39)];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);
    Paint stroke(int color, double width, [double opacity = 1]) => Paint()
      ..color = Color(color).withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    // 몸통: 살짝 찌그러진 귤
    final body = Path()
      ..moveTo(31, 22)
      ..cubicTo(41.5, 21.2, 50.6, 28.2, 50.4, 39.6)
      ..cubicTo(50.2, 50.8, 42.2, 59.2, 31.8, 59.4)
      ..cubicTo(20.6, 59.6, 12, 51.6, 12.2, 40.2)
      ..cubicTo(12.4, 28.6, 20.2, 22.6, 31, 22)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFF4A126));
    // 종이 결 (작게 그릴 때는 점이 뭉개지므로 생략)
    if (size.width >= 40) {
      canvas.save();
      canvas.clipPath(body);
      final dot = Paint()..color = const Color(0xFFFFE6B3).withValues(alpha: 0.35);
      for (final p in _specks) {
        canvas.drawCircle(p, 0.35, dot);
      }
      canvas.restore();
    }

    // 가는 꼭지 · 잎 · 잎맥
    canvas.drawPath(Path()..moveTo(31.2, 23)..cubicTo(31, 18.4, 29.9, 15.4, 27.4, 12.6), stroke(0xFF4A6B57, 1.7));
    final leaf = Path()
      ..moveTo(28.6, 13.8)
      ..cubicTo(32.6, 8.6, 39.6, 6.6, 46.4, 7.6)
      ..cubicTo(44, 13.6, 36.6, 17.2, 28.6, 13.8)
      ..close();
    canvas.drawPath(leaf, Paint()..color = const Color(0xFF5E8B70));
    canvas.drawPath(Path()..moveTo(30.4, 13.4)..cubicTo(35, 11.4, 40, 9.6, 44.8, 8.4), stroke(0xFF4A6B57, 0.7, 0.55));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
