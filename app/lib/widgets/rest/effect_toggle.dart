import 'package:flutter/material.dart';

import '../../controllers/effects_controller.dart';
import '../../i18n/i18n.dart';
import '../../theme.dart';

/// 효과음 켜기 · 끄기 (웹 EffectToggle). 귤 까기 · 숨 고르기가 같은 [EffectsController] 를 씁니다.
class EffectToggle extends StatelessWidget {
  const EffectToggle({super.key, required this.controller});
  final EffectsController controller;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Semantics(
        toggled: controller.on,
        child: TextButton.icon(
          onPressed: controller.toggle,
          icon: Icon(controller.on ? Icons.volume_up_outlined : Icons.volume_off_outlined, size: 16),
          label: Text(s.t(controller.on ? 'rest.sfx.on' : 'rest.sfx.off'), style: const TextStyle(fontSize: 12)),
          style: TextButton.styleFrom(foregroundColor: AppColors.muted),
        ),
      ),
    );
  }
}
