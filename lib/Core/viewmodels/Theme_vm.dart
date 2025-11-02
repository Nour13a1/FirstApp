import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ThemeVM extends ChangeNotifier{
  bool isDark = false;
  ThemeMode get getThemeMode{
    return isDark? ThemeMode.dark: ThemeMode.light;
  }


  toggleTheme(){
    isDark = !isDark;
    notifyListeners();
    //return getThemeMode;

  }
}