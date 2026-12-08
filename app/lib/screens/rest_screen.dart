import 'package:flutter/material.dart';

import '../controllers/effects_controller.dart';
import '../controllers/mood_controller.dart';
import '../controllers/sound_controller.dart';
import '../i18n/i18n.dart';
import '../theme.dart';
import '../widgets/motion.dart';
import '../widgets/rest/breath_timer.dart';
import '../widgets/rest/mood_check.dart';
import '../widgets/rest/sound_scape.dart';
import '../widgets/rest/tangerine_peel.dart';
import '../widgets/state_views.dart';
import 'care_screen.dart';

/// 귤멍 모드 (웹 /rest, 하단 탭 '귤멍'): 귤 까기 · 숨 고르기 타이머 · 제주 소리.
/// 서버 없이 앱 안에서만 돌아가 서버가 꺼져 있어도, 비행기 모드여도 쓸 수 있습니다.
/// 소리는 다른 탭으로 옮겨 가도 계속 납니다(음악 앱처럼). 끄기는 '끄기' 칩으로.
class RestScreen extends StatefulWidget {
  const RestScreen({super.key, this.player, this.effectPlayer});

  /// 시험에서 소리 없는 가짜를 넣을 때
  final LoopPlayer? player;
  final EffectPlayer? effectPlayer;

  @override
  State<RestScreen> createState() => _RestScreenState();
}

class _RestScreenState extends State<RestScreen> {
  late final _sound = SoundController(player: widget.player);
  late final _effects = EffectsController(player: widget.effectPlayer); // 귤 까기 · 숨 고르기 효과음
  final _mood = MoodController(); // 쉼 전후 기분 (위 · 아래 카드가 함께 씀)

  @override
  void initState() {
    super.initState();
    _mood.load();
  }

  @override
  void dispose() {
    _sound.dispose();
    _effects.dispose();
    _mood.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return ListView(
      // 아래 여백 96: 오른쪽 아래 떠 있는 '쉼 도우미' 버튼에 마지막 카드가 가리지 않게
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        CenteredBody(
          maxWidth: 720,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(color: AppColors.orangeSoft, borderRadius: BorderRadius.circular(AppRadius.pill)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Text('🍊'),
                  const SizedBox(width: 6),
                  Text(s.t('rest.title'), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.orange)),
                ]),
              ),
              const SizedBox(height: 10),
              Text(s.t('rest.sub'), textAlign: TextAlign.center, style: AppText.page(context).copyWith(fontSize: 22)),
              const SizedBox(height: 20),
              // 쉬기 전 기분 → (귤 까기 · 숨 고르기 · 소리) → 쉬고 난 뒤 기분 (웹과 같음)
              _Section(
                icon: Icons.wb_cloudy_outlined,
                color: AppColors.accent,
                title: s.t('mood.before_title'),
                child: MoodBefore(controller: _mood),
              ),
              _Section(
                icon: Icons.touch_app_outlined,
                color: AppColors.accent,
                title: s.t('rest.peel.title'),
                hint: s.t('rest.peel.hint'),
                child: TangerinePeel(effects: _effects),
              ),
              Reveal(
                child: _Section(
                  icon: Icons.timer_outlined,
                  color: AppColors.primary,
                  title: s.t('rest.breath.title'),
                  child: BreathTimer(effects: _effects),
                ),
              ),
              Reveal(
                child: _Section(
                  icon: Icons.waves,
                  color: AppColors.secondary,
                  title: s.t('rest.sound.title'),
                  child: SoundScape(controller: _sound),
                ),
              ),
              Reveal(
                child: _Section(
                  icon: Icons.sentiment_satisfied_alt_outlined,
                  color: AppColors.primary,
                  title: s.t('mood.after_title'),
                  child: MoodAfter(controller: _mood),
                ),
              ),
              Reveal(
                child: _Section(
                  icon: Icons.insights_outlined,
                  color: AppColors.secondary,
                  title: s.t('mood.history_title'),
                  child: MoodHistory(controller: _mood),
                ),
              ),
              // 마음이 많이 힘들 때 갈 곳을 조용히 (웹과 같음)
              TextButton.icon(
                onPressed: () => CareScreen.open(context),
                icon: const Icon(Icons.volunteer_activism_outlined, size: 18),
                label: Text('${s.t('footer.care')} →'),
                style: TextButton.styleFrom(foregroundColor: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.color, required this.title, required this.child, this.hint});
  final IconData icon;
  final Color color;
  final String title;
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: AppText.section)),
            ]),
            if (hint != null) ...[
              const SizedBox(height: 4),
              Text(hint!, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            ],
            const SizedBox(height: 16),
            Center(child: child),
          ],
        ),
      ),
    );
  }
}
