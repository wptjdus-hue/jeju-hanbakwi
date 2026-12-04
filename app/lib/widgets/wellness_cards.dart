// 내 주제 카드 네 가지: 웰니스 프로그램 · 숙소 · 카페/식당 · 집에서 쓰는 제품.
// 웹의 WellnessCard · StayCard · PlaceCard · ProductCard 와 같은 내용을 같은 순서로 보여 줍니다.
// 카드는 '사진 → 한 줄(분류 · 지역 · 별점) → 이름 → 소개 한 줄 → 아래 줄(시간·움직임 또는 지도 · 가격)'만.
// 난이도 · 혼자/단체 · 단체 안내 · 효과 해시태그는 상세 화면과 거르기 칩에서 봅니다 (웹 2026-12-02 정리와 같음).
// 글자는 지금 언어로: 이름 · 소개는 데이터 번역(contentOf), 분류 · 난이도 · 시간 · 가격은 사전으로.

import 'package:flutter/material.dart';

import '../format.dart';
import '../i18n/i18n.dart';
import '../links.dart';
import '../models/wellness.dart';
import '../screens/stay_detail_screen.dart';
import '../screens/wellness_detail_screen.dart';
import '../theme.dart';
import 'add_to_cart_button.dart';
import 'badges.dart';
import 'favorite_button.dart';
import 'motion.dart';
import 'net_image.dart';

/// 프로그램 이름 · 부제 · 소개를 지금 언어로 (번역이 없으면 한국어)
({String title, String sub, String overview}) programText(Strings s, WellnessProgram p) {
  final c = s.contentOf('programs', p.sourceId);
  return (title: c?.title ?? p.title, sub: c?.sub ?? p.program, overview: c?.overview ?? p.overview);
}

/// 숙소 이름 · 종류 · 소개 · 편의시설을 지금 언어로
({String title, String type, String overview, List<String> amenities}) stayText(Strings s, WellnessStay st) {
  final c = s.contentOf('stays', st.sourceId);
  final extra = c?.extra;
  return (
    title: c?.title ?? st.title,
    type: c?.sub ?? st.stayType,
    overview: c?.overview ?? st.overview,
    amenities: (extra != null && extra.length == st.amenities.length) ? extra : st.amenities,
  );
}

const _muted = TextStyle(fontSize: 13, color: AppColors.muted);
const _title = TextStyle(fontWeight: FontWeight.w700, fontSize: 16);

/// 카드 윗줄: 표시 · 짧은 주소 · 별점
class _TopLine extends StatelessWidget {
  const _TopLine({required this.badge, this.address, this.rating});
  final Widget badge;
  final String? address;
  final double? rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(child: badge),
        const SizedBox(width: 6),
        Expanded(
          child: Text(address == null ? '' : shortAddress(address!),
              maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ),
        RatingText(rating),
      ],
    );
  }
}

/// 카드 틀: 사진 + 아래 내용. 누르면 [onTap]. 누를 수 있는 카드만 마우스를 올리면 들립니다.
class _CardShell extends StatelessWidget {
  const _CardShell({required this.image, required this.children, this.onTap, this.favorite});
  final Widget image;
  /// 사진 오른쪽 위에 뜨는 하트 버튼
  final Widget? favorite;
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return _card(false);
    return LiftOnHover(builder: (context, hovered) => _card(hovered));
  }

  Widget _card(bool hovered) {
    final body = InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ZoomOnHover(hovered: hovered, child: image),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final c in children) Padding(padding: const EdgeInsets.only(bottom: 5), child: c)],
            ),
          ),
        ],
      ),
    );
    return Card(
      child: favorite == null ? body : Stack(children: [body, Positioned(top: 6, right: 6, child: favorite!)]),
    );
  }
}

/// "120,000원 / 1박" — 자리가 모자라면 말줄임
class _PriceText extends StatelessWidget {
  const _PriceText({required this.price, required this.unit});
  final String price;
  final String unit;

  @override
  Widget build(BuildContext context) => Flexible(
        child: Text.rich(
          TextSpan(children: [
            TextSpan(text: price, style: const TextStyle(fontWeight: FontWeight.w700)),
            // 요금을 모르면('현장 확인') '/ 1박' 같은 단위는 붙이지 않습니다
            if (unit.isNotEmpty) TextSpan(text: ' $unit', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ]),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
}

/// 웰니스 프로그램 카드 → 누르면 프로그램 상세
class WellnessCard extends StatelessWidget {
  const WellnessCard({super.key, required this.program});
  final WellnessProgram program;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final p = program;
    final text = programText(s, p);
    return _CardShell(
      onTap: () => WellnessDetailScreen.open(context, p.id),
      favorite: FavoriteButton(kind: 'program', id: p.id, title: text.title),
      image: NetImage(url: p.imageUrl, tone: toneForCategory(p.category)),
      children: [
        _TopLine(badge: Pill(s.t('category.${p.category}')), address: p.address, rating: p.rating),
        Text(text.title, style: _title),
        Text(text.overview, maxLines: 1, overflow: TextOverflow.ellipsis, style: _muted),
        Row(
          children: [
            const Icon(Icons.schedule, size: 14, color: AppColors.muted),
            const SizedBox(width: 3),
            Expanded(child: Text(dotJoin([s.duration(p.duration), s.t('intensity.${p.intensity}')]), style: _muted)),
            Text(s.price(p.price), style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ],
    );
  }
}

/// 웰니스 숙소 카드 → 누르면 숙소 상세
class StayCard extends StatelessWidget {
  const StayCard({super.key, required this.stay});
  final WellnessStay stay;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final text = stayText(s, stay);
    return _CardShell(
      onTap: () => StayDetailScreen.open(context, stay.id),
      favorite: FavoriteButton(kind: 'stay', id: stay.id, title: text.title),
      image: NetImage(url: stay.imageUrl, tone: toneForCategory(stay.category)),
      children: [
        _TopLine(
          badge: Pill(text.type, icon: Icons.bed_outlined, color: AppColors.amberDeep, background: AppColors.amberSoft),
          address: stay.address,
          rating: stay.rating,
        ),
        Text(text.title, style: _title),
        Text(text.overview, maxLines: 1, overflow: TextOverflow.ellipsis, style: _muted),
        Row(
          children: [
            const Icon(Icons.spa_outlined, size: 14, color: AppColors.secondary),
            const SizedBox(width: 3),
            Expanded(
              child: Text(s.t('common.program_count', {'n': stay.programIds.length}),
                  style: const TextStyle(fontSize: 13, color: AppColors.secondary)),
            ),
            _PriceText(price: s.price(stay.pricePerNight), unit: stay.pricePerNight == null ? '' : s.t('common.per_night')),
          ],
        ),
      ],
    );
  }
}

/// 웰니스 카페 · 식당 카드. 상세 화면 대신 구글 지도로 바로 엽니다(웹과 같음).
class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.place});
  final WellnessPlace place;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final p = place;
    final c = s.contentOf('places', p.sourceId);
    final map = mapsLink(p.lat, p.lng);
    final cafe = p.kind == 'cafe';
    return _CardShell(
      onTap: map == null ? null : () => openLink(map),
      favorite: FavoriteButton(kind: 'place', id: p.sourceId, title: c?.title ?? p.title),
      image: NetImage(url: p.imageUrl, tone: toneForCategory(p.category)),
      children: [
        _TopLine(
          badge: Pill(
            s.t('kind.${p.kind}'),
            icon: cafe ? Icons.local_cafe_outlined : Icons.restaurant_outlined,
            color: cafe ? AppColors.rose : AppColors.lime,
            background: cafe ? AppColors.roseSoft : AppColors.limeSoft,
          ),
          address: p.address,
          rating: p.rating,
        ),
        Text(c?.title ?? p.title, style: _title),
        // 대표 메뉴 한 줄 (소개 · 단체 안내는 웹처럼 카드에서 빼고, 구글 지도에서 봅니다)
        Text(c?.sub ?? p.menu, maxLines: 1, overflow: TextOverflow.ellipsis, style: _muted),
        Row(
          children: [
            if (map != null) ...[
              const Icon(Icons.place_outlined, size: 14, color: AppColors.secondary),
              const SizedBox(width: 3),
              Text(s.t('common.map'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.secondary)),
            ],
            const Spacer(),
            _PriceText(price: s.price(p.avgPrice), unit: p.avgPrice == null ? '' : s.t('common.per_person')),
          ],
        ),
      ],
    );
  }
}

/// 뷰티 · 스파 카드 (온천·스파 · 스파 숙소). 카페 · 식당처럼 누르면 구글 지도로 (웹 BeautyCard 와 같음).
class BeautyCard extends StatelessWidget {
  const BeautyCard({super.key, required this.shop});
  final WellnessBeauty shop;

  static const _icons = {'spa': Icons.hot_tub_outlined, 'stay': Icons.king_bed_outlined};

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final b = shop;
    final c = s.contentOf('beauty', b.sourceId);
    final map = mapsLink(b.lat, b.lng);
    return _CardShell(
      onTap: map == null ? null : () => openLink(map),
      favorite: FavoriteButton(kind: 'beauty', id: b.sourceId, title: c?.title ?? b.title),
      image: NetImage(url: b.imageUrl, tone: toneForCategory(b.category)),
      children: [
        _TopLine(
          badge: Pill(s.t('bkind.${b.kind}'),
              icon: _icons[b.kind] ?? Icons.spa_outlined, color: AppColors.plum, background: AppColors.violetSoft),
          address: b.address,
          rating: b.rating,
        ),
        Text(c?.title ?? b.title, style: _title),
        Text(c?.sub ?? b.menu, maxLines: 1, overflow: TextOverflow.ellipsis, style: _muted),
        Row(
          children: [
            // 실제 데이터는 관리 시간이 없어 그때는 시계 표시를 뺍니다
            if (b.duration.isNotEmpty) ...[
              const Icon(Icons.schedule, size: 14, color: AppColors.muted),
              const SizedBox(width: 3),
              Text(s.duration(b.duration), style: _muted),
            ],
            const Spacer(),
            _PriceText(price: s.price(b.price), unit: b.price == null ? '' : s.t('common.per_person')),
          ],
        ),
      ],
    );
  }
}

/// 집에서 이어 가는 웰니스 제품 카드 (학습용 샘플 · 구매 링크 없음). [reason] 은 쉼 찾기에서 고른 이유.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.reason});
  final WellnessProduct product;
  final String? reason;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final p = product;
    final c = s.contentOf('products', p.sourceId);
    final buy = safeMallUrl(p.buyUrl);
    return _CardShell(
      image: NetImage(url: p.imageUrl),
      onTap: buy == null ? null : () => openLink(buy), // 카드를 누르면 이제주몰 상세로
      children: [
        _TopLine(
          badge: Pill(s.t('pkind.${p.kind}'),
              icon: Icons.home_outlined, color: AppColors.fuchsia, background: AppColors.fuchsiaSoft),
          rating: p.rating,
        ),
        Text(c?.title ?? p.title, style: _title),
        if (p.brand != null) Text(p.brand!, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        if (reason != null) Text('💜 $reason', style: const TextStyle(fontSize: 13, color: AppColors.fuchsia)),
        Text(c?.overview ?? p.overview, maxLines: 1, overflow: TextOverflow.ellipsis, style: _muted),
        Text.rich(
          TextSpan(children: [
            TextSpan(text: s.t('products.how_to'), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
            TextSpan(text: ' · ${c?.sub ?? p.howTo}'),
          ]),
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        if (safeMallUrl(p.buyUrl) != null)
          Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            InkWell(
              onTap: () => openLink(safeMallUrl(p.buyUrl)!),
              child: Text(s.t('products.buy'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.secondary)),
            ),
            if (p.checkedAt != null) Text(s.t('products.checked', {'date': p.checkedAt!}), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ]),
        Row(
          children: [
            AddToCartButton(id: p.sourceId, title: c?.title ?? p.title),
            const SizedBox(width: 8),
            // 좁은 카드 · 긴 언어에서도 넘치지 않게 가격이 먼저 줄어듭니다
            Expanded(
              child: Text(s.price(p.price),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ],
    );
  }
}
