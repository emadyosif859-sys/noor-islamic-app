import 'package:material_ui/material_ui.dart';

/// Calm modern Islamic palette: emerald green & warm gold with light and dark themes.
class AppColors {
  // Brand Emerald
  static const Color emeraldDark = Color(0xFF0A3D31);
  static const Color emerald = Color(0xFF0E5A46);
  static const Color emeraldLight = Color(0xFF1A7A5E);
  static const Color emeraldSoft = Color(0xFFE3F0EC);

  // Warm Gold accents
  static const Color gold = Color(0xFFC9A24B);
  static const Color goldBright = Color(0xFFD9B664);
  static const Color goldSoft = Color(0xFFF6EFDE);

  // Light surfaces (warm ivory reminiscent of calm paper)
  static const Color lightBg = Color(0xFFF8F5EE);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE6DEC9);
  static const Color lightText = Color(0xFF16241F);
  static const Color lightMuted = Color(0xFF5D7068);

  // Dark surfaces (deep serene emerald night)
  static const Color darkBg = Color(0xFF081612);
  static const Color darkCard = Color(0xFF102620);
  static const Color darkSurface = Color(0xFF153129);
  static const Color darkBorder = Color(0xFF1F4237);
  static const Color darkText = Color(0xFFF2EFE6);
  static const Color darkMuted = Color(0xFF9FB5AC);
}

class AppTheme {
  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.emerald,
      onPrimary: Colors.white,
      primaryContainer: AppColors.emeraldSoft,
      onPrimaryContainer: AppColors.emeraldDark,
      secondary: AppColors.gold,
      onSecondary: Color(0xFF231B08),
      secondaryContainer: AppColors.goldSoft,
      onSecondaryContainer: Color(0xFF523F12),
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: AppColors.lightCard,
      onSurface: AppColors.lightText,
      surfaceContainerHighest: Color(0xFFEDE8DB),
      onSurfaceVariant: AppColors.lightMuted,
      outline: AppColors.lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.lightBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBg,
        foregroundColor: AppColors.lightText,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.lightText,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightCard,
        indicatorColor: AppColors.emeraldSoft,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.emerald : AppColors.lightMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.emerald : AppColors.lightMuted,
            size: 24,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightBorder,
        thickness: 1,
      ),
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.goldBright,
      onPrimary: AppColors.darkBg,
      primaryContainer: AppColors.darkSurface,
      onPrimaryContainer: AppColors.goldBright,
      secondary: AppColors.emeraldLight,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFF133A2E),
      onSecondaryContainer: Color(0xFFBDE3D5),
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF601410),
      surface: AppColors.darkCard,
      onSurface: AppColors.darkText,
      surfaceContainerHighest: AppColors.darkSurface,
      onSurfaceVariant: AppColors.darkMuted,
      outline: AppColors.darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBg,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.darkText,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkCard,
        indicatorColor: AppColors.darkSurface,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.goldBright : AppColors.darkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.goldBright : AppColors.darkMuted,
            size: 24,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 1,
      ),
    );
  }
}
