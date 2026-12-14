import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

enum AppFontFamily {
  ibmPlexSansArabic('IBM Plex Sans Arabic'),
  cairo('Cairo'),
  tajawal('Tajawal');

  const AppFontFamily(this.displayName);
  final String displayName;
}

enum DesignDensity {
  comfortable,
  balanced,
  compact,
}

@immutable
class AppDesignTokens extends ThemeExtension<AppDesignTokens> {
  const AppDesignTokens({
    required this.cardRadius,
    required this.chipRadius,
    required this.buttonRadius,
    required this.pagePadding,
    required this.cardPadding,
    required this.itemSpacing,
    required this.useHairlineBorder,
    required this.elevation,
    required this.successColor,
    required this.warningAmberColor,
    required this.streakColor,
    required this.subtleSurface,
    required this.borderColor,
    required this.ringTrackColor,
  });

  final double cardRadius;
  final double chipRadius;
  final double buttonRadius;
  final double pagePadding;
  final double cardPadding;
  final double itemSpacing;
  final bool useHairlineBorder;
  final double elevation;
  final Color successColor;
  final Color warningAmberColor;
  final Color streakColor;
  final Color subtleSurface;
  final Color borderColor;
  final Color ringTrackColor;

  @override
  AppDesignTokens copyWith({
    double? cardRadius,
    double? chipRadius,
    double? buttonRadius,
    double? pagePadding,
    double? cardPadding,
    double? itemSpacing,
    bool? useHairlineBorder,
    double? elevation,
    Color? successColor,
    Color? warningAmberColor,
    Color? streakColor,
    Color? subtleSurface,
    Color? borderColor,
    Color? ringTrackColor,
  }) {
    return AppDesignTokens(
      cardRadius: cardRadius ?? this.cardRadius,
      chipRadius: chipRadius ?? this.chipRadius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      pagePadding: pagePadding ?? this.pagePadding,
      cardPadding: cardPadding ?? this.cardPadding,
      itemSpacing: itemSpacing ?? this.itemSpacing,
      useHairlineBorder: useHairlineBorder ?? this.useHairlineBorder,
      elevation: elevation ?? this.elevation,
      successColor: successColor ?? this.successColor,
      warningAmberColor: warningAmberColor ?? this.warningAmberColor,
      streakColor: streakColor ?? this.streakColor,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      borderColor: borderColor ?? this.borderColor,
      ringTrackColor: ringTrackColor ?? this.ringTrackColor,
    );
  }

  @override
  AppDesignTokens lerp(covariant AppDesignTokens? other, double t) {
    if (other == null) return this;
    return AppDesignTokens(
      cardRadius: _lerpDouble(cardRadius, other.cardRadius, t),
      chipRadius: _lerpDouble(chipRadius, other.chipRadius, t),
      buttonRadius: _lerpDouble(buttonRadius, other.buttonRadius, t),
      pagePadding: _lerpDouble(pagePadding, other.pagePadding, t),
      cardPadding: _lerpDouble(cardPadding, other.cardPadding, t),
      itemSpacing: _lerpDouble(itemSpacing, other.itemSpacing, t),
      useHairlineBorder: t < 0.5 ? useHairlineBorder : other.useHairlineBorder,
      elevation: _lerpDouble(elevation, other.elevation, t),
      successColor: Color.lerp(successColor, other.successColor, t)!,
      warningAmberColor:
          Color.lerp(warningAmberColor, other.warningAmberColor, t)!,
      streakColor: Color.lerp(streakColor, other.streakColor, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      ringTrackColor: Color.lerp(ringTrackColor, other.ringTrackColor, t)!,
    );
  }

  static double _lerpDouble(double a, double b, double t) => a + (b - a) * t;
}

class DesignDirectionSpec {
  const DesignDirectionSpec({
    required this.index,
    required this.id,
    required this.fontFamily,
    required this.density,
    required this.cardRadius,
    required this.chipRadius,
    required this.buttonRadius,
    required this.useHairlineBorder,
    required this.elevation,
    required this.lightPrimary,
    required this.lightOnPrimary,
    required this.lightSecondary,
    required this.lightBackground,
    required this.lightSurface,
    required this.lightSubtleSurface,
    required this.lightOnSurface,
    required this.lightBorder,
    required this.lightSuccess,
    required this.lightWarningAmber,
    required this.lightStreak,
    required this.darkPrimary,
    required this.darkOnPrimary,
    required this.darkSecondary,
    required this.darkBackground,
    required this.darkSurface,
    required this.darkSubtleSurface,
    required this.darkOnSurface,
    required this.darkBorder,
    required this.darkSuccess,
    required this.darkWarningAmber,
    required this.darkStreak,
  });

  final int index;
  final String id;
  final AppFontFamily fontFamily;
  final DesignDensity density;
  final double cardRadius;
  final double chipRadius;
  final double buttonRadius;
  final bool useHairlineBorder;
  final double elevation;

  final Color lightPrimary;
  final Color lightOnPrimary;
  final Color lightSecondary;
  final Color lightBackground;
  final Color lightSurface;
  final Color lightSubtleSurface;
  final Color lightOnSurface;
  final Color lightBorder;
  final Color lightSuccess;
  final Color lightWarningAmber;
  final Color lightStreak;

  final Color darkPrimary;
  final Color darkOnPrimary;
  final Color darkSecondary;
  final Color darkBackground;
  final Color darkSurface;
  final Color darkSubtleSurface;
  final Color darkOnSurface;
  final Color darkBorder;
  final Color darkSuccess;
  final Color darkWarningAmber;
  final Color darkStreak;

  String localizedName(AppLocalizations l10n) => switch (index) {
        0 => l10n.dir1Name,
        1 => l10n.dir2Name,
        2 => l10n.dir3Name,
        3 => l10n.dir4Name,
        4 => l10n.dir5Name,
        5 => l10n.dir6Name,
        6 => l10n.dir7Name,
        _ => l10n.dir8Name,
      };

  String localizedTagline(AppLocalizations l10n) => switch (index) {
        0 => l10n.dir1Tagline,
        1 => l10n.dir2Tagline,
        2 => l10n.dir3Tagline,
        3 => l10n.dir4Tagline,
        4 => l10n.dir5Tagline,
        5 => l10n.dir6Tagline,
        6 => l10n.dir7Tagline,
        _ => l10n.dir8Tagline,
      };

  static final Map<(int, Brightness), ThemeData> _themeCache = {};

  ThemeData buildTheme(Brightness brightness) {
    final cached = _themeCache[(index, brightness)];
    if (cached != null) return cached;

    final isDark = brightness == Brightness.dark;
    final primary = isDark ? darkPrimary : lightPrimary;
    final onPrimary = isDark ? darkOnPrimary : lightOnPrimary;
    final secondary = isDark ? darkSecondary : lightSecondary;
    final background = isDark ? darkBackground : lightBackground;
    final surface = isDark ? darkSurface : lightSurface;
    final subtleSurface = isDark ? darkSubtleSurface : lightSubtleSurface;
    final onSurface = isDark ? darkOnSurface : lightOnSurface;
    final border = isDark ? darkBorder : lightBorder;
    final success = isDark ? darkSuccess : lightSuccess;
    final warningAmber = isDark ? darkWarningAmber : lightWarningAmber;
    final streak = isDark ? darkStreak : lightStreak;

    final pagePadding = switch (density) {
      DesignDensity.comfortable => 18.0,
      DesignDensity.balanced => 16.0,
      DesignDensity.compact => 12.0,
    };
    final cardPadding = switch (density) {
      DesignDensity.comfortable => 16.0,
      DesignDensity.balanced => 14.0,
      DesignDensity.compact => 11.0,
    };
    final itemSpacing = switch (density) {
      DesignDensity.comfortable => 12.0,
      DesignDensity.balanced => 10.0,
      DesignDensity.compact => 7.0,
    };

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primary.withValues(alpha: isDark ? 0.22 : 0.12),
      onPrimaryContainer: isDark ? primary : onSurface,
      secondary: secondary,
      onSecondary: onPrimary,
      secondaryContainer: secondary.withValues(alpha: isDark ? 0.22 : 0.14),
      onSecondaryContainer: isDark ? secondary : onSurface,
      error: warningAmber,
      onError: onPrimary,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerLowest: background,
      surfaceContainerLow: subtleSurface,
      surfaceContainer: subtleSurface,
      surfaceContainerHigh: Color.lerp(surface, primary, isDark ? 0.08 : 0.04)!,
      onSurfaceVariant: onSurface.withValues(alpha: 0.72),
      outline: border,
      outlineVariant: border.withValues(alpha: 0.6),
    );

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      visualDensity: density == DesignDensity.compact
          ? VisualDensity.compact
          : VisualDensity.standard,
    );

    final textTheme = _buildBilingualTextTheme(
      baseTheme.textTheme,
      onSurface: onSurface,
    );

    final built = baseTheme.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: elevation,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: useHairlineBorder
              ? BorderSide(color: border, width: 1)
              : BorderSide.none,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(chipRadius),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius >= 16 ? 7 : 5),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: elevation > 0 ? elevation + 2 : 2,
      ),
      extensions: [
        AppDesignTokens(
          cardRadius: cardRadius,
          chipRadius: chipRadius,
          buttonRadius: buttonRadius,
          pagePadding: pagePadding,
          cardPadding: cardPadding,
          itemSpacing: itemSpacing,
          useHairlineBorder: useHairlineBorder,
          elevation: elevation,
          successColor: success,
          warningAmberColor: warningAmber,
          streakColor: streak,
          subtleSurface: subtleSurface,
          borderColor: border,
          ringTrackColor: border.withValues(alpha: isDark ? 0.5 : 0.7),
        ),
      ],
    );
    _themeCache[(index, brightness)] = built;
    return built;
  }

  TextTheme _buildBilingualTextTheme(
    TextTheme base, {
    required Color onSurface,
  }) {
    return base.apply(
      fontFamily: fontFamily.displayName,
      bodyColor: onSurface,
      displayColor: onSurface,
    );
  }
}

const List<DesignDirectionSpec> kDesignDirections = [
  // 1. Paper Serenity
  DesignDirectionSpec(
    index: 0,
    id: 'paper_serenity',
    fontFamily: AppFontFamily.ibmPlexSansArabic,
    density: DesignDensity.comfortable,
    cardRadius: 14,
    chipRadius: 10,
    buttonRadius: 12,
    useHairlineBorder: true,
    elevation: 0,
    lightPrimary: Color(0xFF1F4E43),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFFB36B27),
    lightBackground: Color(0xFFF8F5EE),
    lightSurface: Color(0xFFFFFDF9),
    lightSubtleSurface: Color(0xFFF1ECE1),
    lightOnSurface: Color(0xFF1E2421),
    lightBorder: Color(0xFFE1D9C8),
    lightSuccess: Color(0xFF1E7A55),
    lightWarningAmber: Color(0xFFB45309),
    lightStreak: Color(0xFFC26A1B),
    darkPrimary: Color(0xFF7FD1B9),
    darkOnPrimary: Color(0xFF0E2620),
    darkSecondary: Color(0xFFE7AD6B),
    darkBackground: Color(0xFF141311),
    darkSurface: Color(0xFF1D1B18),
    darkSubtleSurface: Color(0xFF26231E),
    darkOnSurface: Color(0xFFF1ECE2),
    darkBorder: Color(0xFF353029),
    darkSuccess: Color(0xFF5CCB9A),
    darkWarningAmber: Color(0xFFF0A74B),
    darkStreak: Color(0xFFF59E0B),
  ),
  // 2. Focus Oasis
  DesignDirectionSpec(
    index: 1,
    id: 'focus_oasis',
    fontFamily: AppFontFamily.cairo,
    density: DesignDensity.comfortable,
    cardRadius: 16,
    chipRadius: 12,
    buttonRadius: 14,
    useHairlineBorder: false,
    elevation: 1.5,
    lightPrimary: Color(0xFF0E7C66),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFFC98A1C),
    lightBackground: Color(0xFFF2F7F5),
    lightSurface: Color(0xFFFFFFFF),
    lightSubtleSurface: Color(0xFFE7F1ED),
    lightOnSurface: Color(0xFF132622),
    lightBorder: Color(0xFFD2E3DC),
    lightSuccess: Color(0xFF0E7C66),
    lightWarningAmber: Color(0xFFB45309),
    lightStreak: Color(0xFFD97706),
    darkPrimary: Color(0xFF4ED1B4),
    darkOnPrimary: Color(0xFF072922),
    darkSecondary: Color(0xFFF0BC5E),
    darkBackground: Color(0xFF0C1614),
    darkSurface: Color(0xFF14221F),
    darkSubtleSurface: Color(0xFF1C2E2A),
    darkOnSurface: Color(0xFFE8F3F0),
    darkBorder: Color(0xFF273F3A),
    darkSuccess: Color(0xFF4ED1B4),
    darkWarningAmber: Color(0xFFF2B04C),
    darkStreak: Color(0xFFFBBF24),
  ),
  // 3. Crisp Horizon
  DesignDirectionSpec(
    index: 2,
    id: 'crisp_horizon',
    fontFamily: AppFontFamily.ibmPlexSansArabic,
    density: DesignDensity.balanced,
    cardRadius: 10,
    chipRadius: 8,
    buttonRadius: 10,
    useHairlineBorder: true,
    elevation: 0,
    lightPrimary: Color(0xFF1D4ED8),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFF0284C7),
    lightBackground: Color(0xFFF5F7FB),
    lightSurface: Color(0xFFFFFFFF),
    lightSubtleSurface: Color(0xFFEDF1F9),
    lightOnSurface: Color(0xFF111827),
    lightBorder: Color(0xFFD9E1EE),
    lightSuccess: Color(0xFF15803D),
    lightWarningAmber: Color(0xFFB45309),
    lightStreak: Color(0xFFD97706),
    darkPrimary: Color(0xFF7CA7FF),
    darkOnPrimary: Color(0xFF0A1B44),
    darkSecondary: Color(0xFF56C3F7),
    darkBackground: Color(0xFF0C111C),
    darkSurface: Color(0xFF141B2B),
    darkSubtleSurface: Color(0xFF1C253A),
    darkOnSurface: Color(0xFFEDF2FA),
    darkBorder: Color(0xFF28344E),
    darkSuccess: Color(0xFF4ADE80),
    darkWarningAmber: Color(0xFFF59E0B),
    darkStreak: Color(0xFFFBBF24),
  ),
  // 4. Inked Midnight
  DesignDirectionSpec(
    index: 3,
    id: 'inked_midnight',
    fontFamily: AppFontFamily.ibmPlexSansArabic,
    density: DesignDensity.balanced,
    cardRadius: 12,
    chipRadius: 8,
    buttonRadius: 10,
    useHairlineBorder: true,
    elevation: 0,
    lightPrimary: Color(0xFF27303F),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFFD97706),
    lightBackground: Color(0xFFF4F5F7),
    lightSurface: Color(0xFFFFFFFF),
    lightSubtleSurface: Color(0xFFE9ECEF),
    lightOnSurface: Color(0xFF161920),
    lightBorder: Color(0xFFD5DAE1),
    lightSuccess: Color(0xFF0F766E),
    lightWarningAmber: Color(0xFFC2410C),
    lightStreak: Color(0xFFD97706),
    darkPrimary: Color(0xFFE5A93B),
    darkOnPrimary: Color(0xFF1E1605),
    darkSecondary: Color(0xFF94A3B8),
    darkBackground: Color(0xFF0F1116),
    darkSurface: Color(0xFF171A21),
    darkSubtleSurface: Color(0xFF20252F),
    darkOnSurface: Color(0xFFF3F4F6),
    darkBorder: Color(0xFF2D3340),
    darkSuccess: Color(0xFF34D399),
    darkWarningAmber: Color(0xFFF59E0B),
    darkStreak: Color(0xFFFBBF24),
  ),
  // 5. Athletic Pulse
  DesignDirectionSpec(
    index: 4,
    id: 'athletic_pulse',
    fontFamily: AppFontFamily.cairo,
    density: DesignDensity.comfortable,
    cardRadius: 18,
    chipRadius: 14,
    buttonRadius: 16,
    useHairlineBorder: false,
    elevation: 2,
    lightPrimary: Color(0xFF0F766E),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFFEA580C),
    lightBackground: Color(0xFFF4F8F9),
    lightSurface: Color(0xFFFFFFFF),
    lightSubtleSurface: Color(0xFFE6F0F0),
    lightOnSurface: Color(0xFF0F172A),
    lightBorder: Color(0xFFCBD9DC),
    lightSuccess: Color(0xFF0D9488),
    lightWarningAmber: Color(0xFFEA580C),
    lightStreak: Color(0xFFEA580C),
    darkPrimary: Color(0xFF2DD4BF),
    darkOnPrimary: Color(0xFF042F2E),
    darkSecondary: Color(0xFFFB923C),
    darkBackground: Color(0xFF0B1114),
    darkSurface: Color(0xFF131D22),
    darkSubtleSurface: Color(0xFF1B282E),
    darkOnSurface: Color(0xFFF1F5F9),
    darkBorder: Color(0xFF273840),
    darkSuccess: Color(0xFF2DD4BF),
    darkWarningAmber: Color(0xFFFB923C),
    darkStreak: Color(0xFFFB923C),
  ),
  // 6. Clay & Stone
  DesignDirectionSpec(
    index: 5,
    id: 'clay_stone',
    fontFamily: AppFontFamily.tajawal,
    density: DesignDensity.comfortable,
    cardRadius: 20,
    chipRadius: 16,
    buttonRadius: 18,
    useHairlineBorder: true,
    elevation: 0,
    lightPrimary: Color(0xFF944C36),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFF4F6B54),
    lightBackground: Color(0xFFF6F2EC),
    lightSurface: Color(0xFFFFFCF8),
    lightSubtleSurface: Color(0xFFEDE6DC),
    lightOnSurface: Color(0xFF261F1B),
    lightBorder: Color(0xFFDFD5C7),
    lightSuccess: Color(0xFF3E6B48),
    lightWarningAmber: Color(0xFFB45309),
    lightStreak: Color(0xFFB85C38),
    darkPrimary: Color(0xFFE09780),
    darkOnPrimary: Color(0xFF2D140C),
    darkSecondary: Color(0xFF8DB393),
    darkBackground: Color(0xFF171412),
    darkSurface: Color(0xFF211C19),
    darkSubtleSurface: Color(0xFF2B2521),
    darkOnSurface: Color(0xFFF4EDE4),
    darkBorder: Color(0xFF3B332E),
    darkSuccess: Color(0xFF7EC18B),
    darkWarningAmber: Color(0xFFF0A74B),
    darkStreak: Color(0xFFE99A73),
  ),
  // 7. Compact Ledger
  DesignDirectionSpec(
    index: 6,
    id: 'compact_ledger',
    fontFamily: AppFontFamily.ibmPlexSansArabic,
    density: DesignDensity.compact,
    cardRadius: 6,
    chipRadius: 4,
    buttonRadius: 6,
    useHairlineBorder: true,
    elevation: 0,
    lightPrimary: Color(0xFF0F766E),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFF475569),
    lightBackground: Color(0xFFF8FAFC),
    lightSurface: Color(0xFFFFFFFF),
    lightSubtleSurface: Color(0xFFF1F5F9),
    lightOnSurface: Color(0xFF0F172A),
    lightBorder: Color(0xFFCBD5E1),
    lightSuccess: Color(0xFF15803D),
    lightWarningAmber: Color(0xFFB45309),
    lightStreak: Color(0xFFD97706),
    darkPrimary: Color(0xFF5EEAD4),
    darkOnPrimary: Color(0xFF042F2E),
    darkSecondary: Color(0xFF94A3B8),
    darkBackground: Color(0xFF0F1216),
    darkSurface: Color(0xFF161B22),
    darkSubtleSurface: Color(0xFF1E242D),
    darkOnSurface: Color(0xFFE2E8F0),
    darkBorder: Color(0xFF2D3542),
    darkSuccess: Color(0xFF4ADE80),
    darkWarningAmber: Color(0xFFF59E0B),
    darkStreak: Color(0xFFFBBF24),
  ),
  // 8. Emerald & Gold
  DesignDirectionSpec(
    index: 7,
    id: 'emerald_gold',
    fontFamily: AppFontFamily.cairo,
    density: DesignDensity.balanced,
    cardRadius: 14,
    chipRadius: 10,
    buttonRadius: 12,
    useHairlineBorder: true,
    elevation: 0.5,
    lightPrimary: Color(0xFF14532D),
    lightOnPrimary: Color(0xFFFFFFFF),
    lightSecondary: Color(0xFFA8781C),
    lightBackground: Color(0xFFFBF9F3),
    lightSurface: Color(0xFFFFFFFF),
    lightSubtleSurface: Color(0xFFF2EFE5),
    lightOnSurface: Color(0xFF15221B),
    lightBorder: Color(0xFFE0DAC9),
    lightSuccess: Color(0xFF15803D),
    lightWarningAmber: Color(0xFFB45309),
    lightStreak: Color(0xFFB48327),
    darkPrimary: Color(0xFF6EE7B7),
    darkOnPrimary: Color(0xFF052E16),
    darkSecondary: Color(0xFFE5B85C),
    darkBackground: Color(0xFF0C1611),
    darkSurface: Color(0xFF13221B),
    darkSubtleSurface: Color(0xFF1A2E25),
    darkOnSurface: Color(0xFFECF3EE),
    darkBorder: Color(0xFF274034),
    darkSuccess: Color(0xFF6EE7B7),
    darkWarningAmber: Color(0xFFF59E0B),
    darkStreak: Color(0xFFE5B85C),
  ),
];
