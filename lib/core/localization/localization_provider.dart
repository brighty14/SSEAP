import 'package:flutter/material.dart';

class LocalizationProvider extends ChangeNotifier {
  Locale _locale = const Locale('en'); // Default to English
  
  Locale get locale => _locale;

  void setLocale(Locale locale) {
    if (!['en', 'hi', 'kn', 'ml', 'ta'].contains(locale.languageCode)) return;
    _locale = locale;
    notifyListeners();
  }
}
