import 'package:flutter/material.dart';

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
}