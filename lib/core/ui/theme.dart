// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

/// Spacing scale. Use these instead of literal numbers in paddings and gaps.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Horizontal page margin.
  static const double page = md;
}

/// Corner radii: the website's soft cards, iOS's rounded groups.
abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 22;
}

/// The colours of bognerchess.com (academy `global.css`), which the app
/// matches. Widgets read `ColorScheme` and [AppColors], not these.
abstract final class AppPalette {
  // Dark, the website's default.
  static const Color darkBackground = Color(0xFF0E1413);
  static const Color darkLowest = Color(0xFF090F0E);
  static const Color darkLow = Color(0xFF161D1C);
  static const Color darkContainer = Color(0xFF1A211F);
  static const Color darkHigh = Color(0xFF252B2A);
  static const Color darkHighest = Color(0xFF303635);
  static const Color darkText = Color(0xFFDEE3E1);
  static const Color darkTextMuted = Color(0xFFC1C8C7);
  static const Color darkOutline = Color(0xFF8B9392);
  static const Color darkOutlineVariant = Color(0xFF414848);
  static const Color sage = Color(0xFFAECCCC);
  static const Color sageLight = Color(0xFFCAE8E8);
  static const Color gold = Color(0xFFE9C176);

  // Light.
  static const Color lightBackground = Color(0xFFFAF9F5);
  static const Color lightLow = Color(0xFFF4F4F0);
  static const Color lightContainer = Color(0xFFEFEEEA);
  static const Color lightHigh = Color(0xFFE9E8E4);
  static const Color lightHighest = Color(0xFFE3E2DF);
  static const Color lightText = Color(0xFF1B1C1A);
  static const Color lightTextMuted = Color(0xFF414848);
  static const Color lightOutline = Color(0xFF727878);
  static const Color lightOutlineVariant = Color(0xFFC1C8C7);
  static const Color deepGreen = Color(0xFF032121);
  static const Color goldDark = Color(0xFF775A19);
}

/// The two typefaces of the website next to the system font: Newsreader for
/// titles, JetBrains Mono for the small gold labels. Body text stays in the
/// iOS system font, which is what makes the app feel native.
abstract final class AppFonts {
  static const String serif = 'Newsreader';
  static const String mono = 'JetBrainsMono';
}

/// Text styles that are not one of Material's roles.
abstract final class AppText {
  /// The website's small gold capitals ("SEPTEMBER 2026 · 2").
  static TextStyle eyebrow(BuildContext context, {Color? color}) => TextStyle(
    fontFamily: AppFonts.mono,
    fontVariations: const [FontVariation('wght', 500)],
    fontSize: 11.5,
    letterSpacing: 1.4,
    height: 1.3,
    color: color ?? AppColors.of(context).eyebrow,
  );

  /// A serif title the size of [size], for screen and card headlines.
  static TextStyle serif(BuildContext context, double size) => TextStyle(
    fontFamily: AppFonts.serif,
    fontVariations: [
      const FontVariation('wght', 500),
      FontVariation('opsz', size.clamp(6, 72)),
    ],
    fontSize: size,
    height: 1.15,
    color: AppColors.of(context).title,
  );
}

/// Semantic colours that Material's `ColorScheme` has no role for. Read them
/// with `AppColors.of(context)`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.envBanner,
    required this.onEnvBanner,
    required this.title,
    required this.eyebrow,
    required this.groupBackground,
    required this.groupCard,
  });

  static const AppColors light = AppColors(
    success: Color(0xFF2F6B3F),
    onSuccess: Color(0xFFFFFFFF),
    warning: Color(0xFF8A5A00),
    onWarning: Color(0xFFFFFFFF),
    envBanner: Color(0xFFB3261E),
    onEnvBanner: Color(0xFFFFFFFF),
    title: AppPalette.deepGreen,
    eyebrow: AppPalette.goldDark,
    groupBackground: AppPalette.lightLow,
    groupCard: Color(0xFFFFFFFF),
  );

  static const AppColors dark = AppColors(
    success: Color(0xFF9AD6A4),
    onSuccess: Color(0xFF0B3818),
    warning: Color(0xFFF5BD5B),
    onWarning: Color(0xFF432C00),
    envBanner: Color(0xFFF2B8B5),
    onEnvBanner: Color(0xFF601410),
    title: AppPalette.sageLight,
    eyebrow: AppPalette.gold,
    groupBackground: AppPalette.darkBackground,
    groupCard: AppPalette.darkContainer,
  );

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;
  final Color envBanner;
  final Color onEnvBanner;

  /// Serif titles: sage on dark, deep green on light, as on the website.
  final Color title;

  /// The small capitals above a section.
  final Color eyebrow;

  /// Behind grouped lists, and the cards of those groups (iOS Settings).
  final Color groupBackground;
  final Color groupCard;

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>() ?? light;

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? envBanner,
    Color? onEnvBanner,
    Color? title,
    Color? eyebrow,
    Color? groupBackground,
    Color? groupCard,
  }) {
    return AppColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      envBanner: envBanner ?? this.envBanner,
      onEnvBanner: onEnvBanner ?? this.onEnvBanner,
      title: title ?? this.title,
      eyebrow: eyebrow ?? this.eyebrow,
      groupBackground: groupBackground ?? this.groupBackground,
      groupCard: groupCard ?? this.groupCard,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) {
      return this;
    }
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      envBanner: Color.lerp(envBanner, other.envBanner, t)!,
      onEnvBanner: Color.lerp(onEnvBanner, other.onEnvBanner, t)!,
      title: Color.lerp(title, other.title, t)!,
      eyebrow: Color.lerp(eyebrow, other.eyebrow, t)!,
      groupBackground: Color.lerp(groupBackground, other.groupBackground, t)!,
      groupCard: Color.lerp(groupCard, other.groupCard, t)!,
    );
  }
}

/// Light and dark themes in the website's colours, with the feel of iOS: no
/// ink ripples, iOS page transitions, rounded groups, the system font for
/// text and Newsreader for titles. The app follows the system setting.
abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppPalette.gold,
    onPrimary: Color(0xFF402D00),
    primaryContainer: Color(0xFF5D4201),
    onPrimaryContainer: Color(0xFFFFDEA5),
    secondary: AppPalette.sage,
    onSecondary: Color(0xFF1B3534),
    secondaryContainer: Color(0xFF304B4B),
    onSecondaryContainer: AppPalette.sageLight,
    tertiary: Color(0xFF57F2C8),
    onTertiary: Color(0xFF003829),
    tertiaryContainer: Color(0xFF005143),
    onTertiaryContainer: Color(0xFF7DF6D3),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: AppPalette.darkBackground,
    onSurface: AppPalette.darkText,
    onSurfaceVariant: AppPalette.darkTextMuted,
    surfaceContainerLowest: AppPalette.darkLowest,
    surfaceContainerLow: AppPalette.darkLow,
    surfaceContainer: AppPalette.darkContainer,
    surfaceContainerHigh: AppPalette.darkHigh,
    surfaceContainerHighest: AppPalette.darkHighest,
    surfaceDim: AppPalette.darkBackground,
    surfaceBright: Color(0xFF343A39),
    outline: AppPalette.darkOutline,
    outlineVariant: AppPalette.darkOutlineVariant,
    inverseSurface: AppPalette.darkText,
    onInverseSurface: Color(0xFF2F312E),
    inversePrimary: AppPalette.goldDark,
    surfaceTint: Colors.transparent,
    shadow: Colors.black,
    scrim: Colors.black,
  );

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.goldDark,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFFDEA5),
    onPrimaryContainer: Color(0xFF5D4201),
    secondary: AppPalette.deepGreen,
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: AppPalette.sageLight,
    onSecondaryContainer: Color(0xFF022020),
    tertiary: Color(0xFF00755E),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFF7DF6D3),
    onTertiaryContainer: Color(0xFF00201A),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: AppPalette.lightBackground,
    onSurface: AppPalette.lightText,
    onSurfaceVariant: AppPalette.lightTextMuted,
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: AppPalette.lightLow,
    surfaceContainer: AppPalette.lightContainer,
    surfaceContainerHigh: AppPalette.lightHigh,
    surfaceContainerHighest: AppPalette.lightHighest,
    surfaceDim: Color(0xFFDBDAD6),
    surfaceBright: AppPalette.lightBackground,
    outline: AppPalette.lightOutline,
    outlineVariant: AppPalette.lightOutlineVariant,
    inverseSurface: Color(0xFF2F312E),
    onInverseSurface: Color(0xFFF2F1ED),
    inversePrimary: AppPalette.gold,
    surfaceTint: Colors.transparent,
    shadow: Colors.black,
    scrim: Colors.black,
  );

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final scheme = isLight ? _lightScheme : _darkScheme;
    final colors = isLight ? AppColors.light : AppColors.dark;
    // The iOS system font for text; Material picks it for the iOS platform.
    // Material's tracking (0.1 to 0.5) makes SF look stretched; iOS sets
    // none at text sizes.
    final material = Typography.material2021(
      platform: TargetPlatform.iOS,
      colorScheme: scheme,
    );
    final base = material.copyWith(
      englishLike: _untracked(material.englishLike),
      dense: _untracked(material.dense),
      tall: _untracked(material.tall),
    );
    final text = (isLight ? base.black : base.white).apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    TextStyle? serif(TextStyle? style, double size) => style?.copyWith(
      fontFamily: AppFonts.serif,
      fontVariations: [
        const FontVariation('wght', 500),
        FontVariation('opsz', size.clamp(6, 72)),
      ],
      fontSize: size,
      height: 1.15,
      color: colors.title,
      letterSpacing: 0,
    );
    final textTheme = text.copyWith(
      displaySmall: serif(text.displaySmall, 34),
      headlineLarge: serif(text.headlineLarge, 32),
      headlineMedium: serif(text.headlineMedium, 28),
      headlineSmall: serif(text.headlineSmall, 24),
      titleLarge: text.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelLarge: text.labelLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
    );
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.sm + 2),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      typography: base,
      platform: TargetPlatform.iOS,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      extensions: [colors],
      // iOS has no ink ripples: a tap only dims what was tapped.
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: scheme.onSurface.withValues(alpha: 0.06),
      hoverColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleMedium?.copyWith(fontSize: 17),
        iconTheme: IconThemeData(color: scheme.primary),
        actionsIconTheme: IconThemeData(color: scheme.primary),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colors.groupCard,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 50),
          shape: rounded,
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 50),
          shape: rounded,
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: scheme.primary),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide.none,
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primary,
        secondarySelectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        labelStyle: textTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          fontSize: 14,
          color: scheme.onPrimary,
        ),
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: scheme.surfaceContainerHigh,
          selectedBackgroundColor: scheme.surfaceContainerHighest,
          selectedForegroundColor: scheme.onSurface,
          foregroundColor: scheme.onSurfaceVariant,
          side: BorderSide.none,
          shape: rounded,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? colors.groupCard : scheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm + 2),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm + 2),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm + 2),
          borderSide: BorderSide(color: scheme.primary, width: 1.2),
        ),
        hintStyle: TextStyle(color: scheme.outline),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        tileColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        space: 0.5,
        thickness: 0.5,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        elevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        dragHandleColor: scheme.outlineVariant,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.lg),
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.tertiary.withValues(alpha: isLight ? 1 : 0.8)
              : scheme.surfaceContainerHighest,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}

TextTheme _untracked(TextTheme t) {
  TextStyle? n(TextStyle? s) => s?.copyWith(letterSpacing: 0);
  return TextTheme(
    displayLarge: n(t.displayLarge),
    displayMedium: n(t.displayMedium),
    displaySmall: n(t.displaySmall),
    headlineLarge: n(t.headlineLarge),
    headlineMedium: n(t.headlineMedium),
    headlineSmall: n(t.headlineSmall),
    titleLarge: n(t.titleLarge),
    titleMedium: n(t.titleMedium),
    titleSmall: n(t.titleSmall),
    bodyLarge: n(t.bodyLarge),
    bodyMedium: n(t.bodyMedium),
    bodySmall: n(t.bodySmall),
    labelLarge: n(t.labelLarge),
    labelMedium: n(t.labelMedium),
    labelSmall: n(t.labelSmall),
  );
}
