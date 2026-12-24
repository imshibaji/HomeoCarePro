import 'package:flutter/material.dart';
import 'app_constants.dart';

/// Distinct Day (Light) & Night (Dark) visual themes tailored to
/// Desktop Studio, Mobile-First, and Web Portal UIs.
class AppTheme {
  AppTheme._();

  // Shared Day (Light) clinical palette anchors
  static const Color tealPrimary = Color(0xFF0F4C5C);
  static const Color tealDark = Color(0xFF0A3642);
  static const Color tealAccent = Color(0xFF1A7A91);
  static const Color tealSoft = Color(0xFFF0F9FB);
  static const Color slateBg = Color(0xFFF4F7F9);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF64748B);

  // Mobile-first energetic clinical accent
  static const Color mobilePrimary = Color(0xFF0B6E7D);
  static const Color mobileBg = Color(0xFFF2F6F8);

  // Web SaaS clean indigo-teal accent
  static const Color webPrimary = Color(0xFF0E5A6F);
  static const Color webBg = Color(0xFFF7FAFC);

  // Shared Night (Dark) palette anchors
  static const Color darkBg = Color(0xFF0B1218);
  static const Color darkSurface = Color(0xFF131D27);
  static const Color darkSurfaceAlt = Color(0xFF1A2734);
  static const Color darkBorder = Color(0xFF283848);
  static const Color darkTextPrimary = Color(0xFFE2E8F0);
  static const Color darkTextMuted = Color(0xFF94A3B8);
  static const Color darkTealAccent = Color(0xFF2DD4BF);
  static const Color darkMobilePrimary = Color(0xFF14B8A6);
  static const Color darkWebPrimary = Color(0xFF22D3EE);


  // Theme-aware semantic helpers so every screen stays high-contrast in Day & Night modes
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color primaryHeading(BuildContext context) =>
      isDark(context) ? const Color(0xFF5EEAD4) : tealPrimary;

  static Color bodyText(BuildContext context) =>
      isDark(context) ? darkTextPrimary : textPrimary;

  static Color subText(BuildContext context) =>
      isDark(context) ? const Color(0xFFCBD5E1) : const Color(0xFF334155);

  static Color mutedText(BuildContext context) =>
      isDark(context) ? darkTextMuted : textMuted;

  static Color softBox(BuildContext context) =>
      isDark(context) ? const Color(0xFF132A35) : tealSoft;

  static Color softBoxBorder(BuildContext context) =>
      isDark(context) ? const Color(0xFF1E4E5F) : const Color(0xFFBAE6FD);

  static Color panelBg(BuildContext context) =>
      isDark(context) ? const Color(0xFF182430) : const Color(0xFFF8FAFC);

  static Color cardSurface(BuildContext context) =>
      isDark(context) ? darkSurface : Colors.white;

  static Color borderColor(BuildContext context) =>
      isDark(context) ? darkBorder : borderLight;

  static ThemeData themeForMode({
    required UiPlatformMode platform,
    required bool isDark,
  }) {
    return switch (platform) {
      UiPlatformMode.mobile => isDark ? mobileDarkTheme() : mobileTheme(),
      UiPlatformMode.web => isDark ? webDarkTheme() : webTheme(),
      UiPlatformMode.desktop || UiPlatformMode.auto =>
        isDark ? desktopDarkTheme() : desktopTheme(),
    };
  }

  static ThemeData desktopTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: tealPrimary,
        primary: tealPrimary,
        secondary: tealAccent,
        surface: Colors.white,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: slateBg,
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: borderLight),
        ),
      ),
      inputDecorationTheme: _inputTheme(borderRadius: 8, focusColor: tealPrimary),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tealPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: Color(0xFFCBD5E1)),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  static ThemeData desktopDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: darkTealAccent,
        primary: darkTealAccent,
        secondary: const Color(0xFF38BDF8),
        surface: darkSurface,
        onSurface: darkTextPrimary,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: darkBg,
      dataTableTheme: const DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(Color(0xFF182430)),
        headingTextStyle: TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.w700, fontSize: 12.5),
        dataTextStyle: TextStyle(color: darkTextPrimary, fontSize: 13),
        dividerThickness: 0.7,
      ),
      dividerColor: darkBorder,
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      inputDecorationTheme: _inputTheme(
        borderRadius: 8,
        focusColor: darkTealAccent,
        isDark: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0F766E),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkTextPrimary,
          side: const BorderSide(color: darkBorder),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkSurfaceAlt,
        selectedColor: const Color(0xFF0F766E),
        labelStyle: const TextStyle(color: darkTextPrimary),
        secondaryLabelStyle: const TextStyle(color: Colors.white),
        side: const BorderSide(color: darkBorder),
      ),
    );
  }

  static ThemeData mobileTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: mobilePrimary,
        primary: mobilePrimary,
        secondary: const Color(0xFF14B8A6),
        surface: Colors.white,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: mobileBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: mobilePrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.06),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: _inputTheme(borderRadius: 14, focusColor: mobilePrimary),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: mobilePrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: mobilePrimary.withOpacity(0.14),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 68,
      ),
    );
  }

  static ThemeData mobileDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: darkMobilePrimary,
        primary: darkMobilePrimary,
        secondary: const Color(0xFF2DD4BF),
        surface: darkSurface,
        onSurface: darkTextPrimary,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: darkBg,
      dataTableTheme: const DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(Color(0xFF182430)),
        headingTextStyle: TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.w700, fontSize: 12.5),
        dataTextStyle: TextStyle(color: darkTextPrimary, fontSize: 13),
        dividerThickness: 0.7,
      ),
      dividerColor: darkBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0A2A33),
        foregroundColor: darkTextPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      inputDecorationTheme: _inputTheme(
        borderRadius: 14,
        focusColor: darkMobilePrimary,
        isDark: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0F766E),
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: darkSurface,
        indicatorColor: darkMobilePrimary.withOpacity(0.22),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 68,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkSurfaceAlt,
        selectedColor: const Color(0xFF0F766E),
        labelStyle: const TextStyle(color: darkTextPrimary),
        secondaryLabelStyle: const TextStyle(color: Colors.white),
        side: const BorderSide(color: darkBorder),
      ),
    );
  }

  static ThemeData webTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: webPrimary,
        primary: webPrimary,
        secondary: const Color(0xFF0284C7),
        surface: Colors.white,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: webBg,
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFE5EAF0)),
        ),
      ),
      inputDecorationTheme: _inputTheme(borderRadius: 10, focusColor: webPrimary),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: webPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  static ThemeData webDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: darkWebPrimary,
        primary: darkWebPrimary,
        secondary: const Color(0xFF38BDF8),
        surface: darkSurface,
        onSurface: darkTextPrimary,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: darkBg,
      dataTableTheme: const DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(Color(0xFF182430)),
        headingTextStyle: TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.w700, fontSize: 12.5),
        dataTextStyle: TextStyle(color: darkTextPrimary, fontSize: 13),
        dividerThickness: 0.7,
      ),
      dividerColor: darkBorder,
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      inputDecorationTheme: _inputTheme(
        borderRadius: 10,
        focusColor: darkWebPrimary,
        isDark: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0E7490),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkSurfaceAlt,
        selectedColor: const Color(0xFF0E7490),
        labelStyle: const TextStyle(color: darkTextPrimary),
        secondaryLabelStyle: const TextStyle(color: Colors.white),
        side: const BorderSide(color: darkBorder),
      ),
    );
  }

  static InputDecorationTheme _inputTheme({
    required double borderRadius,
    required Color focusColor,
    bool isDark = false,
  }) {
    final borderColor = isDark ? darkBorder : const Color(0xFFCBD5E1);
    return InputDecorationTheme(
      filled: true,
      fillColor: isDark ? darkSurfaceAlt : Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: focusColor, width: 1.6),
      ),
    );
  }
}
