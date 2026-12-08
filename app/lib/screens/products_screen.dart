import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/filtered_list_controller.dart';
import '../i18n/i18n.dart';
import '../models/wellness.dart';
import '../theme.dart';
import '../widgets/choice_row.dart';
import '../widgets/topic_header.dart';
import '../widgets/wellness_cards.dart';
import 'filtered_list_body.dart';

/// 집에서 이어 가는 웰니스 제품 (웹 /products): 주제 머리 → 효과 칩 → 제품 카드 → 내 컨디션으로 추천받기
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProductsScreen()));

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> with OfficialLink {
  late final _list = FilteredListController<WellnessProduct>(
    (f) => AppScope.of(context).api.listProducts(benefit: f['benefit'], limit: pageSize),
    // 커서 페이지네이션: '더 보기'는 마지막으로 받은 제품 id(nextCursor) 다음부터
    fetchMore: (f, cursor) => AppScope.of(context).api.listProducts(benefit: f['benefit'], cursor: cursor, limit: pageSize),
  );

  static const pageSize = 12;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _list.reload();
      loadOfficial();
    });
  }

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final shell = AppScope.of(context).shell;
    return PushedScaffold(
      body: FilteredListBody(
        controller: _list,
        header: TopicHeader(
          title: s.t('products.title'),
          notice: s.t('products.notice'),
          official: official,
          actions: [
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
                shell.go(AppTab.needs);
              },
              icon: const Icon(Icons.search, size: 18),
              label: Text(s.t('products.to_needs')),
            ),
          ],
        ),
        filters: [
          Text(s.t('products.lead'), style: const TextStyle(color: AppColors.muted)),
          ChoiceRow<String?>(
            options: [
              ChoiceOption(null, s.t('products.benefit_all')),
              for (final b in benefits) ChoiceOption(b, s.label('benefit', b)),
            ],
            selected: _list['benefit'],
            onSelected: (v) => _list.setFilter('benefit', v),
          ),
        ],
        loadingText: s.t('products.loading'),
        emptyTitle: s.t('products.empty'),
        emptyHint: s.t('products.empty_hint'),
        totalText: (n) => s.t('products.shown', {'n': n}),
        moreText: s.t('products.more'),
        card: (p) => ProductCard(product: p),
      ),
    );
  }
}
