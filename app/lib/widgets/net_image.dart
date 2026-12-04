import 'package:flutter/material.dart';

import '../theme.dart';

/// 인터넷 사진. 주소가 없거나(null) 불러오기에 실패하면 [FallbackArt] 를 보여 줍니다.
/// [tone] 은 대체 그림의 색 계열(sea · green · sand). format.dart 의 fallbackTone · toneForCategory 로 고릅니다.
class NetImage extends StatelessWidget {
  const NetImage({super.key, required this.url, this.tone = 'sand', this.aspectRatio = 4 / 3, this.radius = 0});
  final String? url;
  final String tone;
  final double aspectRatio;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final fallback = FallbackArt(tone: tone);
    final image = (url == null || url!.isEmpty)
        ? fallback
        : Image.network(
            url!,
            fit: BoxFit.cover,
            width: double.infinity,
            // 한국관광공사 사진 서버는 CORS 허용이 없어 웹에서 그냥 받으면 막힙니다 → 웹은 <img> 태그로 대신 그립니다 (안드로이드는 상관없음)
            webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
            // 사진을 받아 오는 동안에도 대체 그림을 깔아 두면 깜빡임이 적습니다.
            loadingBuilder: (context, child, progress) => progress == null ? child : fallback,
            errorBuilder: (context, error, stack) => fallback,
          );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: AspectRatio(aspectRatio: aspectRatio, child: image),
    );
  }
}

/// 대체 그림: 색 계열에 따라 다른 부드러운 그라데이션 + 가운데 작은 아이콘 (docs/design.md).
class FallbackArt extends StatelessWidget {
  const FallbackArt({super.key, required this.tone});
  final String tone;

  @override
  Widget build(BuildContext context) {
    final (colors, icon) = switch (tone) {
      'sea' => (const [Color(0xFFE2EBEC), Color(0xFFB8CED1)], Icons.waves),
      'green' => (const [Color(0xFFE6ECE5), Color(0xFFBCCFC2)], Icons.park),
      _ => (const [Color(0xFFF6ECDD), Color(0xFFE7D1B2)], Icons.wb_sunny_outlined),
    };
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
      ),
      child: Center(child: Icon(icon, size: 36, color: AppColors.ink.withValues(alpha: 0.35))),
    );
  }
}
