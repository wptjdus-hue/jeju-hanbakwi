import 'package:flutter/material.dart';

import '../i18n/i18n.dart';
import '../theme.dart';

/// 알약 모양의 작은 표시 (분류 · 종류 · 실내/실외)
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.icon, this.color = AppColors.secondary, this.background = AppColors.tealSoft});
  final String text;
  final IconData? icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: color), const SizedBox(width: 3)],
          // 글이 길면 말줄임(…)으로 줄여 카드 밖으로 넘치지 않게 합니다.
          Flexible(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
          ),
        ],
      ),
    );
  }
}

/// ★ 4.8
class RatingText extends StatelessWidget {
  const RatingText(this.rating, {super.key});
  final double? rating;

  @override
  Widget build(BuildContext context) {
    if (rating == null) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star, size: 14, color: AppColors.amber),
        const SizedBox(width: 2),
        Text('$rating', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      ],
    );
  }
}

/// "혼자 · 단체" 가운데 누구에게 맞는지
class PartyBadge extends StatelessWidget {
  const PartyBadge(this.party, {super.key});
  final List<String> party;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final names = [for (final p in const ['solo', 'group']) if (party.contains(p)) s.t('party.$p')];
    if (names.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(party.contains('group') ? Icons.groups_outlined : Icons.person_outline, size: 14, color: AppColors.indigo),
        const SizedBox(width: 3),
        Flexible(
          child: Text(names.join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.indigo)),
        ),
      ],
    );
  }
}

/// "정적 · 혼자 하는"처럼 몸을 얼마나 쓰는지와 사람과 어울리는지를 한 번에
class ProgramTypeBadge extends StatelessWidget {
  const ProgramTypeBadge({super.key, required this.intensity, required this.social});
  final String intensity;
  final String social;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final (color, bg) = switch (intensity) {
      'static' => (AppColors.sky, AppColors.skySoft),
      'active' => (AppColors.orange, AppColors.orangeSoft),
      _ => (AppColors.emerald, AppColors.emeraldSoft),
    };
    return Pill('${s.t('intensity.$intensity')} · ${s.t('social.$social')}',
        icon: Icons.directions_walk, color: color, background: bg);
  }
}
