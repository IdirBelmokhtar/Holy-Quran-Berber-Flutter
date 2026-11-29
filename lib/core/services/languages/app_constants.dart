import 'language_models.dart';

class AppConstants {
  static const String COUNTRY_CODE = 'country_code';
  static const String LANGUAGE_CODE = 'language_code';

  static List<LanguageModel> languages = [
    LanguageModel(
      languageName: 'English',
      countryCode: 'US',
      languageCode: 'en',
      appLang: 'App Language',
    ),
    LanguageModel(
      languageName: 'العربية',
      countryCode: '',
      languageCode: 'ar',
      appLang: 'لغة التطبيق',
    ),
    LanguageModel(
      languageName: 'Français',
      countryCode: 'FR',
      languageCode: 'fr',
      appLang: 'Langue de l\'application',
    ),
    // "(beta)": the Kabyle interface text is still being reviewed.
    LanguageModel(
      languageName: 'Taqbaylit (beta)',
      countryCode: '',
      languageCode: 'kab',
      appLang: 'Tutlayt n usnas',
    ),
  ];
}
