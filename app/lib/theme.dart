import 'package:flutter/material.dart';

/// 디자인 토큰(docs/design.md). 이 값 몇 개만 바꾸면 브랜드 색이 통째로 바뀝니다.
class AppColors {
  static const primary = Color(0xFFF26B1D); // 감귤 오렌지: 주요 버튼, 선택된 칩
  static const primaryDark = Color(0xFFD4560F); // 눌림
  static const secondary = Color(0xFF0F766E); // 바다 틸: 태그, 링크
  static const ink = Color(0xFF1F2430); // 본문 글자
  static const muted = Color(0xFF6B7280); // 보조 글자
  static const line = Color(0xFFE7E2DA); // 테두리
  static const sand = Color(0xFFFAF7F2); // 페이지 바탕
  static const surface = Color(0xFFFFFFFF); // 카드 바탕

  // ---- 내 주제(웰니스) 화면의 강조 색. 웹(Tailwind)에서 쓰는 색과 같은 값입니다. ----
  static const violet = Color(0xFF6D28D9); // 쉼 찾기: 슬라이더 · 고른 이유
  static const violetSoft = Color(0xFFF5F3FF); // 쉼 찾기: 연한 바탕
  static const emerald = Color(0xFF047857); // 맞춤 코스 · 웰니스 줄
  static const emeraldSoft = Color(0xFFECFDF5);
  static const amber = Color(0xFFF59E0B); // 별점
  static const tealSoft = Color(0xFFF0FDFA); // 분류 표시 바탕
  static const indigo = Color(0xFF4338CA); // 혼자 · 단체 표시
  // 작은 표시(Pill)의 글자색 · 바탕색 짝
  static const sky = Color(0xFF075985), skySoft = Color(0xFFF0F9FF); // 정적
  static const orange = Color(0xFF9A3412), orangeSoft = Color(0xFFFFF7ED); // 동적
  static const amberDeep = Color(0xFF92400E), amberSoft = Color(0xFFFFFBEB); // 숙소
  static const rose = Color(0xFFBE123C), roseSoft = Color(0xFFFFF1F2); // 카페
  static const lime = Color(0xFF3F6212), limeSoft = Color(0xFFF7FEE7); // 식당
  static const fuchsia = Color(0xFF86198F), fuchsiaSoft = Color(0xFFFDF4FF); // 집에서 쓰는 제품
  static const danger = Color(0xFFB91C1C); // 오류 글자
  static const dangerSoft = Color(0xFFFEF2F2);

  // 머리 그림(그라데이션): 쉼 찾기 = 남보라, 맞춤 코스 = 초록 · 청록
  static const needsHeader = [Color(0xFF4338CA), Color(0xFF6D28D9), Color(0xFFA21CAF)];
  static const courseHeader = [Color(0xFF047857), Color(0xFF0F766E), Color(0xFF155E75)];

  // 지도 핀 색 (웹 mapPoints.ts 의 PIN_STYLE 과 같음)
  static const pinProgram = Color(0xFF059669);
  static const pinStay = Color(0xFFD97706);
  static const pinPlace = Color(0xFFE11D48);
  static const pinSpot = Color(0xFF0F766E);
}

class AppRadius {
  static const double card = 16;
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
