// 움직임 — 모두 '천천히, 부드럽게'. 숨 쉬는 원(10초)처럼 서두르지 않는 느낌을 웹(globals.css)과 맞춥니다.
//   Reveal       내릴 때 떠오르기 (홈의 지도 · 관광지 묶음)
//   LiftOnHover  마우스를 올리면 카드가 4px 들리고 사진이 5% 커짐 (웹 · 데스크톱. 휴대폰은 마우스가 없어 그대로)
//   GaugeBar     쉼 찾기 막대가 0 에서 제 값까지 차오름
//   BreatheHalo  표지의 '쉼 찾기' 버튼 둘레에 10초 박자로 빛이 번짐
//   PageEnter    탭을 바꿀 때 0.45초 동안 살며시 나타남 (새로 여는 화면은 Flutter 기본 전환이 이미 부드럽게 나타남)
// 기기의 '움직임 줄이기'(MediaQuery.disableAnimations)를 켜면 모두 멈추고 내용은 처음부터 다 보입니다.

import 'package:flutter/material.dart';

import '../motion.dart';

bool _reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// 화면 아래에 있던 덩어리가 보이기 시작하면 살며시 올라옵니다(0.9초, 18px).
class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.child});
  final Widget child;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  // 처음에는 '보이는 상태'(1). 화면 아래에 있다고 확인된 뒤에만 숨겼다가 떠오르게 합니다.
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900), value: 1);
  ScrollPosition? _position;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  double? _top() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached) return null;
    return box.localToGlobal(Offset.zero).dy;
  }

  void _start() {
    if (!mounted) return;
    final top = _top();
    if (top == null) return;
    final height = MediaQuery.sizeOf(context).height;
    if (!shouldReveal(top: top, viewportHeight: height, reducedMotion: _reduced(context))) return;
    _c.value = 0;
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_check);
    _check();
  }

  void _check() {
    if (!mounted) return;
    final top = _top();
    // 화면 아래 8% 안쪽까지 올라오면 떠오릅니다 (웹 rootMargin -8% 와 같음)
    if (top != null && top < MediaQuery.sizeOf(context).height * 0.92) {
      _position?.removeListener(_check);
      _position = null;
      _c.forward();
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _c, curve: Curves.ease);
    return AnimatedBuilder(
      animation: curved,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: curved.value,
        child: Transform.translate(offset: Offset(0, 18 * (1 - curved.value)), child: child),
      ),
    );
  }
}

/// 마우스를 올리면 살짝 들리는 틀. [builder] 의 hovered 로 안쪽(사진 확대 등)도 함께 움직입니다.
class LiftOnHover extends StatefulWidget {
  const LiftOnHover({super.key, required this.builder});
  final Widget Function(BuildContext context, bool hovered) builder;

  @override
  State<LiftOnHover> createState() => _LiftOnHoverState();
}

class _LiftOnHoverState extends State<LiftOnHover> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final on = _hovered && !_reduced(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.ease,
        transform: Matrix4.translationValues(0, on ? -4 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF23302B).withValues(alpha: on ? 0.3 : 0),
              blurRadius: 28,
              offset: const Offset(0, 14),
              spreadRadius: -14,
            ),
          ],
        ),
        child: widget.builder(context, on),
      ),
    );
  }
}

/// 사진을 살짝 키우는 틀 (LiftOnHover 안에서 씀). 넘치는 부분은 잘라 냅니다.
class ZoomOnHover extends StatelessWidget {
  const ZoomOnHover({super.key, required this.hovered, required this.child});
  final bool hovered;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedScale(
      scale: hovered ? 1.05 : 1,
      duration: const Duration(milliseconds: 800),
      curve: Curves.ease,
      child: child,
    ),
  );
}

/// 0 에서 [value](0~1)까지 차오르는 막대. [delay] 만큼 기다렸다가 1.4초 동안 차오릅니다.
class GaugeBar extends StatefulWidget {
  const GaugeBar({
    super.key,
    required this.value,
    required this.color,
    required this.background,
    this.delay = Duration.zero,
    this.semanticsLabel,
  });
  final double value;
  final Color color;
  final Color background;
  final Duration delay;
  final String? semanticsLabel;

  @override
  State<GaugeBar> createState() => _GaugeBarState();
}

class _GaugeBarState extends State<GaugeBar> with SingleTickerProviderStateMixin {
  static const _grow = Duration(milliseconds: 1400);
  // 기다리는 시간도 애니메이션 안에 넣습니다(Interval) → 따로 타이머를 두지 않아 화면을 닫아도 깔끔합니다.
  late final _c = AnimationController(vsync: this, duration: widget.delay + _grow);
  late final _t = CurvedAnimation(
    parent: _c,
    curve: Interval(
      widget.delay.inMilliseconds / (widget.delay + _grow).inMilliseconds,
      1,
      curve: const Cubic(0.2, 0.7, 0.2, 1),
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduced(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) => LinearProgressIndicator(
        value: widget.value * _t.value,
        minHeight: 10,
        color: widget.color,
        backgroundColor: widget.background,
        semanticsLabel: widget.semanticsLabel,
      ),
    );
  }
}

/// 숨 쉬는 원과 같은 10초 박자로 둘레에 흰 빛이 번졌다 사라집니다 (알약 모양 버튼용).
class BreatheHalo extends StatefulWidget {
  const BreatheHalo({super.key, required this.child});
  final Widget child;

  @override
  State<BreatheHalo> createState() => _BreatheHaloState();
}

class _BreatheHaloState extends State<BreatheHalo> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 10));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduced(context)) {
      _c.stop();
      _c.value = 0;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// 0 → 40% 에서 가장 크게(10px, 흰색 28%) → 100% 에서 사라짐 (웹 @keyframes breathe-halo)
  static double _strength(double t) {
    final x = t < 0.4 ? t / 0.4 : (1 - t) / 0.6;
    return Curves.easeInOut.transform(x.clamp(0, 1));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final k = _strength(_c.value);
        return DecoratedBox(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            shadows: [
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.28 * k),
                spreadRadius: 10 * k,
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}

/// [changeKey] 가 바뀔 때마다 안쪽이 0.45초 동안 살며시 나타납니다 (탭을 바꿀 때).
class PageEnter extends StatefulWidget {
  const PageEnter({super.key, required this.changeKey, required this.child});
  final Object changeKey;
  final Widget child;

  @override
  State<PageEnter> createState() => _PageEnterState();
}

class _PageEnterState extends State<PageEnter> with SingleTickerProviderStateMixin {
  // 앱을 처음 켤 때는 이미 보이는 상태(1)로 시작합니다.
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 450), value: 1);

  @override
  void didUpdateWidget(PageEnter old) {
    super.didUpdateWidget(old);
    if (old.changeKey != widget.changeKey && !_reduced(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _fadeUp(_c, widget.child);
}

/// 투명 → 보임, 8px 아래 → 제자리 (웹 @keyframes page-in)
Widget _fadeUp(Animation<double> animation, Widget child) {
  final t = CurvedAnimation(parent: animation, curve: Curves.ease);
  return AnimatedBuilder(
    animation: t,
    child: child,
    builder: (context, child) => Opacity(
      opacity: t.value,
      child: Transform.translate(offset: Offset(0, 8 * (1 - t.value)), child: child),
    ),
  );
}
