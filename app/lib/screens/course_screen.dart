import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/course_controller.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../links.dart';
import '../models/wellness.dart';
import '../theme.dart';
import '../widgets/card_layouts.dart';
import '../widgets/choice_row.dart';
import '../widgets/course_step_card.dart';
import '../widgets/gradient_header.dart';
import '../widgets/level_slider.dart';
import '../widgets/state_views.dart';
import '../widgets/wellness_cards.dart';

/// 나만의 웰니스 코스 (웹 /course): ① 컨디션 ② 좋아하는 쉼 → 서버가 짠 코스를 타임라인으로
class CourseScreen extends StatefulWidget {
  const CourseScreen({super.key});

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> {
  late final CourseController _course = AppScope.of(context).shell.course; // 쉼 찾기 결과를 넘겨받으려고 탭 틀이 가집니다
  final _resultKey = GlobalKey();
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _course.loadMeta(); // 공식 출처 링크. 서버가 꺼져 있어도 폼은 그대로 쓸 수 있습니다.
  }

  Future<void> _submit() async {
    await _course.submit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _resultKey.currentContext;
      if (target != null && target.mounted) {
        Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 400));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final shell = AppScope.of(context).shell;
    return ListenableBuilder(
      listenable: _course,
      builder: (context, _) {
        final form = _course.form;
        List<String> words(String key) => s.words('course.${key}_words');
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            CenteredBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GradientHeader(
                    colors: AppColors.courseHeader,
                    icon: Icons.spa_outlined,
                    kicker: s.t('topic.title'),
                    title: s.t('course.h1'),
                    lead: s.t('course.lead'),
                  ),
                  const SizedBox(height: 14),
                  // 쉼 찾기에서 넘어왔으면 안내, 아니면 쉼 찾기로 가는 길
                  InkWell(
                    onTap: _course.fromNeeds ? null : () => shell.go(AppTab.needs),
                    child: NoteBox(
                      _course.fromChat
                          ? s.t('course.from_chat')
                          : _course.fromNeeds
                              ? s.t('course.from_needs')
                              : s.t('course.to_needs'),
                      color: AppColors.violetSoft,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // ① 컨디션
                  _Section(
                    title: '① ${s.t('course.step1')}',
                    children: [
                      for (final (key, value) in [
                        ('energy', form.energy),
                        ('stress', form.stress),
                        ('sleep', form.sleep),
                      ])
                        LevelSlider(
                          label: s.t('course.$key'),
                          words: words(key),
                          value: value,
                          onChanged: (v) => _course.update(switch (key) {
                            'energy' => form.copyWith(energy: v),
                            'stress' => form.copyWith(stress: v),
                            _ => form.copyWith(sleep: v),
                          }),
                        ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: form.easyWalk,
                        onChanged: (v) => _course.update(form.copyWith(easyWalk: v ?? false)),
                        title: Text(s.t('course.easy_walk'), style: const TextStyle(fontSize: 14)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // ② 좋아하는 쉼
                  _Section(
                    title: '② ${s.t('course.step2')}',
                    children: [
                      LabeledRow(
                        label: s.t('course.who'),
                        child: PartyChips(
                          value: form.party,
                          allKey: 'common.any',
                          onChanged: (v) => _course.update(form.withParty(v)),
                        ),
                      ),
                      LabeledRow(
                        label: s.t('course.like'),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in wellnessCategories)
                              FilterChip(
                                // 고른 칩은 바탕이 진한 초록이라 글자를 흰색으로 (테마 기본 글자색은 진한 색)
                                label: Text(
                                  s.t('category.$c'),
                                  style: TextStyle(
                                    fontFamily: 'Pretendard',
                                    fontSize: 14,
                                    color: form.prefer.contains(c) ? Colors.white : AppColors.ink,
                                  ),
                                ),
                                selected: form.prefer.contains(c),
                                onSelected: (_) => _course.toggle(c, prefer: true),
                              ),
                          ],
                        ),
                      ),
                      LabeledRow(
                        label: s.t('course.avoid'),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in wellnessCategories)
                              FilterChip(
                                label: Text(
                                  s.t('category.$c'),
                                  style: TextStyle(
                                    fontFamily: 'Pretendard',
                                    fontSize: 14,
                                    color: form.avoid.contains(c) ? Colors.white : AppColors.ink,
                                    decoration: form.avoid.contains(c) ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                                selectedColor: AppColors.ink,
                                selected: form.avoid.contains(c),
                                onSelected: (_) => _course.toggle(c, prefer: false),
                              ),
                          ],
                        ),
                      ),
                      LabeledRow(
                        label: s.t('course.season'),
                        child: ChoiceRow<String?>(
                          scroll: false,
                          options: [
                            ChoiceOption(null, s.t('common.any')),
                            for (final x in seasons) ChoiceOption(x, s.label('season', x)),
                          ],
                          selected: form.season,
                          onSelected: (v) => _course.update(form.withSeason(v)),
                        ),
                      ),
                      LabeledRow(
                        label: s.t('course.length'),
                        child: ChoiceRow<String>(
                          scroll: false,
                          options: [
                            for (final l in courseLengths)
                              ChoiceOption(l, s.t('course.len_$l'), hint: s.t('course.len_${l}_hint')),
                          ],
                          selected: form.length,
                          onSelected: (v) => _course.update(form.copyWith(length: v)),
                        ),
                      ),
                      LabeledRow(
                        label: s.t('course.budget'),
                        child: ChoiceRow<int?>(
                          scroll: false,
                          options: [
                            for (final b in budgets)
                              ChoiceOption(b, b == null ? s.t('course.budget_none') : s.price(b)),
                          ],
                          selected: form.budget,
                          onSelected: (v) => _course.update(form.withBudget(v)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: _course.loading ? null : _submit,
                        icon: _course.loading
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.auto_awesome),
                        label: Text(_course.loading ? s.t('course.making') : s.t('course.make')),
                      ),
                      OutlinedButton.icon(
                        onPressed: _course.reset,
                        icon: const Icon(Icons.restart_alt, size: 18),
                        label: Text(s.t('common.reset')),
                      ),
                    ],
                  ),
                  if (_course.error != null) ...[
                    const SizedBox(height: 16),
                    ErrorView(message: errorText(s, _course.error), onRetry: _submit),
                  ],
                  if (_course.course != null) ...[
                    const SizedBox(height: 24),
                    _CourseResult(key: _resultKey, course: _course.course!, official: _course.official),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // 넓은 화면에서도 내용 길이와 상관없이 가로를 꽉 채웁니다.
    return SizedBox(
      width: double.infinity,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              for (final c in children) Padding(padding: const EdgeInsets.only(top: 14), child: c),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourseResult extends StatelessWidget {
  const _CourseResult({super.key, required this.course, required this.official});
  final Course course;
  final String? official;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    const gap = SizedBox(height: 18);
    String codeAt(List<String> codes, int i) => i < codes.length ? codes[i] : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.t('course.result', {'n': course.steps.length}),
          style: AppText.section,
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.emeraldSoft,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.t('course.understood'),
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.emerald),
              ),
              const SizedBox(height: 4),
              for (var i = 0; i < course.understood.length; i++)
                Text('· ${s.server(codeAt(course.understoodCodes, i), course.understood[i])}'),
            ],
          ),
        ),
        gap,
        if (course.steps.isEmpty)
          Text(s.t('course.empty'), style: const TextStyle(color: AppColors.muted))
        else
          for (var i = 0; i < course.steps.length; i++)
            CourseStepCard(step: course.steps[i], isLast: i == course.steps.length - 1),
        if (course.meals.isNotEmpty) ...[
          Text(s.t('course.meals_title'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          CardGrid(
            children: [
              for (final meal in course.meals)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                              ),
                              child: Text(
                                meal.whenCode == null
                                    ? meal.when
                                    : s.label('meal.when', meal.whenCode!.split('.').last),
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          TextSpan(
                            text:
                                '${s.server(meal.reasonCode, meal.reason)} · ${s.t('course.meal_distance', {'km': meal.moveKm})}',
                            style: const TextStyle(fontSize: 13, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    PlaceCard(place: meal.place),
                  ],
                ),
            ],
          ),
          gap,
        ],
        Row(
          children: [
            Expanded(
              child: _Total(label: s.t('course.total_price'), value: s.price(course.totalPrice)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Total(label: s.t('course.total_move'), value: '${course.totalMoveKm}km'),
            ),
          ],
        ),
        if (course.priceUnknown > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(s.t('course.price_unknown', {'n': '${course.priceUnknown}'}),
                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ),
        gap,
        for (var i = 0; i < course.tips.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              'ⓘ ${s.server(codeAt(course.tipCodes, i), course.tips[i])}',
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ),
        const SizedBox(height: 8),
        NoteBox(s.t('course.notice')),
        if (official != null)
          TextButton(
            onPressed: () => openLink(official!),
            child: Text(
              '${s.t('course.official')} ${s.t('course.official_link')}',
              style: const TextStyle(color: AppColors.secondary, decoration: TextDecoration.underline),
            ),
          ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        ],
      ),
    ),
  );
}
