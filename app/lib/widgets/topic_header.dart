import 'package:flutter/material.dart';

import '../i18n/i18n.dart';
import '../links.dart';
import '../theme.dart';

/// 과제가 요구한 "학습용" 표시. 주제 화면이라면 어디서든 같은 모양으로 보입니다.
class LearningNotice extends StatelessWidget {
  const LearningNotice({super.key, this.text});
  final String? text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(text ?? I18n.of(context).t('common.notice'),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.muted)),
    );
  }
}

/// 내 주제 화면의 머리. 웹의 TopicHeader 와 같은 순서입니다:
/// 주제 표시 → 질문 → 학습용 표시 → 접어 둔 조건 → 화면 이름 (+ 버튼들)
class TopicHeader extends StatelessWidget {
  const TopicHeader({super.key, required this.title, this.notice, this.official, this.actions = const []});
  final String title;
  final String? notice;

  /// 공식 출처 주소(서버 /wellness/meta). 서버를 못 불러왔으면 null → 조건 묶음은 빼고 그립니다.
  final String? official;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(AppRadius.pill)),
                    child: Text(s.t('topic.badge'),
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 6),
                  Text(s.t('topic.field'),
                      style: const TextStyle(color: AppColors.secondary, fontSize: 12, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 10),
                Text(s.t('topic.question'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                const SizedBox(height: 10),
                LearningNotice(text: notice),
                if (official != null) _Brief(official: official!),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ],
    );
  }
}

/// 내가 정한 조건. 본문을 가리지 않게 접어 두고, 눌러서 폅니다.
class _Brief extends StatelessWidget {
  const _Brief({required this.official});
  final String official;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 84, child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
            Expanded(child: Text(value, style: const TextStyle(fontSize: 13, color: AppColors.muted))),
          ]),
        );
    return Theme(
      // ExpansionTile 의 위아래 선을 없앱니다.
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        title: Text(s.t('topic.show_brief'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.secondary)),
        children: [
          row(s.t('topic.row_topic'), s.t('topic.title')),
          row(s.t('topic.row_target'), s.t('topic.target')),
          row(s.t('topic.row_scope'), s.t('topic.scope')),
          row(s.t('topic.row_story'), s.t('topic.story')),
          Row(children: [
            SizedBox(
                width: 84,
                child: Text(s.t('topic.row_official'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
            Expanded(
              child: InkWell(
                onTap: () => openLink(official),
                child: Text(s.t('topic.official_link'),
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.secondary, decoration: TextDecoration.underline)),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
