import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../i18n/i18n.dart';
import '../theme.dart';

/// 하트 버튼: 누르면 찜 · 찜 해제. 카드 사진 위나 상세 제목 옆에 둡니다.
/// AppScope 가 없는 곳(일부 위젯 테스트)에서는 아무것도 그리지 않습니다.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.kind, required this.id, required this.title});
  final String kind;
  final Object id;
  final String title;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    if (scope == null) return const SizedBox.shrink();
    final favorites = scope.shell.favorites;
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final on = favorites.isFavorite(kind, id);
        final action = s.t(on ? 'fav.remove' : 'fav.add');
        return Material(
          color: Colors.white.withValues(alpha: 0.9),
          shape: const CircleBorder(side: BorderSide(color: AppColors.line)),
          child: IconButton(
            tooltip: '$title — $action',
            visualDensity: VisualDensity.compact,
            icon: Icon(on ? Icons.favorite : Icons.favorite_border, size: 20, color: on ? AppColors.rose : AppColors.muted),
            onPressed: () => favorites.toggle(kind, id),
          ),
        );
      },
    );
  }
}
