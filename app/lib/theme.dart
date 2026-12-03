import 'package:flutter/material.dart';

/// 디자인 토큰(docs/design.md). 이 값 몇 개만 바꾸면 브랜드 색이 통째로 바뀝니다.
class AppColors {
  // '숨 고르러, 제주' — 은은하고 차분하게: 깊은 숲 · 잔잔한 바다 · 현무암 · 아이보리 (웹 globals.css 와 같은 값).
  static const primary = Color(0xFF34584A); // 깊은 숲: 주요 버튼, 선택된 칩, 로고
  static const primaryDark = Color(0xFF284539); // 눌림
  static const secondary = Color(0xFF3E6E73); // 잔잔한 바다: 태그, 링크
  static const accent = Color(0xFFC98545); // 부드러운 감귤: 꼭 눈에 띄어야 하는 곳만 (지도 카페·식당 핀)
  static const accentDark = Color(0xFF8A5A2B); // 감귤 글씨 (밝은 바탕에서 읽히게)
  static const plum = Color(0xFF6F5D8A); // 마음 · 쉼 찾기의 은은한 보라
  static const ink = Color(0xFF23302B); // 본문 글자 (현무암)
  static const muted = Color(0xFF6E7671); // 보조 글자
  static const line = Color(0xFFE7E3DA); // 테두리
  static const sand = Color(0xFFF7F5F0); // 페이지 바탕 (아이보리)
  static const surface = Color(0xFFFFFEFB); // 카드 바탕 (따뜻한 흰색)

  // ---- 내 주제(웰니스) 화면의 강조 색. 쨍한 원색 대신 위 테마 색과 그 옅은 바탕을 씁니다 (웹과 같음). ----
  // 이름은 예전 그대로 두어(화면 코드는 고치지 않음) 값만 차분하게 바꿨습니다.
  static const _primarySoft = Color(0xFFECF0EC), _secondarySoft = Color(0xFFEBF0F1);
  static const _accentSoft = Color(0xFFF8F0E7), _plumSoft = Color(0xFFF1EEF4);
  static const violet = plum; // 쉼 찾기: 슬라이더 · 고른 이유
  static const violetSoft = _plumSoft; // 쉼 찾기: 연한 바탕
  static const emerald = primary; // 맞춤 코스 · 웰니스 줄
  static const emeraldSoft = _primarySoft;
  static const amber = Color(0xFFD9A441); // 별점 (조금 차분한 금빛)
  static const tealSoft = _secondarySoft; // 분류 표시 바탕
  static const indigo = secondary; // 혼자 · 단체 표시
  // 작은 표시(Pill)의 글자색 · 바탕색 짝
  static const sky = secondary, skySoft = _secondarySoft; // 정적
  static const orange = accentDark, orangeSoft = _accentSoft; // 동적
  static const amberDeep = accentDark, amberSoft = _accentSoft; // 숙소
  static const rose = accentDark, roseSoft = _accentSoft; // 카페
  static const lime = primary, limeSoft = _primarySoft; // 식당
  static const fuchsia = plum, fuchsiaSoft = _plumSoft; // 집에서 쓰는 제품
  static const danger = Color(0xFFA23B2E); // 오류 글자
  static const dangerSoft = Color(0xFFFAEFEC);

  // 머리 그림(그라데이션): 쉼 찾기 = 은은한 자두빛, 맞춤 코스 = 깊은 숲 · 바다
  static const needsHeader = [Color(0xFF4A4566), plum, Color(0xFF8A7397)];
  static const courseHeader = [primaryDark, primary, secondary];

  // 지도 핀 색 (웹 mapPoints.ts 의 PIN_STYLE 과 같음): 숲 · 바다 · 감귤 · 현무암
  static const pinProgram = primary;
  static const pinStay = secondary;
  static const pinPlace = accent;
  static const pinBeauty = Color(0xFFA86F7A); // 뷰티 · 스파: 은은한 장밋빛
  static const pinSpot = Color(0xFF5B6560);
  static const pinCare = Color(0xFF7D6A9A); // 마음 돌봄
}

/// 귤멍 모드의 귤 그림 색 (웹 TangerinePeel 과 같은 값)
class TangerineColors {
  static const peel = Color(0xFFF08A2C), peelAlt = Color(0xFFEC7F22), peelLine = Color(0xFFE57519);
  static const flesh = Color(0xFFF8B65C), fleshLine = Color(0xFFFDE3B8);
  static const stem = Color(0xFF4D7C3A), leaf = Color(0xFF5F9446);
}

/// 제목 크기 두 가지 (웹 globals.css 의 title-page · title-section 과 같음).
/// 화면마다 제각각이던 제목 크기를 맞추려고 한 곳에 둡니다.
/// 제목은 웹처럼 명조체로: 큰 글꼴 파일을 앱에 넣지 않고 기기의 명조체(serif)를 씁니다.
/// (안드로이드 9 이상은 한글 명조 Noto Serif CJK 가 들어 있고, 웹 빌드는 브라우저의 명조체)
class AppText {
  static const serif = 'serif';
  static const serifFallback = ['Noto Serif KR', 'Noto Serif CJK KR', 'Nanum Myeongjo', 'Batang'];

  /// 화면 맨 위 제목: 휴대폰 24 · 넓은 화면(768 이상) 30
  static TextStyle page(BuildContext context) => TextStyle(
        fontFamily: serif,
        fontFamilyFallback: serifFallback,
        fontSize: MediaQuery.sizeOf(context).width >= 768 ? 30 : 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        height: 1.3,
      );

  /// 화면 안 묶음 제목(홈의 줄 제목 · 지도 · 결과 제목): 20
  static const section = TextStyle(
      fontFamily: serif,
      fontFamilyFallback: serifFallback,
      fontSize: 20,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      height: 1.4);
}

class AppRadius {
  static const double card = 20;
  static const double pill = 999;
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    outline: AppColors.line,
  );
  const pill = StadiumBorder();
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.sand,
    // 글꼴은 앱에 함께 넣은 Pretendard 를 씁니다. (pubspec.yaml 의 fonts)
    fontFamily: 'Pretendard',
    // textTheme 은 따로 주지 않습니다. (기본 글자색은 위 colorScheme 의 onSurface 에서 옵니다)
    // Typography.xxx 를 넣으면 그 안의 Roboto 글꼴이 fontFamily 를 덮어써 한글 너비가 틀어집니다.
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.sand,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(pill),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.pressed) ? AppColors.primaryDark : AppColors.primary,
        ),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20, vertical: 14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(pill),
        side: const WidgetStatePropertyAll(BorderSide(color: AppColors.line)),
        foregroundColor: const WidgetStatePropertyAll(AppColors.ink),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20, vertical: 14)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(side: BorderSide(color: AppColors.line)),
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary,
      // 칩 글자 스타일에는 글꼴과 크기를 꼭 함께 적습니다.
      // 색만 적으면 칩이 기본 글꼴로 너비를 재서, 웹 실행에서 한글이 잘려 보입니다.
      labelStyle: const TextStyle(fontFamily: 'Pretendard', fontSize: 14, color: AppColors.ink),
      secondaryLabelStyle: const TextStyle(fontFamily: 'Pretendard', fontSize: 14, color: Colors.white),
      checkmarkColor: Colors.white,
      showCheckmark: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primary.withValues(alpha: 0.15),
      // 일본어 'おすすめコース'(7자)가 휴대폰 폭의 탭 한 칸(약 82)을 넘어 잘려서,
      // 글자를 조금 줄이고 자간을 없앱니다. (기본: 12, 자간 0.5)
      labelTextStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 11, letterSpacing: 0)),
    ),
  );
}
