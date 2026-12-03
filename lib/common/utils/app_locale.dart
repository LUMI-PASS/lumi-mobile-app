import 'package:lumi_pass/data/storage/storage.dart';
import 'package:lumi_pass/di/injection.dart';

/// Returns the current language code for API calls ('uz', 'ru', 'en').
/// Reads from storage (set when user changes language).
/// Falls back to 'en'.
String get currentLang {
  try {
    final stored = getIt<Storage>().localeCode.call();
    if (stored != null && stored.isNotEmpty) return stored;
  } catch (_) {}
  return 'uz';
}

/// Initialize the lang in storage if not yet set.
void initLangIfNeeded(String langCode) {
  try {
    final stored = getIt<Storage>().localeCode.call();
    if (stored == null || stored.isEmpty) {
      getIt<Storage>().localeCode.set(langCode);
    }
  } catch (_) {}
}

/// Keeps the language the API is asked in in step with the locale the UI is
/// actually showing.
///
/// The two are stored apart: easy_localization persists the locale in
/// SharedPreferences, while [currentLang] — the `X-Language` header, every
/// `multiLang` lookup, the month names — reads Hive. Nothing kept them
/// together except each screen remembering to write both, so they could drift:
/// an install whose UI came back in Russian but whose `localeCode` had never
/// been written asked the backend for Uzbek under a Russian UI for the rest of
/// its life, and no language change was needed to get there.
///
/// Called from the app root on every build, which is the one place that always
/// knows the locale in force. A no-op unless the two differ.
void alignLangWithLocale(String langCode) {
  if (langCode.isEmpty) return;
  try {
    final storage = getIt<Storage>();
    if (storage.localeCode.call() == langCode) return;
    storage.localeCode.set(langCode);
  } catch (_) {}
}

/// Save language code to storage for API usage.
void setCurrentLang(String langCode) {
  try {
    getIt<Storage>().localeCode.set(langCode);
  } catch (_) {}
}
