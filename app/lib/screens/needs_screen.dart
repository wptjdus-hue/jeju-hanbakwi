import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/needs_controller.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../models/wellness.dart';
import '../motion.dart';
import '../theme.dart';
import '../widgets/card_layouts.dart';
import '../widgets/choice_row.dart';
import '../widgets/level_slider.dart';
import '../widgets/motion.dart';
import '../widgets/state_views.dart';
import '../widgets/wellness_cards.dart';
import '../widgets/gradient_header.dart';
import 'places_screen.dart';
import 'products_screen.dart';
import 'stays_screen.dart';
import 'care_screen.dart';

/// 나에게 필요한 쉼 찾기 (웹 /needs):
/// ① 몸 · 마음 · 관계 질문 8개 → ② 쉼 유형 · 상태 막대 → ③ 혼자 하는 쉼 · 함께 하는 쉼 → ④ 이 결과로 하루 코스 만들기
/// 답변은 서버에 저장되지 않고, 추천 계산에만 쓰입니다.
class NeedsScreen extends StatefulWidget {
  const NeedsScreen({super.key});

  @override
  State<NeedsScreen> createState() => _NeedsScreenState();
}

class _NeedsScreenState extends State<NeedsScreen> {
  late final NeedsController _needs = NeedsController(AppScope.of(context).api);
  final _resultKey = GlobalKey();

  @override
  void dispose() {
    _needs.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await _needs.submit();
    // 결과가 그려진 다음 그쪽으로 내려갑니다.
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
    return ListenableBuilder(
      listenable: _needs,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          CenteredBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GradientHeader(
                  colors: AppColors.needsHeader,
                  icon: Icons.search,
                  kicker: s.t('topic.title'),
                  title: s.t('needs.h1'),
                  lead: s.t('needs.lead'),
                  badge: '🔒 ${s.t('needs.privacy')}',
                ),
                const SizedBox(height: 20),
                for (final group in needsGroups) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${group.emoji} ${s.t(group.key)}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        for (final q in group.questions)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: LevelSlider(
                              label: s.t('needs.q.$q'),
                              words: s.words('needs.w.$q'),
                              value: _needs.answer(q),
                              color: AppColors.violet,
                              onChanged: (v) => _needs.setAnswer(q, v),
                            ),
                          ),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                LabeledRow(
                  label: s.t('needs.season'),
                  child: ChoiceRow<String?>(
                    scroll: false,
                    options: [ChoiceOption(null, s.t('common.any')), for (final x in seasons) ChoiceOption(x, s.label('season', x))],
                    selected: _needs.form.season,
                    onSelected: _needs.setSeason,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(spacing: 10, runSpacing: 10, children: [
                  FilledButton.icon(
                    onPressed: _needs.loading ? null : _submit,
                    icon: _needs.loading
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.search),
                    label: Text(_needs.loading ? s.t('needs.finding') : s.t('needs.find')),
                  ),
                  OutlinedButton.icon(
                    onPressed: _needs.reset,
                    icon: const Icon(Icons.restart_alt, size: 18),
                    label: Text(s.t('common.reset')),
                  ),
                ]),
                if (_needs.error != null) ...[
                  const SizedBox(height: 16),
                  ErrorView(message: errorText(s, _needs.error), onRetry: _submit),
                ],
                if (_needs.result != null) ...[
                  const SizedBox(height: 24),
                  _NeedsResultView(key: _resultKey, result: _needs.result!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NeedsResultView extends StatelessWidget {
  const _NeedsResultView({super.key, required this.result});
  final NeedsResult result;

  static const _gaugeKeys = ['body', 'mind', 'connect'];

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final shell = AppScope.of(context).shell;
    const gap = SizedBox(height: 18);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 마음이 많이 무거울 때만: 상담 전화 안내를 맨 위에
        if (result.care) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.violetSoft,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.violet.withValues(alpha: 0.25)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('🤝 ${s.t('needs.care_title')}',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.violet)),
              const SizedBox(height: 6),
              Text(s.t('needs.care_message'), style: const TextStyle(color: AppColors.violet)),
              const SizedBox(height: 6),
              for (final c in [s.t('needs.care_crisis'), s.t('needs.care_suicide')])
                Text('☎ $c', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.violet)),
              // 가까운 공공 상담센터 · 누르면 바로 거는 전화까지 한 번에 (웹과 같음)
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: AppColors.violet),
                onPressed: () => CareScreen.open(context),
                child: Text('${s.t('needs.care_more')} →',
                    style: const TextStyle(fontWeight: FontWeight.w800, decoration: TextDecoration.underline)),
              ),
            ]),
          ),
          gap,
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.t('needs.result_kicker'), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.muted)),
              const SizedBox(height: 4),
              Text('${result.typeEmoji} ${s.t('needs.type.${result.typeId}')}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(s.t('needs.desc.${result.typeId}')),
              const SizedBox(height: 14),
              for (var i = 0; i < result.gauges.length; i++)
                _Gauge(gauge: result.gauges[i], keyName: i < 3 ? _gaugeKeys[i] : null, index: i),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (var i = 0; i < result.understood.length; i++)
                    Text('· ${s.server(i < result.understoodCodes.length ? result.understoodCodes[i] : null, result.understood[i])}',
                        style: const TextStyle(fontSize: 14)),
                ]),
              ),
            ]),
          ),
        ),
        gap,
        _PickColumn(title: s.t('needs.col_solo'), hint: s.t('needs.col_solo_hint'), icon: Icons.person_outline, picks: result.solo),
        gap,
        _PickColumn(
            title: s.t('needs.col_together'), hint: s.t('needs.col_together_hint'), icon: Icons.groups_outlined, picks: result.together),
        // 집에서 이어 가는 웰니스: 컨디션에 맞춘 제품
        if (result.products.isNotEmpty) ...[
          gap,
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.fuchsiaSoft,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SectionTitle(
                s.t('needs.products_title'),
                subtitle: s.t('needs.products_hint'),
                trailing: TextButton(onPressed: () => ProductsScreen.open(context), child: Text('${s.t('needs.to_products')} →')),
              ),
              const SizedBox(height: 10),
              CardGrid(children: [
                for (final pick in result.products)
                  ProductCard(
                    product: pick.item,
                    reason: s.server(pick.reasonCode, pick.reason, {
                      ...pick.reasonParams,
                      'benefit': pick.reasonParams['benefit'] == null ? '' : s.label('benefit', pick.reasonParams['benefit']!),
                    }),
                  ),
              ]),
              const SizedBox(height: 8),
              Text(s.t('products.notice'), style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            ]),
          ),
        ],
        gap,
        Wrap(spacing: 10, runSpacing: 10, children: [
          FilledButton.icon(
            onPressed: () => shell.goCourse(hint: result.courseHint),
            icon: const Icon(Icons.arrow_forward),
            label: Text(s.t('needs.to_course')),
          ),
          OutlinedButton(onPressed: () => StaysScreen.open(context), child: Text(s.t('wellness.to_stays'))),
          OutlinedButton(onPressed: () => PlacesScreen.open(context), child: Text(s.t('needs.to_places'))),
        ]),
        gap,
        NoteBox(s.t('needs.notice')),
      ],
    );
  }
}

class _Gauge extends StatelessWidget {
  const _Gauge({required this.gauge, required this.keyName, required this.index});
  final NeedsGauge gauge;
  final int index; // 막대마다 0.15초씩 늦게 차오르게
  final String? keyName; // body · mind · connect — 사전에 이름이 있으면 지금 언어로

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final name = keyName == null ? gauge.label : s.t('needs.gauge.$keyName');
    final hint = keyName == null ? gauge.hint : s.t('needs.gauge.${keyName}_hint');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w700))),
          Text('${gauge.value}', style: const TextStyle(color: AppColors.muted)),
        ]),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          // 0 에서 제 값까지 차오름 (웹 gauge-fill)
          child: GaugeBar(
            value: gauge.value.clamp(0, 100) / 100,
            delay: gaugeDelay(index),
            color: AppColors.violet,
            background: AppColors.line,
            semanticsLabel: '$name ${gauge.value}',
          ),
        ),
        Text(hint, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
      ]),
    );
  }
}

/// 혼자 하는 쉼 / 함께 하는 쉼 한 묶음: 고른 이유 + 프로그램 카드
class _PickColumn extends StatelessWidget {
  const _PickColumn({required this.title, required this.hint, required this.icon, required this.picks});
  final String title;
  final String hint;
  final IconData icon;
  final List<Pick<WellnessProgram>> picks;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);

    // 서버가 보낸 이유 코드를 지금 언어로. 효과 이름 · 몸 쓰는 정도도 지금 언어로 바꿔 넣습니다.
    String reasonOf(Pick<WellnessProgram> pick) {
      final params = pick.reasonParams;
      final intensity = params['intensity'] == null ? '' : s.t('intensity.${params['intensity']}');
      return s.server(pick.reasonCode, pick.reason, {
        ...params,
        'benefit': params['benefit'] == null ? '' : s.label('benefit', params['benefit']!),
        'intensity': s.lang == Lang.en ? intensity.toLowerCase() : intensity,
      });
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, size: 20),
        const SizedBox(width: 6),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ]),
      Text(hint, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
      const SizedBox(height: 10),
      if (picks.isEmpty)
        Text(s.t('needs.col_empty'), style: const TextStyle(color: AppColors.muted))
      else
        CardGrid(children: [
          for (final pick in picks)
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('💜 ${reasonOf(pick)}', style: const TextStyle(fontSize: 13, color: AppColors.violet)),
              const SizedBox(height: 6),
              WellnessCard(program: pick.item),
            ]),
        ]),
    ]);
  }
}
