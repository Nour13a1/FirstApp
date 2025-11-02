import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
//import 'package:untitled4/vmmodels/ThemeVM.dart';

import '../../Core/viewmodels/Theme_vm.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("settings".tr())),
      body: Consumer<ThemeVM>(
        builder: (context, themeVM, child) {
          return Column(
            children: [
              // Language Switch
              Card(
                child: ListTile(
                  title: Text('language'.tr()),
                  subtitle: Text(_getCurrentLanguage(context)),
                  leading: Icon(Icons.language),
                  trailing: Switch(
                    value: _isArabic(context),
                    onChanged: (value) {
                      _toggleLanguage(context, value);
                    },
                  ),
                ),
              ),

              // Theme Mode Switch
              Card(
                child: ListTile(
                  title: Text('mode'.tr()),
                  subtitle: Text(themeVM.isDark ? 'Dark'.tr() : 'Light'.tr()),
                  leading: Icon(themeVM.isDark ? Icons.dark_mode : Icons.light_mode),
                  trailing: Switch(
                    value: themeVM.isDark,
                    onChanged: (value) {
                      Provider.of<ThemeVM>(context, listen: false).toggleTheme();
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Check if current locale is Arabic
  bool _isArabic(BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'ar';
  }

  // Get current language display text
  String _getCurrentLanguage(BuildContext context) {
    return _isArabic(context) ? 'العربية' : 'English';
  }

  // Toggle between Arabic and English
  void _toggleLanguage(BuildContext context, bool toArabic) {
    if (toArabic) {
      // Switch to Arabic
      context.setLocale(Locale('ar'));
    } else {
      // Switch to English
      context.setLocale(Locale('en'));
    }
  }
}