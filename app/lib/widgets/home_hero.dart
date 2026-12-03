// 홈 표지: "숨 고르러, 제주" (웹의 HomeHero)
//   배경  한눈에 제주인 자연 풍경 — 칩으로 분위기를 바꾸면 사진이 부드럽게 바뀝니다 (웹과 같은 사진)
//   가운데 숨 쉬는 원 — 4초 들이쉬고 6초 내쉬는 박자로 커졌다 작아집니다
//   버튼  쉼 찾기 · 맞춤 코스 · 지도
// 처음 분위기는 지금 달로 고릅니다(format.dart 의 moodForMonth).
// 사진은 위키미디어 공용의 공개 라이선스(CC BY-SA)라, 지금 보이는 사진의 저작자 · 라이선스를 보여 주고 누르면 원본이 열립니다.

import 'dart:async';

import 'package:flutter/material.dart';

import '../brand.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../links.dart';
import '../models/wellness.dart';
import '../motion.dart';
import '../theme.dart';
import 'motion.dart';
import 'net_image.dart';

const _commons = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/';
const _file = 'https://commons.wikimedia.org/wiki/File:';

/// 분위기 → (사진, 저작자 · 라이선스, 원본). 휴대폰이라 가로 1280px 사진을 씁니다.
const _moodPhotos = {
  'forest': ( // 한라산 어리목 탐방로, 해 질 녘 숲
    url: '${_commons}5/56/Wooden_staircase_steps_in_the_forest_of_Hallasan_Park_Eorimok_Trail_at_dusk_on_Jeju_Island_in_South_Korea.jpg/1280px-Wooden_staircase_steps_in_the_forest_of_Hallasan_Park_Eorimok_Trail_at_dusk_on_Jeju_Island_in_South_Korea.jpg',
    credit: 'Basile Morin · CC BY-SA 4.0',
    source: '${_file}Wooden_staircase_steps_in_the_forest_of_Hallasan_Park_Eorimok_Trail_at_dusk_on_Jeju_Island_in_South_Korea.jpg',
  ),
  'sea': ( // 협재해수욕장과 비양도
    url: '${_commons}2/2e/Hyeopjae_Beach_Scenery.jpg/1280px-Hyeopjae_Beach_Scenery.jpg',
    credit: 'Lcarrion88 · CC BY-SA 4.0',
    source: '${_file}Hyeopjae_Beach_Scenery.jpg',
  ),
  'oreum': ( // 하늘에서 본 성산일출봉
    url: '${_commons}6/61/Seongsan_Ilchulbong_from_the_air.jpg/1280px-Seongsan_Ilchulbong_from_the_air.jpg',
    credit: 'Korea.net / Korean Culture and Information Service · CC BY-SA 2.0',
    source: '${_file}Seongsan_Ilchulbong_from_the_air.jpg',
  ),
  'tea': ( // 새벽빛 성산일출봉 — 겨울 아침의 고요함
    url: '${_commons}f/f4/Sunrise_with_Seongsan_Ilchulbong.jpg/1280px-Sunrise_with_Seongsan_Ilchulbong.jpg',
    credit: 'Sukkim1996 · CC BY-SA 4.0',
    source: '${_file}Sunrise_with_Seongsan_Ilchulbong.jpg',
  ),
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

  // 그다음에는 바다 → 숲 → 새벽 세 장면이 8초마다 천천히 겹쳐 바뀝니다 (웹과 같음).
  // 분위기 칩을 누르면 그 장면에 머물고(_auto = false), 기기의 '움직임 줄이기'를 켜면 저절로 바뀌지 않습니다.
  Timer? _timer;
  bool _auto = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_auto && !reduced) {
      _timer ??= Timer.periodic(heroSceneDuration, (_) {
        if (mounted) setState(() => _mood = nextScene(_mood));
      });
    } else {
      _stop();
    }
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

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
                duration: heroFadeDuration,
                curve: Curves.easeInOut,
                child: NetImage(url: _moodPhotos[mood]!.url, tone: toneForCategory(mood), aspectRatio: 1),
              ),
            ),
          // 은은하게: 아래쪽만 깊게 어둡게 (웹과 같은 느낌)
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Color(0xB3000000), Color(0x33000000), Color(0x1A000000)],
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
                Text('JEJU · WELLNESS', style: white.copyWith(fontSize: 11, letterSpacing: 3.5, color: Colors.white70)),
                const SizedBox(height: 6),
                Text(s.t('brand.greeting'),
                    style: white.copyWith(
                        fontFamily: AppText.serif,
                        fontFamilyFallback: AppText.serifFallback,
                        fontSize: 34,
                        fontWeight: FontWeight.w600,
                        height: 1.2)),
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
                    // 작은 알약 버튼: 고른 것은 흰 바탕, 나머지는 테두리만 (웹 표지와 같은 은은한 모양)
                    Semantics(
                      button: true,
                      selected: mood == _mood,
                      child: GestureDetector(
                        onTap: () {
                          _auto = false; // 고른 장면에 머물기
                          _stop();
                          setState(() => _mood = mood);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: mood == _mood ? Colors.white.withValues(alpha: 0.92) : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(color: mood == _mood ? Colors.transparent : Colors.white.withValues(alpha: 0.35)),
                          ),
                          child: Text(
                            s.t('category.$mood'),
                            style: TextStyle(
                              fontFamily: 'Pretendard',
                              fontSize: 12,
                              fontWeight: mood == _mood ? FontWeight.w700 : FontWeight.w400,
                              color: mood == _mood ? AppColors.ink : Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ),
                    ),
                ]),
                const SizedBox(height: 10),
                // 지금 보이는 사진의 출처. 누르면 원본(위키미디어 공용)이 열립니다.
                GestureDetector(
                  onTap: () => openLink(_moodPhotos[_mood]!.source),
                  child: Text(
                    '${s.t('brand.author', {'name': Brand.author})} · ${s.t('common.photo', {'credit': _moodPhotos[_mood]!.credit})}',
                    style: white.copyWith(fontSize: 11, color: Colors.white60),
                  ),
                ),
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
        backgroundColor: WidgetStatePropertyAll(Colors.white.withValues(alpha: 0.06)),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
        side: WidgetStatePropertyAll(BorderSide(color: Colors.white.withValues(alpha: 0.4))),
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
              final scale = breathScale(_c.value);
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
