// 이제주몰 링크 · 제품 읽기 시험 (웹 mall.test.ts 와 같은 규칙)
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/format.dart';
import 'package:jeju_hanbakwi/models/wellness.dart';

void main() {
  test('이제주몰 https 주소만 링크로 쓴다', () {
    expect(safeMallUrl('https://mall.ejeju.net/goods/5441'), 'https://mall.ejeju.net/goods/5441');
    expect(safeMallUrl('http://mall.ejeju.net/goods/1'), isNull);
    expect(safeMallUrl('https://evil.example.com/mall.ejeju.net'), isNull);
    expect(safeMallUrl('javascript:alert(1)'), isNull);
    expect(safeMallUrl(null), isNull);
  });

  test('실제 제품은 판매 업체 · 공식몰 주소 · 확인한 날을 읽고, 샘플은 null', () {
    final base = {'id': 1, 'source_id': 'EJ1', 'kind': 'tea', 'title': 't', 'price': 9000};
    final real = WellnessProduct.fromJson({...base, 'brand': '더불어', 'buy_url': 'https://mall.ejeju.net/goods/1', 'checked_at': '2026-12-04'});
    expect(real.brand, '더불어');
    expect(real.checkedAt, '2026-12-04');
    final sample = WellnessProduct.fromJson(base);
    expect(sample.brand, isNull);
    expect(sample.buyUrl, isNull);
  });
}
