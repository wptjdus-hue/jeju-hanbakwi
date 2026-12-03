import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/mood_controller.dart';
import '../../i18n/i18n.dart';
import '../../mood.dart';
import '../../screens/care_screen.dart';
import '../../theme.dart';

/// 얼굴 5개 (웹 MoodCheck 의 FacePicker 와 같음)
class _FacePicker extends StatelessWidget {
  const _FacePicker({required this.onPick, required this.keyPrefix});
  final ValueChanged<int> onPick;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return Row(
      children: [
        for (final level in moodLevels)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Material(
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.line)),
                child: InkWell(
                  key: Key('$keyPrefix-$level'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onPick(level);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(children: [
                      Text(faceOf(level), style: const TextStyle(fontSize: 28)),
                      const SizedBox(height: 4),
                      Text(
                        s.t('mood.level.$level'),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: const TextStyle(fontSize: 11, color: AppColors.muted),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// 맨 위: 쉬기 전 기분
class MoodBefore extends StatelessWidget {
  const MoodBefore({super.key, required this.controller});
  final MoodController controller;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final b = controller.before;
        if (b == null) {
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.t('mood.before_q'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            const SizedBox(height: 10),
            _FacePicker(onPick: controller.setBefore, keyPrefix: 'mood-before'),
          ]);
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.t('mood.before_picked', {'face': faceOf(b), 'label': s.t('mood.level.$b')}),
              style: const TextStyle(fontSize: 14, height: 1.4)),
          TextButton(onPressed: () => controller.setBefore(null), child: Text(s.t('mood.change'))),
        ]);
      },
    );
  }
}

/// 맨 아래: 쉬고 난 뒤 기분 → 결과 한 줄
class MoodAfter extends StatelessWidget {
  const MoodAfter({super.key, required this.controller});
  final MoodController controller;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final done = controller.done;
        if (done != null) {
          final key = liftKey(done.before, done.after);
          final down = key == 'mood.result.down';
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: down ? AppColors.violetSoft : AppColors.emeraldSoft,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Text(
                s.t(key, {'before': faceOf(done.before), 'after': faceOf(done.after), 'lift': done.lift}),
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              if (down)
                OutlinedButton.icon(
                  onPressed: () => CareScreen.open(context),
                  icon: const Icon(Icons.volunteer_activism_outlined, size: 18),
                  label: Text(s.t('mood.care_link')),
                ),
              OutlinedButton(onPressed: controller.again, child: Text(s.t('mood.again'))),
            ]),
          ]);
        }
        if (controller.before == null) {
          return Text(s.t('mood.after_wait'), style: const TextStyle(fontSize: 13, color: AppColors.muted));
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.t('mood.after_q'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          const SizedBox(height: 10),
          _FacePicker(onPick: (after) => controller.finish(after), keyPrefix: 'mood-after'),
        ]);
      },
    );
  }
}

/// 나의 쉼 기록: 최근 7번의 전 · 후 막대 + 평균
class MoodHistory extends StatelessWidget {
  const MoodHistory({super.key, required this.controller});
  final MoodController controller;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final sum = moodSummary(controller.log);
        if (sum.count == 0) {
          return Text(s.t('mood.history_empty'), style: const TextStyle(fontSize: 13, color: AppColors.muted));
        }
        final rows = recentMoods(controller.log);
        Widget bar(int level, Color color) => Container(
              width: 12,
              height: 96 * level / 5,
              decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
            );
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // 평균이 0 이하이면 '0만큼 가벼워졌어요' 대신 쉰 것 자체를 알아 줍니다 (웹과 같음)
          Text(
            sum.avgLift > 0
                ? s.t('mood.summary', {'count': sum.count, 'lift': '+${formatLift(sum.avgLift)}'})
                : s.t('mood.summary_flat', {'count': sum.count}),
            key: const Key('mood-summary'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 100,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              for (final r in rows)
                Expanded(
                  child: Semantics(
                    label: s.t('mood.bar_label', {
                      'date': shortDate(r.at),
                      'before': s.t('mood.level.${r.before}'),
                      'after': s.t('mood.level.${r.after}'),
                    }),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                      bar(r.before, AppColors.line),
                      const SizedBox(width: 3),
                      bar(r.after, AppColors.primary),
                    ]),
                  ),
                ),
            ]),
          ),
          const Divider(height: 1, color: AppColors.line),
          const SizedBox(height: 4),
          Row(children: [
            for (final r in rows)
              Expanded(
                child: Text('${shortDate(r.at)}\n${faceOf(r.after)}',
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
              ),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 12, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            _Legend(color: AppColors.line, label: s.t('mood.legend_before')),
            _Legend(color: AppColors.primary, label: s.t('mood.legend_after')),
            Text(s.t('mood.local_note'), style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          ]),
          TextButton(onPressed: controller.clear, child: Text(s.t('mood.clear'))),
        ]);
      },
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
      ]);
}
