import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Light theme colors
  static const _lightPrimary = Color(0xFF00BFA5);
  static const _lightSecondary = Color(0xFF2196F3);
  static const _lightBackground = Color(0xFFF5F7FA);
  static const _lightSurface = Colors.white;
  static const _lightOnSurface = Color(0xFF1A1A1A);
  static const _lightOnSurfaceVariant = Color(0xFF4A4A4A);
  
  // Dark theme colors - OPTIMIZED for eye comfort
  static const _darkPrimary = Color(0xFF5DDCC4); // Warmer, softer teal
  static const _darkSecondary = Color(0xFF7FA8E8); // Muted blue, less harsh
  static const _darkBackground = Color(0xFF0D0D0D); // Deep black for OLED
  static const _darkSurface = Color(0xFF1A1A1A); // Primary surface
  static const _darkSurfaceVariant = Color(0xFF242424); // Elevated surface
  static const _darkSurfaceHighlight = Color(0xFF2E2E2E); // Highest elevation
  static const _darkOnSurface = Color(0xFFE0E0E0); // Warm off-white, not pure white
  static const _darkOnSurfaceVariant = Color(0xFFA8A8A8); // Softer gray
  static const _darkOnSurfaceMuted = Color(0xFF888888); // Very muted text
  
  // Success/Error colors for dark mode - warmer tones
  static const _darkSuccess = Color(0xFF5DDCC4); // Matches primary
  static const _darkError = Color(0xFFFF7A7A); // Softer, warmer red
  static const _darkWarning = Color(0xFFFFB84D); // Warm amber
  
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: _lightPrimary,
    scaffoldBackgroundColor: _lightBackground,
    
    appBarTheme: AppBarTheme(
      backgroundColor: _lightSurface,
      elevation: 0,
      iconTheme: const IconThemeData(color: _lightOnSurface),
      titleTextStyle: GoogleFonts.urbanist(
        color: _lightOnSurface,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      surfaceTintColor: Colors.transparent,
    ),
    
    textTheme: GoogleFonts.urbanistTextTheme(
      ThemeData.light().textTheme.apply(
        bodyColor: _lightOnSurface,
        displayColor: _lightOnSurface,
      ),
    ),
    
    cardColor: _lightSurface,
    
    colorScheme: const ColorScheme.light(
      primary: _lightPrimary,
      secondary: _lightSecondary,
      surface: _lightSurface,
      background: _lightBackground,
      onSurface: _lightOnSurface,
      onSurfaceVariant: _lightOnSurfaceVariant,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      error: Color(0xFFD32F2F),
      onError: Colors.white,
    ),
    
    dividerColor: Colors.black.withOpacity(0.08),
    
    iconTheme: const IconThemeData(
      color: _lightOnSurfaceVariant,
    ),
  );

  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: _darkPrimary,
    scaffoldBackgroundColor: _darkBackground,
    
    appBarTheme: AppBarTheme(
      backgroundColor: _darkSurface,
      elevation: 0,
      iconTheme: const IconThemeData(color: _darkOnSurface),
      titleTextStyle: GoogleFonts.urbanist(
        color: _darkOnSurface,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      surfaceTintColor: Colors.transparent,
    ),
    
    textTheme: GoogleFonts.urbanistTextTheme(
      ThemeData.dark().textTheme.apply(
        bodyColor: _darkOnSurface,
        displayColor: _darkOnSurface,
      ),
    ),
    
    cardColor: _darkSurface,
    
    colorScheme: const ColorScheme.dark(
      primary: _darkPrimary,
      secondary: _darkSecondary,
      surface: _darkSurface,
      surfaceVariant: _darkSurfaceVariant,
      background: _darkBackground,
      onSurface: _darkOnSurface,
      onSurfaceVariant: _darkOnSurfaceVariant,
      onPrimary: Color(0xFF003D33),
      onSecondary: Color(0xFF002449),
      error: _darkError,
      onError: Color(0xFF1A1A1A),
    ),
    
    dividerColor: Colors.white.withOpacity(0.06),
    
    iconTheme: const IconThemeData(
      color: _darkOnSurfaceVariant,
    ),
    
    // Input decoration theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _darkSurfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _darkPrimary, width: 2),
      ),
      labelStyle: const TextStyle(color: _darkOnSurfaceVariant),
      hintStyle: TextStyle(color: _darkOnSurfaceMuted.withOpacity(0.6)),
    ),
    
    // Switch theme
    switchTheme: SwitchThemeData(
      thumbColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return _darkPrimary;
        }
        return _darkOnSurfaceVariant;
      }),
      trackColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return _darkPrimary.withOpacity(0.4);
        }
        return _darkSurfaceVariant;
      }),
    ),
  );
  
  // Helper methods for adaptive colors
  static Color getAdaptiveColor(BuildContext context, {
    required Color lightColor,
    required Color darkColor,
  }) {
    return Theme.of(context).brightness == Brightness.dark 
        ? darkColor 
        : lightColor;
  }
  
  static Color textPrimary(BuildContext context) => 
      getAdaptiveColor(context, lightColor: _lightOnSurface, darkColor: _darkOnSurface);
      
  static Color textSecondary(BuildContext context) => 
      getAdaptiveColor(context, lightColor: _lightOnSurfaceVariant, darkColor: _darkOnSurfaceVariant);
      
  static Color textMuted(BuildContext context) => 
      getAdaptiveColor(context, lightColor: _lightOnSurfaceVariant, darkColor: _darkOnSurfaceMuted);
      
  static Color cardBackground(BuildContext context) => 
      getAdaptiveColor(context, lightColor: _lightSurface, darkColor: _darkSurface);
      
  static Color elevatedCard(BuildContext context) => 
      getAdaptiveColor(context, lightColor: _lightSurface, darkColor: _darkSurfaceVariant);
      
  static Color highlightCard(BuildContext context) => 
      getAdaptiveColor(context, lightColor: _lightSurface, darkColor: _darkSurfaceHighlight);
  
  // Dashboard-specific colors
  static Color successColor(BuildContext context) =>
      getAdaptiveColor(context, lightColor: const Color(0xFF00BFA5), darkColor: _darkSuccess);
      
  static Color errorColor(BuildContext context) =>
      getAdaptiveColor(context, lightColor: const Color(0xFFFF5252), darkColor: _darkError);
      
  static Color warningColor(BuildContext context) =>
      getAdaptiveColor(context, lightColor: const Color(0xFFFFB300), darkColor: _darkWarning);
      
  static Color infoColor(BuildContext context) =>
      getAdaptiveColor(context, lightColor: const Color(0xFF2196F3), darkColor: _darkSecondary);
  
  // Shadow helpers for dark mode
  static List<BoxShadow> getCardShadow(BuildContext context, {Color? color}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (isDark) {
      return [
        BoxShadow(
          color: Colors.black.withOpacity(0.25),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
    } else {
      return [
        BoxShadow(
          color: (color ?? Colors.black).withOpacity(0.06),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ];
    }
  }
  
  static List<BoxShadow> getElevatedShadow(BuildContext context, {Color? color}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (isDark) {
      return [
        BoxShadow(
          color: Colors.black.withOpacity(0.35),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
    } else {
      return [
        BoxShadow(
          color: (color ?? Colors.black).withOpacity(0.08),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
    }
  }
}