// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'meuBR';

  @override
  String get welcomeTitle => 'Bem-vindo ao meuBR';

  @override
  String get welcomeSubtitle =>
      'O meuBR conecta você a negócios, eventos e oportunidades da comunidade brasileira na sua região.';

  @override
  String get chooseLanguage => 'Escolha o idioma';

  @override
  String get chooseRegion => 'Escolha sua região';

  @override
  String get chooseRegionDescription =>
      'Selecione a região para ver anúncios, eventos e destaques perto de você.';

  @override
  String get regionCanChangeLater =>
      'Você poderá alterar essa região depois nas configurações do app.';

  @override
  String get continueButton => 'Continuar';

  @override
  String get saving => 'Salvando...';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageEnglish => 'English';
}
