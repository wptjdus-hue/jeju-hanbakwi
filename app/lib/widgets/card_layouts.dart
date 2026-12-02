import 'package:flutter/material.dart';

import '../controllers/loader.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../theme.dart';
import 'state_views.dart';

/// 카드 여러 장을 화면 너비에 맞춰 1~4열로 놓습니다. (웹의 grid-cols-1 sm:2 lg:3 xl:4)
class CardGrid extends StatelessWidget {
  const CardGrid({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      const gap = 16.0;
      final cols = box.maxWidth >= 1100 ? 4 : box.maxWidth >= 800 ? 3 : box.maxWidth >= 560 ? 2 : 1;
      final width = (box.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final c in children) SizedBox(width: width, child: c)],
      );
    });
  }
}

/// 홈의 가로로 밀어 보는 카드 줄: 제목 · 설명 · 전체 보기 + (불러오는 중 / 오류 / 없음 / 카드들).
/// 줄마다 따로 불러오고 따로 실패합니다.
class CardRow<T> extends StatelessWidget {
  const CardRow({
    super.key,
    required this.title,
    required this.loader,
    required this.itemBuilder,
    this.subtitle,
    this.onSeeAll,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onSeeAll;
  final Loader<List<T>> loader;
  final Widget Function(T item) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: loader,
      builder: (context, _) {
        final Widget body;
        final items = loader.data;
        if (loader.loading || (items == null && loader.error == null)) {
          body = SizedBox(
            height: 120,
            child: Center(child: Text(s.t('common.loading'), style: const TextStyle(color: AppColors.muted))),
          );
        } else if (loader.error != null) {
          body = ErrorView(message: errorText(s, loader.error), onRetry: loader.load);
        } else if (items!.isEmpty) {
          body = NoteBox(s.t('home.row_empty'), color: AppColors.surface);
        } else {
          body = SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in items)
                  Padding(padding: const EdgeInsets.only(right: 14), child: SizedBox(width: 256, child: itemBuilder(item))),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(
              title,
              subtitle: subtitle,
              trailing: onSeeAll == null
                  ? null
                  : TextButton(
                      onPressed: onSeeAll,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(s.t('common.see_all'),
                            style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w700)),
                        const Icon(Icons.chevron_right, size: 18, color: AppColors.secondary),
                      ]),
                    ),
            ),
            const SizedBox(height: 10),
            body,
          ],
        );
      },
    );
  }
}
