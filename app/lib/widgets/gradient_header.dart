import 'package:flutter/material.dart';

import '../theme.dart';

/// 쉼 찾기 · 맞춤 코스 맨 위의 색 머리: 작은 주제 글 → 큰 제목 → 설명 (→ 작은 알약 글)
class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    required this.colors,
    required this.icon,
    required this.kicker,
    required this.title,
    required this.lead,
    this.badge,
  });

  final List<Color> colors;
  final IconData icon;
  final String kicker;
  final String title;
  final String lead;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    const white = TextStyle(color: Colors.white);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 6),
          Expanded(
            child: Text(kicker,
                style: white.copyWith(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white70, letterSpacing: 1)),
          ),
        ]),
        const SizedBox(height: 8),
        Text(title, style: white.copyWith(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(lead, style: white.copyWith(fontSize: 14, color: Colors.white.withValues(alpha: 0.9))),
        if (badge != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(badge!, style: white.copyWith(fontSize: 12)),
          ),
        ],
      ]),
    );
  }
}
