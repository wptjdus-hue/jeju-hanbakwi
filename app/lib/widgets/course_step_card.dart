import 'package:flutter/material.dart';

import '../format.dart';
import '../i18n/i18n.dart';
import '../links.dart';
import '../models/wellness.dart';
import '../screens/wellness_detail_screen.dart';
import '../theme.dart';
import 'badges.dart';
import 'net_image.dart';
import 'wellness_cards.dart';

/// 맞춤 코스의 한 단계 (웹의 CourseStepCard): 왼쪽 번호 동그라미 + 이어지는 선, 오른쪽에 시간대 · 사진 · 고른 이유 · 가격.
class CourseStepCard extends StatelessWidget {
  const CourseStepCard({super.key, required this.step, required this.isLast});
  final CourseStep step;
  final bool isLast;

  static const _slotIcons = {'아침': Icons.wb_twilight, '낮': Icons.wb_sunny_outlined, '저녁': Icons.nightlight_outlined};

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final p = step.program;
    final text = programText(s, p);
    final map = mapsLink(p.lat, p.lng);
    // 서버가 보낸 이유 코드를 지금 언어로. '좋아하는 분류' 이유의 분류 이름도 지금 언어로 바꿔 넣습니다.
    final reason = s.server(step.reasonCode, step.reason, {...step.reasonParams, 'category': s.t('category.${p.category}')});

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 왼쪽 타임라인
          SizedBox(
            width: 44,
            child: Column(children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.primary,
                child: Text('${step.order}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
              if (!isLast) Expanded(child: Container(width: 2, color: AppColors.line)),
            ]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (step.order > 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('👣 ${s.t('common.km_from_prev', {'km': step.moveKm})}',
                        style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ),
                Card(
                  child: InkWell(
                    onTap: () => WellnessDetailScreen.open(context, p.id),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      NetImage(url: p.imageUrl, tone: toneForCategory(p.category), aspectRatio: 16 / 9),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Pill(s.label('slot', step.slot), icon: _slotIcons[step.slot]),
                            const SizedBox(width: 6),
                            Pill(s.t('category.${p.category}'), color: AppColors.ink, background: AppColors.sand),
                            const Spacer(),
                            RatingText(p.rating),
                          ]),
                          const SizedBox(height: 8),
                          Text(text.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                          Text(text.sub, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(12)),
                            child: Text('💚 $reason', style: const TextStyle(fontSize: 13, color: AppColors.secondary)),
                          ),
                          const SizedBox(height: 8),
                          Wrap(spacing: 14, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                            Text('🕒 ${dotJoin([s.duration(p.duration), s.label('level', p.level)])}',
                                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                            Text(s.price(p.price), style: const TextStyle(fontWeight: FontWeight.w700)),
                            if (map != null)
                              InkWell(
                                onTap: () => openLink(map),
                                child: Text('📍 ${s.t('common.map')}',
                                    style: const TextStyle(fontSize: 13, color: AppColors.secondary)),
                              ),
                          ]),
                          if (p.imageCredit != null)
                            Text(s.t('common.photo', {'credit': p.imageCredit!}),
                                style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
