import 'package:flutter/material.dart';
import 'l10n.dart';

class LanguageController extends ChangeNotifier {
  AppLanguage _language = AppLanguage.tr;

  AppLanguage get language => _language;
  S get s => S.of(_language);

  void setLanguage(AppLanguage lang) {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
  }
}
