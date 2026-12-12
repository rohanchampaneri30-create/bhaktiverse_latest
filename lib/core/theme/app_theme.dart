import 'package:flutter/material.dart';

class AppTheme {
  // Sacred Divine Palette - Harmonized with App Logo
  static const Color saffronPrimary = Color(0xFFFF7A00); // Deep Radiant Saffron
  static const Color saffronLight = Color(0xFFFFAB40);
  static const Color goldAccent = Color(0xFFFFC107); // Sacred Temple Gold
  static const Color royalAmethyst = Color(0xFF7928CA); // Cosmic Spiritual Purple
  static const Color royalAmethystLight = Color(0xFFA855F7);
  static const Color morPankhTeal = Color(0xFF00B4D8); // Krishna Peacock Feather Jewel
  static const Color tulsiEmerald = Color(0xFF10B981); // Sacred Tulsi Green
  static const Color lotusPink = Color(0xFFF43F5E); // Divine Lotus
  
  // Backgrounds
  static const Color lightBg = Color(0xFFFAF7F2); // Warm temple marble
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceHigher = Color(0xFFF3EFE6);

  static const Color darkBg = Color(0xFF0F091E); // Deep cosmic midnight amethyst
  static const Color darkSurface = Color(0xFF191030); // Layer 1 surface
  static const Color darkSurfaceHigher = Color(0xFF261845); // Layer 2 elevated card

  // Gradient Presets matching the App Logo
  static const LinearGradient saffronGradient = LinearGradient(
    colors: [Color(0xFFFF7A00), Color(0xFFFF9E00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient divineAuraGradient = LinearGradient(
    colors: [Color(0xFFFF7A00), Color(0xFF7928CA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cosmicMandalaGradient = LinearGradient(
    colors: [Color(0xFF2A164D), Color(0xFF140A28)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFD54F), Color(0xFFFF7A00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient morPankhGradient = LinearGradient(
    colors: [Color(0xFF00B4D8), Color(0xFF0077B6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [Color(0xFF23153D), Color(0xFF160D29)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: saffronPrimary,
      primary: saffronPrimary,
      secondary: royalAmethyst,
      tertiary: goldAccent,
      surface: lightSurface,
      surfaceContainerHighest: lightSurfaceHigher,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: lightBg,
      fontFamily: 'sans-serif',
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: Color(0xFF1C1917),
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: Color(0xFF1C1917)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        color: lightSurface,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: lightSurface.withValues(alpha: 0.95),
        indicatorColor: saffronPrimary.withValues(alpha: 0.15),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: saffronPrimary);
          }
          return const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFF78716C));
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: saffronPrimary, size: 24);
          }
          return const IconThemeData(color: Color(0xFF78716C), size: 24);
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: saffronPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
    );
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: saffronPrimary,
      primary: saffronLight,
      secondary: royalAmethystLight,
      tertiary: goldAccent,
      surface: darkSurface,
      surfaceContainerHighest: darkSurfaceHigher,
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkBg,
      fontFamily: 'sans-serif',
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        color: darkSurface,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: darkSurface.withValues(alpha: 0.95),
        indicatorColor: saffronLight.withValues(alpha: 0.20),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: saffronLight);
          }
          return const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFFA8A29E));
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: saffronLight, size: 24);
          }
          return const IconThemeData(color: Color(0xFFA8A29E), size: 24);
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: saffronPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
    );
  }
}
