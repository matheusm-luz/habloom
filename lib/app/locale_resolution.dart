import 'dart:ui';

/// Picks the app locale from the device locale.
///
/// English devices get `en`; every other language (or none) gets the primary
/// locale, pt-BR. Flutter's default resolution picks by list order, which
/// would make the fallback depend on the order of `supportedLocales`.
Locale resolveAppLocale(Locale? deviceLocale) =>
    deviceLocale?.languageCode == 'en'
    ? const Locale('en')
    : const Locale('pt');
