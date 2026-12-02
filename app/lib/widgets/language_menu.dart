import 'package:flutter/material.dart';

import '../i18n/i18n.dart';
import '../theme.dart';

/// 오른쪽 위 언어 고르기: 한국어 · English · 简体中文 · 日本語 (웹의 LanguageSwitcher)
class LanguageMenu extends StatelessWidget {
  const LanguageMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = I18n.controllerOf(context);
    return PopupMenuButton<Lang>(
      tooltip: controller.strings.t('lang.label'),
      initialValue: controller.lang,
      onSelected: controller.setLang,
      itemBuilder: (context) => [
        for (final lang in Lang.values) PopupMenuItem(value: lang, child: Text(lang.label)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.language, size: 18, color: AppColors.muted),
          const SizedBox(width: 4),
          Text(controller.lang.label, style: const TextStyle(fontWeight: FontWeight.w700)),
          const Icon(Icons.arrow_drop_down, size: 18),
        ]),
      ),
    );
  }
}
