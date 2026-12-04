import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../controllers/loader.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../links.dart';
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

/// 상세 화면의 '가기 전에 볼 것': 주소 · 전화 · 운영 시간 · 공식 홈페이지.
/// 실제 데이터(한국관광공사)는 전화번호가 진짜라 '(샘플 번호)'를 빼고, 홈페이지는 http(s) 주소만 링크로 씁니다.
class VisitInfo extends StatelessWidget {
  const VisitInfo({super.key, required this.sourceId, required this.address, required this.tel, this.hours = '', this.homepage});
  final String sourceId, address, tel, hours;
  final String? homepage;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final link = safeHomepage(homepage);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
      if (address.isNotEmpty) IconLine(icon: Icons.place_outlined, text: address),
      if (tel.isNotEmpty)
        IconLine(icon: Icons.phone_outlined, text: tel, trailing: isRealData(sourceId) ? null : s.t('common.sample_tel')),
      if (hours.isNotEmpty)
        Semantics(label: s.t('common.hours'), child: IconLine(icon: Icons.schedule, text: hours)),
      if (link != null)
        TextButton.icon(
          onPressed: () => openLink(link),
          icon: const Icon(Icons.language, size: 18),
          label: Text(s.t('common.homepage')),
          style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: AppColors.secondary),
        ),
    ]);
  }
}
