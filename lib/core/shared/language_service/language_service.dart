import 'package:flutter/material.dart';

abstract class LanguageService {
  String get currentLanguageCode;
  bool get isArabic;
}

class LanguageServiceImpl implements LanguageService {
  LanguageServiceImpl(this.navigatorKey);

  final GlobalKey<NavigatorState> navigatorKey;

  @override
  String get currentLanguageCode {
    final context = navigatorKey.currentContext;

    if (context == null) return 'ar';

    return Localizations.localeOf(context).languageCode;
  }

  @override
  bool get isArabic => currentLanguageCode == 'ar';
}
