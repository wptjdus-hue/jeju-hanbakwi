/// 서비스 이름과 바뀌지 않는 값. 웹의 web/src/lib/brand.ts 와 같습니다.
/// 화면에 보이는 문구는 언어를 바꿀 수 있도록 번역 사전(assets/i18n, 키 brand.* · nav.*)에 있습니다.
class Brand {
  // 귤멍: 불멍 · 물멍처럼 "귤 한 알 까 놓고 멍하니 쉬기". 제주(감귤)와 쉼(웰니스)이 두 글자에 함께 들어 있습니다.
  static const String name = '귤멍';

  /// 홈 표지에 보이는 만든 사람 이름
  static const String author = 'Seoyeon';
}
