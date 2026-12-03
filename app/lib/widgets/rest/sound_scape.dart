import 'package:flutter/material.dart';

import '../../controllers/sound_controller.dart';
import '../../i18n/i18n.dart';
import '../../sound.dart';
import '../../theme.dart';

/// 제주 소리 (웹 SoundScape): 시냇물 · 숲 새소리 · 물방울 중 하나를 틀고, 소리 크기를 조절합니다.
/// 무엇을 트는지는 [SoundController] 가 맡습니다(화면을 떠나면 소리도 꺼짐).
class SoundScape extends StatelessWidget {
  const SoundScape({super.key, required this.controller});
  final SoundController controller;

  static const _icons = {SoundKind.wave: Icons.waves, SoundKind.wind: Icons.air, SoundKind.rain: Icons.water_drop_outlined};

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kind in SoundKind.values)
                FilterChip(
                  avatar: Icon(_icons[kind], size: 18, color: controller.playing == kind ? Colors.white : AppColors.secondary),
                  label: Text(s.t('rest.sound.${kind.name}')),
                  selected: controller.playing == kind,
                  showCheckmark: false,
                  selectedColor: AppColors.secondary,
                  labelStyle: TextStyle(
                    color: controller.playing == kind ? Colors.white : AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => controller.choose(kind),
                ),
              ActionChip(
                avatar: const Icon(Icons.volume_off_outlined, size: 18),
                label: Text(s.t('rest.sound.off')),
                onPressed: controller.playing == null ? null : controller.off,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Row(
              children: [
                const Icon(Icons.volume_down, color: AppColors.muted),
                Expanded(
                  child: Slider(
                    value: controller.volume,
                    activeColor: AppColors.secondary,
                    label: s.t('rest.sound.volume'),
                    semanticFormatterCallback: (v) => '${s.t('rest.sound.volume')} ${(v * 100).round()}%',
                    onChanged: controller.setVolume,
                  ),
                ),
                const Icon(Icons.volume_up, color: AppColors.muted),
              ],
            ),
          ),
          Text(
            controller.failed ? s.t('app.sound_failed') : s.t('app.sound_hint'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: controller.failed ? AppColors.danger : AppColors.muted),
          ),
        ],
      ),
    );
  }
}
