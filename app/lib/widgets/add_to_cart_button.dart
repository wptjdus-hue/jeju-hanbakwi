import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../i18n/i18n.dart';
import '../theme.dart';

/// 제품 카드의 '담기' 버튼. 이미 담았으면 담은 개수를 함께 보여 줍니다.
/// AppScope 가 없는 곳(일부 위젯 테스트)에서는 아무것도 그리지 않습니다.
class AddToCartButton extends StatelessWidget {
  const AddToCartButton({super.key, required this.id, required this.title});
  final String id;
  final String title;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    if (scope == null) return const SizedBox.shrink();
    final cart = scope.shell.cart;
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final qty = cart.qtyOf(id);
        return Tooltip(
          message: '$title — ${s.t('cart.add')}',
          child: OutlinedButton.icon(
            onPressed: () => cart.add(id),
            icon: const Icon(Icons.shopping_basket_outlined, size: 16),
            label: Text(qty > 0 ? '${s.t('cart.add')}  $qty' : s.t('cart.add')),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              visualDensity: VisualDensity.compact,
              side: const BorderSide(color: AppColors.line),
            ),
          ),
        );
      },
    );
  }
}
