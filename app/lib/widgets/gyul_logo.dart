// 귤멍 로고: 붓으로 한 번에 그은 귤 테두리(꼭지에서 가늘게 시작해 굵어졌다 가늘게 끝남) + 붓끝 꼭지 + 초록 잎 + 영어 이름 'Gyulmeong'.
// 붓 자국 모양(점 목록)은 웹 icon.svg 와 같은 좌표입니다. 웹의 마른 붓 결(SVG 필터)은 Flutter 에 없어 모양만 같습니다.
// 웹의 web/src/app/icon.svg · components/Logo.tsx 와 같은 모양을 패키지 없이 CustomPainter 로 그립니다.
// (SVG 를 그리려면 패키지를 더해야 해서, 좌표 64×64 를 그대로 옮겨 그렸습니다. 하나를 고치면 셋을 함께 고치세요)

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
      fontSize: 16,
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

  // 붓 자국 테두리 · 꼭지 (64×64 좌표, 웹 icon.svg 와 같음)
  static const _ring = [Offset(33.56, 22.26), Offset(35.11, 22.45), Offset(36.59, 22.94), Offset(38.03, 23.52), Offset(39.44, 24.16), Offset(40.84, 24.85), Offset(42.22, 25.6), Offset(43.57, 26.46), Offset(44.83, 27.45), Offset(45.97, 28.59), Offset(46.98, 29.86), Offset(47.84, 31.23), Offset(48.59, 32.67), Offset(49.26, 34.15), Offset(49.89, 35.67), Offset(50.49, 37.24), Offset(51.03, 38.87), Offset(51.46, 40.56), Offset(51.7, 42.31), Offset(51.68, 44.08), Offset(51.37, 45.83), Offset(50.77, 47.5), Offset(49.92, 49.06), Offset(48.89, 50.48), Offset(47.75, 51.8), Offset(46.56, 53.02), Offset(45.34, 54.19), Offset(44.11, 55.32), Offset(42.83, 56.39), Offset(41.49, 57.39), Offset(40.06, 58.28), Offset(38.55, 59.03), Offset(36.97, 59.62), Offset(35.34, 60.06), Offset(33.68, 60.39), Offset(32.0, 60.62), Offset(30.29, 60.77), Offset(28.56, 60.83), Offset(26.81, 60.77), Offset(25.07, 60.53), Offset(23.35, 60.08), Offset(21.72, 59.4), Offset(20.19, 58.5), Offset(18.79, 57.41), Offset(17.51, 56.21), Offset(16.32, 54.92), Offset(15.21, 53.59), Offset(14.15, 52.23), Offset(13.16, 50.8), Offset(12.27, 49.3), Offset(11.54, 47.71), Offset(11.03, 46.04), Offset(10.78, 44.31), Offset(10.78, 42.57), Offset(11.0, 40.85), Offset(11.38, 39.19), Offset(11.83, 37.58), Offset(12.31, 36.01), Offset(12.79, 34.46), Offset(13.28, 32.92), Offset(13.83, 31.37), Offset(14.5, 29.85), Offset(15.32, 28.4), Offset(16.32, 27.05), Offset(17.5, 25.85), Offset(18.81, 24.8), Offset(20.22, 23.9), Offset(21.7, 23.14), Offset(23.23, 22.49), Offset(24.8, 21.97), Offset(26.41, 21.6), Offset(28.04, 21.45), Offset(29.69, 21.74), Offset(29.74, 22.54), Offset(28.31, 23.21), Offset(26.95, 23.83), Offset(25.66, 24.53), Offset(24.43, 25.27), Offset(23.26, 26.04), Offset(22.11, 26.81), Offset(21.01, 27.63), Offset(19.97, 28.53), Offset(19.04, 29.54), Offset(18.25, 30.66), Offset(17.65, 31.88), Offset(17.22, 33.17), Offset(16.94, 34.48), Offset(16.76, 35.78), Offset(16.62, 37.05), Offset(16.49, 38.29), Offset(16.35, 39.52), Offset(16.24, 40.76), Offset(16.18, 42.01), Offset(16.23, 43.28), Offset(16.41, 44.55), Offset(16.73, 45.79), Offset(17.17, 47.0), Offset(17.71, 48.17), Offset(18.33, 49.31), Offset(19.02, 50.43), Offset(19.79, 51.52), Offset(20.66, 52.53), Offset(21.66, 53.44), Offset(22.78, 54.18), Offset(24.02, 54.71), Offset(25.33, 55.01), Offset(26.67, 55.11), Offset(27.99, 55.07), Offset(29.27, 54.95), Offset(30.5, 54.83), Offset(31.7, 54.74), Offset(32.91, 54.7), Offset(34.14, 54.66), Offset(35.39, 54.57), Offset(36.65, 54.36), Offset(37.87, 53.98), Offset(39.03, 53.43), Offset(40.1, 52.72), Offset(41.08, 51.9), Offset(42.0, 51.0), Offset(42.88, 50.06), Offset(43.74, 49.09), Offset(44.57, 48.07), Offset(45.36, 46.99), Offset(46.04, 45.83), Offset(46.58, 44.58), Offset(46.94, 43.26), Offset(47.1, 41.91), Offset(47.09, 40.55), Offset(46.94, 39.2), Offset(46.69, 37.87), Offset(46.39, 36.57), Offset(46.02, 35.28), Offset(45.58, 34.01), Offset(45.04, 32.77), Offset(44.36, 31.6), Offset(43.55, 30.52), Offset(42.61, 29.55), Offset(41.58, 28.69), Offset(40.49, 27.9), Offset(39.4, 27.15), Offset(38.29, 26.39), Offset(37.18, 25.59), Offset(36.01, 24.77), Offset(34.77, 23.95), Offset(33.45, 23.05)];
  static const _stem = [Offset(32.4, 23.1), Offset(31.88, 19.3), Offset(30.47, 15.96), Offset(27.85, 12.83), Offset(27.35, 13.17), Offset(29.13, 16.64), Offset(29.92, 19.7), Offset(30.0, 23.3)];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);
    Paint stroke(int color, double width, [double opacity = 1]) => Paint()
      ..color = Color(color).withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    // 붓으로 그은 귤 테두리
    canvas.drawPath(Path()..addPolygon(_ring, true), Paint()..color = const Color(0xFFF4A126));

    // 가는 꼭지 · 잎 · 잎맥
    canvas.drawPath(Path()..addPolygon(_stem, true), Paint()..color = const Color(0xFF4A6B57));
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
