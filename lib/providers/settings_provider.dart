import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this.language);
  Locale language;
  ThemeMode mode = ThemeMode.system;
  void changeTheme(bool dark) {
    mode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Future<void> switchLanguage(BuildContext context) async {
    final next = language.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    await context.setLocale(next);
    language = next;
    notifyListeners();
  }
}
