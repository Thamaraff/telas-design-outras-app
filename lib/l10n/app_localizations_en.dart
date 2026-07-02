// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'meuBR';

  @override
  String get welcomeTitle => 'Welcome to meuBR';

  @override
  String get welcomeSubtitle =>
      'meuBR connects you with businesses, events, and opportunities from the Brazilian community in your area.';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get chooseRegion => 'Choose your region';

  @override
  String get chooseRegionDescription =>
      'Select a region to see listings, events, and highlights near you.';

  @override
  String get regionCanChangeLater =>
      'You can change this region later in app settings.';

  @override
  String get continueButton => 'Continue';

  @override
  String get saving => 'Saving...';

  @override
  String get languagePortuguese => 'Portuguese';

  @override
  String get languageEnglish => 'English';
}
