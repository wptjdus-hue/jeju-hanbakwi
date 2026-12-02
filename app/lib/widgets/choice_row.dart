import 'package:flutter/material.dart';

import '../i18n/i18n.dart';
import '../theme.dart';

/// 칩 하나의 값 · 이름 · 작은 설명. value 가 null 이면 "전체(상관없음)" 칩입니다.
class ChoiceOption<T> {
  final T value;
  final String label;
  final String? hint;
  final IconData? icon;
  const ChoiceOption(this.value, this.label, {this.hint, this.icon});
}

/// 하나만 고르는 칩 줄. [scroll] 이 true 면 가로로 밀어 보고, false 면 여러 줄로 감깁니다.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({super.key, required this.options, required this.selected, required this.onSelected, this.scroll = true});
  final List<ChoiceOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final chips = [
      for (final o in options)
        ChoiceChip(
          avatar: o.icon == null ? null : Icon(o.icon, size: 16, color: o.value == selected ? Colors.white : AppColors.ink),
          label: Text.rich(TextSpan(children: [
            TextSpan(text: o.label),
            if (o.hint != null) TextSpan(text: '  ${o.hint}', style: const TextStyle(fontSize: 12)),
          ])),
          selected: o.value == selected,
          onSelected: (_) => onSelected(o.value),
        ),
    ];
    if (!scroll) return Wrap(spacing: 8, runSpacing: 8, children: chips);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [for (final c in chips) Padding(padding: const EdgeInsets.only(right: 8), child: c)]),
    );
  }
}

/// "누구와 가나요?" 누구와든(또는 상관없음) · 혼자 · 단체. 목록 화면 · 홈 · 맞춤 코스가 같은 모양으로 씁니다.
class PartyChips extends StatelessWidget {
  const PartyChips({super.key, required this.value, required this.onChanged, this.allKey = 'common.anyone'});
  final String? value;
  final ValueChanged<String?> onChanged;
  final String allKey;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return ChoiceRow<String?>(
      scroll: false,
      selected: value,
      onSelected: onChanged,
      options: [
        ChoiceOption(null, s.t(allKey)),
        ChoiceOption('solo', s.t('party.solo'), hint: s.t('party.solo_hint'), icon: Icons.person_outline),
        ChoiceOption('group', s.t('party.group'), hint: s.t('party.group_hint'), icon: Icons.groups_outlined),
      ],
    );
  }
}

/// 칩 줄 위에 붙는 작은 제목
class LabeledRow extends StatelessWidget {
  const LabeledRow({super.key, required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}
