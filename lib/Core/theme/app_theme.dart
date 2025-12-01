import 'package:flutter/material.dart';

/*
class AppTheme{
  static ThemeData light = ThemeData(
      useMaterial3: false,
      // primaryColor: Colors.red,
      elevatedButtonTheme: ElevatedButtonThemeData(style:
      ElevatedButton.styleFrom(
        elevation: 10,
        shadowColor: Colors.blue,

      )
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.yellow,
      ),
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.red)
  );
  static ThemeData dark = ThemeData(

      brightness: Brightness.dark
  );

  static ThemeMode toggleTheme(String theme){
    if(theme == "light")
      return ThemeMode.light;
    else
      return ThemeMode.dark;
  }
}*/
import 'package:flutter/material.dart';

class AppTheme {
  // Light Theme - Modern & Professional
  static ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: Colors.brown,      // Professional blue
      secondary: Color(0xFF00C853),    // Success green
      tertiary: Color(0xFFFF6D00),     // Accent orange
      surface: Color(0xFFFFFFFF),      // White background
      surfaceVariant: Color(0xFFF5F5F5), // Light gray
      background: Color(0xFFFAFAFA),   // Off-white
      onPrimary: Color(0xFFFFFFFF),    // White text on primary
      onSecondary: Color(0xFFFFFFFF),  // White text on secondary
      onSurface: Color(0xFF1A1A1A),    // Dark text on surface
      error: Color(0xFFD32F2F),        // Error red
    ),

    // App Bar Theme
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.brown,
      foregroundColor: Colors.white,
      elevation: 2,
      shadowColor: Colors.black26,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
    ),

    // Elevated Button Theme
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFF0066CC),
        foregroundColor: Colors.white,
        elevation: 3,
        shadowColor: Color(0xFF0066CC).withOpacity(0.3),
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    // Floating Action Button Theme
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF00C853),
      foregroundColor: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    // Text Theme
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: Color(0xFF1A1A1A),
      ),
      displayMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1A1A1A),
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1A1A1A),
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: Color(0xFF333333),
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: Color(0xFF666666),
      ),
      labelLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),

    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFFE0E0E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF0066CC), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFFD32F2F)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFFD32F2F), width: 2),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: TextStyle(color: Color(0xFF666666)),
      hintStyle: TextStyle(color: Color(0xFF999999)),
    ),

    // Card Theme

    // Dialog Theme

    // Bottom Navigation Bar Theme
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: Color(0xFF0066CC),
      unselectedItemColor: Color(0xFF999999),
      elevation: 8,
      type: BottomNavigationBarType.fixed,
    ),

    // Divider Theme
    dividerTheme: DividerThemeData(
      color: Color(0xFFE0E0E0),
      thickness: 1,
      space: 1,
    ),
  );

  // Dark Theme - Elegant & Modern
  static ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: Color(0xFF66BB6A),          // Soft green
      secondary: Color(0xFF29B6F6),        // Light blue
      tertiary: Color(0xFFFFB74D),         // Warm orange
      surface: Color(0xFF1E1E1E),          // Dark surface
      surfaceVariant: Color(0xFF2D2D2D),   // Slightly lighter dark
      background: Color(0xFF121212),       // Dark background
      onPrimary: Color(0xFF000000),        // Black text on primary
      onSecondary: Color(0xFF000000),      // Black text on secondary
      onSurface: Color(0xFFFFFFFF),        // White text on surface
      error: Color(0xFFCF6679),            // Soft error red
    ),

    // App Bar Theme - Dark
    appBarTheme: AppBarTheme(
      backgroundColor: Color(0xFF1E1E1E),
      foregroundColor: Colors.white,
      elevation: 2,
      shadowColor: Colors.black45,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
    ),

    // Elevated Button Theme - Dark
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFF66BB6A),
        foregroundColor: Colors.black,
        elevation: 3,
        shadowColor: Colors.black45,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    // Floating Action Button Theme - Dark
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF29B6F6),
      foregroundColor: Colors.black,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    // Text Theme - Dark
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
      displayMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: Color(0xFFE0E0E0),
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: Color(0xFFB0B0B0),
      ),
      labelLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
    ),

    // Input Decoration Theme - Dark
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFF2D2D2D),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF404040)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF404040)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF66BB6A), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFFCF6679)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFFCF6679), width: 2),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: TextStyle(color: Color(0xFFB0B0B0)),
      hintStyle: TextStyle(color: Color(0xFF808080)),
    ),


    // Bottom Navigation Bar Theme - Dark
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF1E1E1E),
      selectedItemColor: Color(0xFF66BB6A),
      unselectedItemColor: Color(0xFF808080),
      elevation: 8,
      type: BottomNavigationBarType.fixed,
    ),

    // Divider Theme - Dark
    dividerTheme: DividerThemeData(
      color: Color(0xFF404040),
      thickness: 1,
      space: 1,
    ),
  );

  // Theme Mode Toggle
  static ThemeMode toggleTheme(String theme) {
    return theme == "light" ? ThemeMode.light : ThemeMode.dark;
  }

  // Additional Theme Utilities
  static Color getSuccessColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? Color(0xFF00C853)
        : Color(0xFF66BB6A);
  }

  static Color getWarningColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? Color(0xFFFF6D00)
        : Color(0xFFFFB74D);
  }

  static Color getErrorColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? Color(0xFFD32F2F)
        : Color(0xFFCF6679);
  }

  // Gradient backgrounds
  static LinearGradient getPrimaryGradient(BuildContext context) {
    return LinearGradient(
      colors: [
        Theme.of(context).colorScheme.primary,
        Theme.of(context).colorScheme.primary.withOpacity(0.8),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  // Text styles for specific use cases
  static TextStyle productTitleStyle(BuildContext context) {
    return TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }

  static TextStyle productPriceStyle(BuildContext context) {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.secondary,
    );
  }

  static TextStyle productDescriptionStyle(BuildContext context) {
    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
    );
  }
}