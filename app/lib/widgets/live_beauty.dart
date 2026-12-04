import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../links.dart';
import '../models/wellness.dart';
import '../theme.dart';
import 'badges.dart';
import 'card_layouts.dart';
import 'state_views.dart';

/// 지도에서 찾은 근처 에스테틱 · 피부관리 (웹 components/LiveBeauty.tsx): 카카오맵을 요청마다 실시간으로 찾은 결과.
/// 카카오 약관상 서버도 이 화면도 저장하지 않습니다(화면을 닫으면 사라지고 다시 열면 다시 찾음).
class LiveBeautySection extends StatefulWidget {
  const LiveBeautySection({super.key});

  @override
  State<LiveBeautySection> createState() => _LiveBeautySectionState();
}

class _LiveBeautySectionState extends State<LiveBeautySection> {
  List<LivePlace> _items = [];
  int _page = 0;
  bool _hasMore = false;
  bool _available = true;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load(1));
  }

  Future<void> _load(int page) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await AppScope.of(context).api.listBeautyLive(page: page);
      if (!mounted) return;
      setState(() {
        _items = page == 1 ? r.items : mergePlaces(_items, r.items);
        _page = page;
        _hasMore = r.hasMore;
        _available = r.available;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final Widget body;
    if (_loading && _items.isEmpty) {
      body = LoadingView(message: s.t('live.loading'));
    } else if (!_available) {
      body = NoteBox(s.t('live.unavailable'));
    } else if (_error != null && _items.isEmpty) {
      body = ErrorView(message: errorText(s, _error), onRetry: () => _load(1));
    } else if (_items.isEmpty) {
      body = Text(s.t('live.empty'), style: const TextStyle(color: AppColors.muted));
    } else {
      body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CardGrid(children: [for (final p in _items) _PlaceCard(place: p)]),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(errorText(s, _error), style: const TextStyle(fontSize: 13, color: AppColors.danger)),
        ],
        if (_hasMore) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _loading ? null : () => _load(_page + 1),
            child: Text(_loading ? s.t('live.loading') : s.t('live.more')),
          ),
        ],
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Divider(height: 40),
      SectionTitle(s.t('live.title'), subtitle: s.t('live.lead')),
      const SizedBox(height: 12),
      body,
      const SizedBox(height: 12),
      Text(s.t('live.credit'), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
    ]);
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place});
  final LivePlace place;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final p = place;
    final url = safeKakaoUrl(p.url);
    final phone = p.phone;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Pill(p.category.isEmpty ? s.t('live.kind') : p.category,
                color: AppColors.plum, background: AppColors.violetSoft),
            const SizedBox(height: 6),
            Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 4),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.place_outlined, size: 14, color: AppColors.muted),
              const SizedBox(width: 3),
              Expanded(child: Text(p.address, style: const TextStyle(fontSize: 13, color: AppColors.muted))),
            ]),
            const SizedBox(height: 6),
            Wrap(spacing: 16, runSpacing: 4, children: [
              if (phone != null && phone.isNotEmpty)
                InkWell(
                  onTap: () => openLink('tel:${phone.replaceAll(RegExp(r'[^0-9+]'), '')}'),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.phone_outlined, size: 14, color: AppColors.secondary),
                    const SizedBox(width: 3),
                    Text(phone, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.secondary)),
                  ]),
                ),
              if (url != null)
                InkWell(
                  onTap: () => openLink(url),
                  child: Text(s.t('live.open'),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.secondary)),
                ),
            ]),
          ],
        ),
      ),
    );
  }
}
