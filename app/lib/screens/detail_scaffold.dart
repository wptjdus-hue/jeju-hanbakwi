import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../controllers/loader.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../theme.dart';
import '../widgets/language_menu.dart';
import '../widgets/state_views.dart';

/// 상세 화면(관광지 · 프로그램 · 숙소)의 공통 틀: 뒤로 가기 + 불러오는 중 / 없음(404) / 오류 / 내용.
/// [builder] 가 돌려준 위젯들을 위에서 아래로 간격을 두고 쌓습니다.
class DetailScaffold<T> extends StatelessWidget {
  const DetailScaffold({
    super.key,
    required this.loader,
    required this.builder,
    required this.notFoundTitle,
    required this.notFoundHint,
    required this.failedTitle,
  });

  final Loader<T> loader;
  final List<Widget> Function(T data) builder;
  final String notFoundTitle;
  final String notFoundHint;
  final String failedTitle;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return Scaffold(
      appBar: AppBar(actions: const [LanguageMenu(), SizedBox(width: 8)]),
      body: ListenableBuilder(
        listenable: loader,
        builder: (context, _) {
          final data = loader.data;
          final error = loader.error;
          if (loader.loading || (data == null && error == null)) return const LoadingView();
          if (error is ApiException && error.isMissing) return EmptyView(title: notFoundTitle, hint: notFoundHint);
          if (data == null) {
            return ListView(padding: const EdgeInsets.all(16), children: [
              EmptyView(title: failedTitle, icon: Icons.cloud_off),
              ErrorView(message: errorText(s, error), onRetry: loader.load),
            ]);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            children: [
              CenteredBody(
                maxWidth: 820,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final w in builder(data)) Padding(padding: const EdgeInsets.only(bottom: 14), child: w),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 아이콘 + 글 한 줄 (주소 · 전화)
class IconLine extends StatelessWidget {
  const IconLine({super.key, required this.icon, required this.text, this.trailing});
  final IconData icon;
  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 18, color: AppColors.muted),
      const SizedBox(width: 8),
      Expanded(
        child: Text.rich(
          TextSpan(children: [
            TextSpan(text: text),
            if (trailing != null) TextSpan(text: '  $trailing', style: const TextStyle(fontSize: 12)),
          ]),
          style: const TextStyle(color: AppColors.muted),
        ),
      ),
    ]);
  }
}
