// 귤멍 로고: 멍하니 쉬는 귤(눈을 편히 감고, 볼이 발그레하고, 입은 작게 '오~').
// 웹의 web/src/app/icon.svg · components/Logo.tsx 와 같은 모양을 패키지 없이 CustomPainter 로 그립니다.
// (SVG 를 그리려면 패키지를 더해야 해서, 좌표 64×64 를 그대로 옮겨 그렸습니다. 하나를 고치면 셋을 함께 고치세요)

import 'package:flutter/material.dart';

import '../i18n/i18n.dart';
import '../theme.dart';

/// 로고 그림만 (하단 탭 · 작은 자리)
class GyulLogo extends StatelessWidget {
  const GyulLogo({super.key, this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: CustomPaint(size: Size.square(size), painter: const _GyulPainter()));
}

/// 로고 그림 + 이름. 한국어는 '귤'(감귤색) · '멍'(숲 초록) 두 색, 다른 언어는 숲 초록 한 색 (웹과 같음)
class GyulWordmark extends StatelessWidget {
  const GyulWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final name = s.t('brand.name');
    const style = TextStyle(fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.3);
    final text = s.lang == Lang.ko && name.length == 2
        ? Text.rich(TextSpan(style: style, children: [
            TextSpan(text: name[0], style: const TextStyle(color: AppColors.accent)),
            TextSpan(text: name[1], style: const TextStyle(color: AppColors.primary)),
          ]))
        : Text(name, style: style.copyWith(color: AppColors.primary, fontSize: 18));
    return Semantics(
      label: name,
      // 좁은 휴대폰 막대에서 긴 이름(영어 · 일본어)은 잘리지 않고 조금 작아지게
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const GyulLogo(size: 30),
        const SizedBox(width: 6),
        Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: ExcludeSemantics(child: text))),
      ]),
    );
  }
}

class _GyulPainter extends CustomPainter {
  const _GyulPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);
    Paint fill(int color, [double opacity = 1]) => Paint()..color = Color(color).withValues(alpha: opacity);
    Paint stroke(int color, double width) => Paint()
      ..color = Color(color)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    // 몸통 · 반짝임
    canvas.drawCircle(const Offset(32, 37), 24, fill(0xFFE49A5A));
    canvas.save();
    canvas.translate(22.5, 27);
    canvas.rotate(-32 * 3.1415926535 / 180);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 14, height: 8), fill(0xFFF6CF9F, 0.75));
    canvas.restore();

    // 꼭지 · 잎 · 잎맥
    canvas.drawLine(const Offset(32, 14), const Offset(32, 10), stroke(0xFF6B4E35, 2.6));
    final leaf = Path()
      ..moveTo(33, 11)
      ..cubicTo(37, 3.5, 47, 3, 51, 7.5)
      ..cubicTo(46.5, 12.5, 38.5, 13.5, 33, 11)
      ..close();
    canvas.drawPath(leaf, fill(0xFF34584A));
    canvas.drawPath(Path()..moveTo(35, 10.5)..cubicTo(40, 8.5, 44.5, 7.8, 48.5, 7.8), stroke(0xFF8DB39F, 1.3));

    // 편히 감은 눈 · 볼 · 작은 입
    for (final x in [20.5, 35.5]) {
      canvas.drawPath(Path()..moveTo(x, 37)..quadraticBezierTo(x + 4, 40.5, x + 8, 37), stroke(0xFF2A332F, 2.2));
    }
    for (final x in [18.5, 45.5]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(x, 43.5), width: 7.2, height: 4.6), fill(0xFFD8664A, 0.28));
    }
    canvas.drawOval(Rect.fromCenter(center: const Offset(32, 46), width: 4.2, height: 3.4), fill(0xFF2A332F));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
