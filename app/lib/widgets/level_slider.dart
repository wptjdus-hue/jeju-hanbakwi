import 'package:flutter/material.dart';

import '../theme.dart';

/// 1~5 슬라이더. 숫자만 보지 않도록 값마다 짧은 말([words] 다섯 개)을 붙입니다.
/// 쉼 찾기(보라)와 맞춤 코스(주황)가 같은 모양으로 씁니다.
class LevelSlider extends StatelessWidget {
  const LevelSlider({
    super.key,
    required this.label,
    required this.words,
    required this.value,
    required this.onChanged,
    this.color = AppColors.primary,
  });

  final String label;
  final List<String> words; // 1~5 각각의 말
  final int value;
  final ValueChanged<int> onChanged;
  final Color color;

  @override
  Widget build(BuildContext context) {
    String word(int i) => (i >= 0 && i < words.length) ? words[i] : '';
    const small = TextStyle(fontSize: 11, color: AppColors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
            Text(word(value - 1), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            thumbColor: color,
            inactiveTrackColor: color.withValues(alpha: 0.18),
          ),
          child: Slider(
            value: value.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            label: word(value - 1),
            semanticFormatterCallback: (v) => word(v.round() - 1),
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        Row(children: [Text(word(0), style: small), const Spacer(), Text(word(4), style: small)]),
      ],
    );
  }
}
