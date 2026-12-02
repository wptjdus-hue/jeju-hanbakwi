// 홈 표지: "숨 고르러, 제주" (웹의 HomeHero)
//   배경  제주 자연 사진(숲 · 바다 · 오름 · 차밭) — 칩으로 분위기를 바꾸면 사진이 부드럽게 바뀝니다
//   가운데 숨 쉬는 원 — 4초 들이쉬고 6초 내쉬는 박자로 커졌다 작아집니다
//   버튼  쉼 찾기 · 맞춤 코스 · 지도
// 처음 분위기는 지금 달로 고릅니다(format.dart 의 moodForMonth). 사진은 Unsplash 무료 라이선스.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../brand.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../models/wellness.dart';
import '../theme.dart';
import 'motion.dart';
import 'net_image.dart';

String _photo(String id) => 'https://images.unsplash.com/photo-$id?w=1200&q=70&auto=format&fit=crop';

const _moodPhotos = {
  'forest': '1673963853464-516106d51635', // 안개 낀 숲길
  'sea': '1613186448181-7ba25cc0ff2a', // 해 질 녘 바다와 섬
  'oreum': '1724078715426-4655c0087e8e', // 초록 오름 능선
  'tea': '1593335663758-4da70281a917', // 녹차밭
};

class HomeHero extends StatefulWidget {
  const HomeHero({super.key, required this.onNeeds, required this.onCourse, required this.onMap});
  final VoidCallback onNeeds;
  final VoidCallback onCourse;
  final VoidCallback onMap;

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero> {
  // 한국 시간(UTC+9)으로 이번 달을 셉니다 → 웹과 같은 분위기로 시작합니다.
  String _mood = moodForMonth(DateTime.now().toUtc().add(const Duration(hours: 9)).month);

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    const white = TextStyle(color: Colors.white);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Stack(
        children: [
          // 배경 사진: 네 장을 겹쳐 두고 고른 것만 보이게 → 바꿀 때 부드럽게 겹쳐 바뀝니다
          for (final mood in wellnessCategories)
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: mood == _mood ? 1 : 0,
                duration: const Duration(milliseconds: 900),
                child: NetImage(url: _photo(_moodPhotos[mood]!), tone: toneForCategory(mood), aspectRatio: 1),
              ),
            ),
          // 글씨가 잘 읽히도록 아래쪽을 어둡게
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Color(0xC0000000), Color(0x59000000), Color(0x33000000)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: _BreathingCircle(inhale: s.t('hero.inhale'), exhale: s.t('hero.exhale'), label: s.t('hero.breath_label'))),
                const SizedBox(height: 22),
                Text(s.t('brand.greeting'),
                    style: white.copyWith(fontSize: 34, fontWeight: FontWeight.w800, height: 1.15)),
                const SizedBox(height: 8),
                Text(s.t('brand.sub'), style: white.copyWith(fontSize: 15, color: Colors.white.withValues(alpha: 0.9))),
                const SizedBox(height: 18),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  // 숨 쉬는 원과 같은 10초 박자로 둘레에 빛이 번짐 (웹 breathe-halo)
                  BreatheHalo(
                    child: FilledButton.icon(
                      style: const ButtonStyle(
                        backgroundColor: WidgetStatePropertyAll(Colors.white),
                        foregroundColor: WidgetStatePropertyAll(AppColors.ink),
                      ),
                      onPressed: widget.onNeeds,
                      icon: const Icon(Icons.search, size: 18),
                      label: Text(s.t('hero.cta_needs'), style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  _GlassButton(icon: Icons.auto_awesome, label: s.t('hero.cta_course'), onPressed: widget.onCourse),
                  _GlassButton(icon: Icons.map_outlined, label: s.t('hero.cta_map'), onPressed: widget.onMap),
                ]),
                const SizedBox(height: 18),
                Text(s.t('hero.mood'), style: white.copyWith(fontSize: 12, color: Colors.white70)),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final mood in wellnessCategories)
                    ChoiceChip(
                      label: Text(s.t('category.$mood')),
                      selected: mood == _mood,
                      onSelected: (_) => setState(() => _mood = mood),
                      backgroundColor: Colors.black26,
                      selectedColor: Colors.white,
                      side: BorderSide.none,
                      labelStyle: TextStyle(
                        fontFamily: 'Pretendard',
                        fontSize: 12,
                        color: mood == _mood ? AppColors.ink : Colors.white,
                      ),
                    ),
                ]),
                const SizedBox(height: 10),
                Text('${s.t('brand.author', {'name': Brand.author})} · ${s.t('hero.photo')}',
                    style: white.copyWith(fontSize: 11, color: Colors.white60)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.label, required this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.white.withValues(alpha: 0.15)),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
        side: const WidgetStatePropertyAll(BorderSide(color: Colors.white60)),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 17),
      label: Text(label),
    );
  }
}

/// 숨 쉬는 원: 10초 한 번 — 4초 들이쉬기(커짐) → 6초 내쉬기(작아짐).
/// 기기에서 "움직임 줄이기"를 켠 사람에게는 원을 멈춰 두고 "들이쉬고" 한 가지 글만 보여 줍니다.
class _BreathingCircle extends StatefulWidget {
  const _BreathingCircle({required this.inhale, required this.exhale, required this.label});
  final String inhale;
  final String exhale;
  final String label;

  @override
  State<_BreathingCircle> createState() => _BreathingCircleState();
}

class _BreathingCircleState extends State<_BreathingCircle> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 10));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// 0~1 진행도 → 크기. 0~0.4 는 커지고(들이쉬기), 0.4~1 은 작아집니다(내쉬기).
  static double scaleAt(double t) {
    final phase = t < 0.4 ? t / 0.4 : 1 - (t - 0.4) / 0.6;
    final eased = (1 - math.cos(math.pi * phase)) / 2; // 부드럽게 (ease-in-out)
    return 0.72 + 0.28 * eased;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.label,
      child: ExcludeSemantics(
        child: SizedBox(
          width: 150,
          height: 150,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final scale = scaleAt(_c.value);
              final inhaling = _c.value < 0.4;
              return Stack(alignment: Alignment.center, children: [
                Transform.scale(
                  scale: scale,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.2),
                      border: Border.all(color: Colors.white54),
                    ),
                  ),
                ),
                Transform.scale(
                  scale: scale * 0.7,
                  child: Container(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.15))),
                ),
                Text(inhaling ? widget.inhale : widget.exhale,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 3)),
              ]);
            },
          ),
        ),
      ),
    );
  }
}
