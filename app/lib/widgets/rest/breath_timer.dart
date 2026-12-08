import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../controllers/effects_controller.dart';
import '../../i18n/i18n.dart';
import '../../motion.dart';
import '../../rest.dart';
import '../../theme.dart';
import '../choice_row.dart';
import 'effect_toggle.dart';

/// 숨 고르기 타이머 (웹 BreathTimer): 1 · 3 · 5분 중에 고르면, 그동안 큰 원과 함께 숨을 쉽니다(4초 들이쉬고 6초 내쉬기).
/// 시간은 화면이 그려질 때마다 받는 Ticker 로 셉니다 → 시험에서 시간을 앞당겨 확인할 수 있습니다.
/// 끝나면 살짝 진동으로 알려 줍니다(눈을 감고 있어도 알 수 있게).
/// [effects] 가 있으면 들이쉴 때 올라가고 내쉴 때 내려가는 부드러운 소리가 같은 박자로 납니다.
class BreathTimer extends StatefulWidget {
  const BreathTimer({super.key, this.effects});
  final EffectsController? effects;

  @override
  State<BreathTimer> createState() => _BreathTimerState();
}

class _BreathTimerState extends State<BreathTimer> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  int _minutes = 3;
  bool _running = false;
  double _elapsed = 0; // 초
  int? _finished; // 끝낸 분

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick); // initState 에서 만들어야 화면을 닫을 때(dispose) 안전합니다
  }

  void _onTick(Duration elapsed) {
    final seconds = elapsed.inMilliseconds / 1000;
    if (seconds >= _minutes * 60) {
      _ticker.stop();
      widget.effects?.stopBreath();
      HapticFeedback.mediumImpact();
      setState(() {
        _running = false;
        _finished = _minutes;
      });
      return;
    }
    setState(() => _elapsed = seconds);
  }

  void _start() {
    setState(() {
      _running = true;
      _elapsed = 0;
      _finished = null;
    });
    _ticker.start();
    widget.effects?.startBreath();
  }

  void _stop() {
    _ticker.stop();
    widget.effects?.stopBreath();
    setState(() => _running = false);
  }

  @override
  void dispose() {
    if (_running) widget.effects?.stopBreath();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final remaining = _running ? _minutes * 60 - _elapsed : _minutes * 60.0;
    // 움직임 줄이기를 켰으면 원은 그대로 두고 글자만 바뀝니다
    final scale = _running && !reduced ? breathScale((_elapsed % breathCycle) / breathCycle) : 0.86;
    return Column(
      children: [
        IgnorePointer(
          ignoring: _running,
          child: Opacity(
            opacity: _running ? 0.5 : 1,
            child: ChoiceRow<int>(
              scroll: false,
              options: [for (final m in breathMinutes) ChoiceOption(m, s.t('rest.breath.minutes', {'n': m}))],
              selected: _minutes,
              onSelected: (m) => setState(() => _minutes = m),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: scale,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.15),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
                  ),
                ),
              ),
              Transform.scale(
                scale: scale * 0.7,
                child: Container(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.primary.withValues(alpha: 0.2)),
                ),
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  _running ? (isInhale(_elapsed) ? s.t('hero.inhale') : s.t('hero.exhale')) : formatTime(remaining),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 3, color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
        if (_running)
          Text(s.t('rest.breath.remaining', {'time': formatTime(remaining)}), style: const TextStyle(color: AppColors.muted)),
        if (_finished != null && !_running)
          Text(s.t('rest.breath.done', {'n': _finished!}),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
        const SizedBox(height: 12),
        _running
            ? OutlinedButton.icon(onPressed: _stop, icon: const Icon(Icons.stop, size: 18), label: Text(s.t('rest.breath.stop')))
            : FilledButton.icon(
                onPressed: _start, icon: const Icon(Icons.play_arrow, size: 18), label: Text(s.t('rest.breath.start'))),
        const SizedBox(height: 8),
        Text(s.t('rest.breath.hint'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        if (widget.effects != null) EffectToggle(controller: widget.effects!),
      ],
    );
  }
}
