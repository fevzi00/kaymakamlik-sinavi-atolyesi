import 'package:flutter/material.dart';

/// Shared editorial foundation; exam brands can supply their own color scheme.
class AppTheme {
  static const lightBg = Color(0xFFFFFFFF);
  static const darkBg = Color(0xFF2B2B2C);
  static ThemeData get lightTheme => build(Brightness.light);
  static ThemeData get darkTheme => build(Brightness.dark);
  static ThemeData get vibrantTheme => build(Brightness.light, vibrant: true);

  static ThemeData build(Brightness brightness, {bool vibrant = false}) {
    final dark = brightness == Brightness.dark;
    final scheme = vibrant
        ? const ColorScheme.light(
            primary: Color(0xFF56358C),
            onPrimary: Colors.white,
            secondary: Color(0xFF006B63),
            onSecondary: Colors.white,
            tertiary: Color(0xFFAB412C),
            onTertiary: Colors.white,
            surface: Color(0xFFFFE4D4),
            onSurface: Color(0xFF2B2339),
            surfaceContainerLow: Color(0xFFFFF1E7),
            surfaceContainerHighest: Color(0xFFF3CFBD),
            onSurfaceVariant: Color(0xFF645269),
            outlineVariant: Color(0xFFCBB0B8),
            primaryContainer: Color(0xFFDFCCFF),
            onPrimaryContainer: Color(0xFF3E226C),
            error: Color(0xFF810D1B),
            onError: Colors.white,
            errorContainer: Color(0xFFFBE9ED),
            onErrorContainer: Color(0xFF78172B),
          )
        : dark
        ? const ColorScheme.dark(
            primary: Color(0xFF88F4FF),
            onPrimary: Color(0xFF172F33),
            secondary: Color(0xFF1F9CE4),
            onSecondary: Color(0xFF101F29),
            tertiary: Color(0xFFF50057),
            onTertiary: Color(0xFF19000A),
            surface: darkBg,
            onSurface: Color(0xFFF2F2ED),
            surfaceContainerLow: Color(0xFF333335),
            surfaceContainerHighest: Color(0xFF3C3D40),
            onSurfaceVariant: Color(0xFFBCC1C3),
            outlineVariant: Color(0xFF4B4D50),
            primaryContainer: Color(0xFF30464A),
            onPrimaryContainer: Color(0xFF88F4FF),
            error: Color(0xFFFFABB8),
            onError: Color(0xFF430E1D),
            errorContainer: Color(0xFF4B3037),
            onErrorContainer: Color(0xFFFFD9DF),
          )
        : const ColorScheme.light(
            primary: Color(0xFF018558),
            onPrimary: Colors.white,
            secondary: Color(0xFFBDE902),
            onSecondary: Color(0xFF253000),
            tertiary: Color(0xFFFEF031),
            onTertiary: Color(0xFF343000),
            surface: lightBg,
            onSurface: Color(0xFF202923),
            surfaceContainerLow: Color(0xFFF6F8F5),
            surfaceContainerHighest: Color(0xFFEDF1EB),
            onSurfaceVariant: Color(0xFF59645D),
            outlineVariant: Color(0xFFDCE3DA),
            primaryContainer: Color(0xFFE4F2EA),
            onPrimaryContainer: Color(0xFF006540),
            error: Color(0xFFAD2944),
            onError: Colors.white,
            errorContainer: Color(0xFFFBE9ED),
            onErrorContainer: Color(0xFF78172B),
          );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    final text = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    // One shared state layer for buttons, cards, menus, tabs and navigation.
    // Disabled controls never show an interactive state.
    WidgetStateProperty<Color?> overlay(Color color) =>
        WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return Colors.transparent;
          if (states.contains(WidgetState.pressed)) {
            return color.withValues(alpha: .22);
          }
          if (states.contains(WidgetState.focused)) {
            return color.withValues(alpha: .16);
          }
          if (states.contains(WidgetState.hovered)) {
            return color.withValues(alpha: .08);
          }
          return null;
        });
    final pressOverlay = overlay(scheme.primary);
    return base.copyWith(
      extensions: [if (vibrant) const ModeTilePalette()],
      splashFactory: InkRipple.splashFactory,
      splashColor: scheme.primary.withValues(alpha: .22),
      highlightColor: scheme.primary.withValues(alpha: .10),
      hoverColor: scheme.primary.withValues(alpha: .08),
      focusColor: scheme.primary.withValues(alpha: .16),
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text.copyWith(
        headlineLarge: text.headlineLarge?.copyWith(
          fontFamily: 'serif',
          fontSize: 36,
          height: 1.15,
          fontWeight: FontWeight.w500,
        ),
        headlineMedium: text.headlineMedium?.copyWith(
          fontFamily: 'serif',
          fontSize: 30,
          height: 1.2,
          fontWeight: FontWeight.w500,
        ),
        headlineSmall: text.headlineSmall?.copyWith(
          fontFamily: 'serif',
          fontSize: 26,
          height: 1.25,
        ),
        titleLarge: text.titleLarge?.copyWith(fontSize: 21, height: 1.35),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.5),
      ),
      appBarTheme: AppBarTheme(
        titleSpacing: 24,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: shape.copyWith(side: BorderSide(color: scheme.outlineVariant)),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: shape,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ).copyWith(overlayColor: overlay(scheme.onPrimary)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          shape: shape,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ).copyWith(overlayColor: overlay(scheme.onPrimary)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outlineVariant),
          shape: shape,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.all(16),
        ).copyWith(overlayColor: pressOverlay),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: shape,
        ).copyWith(overlayColor: pressOverlay),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          overlayColor: pressOverlay,
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        overlayColor: pressOverlay,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
            size: 24,
          ),
        ),
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 76,
        labelTextStyle: WidgetStatePropertyAll(
          text.labelSmall?.copyWith(fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        color: WidgetStateProperty.resolveWith((states) {
          final surface = states.contains(WidgetState.selected)
              ? scheme.primaryContainer
              : scheme.surfaceContainerLow;
          return states.contains(WidgetState.pressed) &&
                  !states.contains(WidgetState.disabled)
              ? Color.alphaBlend(scheme.primary.withValues(alpha: .18), surface)
              : surface;
        }),
        selectedColor: scheme.primaryContainer,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: text.labelLarge?.copyWith(
          color: scheme.onPrimaryContainer,
        ),
        checkmarkColor: scheme.onPrimaryContainer,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
      ),
    );
  }
}

/// Colored module surfaces are exclusive to the user's vibrant appearance.
class ModeTilePalette extends ThemeExtension<ModeTilePalette> {
  final Color coral, lilac, aqua, amber;
  const ModeTilePalette({
    this.coral = const Color(0xFFFFB6A3),
    this.lilac = const Color(0xFFD6C1FA),
    this.aqua = const Color(0xFF9FE3D5),
    this.amber = const Color(0xFFF9D681),
  });
  List<Color> get colors => [coral, lilac, aqua, amber, aqua, lilac];
  @override
  ModeTilePalette copyWith({
    Color? coral,
    Color? lilac,
    Color? aqua,
    Color? amber,
  }) => ModeTilePalette(
    coral: coral ?? this.coral,
    lilac: lilac ?? this.lilac,
    aqua: aqua ?? this.aqua,
    amber: amber ?? this.amber,
  );
  @override
  ModeTilePalette lerp(covariant ModeTilePalette? other, double t) =>
      other == null
      ? this
      : ModeTilePalette(
          coral: Color.lerp(coral, other.coral, t)!,
          lilac: Color.lerp(lilac, other.lilac, t)!,
          aqua: Color.lerp(aqua, other.aqua, t)!,
          amber: Color.lerp(amber, other.amber, t)!,
        );
}
