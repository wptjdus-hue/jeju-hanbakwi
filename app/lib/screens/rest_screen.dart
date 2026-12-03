import 'package:flutter/material.dart';

import '../controllers/sound_controller.dart';
import '../i18n/i18n.dart';
import '../theme.dart';
import '../widgets/motion.dart';
import '../widgets/rest/breath_timer.dart';
import '../widgets/rest/sound_scape.dart';
import '../widgets/rest/tangerine_peel.dart';
import '../widgets/state_views.dart';
import 'care_screen.dart';

/// 귤멍 모드 (웹 /rest, 하단 탭 '귤멍'): 귤 까기 · 숨 고르기 타이머 · 제주 소리.
/// 서버 없이 앱 안에서만 돌아가 서버가 꺼져 있어도, 비행기 모드여도 쓸 수 있습니다.
/// 소리는 다른 탭으로 옮겨 가도 계속 납니다(음악 앱처럼). 끄기는 '끄기' 칩으로.
class RestScreen extends StatefulWidget {
  const RestScreen({super.key, this.player});

  /// 시험에서 소리 없는 가짜를 넣을 때
  final LoopPlayer? player;

  @override
  State<RestScreen> createState() => _RestScreenState();
}

class _RestScreenState extends State<RestScreen> {
  late final _sound = SoundController(player: widget.player);

  @override
  void dispose() {
    _sound.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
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
              _Section(
                icon: Icons.touch_app_outlined,
                color: AppColors.accent,
                title: s.t('rest.peel.title'),
                hint: s.t('rest.peel.hint'),
                child: const TangerinePeel(),
              ),
              Reveal(
                child: _Section(
                  icon: Icons.timer_outlined,
                  color: AppColors.primary,
                  title: s.t('rest.breath.title'),
                  child: const BreathTimer(),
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
