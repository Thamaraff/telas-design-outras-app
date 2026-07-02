import '/backend/firebase_storage/storage.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_place_picker.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/navigation_ui_helper.dart';
import '/flutter_flow/app_card_styles.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/permissions_util.dart';
import '/flutter_flow/upload_data.dart';
import '/pagamento/business/adjust_banner/adjust_banner_widget.dart';
import '/utils/business_plan_utils.dart';
import '/utils/region_utils.dart';
import '/utils/url_input_utils.dart';
import '/widgets/business_banner_frame.dart';
import '/widgets/business_banner_utils.dart';
import '/index.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'cadastrar_business_model.dart';
export 'cadastrar_business_model.dart';

class CadastrarBusinessWidget extends StatefulWidget {
  const CadastrarBusinessWidget({super.key});

  static String routeName = 'CadastrarBusiness';
  static String routePath = '/CadastrarBusiness';

  @override
  State<CadastrarBusinessWidget> createState() =>
      _CadastrarBusinessWidgetState();
}

class _CadastrarBusinessWidgetState extends State<CadastrarBusinessWidget> {
  late CadastrarBusinessModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  int _step = 1;
  String? _selectedCategory;
  bool _highlightOnHomepage = false;
  String? _homepageType;
  int? _homepagePlanDays;
  bool _hasWebsite = false;
  bool _hasGallery = false;
  bool _isUploadingGallery = false;
  bool _isUploadingPromoBanner = false;
  String _bannerImageUrl = '';
  double _bannerOffsetX = 0.0;
  double _bannerOffsetY = 0.0;
  double _bannerScale = 1.0;
  String _uploadedPromoImageUrl = '';
  double? _promoImageWidth;
  double? _promoImageHeight;
  String? _promoImageValidationMessage;
  final List<String> _galleryImages = [];
  String? _selectedRegionSlug;
  String _planType = kBusinessPlanLocal;
  String _businessType = 'local';
  String _coverageType = 'region';
  String _selectedCountrySlug = 'australia';
  List<String> _selectedRegions = const [];
  List<String> _selectedCountries = const [];
  bool _didLoadPlanParams = false;
  late TextEditingController _businessHoursController;
  late TextEditingController _bairroController;
  late TextEditingController _ruaNumeroController;
  late TextEditingController _cidadeController;

  final List<String> _categories = const [
    'Alimentação',
    'Beleza & Estética',
    'Saúde & Fitness',
    'Serviços Gerais',
    'Educação',
    'Profissional',
    'Acomodação',
    'Outros',
  ];

  String _t(String pt, String en) =>
      FFLocalizations.of(context).getVariableText(ptText: pt, enText: en);

  Future<void> _dismissKeyboard() async {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    await Future.delayed(const Duration(milliseconds: 50));
  }

  String _localizedCategoryLabel(String category) {
    switch (category) {
      case 'Alimentação':
        return _t('Alimentação', 'Food');
      case 'Beleza & Estética':
        return _t('Beleza & Estética', 'Beauty & Aesthetics');
      case 'Saúde & Fitness':
        return _t('Saúde & Fitness', 'Health & Fitness');
      case 'Serviços Gerais':
        return _t('Serviços Gerais', 'General Services');
      case 'Educação':
        return _t('Educação', 'Education');
      case 'Profissional':
        return _t('Profissional', 'Professional');
      case 'Acomodação':
        return _t('Acomodação', 'Accommodation');
      case 'Outros':
        return _t('Outros', 'Others');
      default:
        return category;
    }
  }

  bool get _isOnlinePlan => isOnlineBusinessPlan(_planType);
  bool get _isLocalPlan => !_isOnlinePlan;

  BusinessPlanOption get _currentPlanOption =>
      businessPlanOptionFromType(_planType);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CadastrarBusinessModel());
    _businessHoursController = TextEditingController();
    _bairroController = TextEditingController();
    _ruaNumeroController = TextEditingController();
    _cidadeController = TextEditingController();
    _model.nomeTextController ??= TextEditingController();
    _model.descricaoTextController ??= TextEditingController();
    _model.palavraschavesTextController ??= TextEditingController();
    _model.websiteTextController ??= TextEditingController();
    _model.uRLinstaTextController ??= TextEditingController();
    _model.telefoneTextController ??= TextEditingController();
    _model.enderecoTextController ??= TextEditingController();

    _model.nomeFocusNode ??= FocusNode();
    _model.descricaoFocusNode ??= FocusNode();
    _model.palavraschavesFocusNode ??= FocusNode();
    _model.websiteFocusNode ??= FocusNode();
    _model.uRLinstaFocusNode ??= FocusNode();
    _model.telefoneFocusNode ??= FocusNode();
    _model.enderecoFocusNode ??= FocusNode();
    _selectedRegionSlug = normalizeRegionSlug(FFAppState().selectedRegion);
    _selectedCountrySlug = countrySlugFromRegion(_selectedRegionSlug);
    _selectedRegions = [_selectedRegionSlug ?? kDefaultRegionSlug];
    _selectedCountries = [_selectedCountrySlug];

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoadPlanParams) return;
    _didLoadPlanParams = true;
    _loadPlanFromQuery();
  }

  @override
  void dispose() {
    _businessHoursController.dispose();
    _bairroController.dispose();
    _ruaNumeroController.dispose();
    _cidadeController.dispose();
    _model.dispose();
    super.dispose();
  }

  Future<void> _pickBusinessImage() async {
    if (!kIsWeb) {
      await requestPermission(photoLibraryPermission);
      await requestPermission(cameraPermission);
    }

    final selectedMedia = await selectMediaWithSourceBottomSheet(
      context: context,
      maxWidth: 1200.0,
      maxHeight: 1200.0,
      imageQuality: 100,
      allowPhoto: true,
      allowVideo: false,
      includeDimensions: true,
    );

    if (selectedMedia != null &&
        selectedMedia
            .every((m) => validateFileFormat(m.storagePath, context))) {
      final adjustment =
          await Navigator.of(context).push<BannerAdjustmentResult>(
        MaterialPageRoute(
          builder: (_) => AdjustBannerWidget(
            imageProvider: MemoryImage(selectedMedia.first.bytes),
          ),
        ),
      );
      if (adjustment == null) return;

      safeSetState(() => _model.isDataUploading_uploadData69f3 = true);

      var selectedUploadedFiles = <FFUploadedFile>[];
      var downloadUrls = <String>[];

      try {
        selectedUploadedFiles = selectedMedia
            .map(
              (m) => FFUploadedFile(
                name: m.storagePath.split('/').last,
                bytes: m.bytes,
                height: m.dimensions?.height,
                width: m.dimensions?.width,
                blurHash: m.blurHash,
              ),
            )
            .toList();

        downloadUrls = (await Future.wait(
          selectedMedia.map(
            (m) async => await uploadData(m.storagePath, m.bytes),
          ),
        ))
            .whereType<String>()
            .toList();
      } finally {
        _model.isDataUploading_uploadData69f3 = false;
      }

      if (selectedUploadedFiles.length == selectedMedia.length &&
          downloadUrls.length == selectedMedia.length) {
        safeSetState(() {
          _model.uploadedLocalFile_uploadData69f3 = selectedUploadedFiles.first;
          _model.uploadedFileUrl_uploadData69f3 = downloadUrls.first;
          _bannerImageUrl = downloadUrls.first;
          _bannerOffsetX = adjustment.offsetX;
          _bannerOffsetY = adjustment.offsetY;
          _bannerScale = adjustment.scale;
        });

        appLog('URL PREVIEW: ${_model.uploadedFileUrl_uploadData69f3}');
      } else {
        safeSetState(() {});
      }
    }
  }

  Future<void> _editCurrentBanner() async {
    final imageUrl = _bannerImageUrl.trim().isNotEmpty
        ? _bannerImageUrl.trim()
        : _model.uploadedFileUrl_uploadData69f3.trim();
    if (imageUrl.isEmpty) return;

    final adjustment = await Navigator.of(context).push<BannerAdjustmentResult>(
      MaterialPageRoute(
        builder: (_) => AdjustBannerWidget(
          imageProvider: NetworkImage(imageUrl),
          initialOffsetX: _bannerOffsetX,
          initialOffsetY: _bannerOffsetY,
          initialScale: _bannerScale,
        ),
      ),
    );
    if (adjustment == null) return;

    safeSetState(() {
      _bannerImageUrl = imageUrl;
      _bannerOffsetX = adjustment.offsetX;
      _bannerOffsetY = adjustment.offsetY;
      _bannerScale = adjustment.scale;
    });
  }

  Future<void> _pickGalleryImages() async {
    if (_isUploadingGallery || !_hasGallery || _galleryImages.length >= 6) {
      return;
    }

    if (!kIsWeb) {
      await requestPermission(photoLibraryPermission);
    }

    final selectedMedia = await selectMedia(
      maxWidth: 1400.0,
      maxHeight: 1400.0,
      imageQuality: 95,
      mediaSource: MediaSource.photoGallery,
      multiImage: true,
    );

    if (selectedMedia == null ||
        selectedMedia.isEmpty ||
        !selectedMedia
            .every((m) => validateFileFormat(m.storagePath, context))) {
      return;
    }

    final remainingSlots = 6 - _galleryImages.length;
    final mediaToUpload = selectedMedia.take(remainingSlots).toList();
    if (mediaToUpload.isEmpty) return;

    safeSetState(() => _isUploadingGallery = true);
    try {
      final downloadUrls = (await Future.wait(
        mediaToUpload.map((m) => uploadData(m.storagePath, m.bytes)),
      ))
          .whereType<String>()
          .where((url) => url.trim().isNotEmpty)
          .toList();

      if (downloadUrls.isEmpty) return;

      safeSetState(() {
        for (final url in downloadUrls) {
          if (!_galleryImages.contains(url) && _galleryImages.length < 6) {
            _galleryImages.add(url);
          }
        }
      });
    } finally {
      if (mounted) {
        safeSetState(() => _isUploadingGallery = false);
      }
    }
  }

  List<String> _decodeStringListParam(
    String? raw,
    String Function(String?) normalizer,
  ) {
    final safeRaw = (raw ?? '').trim();
    if (safeRaw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(safeRaw);
      if (decoded is List) {
        return decoded
            .map((item) => normalizer(item?.toString()))
            .where((item) => item.trim().isNotEmpty)
            .toSet()
            .toList(growable: false);
      }
    } catch (_) {}
    return const [];
  }

  void _loadPlanFromQuery() {
    final qp = GoRouterState.of(context).uri.queryParameters;
    final region =
        normalizeRegionSlug(qp['region'] ?? FFAppState().selectedRegion);
    final planType = normalizeBusinessPlanType(qp['planType']);
    final derived = businessCoverageFieldsForPlan(
      planType: planType,
      selectedRegion: region,
    );
    final decodedRegions = _decodeStringListParam(
      qp['regions'],
      normalizeRegionSlug,
    );
    final decodedCountries = _decodeStringListParam(
      qp['countries'],
      normalizeCountrySlug,
    );

    _planType = planType;
    _businessType =
        (qp['businessType'] ?? derived['businessType'] ?? 'local').toString();
    _coverageType =
        (qp['coverageType'] ?? derived['coverageType'] ?? 'region').toString();
    _selectedRegionSlug = region;
    _selectedCountrySlug = normalizeCountrySlug(
      qp['country'] ?? derived['country']?.toString(),
    );
    _selectedRegions = decodedRegions.isNotEmpty
        ? decodedRegions
        : List<String>.from(derived['regions'] as List<dynamic>);
    _selectedCountries = decodedCountries.isNotEmpty
        ? decodedCountries
        : List<String>.from(derived['countries'] as List<dynamic>);
    _model.switchListTileValue = _isOnlinePlan;
    if (_isOnlinePlan) {
      _model.enderecoTextController?.text = 'Online';
    }
  }

  Future<void> _pickPromoBannerImage() async {
    if (_isUploadingPromoBanner) return;

    if (!kIsWeb) {
      await requestPermission(photoLibraryPermission);
    }

    final selectedMedia = await selectMedia(
      maxWidth: 1600.0,
      maxHeight: 900.0,
      imageQuality: 95,
      mediaSource: MediaSource.photoGallery,
      multiImage: false,
      includeDimensions: true,
    );

    if (selectedMedia == null ||
        selectedMedia.isEmpty ||
        !selectedMedia
            .every((m) => validateFileFormat(m.storagePath, context))) {
      return;
    }

    safeSetState(() => _isUploadingPromoBanner = true);
    try {
      final first = selectedMedia.first;
      final dimensions = await _resolveDimensions(first);
      final width = dimensions?.width;
      final height = dimensions?.height;
      if (width == null || height == null) {
        safeSetState(() {
          _promoImageValidationMessage = _t(
            _t(
              'Não foi possível validar as dimensões da imagem. Tente outra imagem.',
              'Could not validate image dimensions. Please try another image.',
            ),
            'Could not validate image dimensions. Please try another image.',
          );
        });
      }

      if (width != null &&
          height != null &&
          !_isBannerImageSpecValid(width: width, height: height)) {
        safeSetState(() {
          _promoImageWidth = width;
          _promoImageHeight = height;
          _promoImageValidationMessage = _t(
            _t(
              'Sua imagem não está no formato ideal para banner e poderá ser cortada ou ajustada na exibição final.',
              'Your image is not in the ideal banner format and may be cropped or adjusted in the final display.',
            ),
            'Your image is not in the ideal banner format and may be cropped or adjusted in the final display.',
          );
        });
      }
      final url = await uploadData(first.storagePath, first.bytes);
      if (url != null && url.trim().isNotEmpty) {
        safeSetState(() {
          _uploadedPromoImageUrl = url.trim();
          _promoImageWidth = width;
          _promoImageHeight = height;
          if (width != null &&
              height != null &&
              _isBannerImageSpecValid(width: width, height: height)) {
            _promoImageValidationMessage = null;
          }
        });
      }
    } finally {
      if (mounted) {
        safeSetState(() => _isUploadingPromoBanner = false);
      }
    }
  }

  bool _isBannerImageSpecValid({
    required double width,
    required double height,
  }) {
    if (width < 1200 || height < 400) return false;
    if (width <= height) return false;
    final ratio = width / height;
    return ratio >= 2.6 && ratio <= 3.4;
  }

  Future<MediaDimensions?> _resolveDimensions(SelectedFile file) async {
    if (file.dimensions?.width != null && file.dimensions?.height != null) {
      return file.dimensions;
    }
    try {
      final decoded = await decodeImageFromList(file.bytes);
      return MediaDimensions(
        width: decoded.width.toDouble(),
        height: decoded.height.toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  void _removeGalleryImageAt(int index) {
    if (index < 0 || index >= _galleryImages.length) return;
    safeSetState(() => _galleryImages.removeAt(index));
  }

  int _keywordCount(String raw) {
    return raw
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .length;
  }

  bool _validateStep1() {
    final businessName = _model.nomeTextController.text.trim();
    appLog('VALIDANDO NOME: "$businessName"');

    if (businessName.isEmpty) {
      _showSnack(_t('Adicione o nome do business.', 'Add the business name.'));
      return false;
    }

    if (_selectedCategory == null || _selectedCategory!.trim().isEmpty) {
      _showSnack(_t('Escolha uma categoria.', 'Choose a category.'));
      return false;
    }
    if ((_selectedRegionSlug ?? '').trim().isEmpty) {
      _showSnack(_t('Escolha a região do anúncio.', 'Choose the ad region.'));
      return false;
    }
    if (_keywordCount(_model.palavraschavesTextController.text) > 7) {
      _showSnack(
        _t(
          'Adicione no máximo 7 palavras-chave.',
          'Add up to 7 keywords.',
        ),
      );
      return false;
    }

    return true;
  }

  bool _validateStep2() {
    return true;
  }

  bool _validateStep3() {
    if (_isOnlinePlan || (_model.switchListTileValue ?? false)) return true;
    if (_bairroController.text.trim().isEmpty) {
      _showSnack(_t('Adicione o bairro.', 'Add the suburb.'));
      return false;
    }
    if (_ruaNumeroController.text.trim().isEmpty) {
      _showSnack(_t('Adicione rua e número.', 'Add street and number.'));
      return false;
    }
    if (_cidadeController.text.trim().isEmpty) {
      _showSnack(_t('Adicione a cidade.', 'Add the city.'));
      return false;
    }
    return true;
  }

  String _composeAddress() {
    final ruaNumero = _ruaNumeroController.text.trim();
    final bairro = _bairroController.text.trim();
    final cidade = _cidadeController.text.trim();
    if ((ruaNumero.isEmpty && bairro.isEmpty && cidade.isEmpty) ||
        _isOnlinePlan ||
        (_model.switchListTileValue ?? false)) {
      return 'Online';
    }
    return [ruaNumero, bairro, cidade].where((e) => e.isNotEmpty).join(' - ');
  }

  double _homepagePrice() {
    if (!_highlightOnHomepage ||
        _homepageType == null ||
        _homepagePlanDays == null) {
      return 0.0;
    }
    return businessHighlightPriceAud(
      planType: _planType,
      type: _homepageType ?? 'normal',
      days: _homepagePlanDays ?? 0,
    );
  }

  String _homepageDurationLabel(int days) {
    final type = _homepageType ?? 'normal';
    final price = businessHighlightPriceAud(
      planType: _planType,
      type: type,
      days: days,
    );
    return _t(
      '$days dias — \$${price.toStringAsFixed(2)}',
      '$days days — \$${price.toStringAsFixed(2)}',
    );
  }

  void _fillAddressFromPlace(FFPlace place) {
    final address = place.address.trim();
    if (address.isEmpty) return;
    final parts = address
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    safeSetState(() {
      _ruaNumeroController.text = parts.isNotEmpty ? parts.first : '';
      _bairroController.text = parts.length > 1 ? parts[1] : '';
      _cidadeController.text =
          parts.length > 2 ? parts[2] : (parts.isNotEmpty ? parts.last : '');
      _model.enderecoTextController.text = _composeAddress();
    });
  }

  bool _validateStep4() {
    if ((_model.descricaoTextController.text).trim().isEmpty) {
      _showSnack(
        _t('Adicione uma descrição do seu negócio.',
            'Add a business description.'),
      );
      return false;
    }
    if (_highlightOnHomepage &&
        (_homepageType == null || _homepagePlanDays == null)) {
      _showSnack(
        _t(
          _t(
            'Selecione o formato da divulgação e a duração.',
            'Select the promotion format and duration.',
          ),
          'Select the promotion format and duration.',
        ),
      );
      return false;
    }
    if (_highlightOnHomepage &&
        _homepageType == 'banner' &&
        _uploadedPromoImageUrl.trim().isEmpty) {
      _showSnack('Envie uma imagem para o banner antes de continuar.');
      return false;
    }
    final normalizedWebsite = _normalizeWebsiteField();
    if (_hasWebsite && normalizedWebsite.isEmpty) {
      _showSnack(
        _t(
          'Informe o website completo com https://.',
          'Enter the full website link with https://.',
        ),
      );
      return false;
    }
    if (_hasWebsite &&
        normalizedWebsite.isNotEmpty &&
        !isValidWebsiteUrl(normalizedWebsite)) {
      _showSnack(
        _t(
          'Digite um URL de website válido.',
          'Please enter a valid website URL.',
        ),
      );
      return false;
    }
    return true;
  }

  bool _canAdvance() {
    switch (_step) {
      case 1:
        return _validateStep1();
      case 2:
        return _validateStep2();
      case 3:
        return _validateStep3();
      case 4:
        return _validateStep4();
      default:
        return true;
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _normalizeWebsiteField({bool showFeedback = false}) {
    final websiteController = _model.websiteTextController;
    if (websiteController == null) return '';
    final currentValue = websiteController.text;
    final normalizedResult = normalizeWebsiteUrl(currentValue);
    if (normalizedResult.normalized != currentValue.trim()) {
      websiteController.value = TextEditingValue(
        text: normalizedResult.normalized,
        selection:
            TextSelection.collapsed(offset: normalizedResult.normalized.length),
      );
      if (showFeedback && normalizedResult.addedHttps) {
        _showSnack(
          _t(
            'Adicionamos https:// ao seu link.',
            'We added https:// to your link.',
          ),
        );
      }
    }
    return normalizedResult.normalized;
  }

  Future<void> _submitBusiness() async {
    await _dismissKeyboard();
    if (!_validateStep4()) return;
    final canProceed = await ensureEmailVerifiedOrShowDialog(context);
    if (!canProceed) return;
    final normalizedWebsite =
        _hasWebsite ? _normalizeWebsiteField(showFeedback: true) : '';

    context.pushNamed(
      TermosBusinessWidget.routeName,
      queryParameters: {
        'nome': _model.nomeTextController.text,
        'categoria': _selectedCategory ?? '',
        'descricao': _model.descricaoTextController.text,
        'imagem': _model.uploadedFileUrl_uploadData69f3,
        'bannerImageUrl': _bannerImageUrl.trim().isNotEmpty
            ? _bannerImageUrl.trim()
            : _model.uploadedFileUrl_uploadData69f3,
        'bannerOffsetX': _bannerOffsetX.toString(),
        'bannerOffsetY': _bannerOffsetY.toString(),
        'bannerScale': _bannerScale.toString(),
        'site': normalizedWebsite,
        'palavraschave': _model.palavraschavesTextController.text,
        'telefone': _model.telefoneTextController.text,
        'instagram': _model.uRLinstaTextController.text.trim().isEmpty
            ? ''
            : 'https://www.instagram.com/${_model.uRLinstaTextController.text.trim()}',
        'local': _composeAddress(),
        'online': _isOnlinePlan.toString(),
        'latitude': _model.placePickerValue.latLng.latitude.toString(),
        'longitude': _model.placePickerValue.latLng.longitude.toString(),
        'adType': 'Business',
        'isFree': 'false',
        'homepage': _highlightOnHomepage.toString(),
        'homepageType': (_highlightOnHomepage ? (_homepageType ?? '') : ''),
        'homepageDays': (_highlightOnHomepage && _homepagePlanDays != null)
            ? _homepagePlanDays.toString()
            : '',
        'homepagePrice': _homepagePrice().toStringAsFixed(2),
        'uploadedPromoImage':
            (_highlightOnHomepage && _homepageType == 'banner')
                ? _uploadedPromoImageUrl
                : '',
        'hasGallery': _hasGallery.toString(),
        'galleryImages': jsonEncode(_hasGallery ? _galleryImages : <String>[]),
        'horarioFuncionamento': _businessHoursController.text.trim(),
        'basePrice': _currentPlanOption.monthlyPriceAud.toStringAsFixed(2),
        'businessType': _businessType,
        'coverageType': _coverageType,
        'planType': _planType,
        'region': normalizeRegionSlug(_selectedRegionSlug),
        'regionLabel': regionLabelFromSlug(_selectedRegionSlug),
        'country': _selectedCountrySlug,
        'countries': jsonEncode(_selectedCountries),
        'regions': jsonEncode(_selectedRegions),
      },
    );
  }

  Widget _buildRegionField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: const [
          BoxShadow(
            color: AppCardStyles.shadowColor,
            offset: AppCardStyles.shadowOffset,
            blurRadius: 2.0,
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: _t('Região', 'Region'),
          enabledBorder: _globalFieldBorder(),
          focusedBorder: _globalFieldBorder(),
          filled: true,
          fillColor: const Color(0xFFFFFCF6),
        ),
        items: enabledRegionOptions
            .map(
              (option) => DropdownMenuItem<String>(
                value: option.slug,
                child: Text(option.label),
              ),
            )
            .toList(),
        onChanged: (value) => safeSetState(() {
          final normalized = normalizeRegionSlug(value);
          _selectedRegionSlug = normalized;
          _selectedCountrySlug = countrySlugFromRegion(normalized);
          _selectedRegions = [normalized];
          _selectedCountries = [_selectedCountrySlug];
        }),
      ),
    );
  }

  Widget _buildPlanSummaryCard() {
    final coverageSummary = businessCoverageSummaryFromData(
      {
        'planType': _planType,
        'coverageType': _coverageType,
        'region': _selectedRegionSlug,
        'regions': _selectedRegions,
        'country': _selectedCountrySlug,
        'countries': _selectedCountries,
      },
      english: !FFLocalizations.of(context)
          .languageCode
          .toLowerCase()
          .startsWith('pt'),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14.0),
      decoration: AppCardStyles.highlightedCard(
        context,
        color: FlutterFlowTheme.of(context).secondaryBackground,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t(_currentPlanOption.titlePt, _currentPlanOption.titleEn),
            style: FlutterFlowTheme.of(context).titleMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleMediumIsCustom,
                ),
          ),
          const SizedBox(height: 6.0),
          Text(
            coverageSummary,
            style: FlutterFlowTheme.of(context).bodySmall.override(
                  fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                  color: FlutterFlowTheme.of(context).secondaryText,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodySmallIsCustom,
                ),
          ),
          const SizedBox(height: 8.0),
          Text(
            'AUD \$${_currentPlanOption.monthlyPriceAud.toStringAsFixed(2)}/mês',
            style: FlutterFlowTheme.of(context).bodyMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                  color: FlutterFlowTheme.of(context).primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 8.0),
      child: Column(
        children: [
          Text(
            _t('Cadastre seu Negócio', 'Register your business'),
            textAlign: TextAlign.center,
            style: FlutterFlowTheme.of(context).headlineSmall.override(
                  fontFamily: FlutterFlowTheme.of(context).headlineSmallFamily,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).headlineSmallIsCustom,
                ),
          ),
          const SizedBox(height: 8.0),
          Text(
            _t(
              _t(
                'Preencha as informações do seu negócio em poucos passos.',
                'Fill in your business details in a few steps.',
              ),
              'Fill in your business information in a few steps.',
            ),
            textAlign: TextAlign.center,
            style: FlutterFlowTheme.of(context).bodyMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                  color: FlutterFlowTheme.of(context).secondaryText,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                ),
          ),
          const SizedBox(height: 18.0),
          Row(
            children: List.generate(
              4,
              (index) => Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index < 3 ? 6.0 : 0.0),
                  height: 6.0,
                  decoration: BoxDecoration(
                    color: _step >= index + 1
                        ? FlutterFlowTheme.of(context).primary
                        : FlutterFlowTheme.of(context).alternate,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10.0),
          Text(
            _t('Passo $_step de 4', 'Step $_step of 4'),
            style: FlutterFlowTheme.of(context).bodySmall.override(
                  fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                  color: FlutterFlowTheme.of(context).secondaryText,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodySmallIsCustom,
                ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _globalFieldBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.0),
      borderSide: const BorderSide(
        color: AppCardStyles.borderColor,
        width: 0.07,
      ),
    );
  }

  OutlineInputBorder _contactFieldBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.0),
      borderSide: const BorderSide(
        color: Color(0xFFDFB23C),
        width: 0.075,
      ),
    );
  }

  BoxDecoration _globalFieldContainerDecoration({Color? color}) {
    return AppCardStyles.highlightedCard(
      context,
      color: color ?? FlutterFlowTheme.of(context).primaryBackground,
    ).copyWith(
      boxShadow: const [
        BoxShadow(
          color: AppCardStyles.shadowColor,
          offset: AppCardStyles.shadowOffset,
          blurRadius: 2.0,
        ),
      ],
    );
  }

  Widget _buildMainCard({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18.0),
        decoration:
            _globalFieldContainerDecoration(color: const Color(0xFFFFFFFF)),
        child: child,
      ),
    );
  }

  double _homepageBannerAspectRatio() {
    return (MediaQuery.sizeOf(context).width / 210.0)
        .clamp(1.4, 2.4)
        .toDouble();
  }

  Widget _buildImagePreview() {
    final bool hasRemoteImage =
        _model.uploadedFileUrl_uploadData69f3.isNotEmpty;
    final previewImageUrl = _bannerImageUrl.trim().isNotEmpty
        ? _bannerImageUrl.trim()
        : _model.uploadedFileUrl_uploadData69f3.trim();

    return Center(
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360.0),
            child: AspectRatio(
              aspectRatio: kBusinessProfileBannerAspectRatio,
              child: Container(
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  borderRadius: BorderRadius.circular(10.0),
                  border: const Border.fromBorderSide(
                    BorderSide(
                      color: AppCardStyles.borderColor,
                      width: 0.07,
                    ),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppCardStyles.shadowColor,
                      offset: AppCardStyles.shadowOffset,
                      blurRadius: 2.0,
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: hasRemoteImage
                    ? BusinessBannerFrame(
                        imageProvider: NetworkImage(previewImageUrl),
                        offsetX: _bannerOffsetX,
                        offsetY: _bannerOffsetY,
                        scale: _bannerScale,
                        aspectRatio: kBusinessProfileBannerAspectRatio,
                        backgroundColor:
                            FlutterFlowTheme.of(context).secondaryBackground,
                        errorWidget: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: 42.0,
                              color: FlutterFlowTheme.of(context).primary,
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              _t(
                                _t(
                                  'Não foi possível carregar a prévia',
                                  'Could not load preview',
                                ),
                                'Could not load preview',
                              ),
                              textAlign: TextAlign.center,
                              style: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodyMediumFamily,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .bodyMediumIsCustom,
                                  ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_outlined,
                            size: 42.0,
                            color: FlutterFlowTheme.of(context).primary,
                          ),
                          const SizedBox(height: 8.0),
                          Text(
                            _t(
                              _t(
                                'Prévia do banner do perfil',
                                'Profile banner preview',
                              ),
                              'Profile banner preview',
                            ),
                            textAlign: TextAlign.center,
                            style: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .bodyMediumFamily,
                                  color: FlutterFlowTheme.of(context)
                                      .secondaryText,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .bodyMediumIsCustom,
                                ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 14.0),
          Text(
            _t('Adjust your banner to fit', 'Adjust your banner to fit'),
            textAlign: TextAlign.center,
            style: FlutterFlowTheme.of(context).bodySmall.override(
                  fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                  color: FlutterFlowTheme.of(context).secondaryText,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodySmallIsCustom,
                ),
          ),
          const SizedBox(height: 14.0),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10.0,
            runSpacing: 10.0,
            children: [
              FFButtonWidget(
                onPressed: _pickBusinessImage,
                text: hasRemoteImage
                    ? _t('Trocar imagem', 'Change image')
                    : _t('Selecionar imagem', 'Select image'),
                options: FFButtonOptions(
                  width: 220.0,
                  height: 46.0,
                  padding: const EdgeInsets.all(0.0),
                  color: FlutterFlowTheme.of(context).primary,
                  textStyle: FlutterFlowTheme.of(context).titleSmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).titleSmallFamily,
                        color: Colors.white,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).titleSmallIsCustom,
                      ),
                  elevation: 2.0,
                  borderSide: const BorderSide(
                    color: Colors.transparent,
                    width: 1.0,
                  ),
                ),
              ),
              if (hasRemoteImage)
                FFButtonWidget(
                  onPressed: _editCurrentBanner,
                  text: _t('Ajustar banner', 'Adjust banner'),
                  options: FFButtonOptions(
                    width: 220.0,
                    height: 46.0,
                    padding: const EdgeInsets.all(0.0),
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                    textStyle: FlutterFlowTheme.of(context).titleSmall.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).titleSmallFamily,
                          color: FlutterFlowTheme.of(context).primary,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).titleSmallIsCustom,
                        ),
                    elevation: 0.0,
                    borderSide: BorderSide(
                      color: FlutterFlowTheme.of(context).alternate,
                      width: 1.0,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        runAlignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10.0,
        runSpacing: 10.0,
        children: _categories.map((category) {
          final isSelected = _selectedCategory == category;
          return ChoiceChip(
            label: Text(
              _localizedCategoryLabel(category),
              textAlign: TextAlign.center,
            ),
            selected: isSelected,
            onSelected: (_) {
              safeSetState(() => _selectedCategory = category);
            },
            backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
            selectedColor:
                FlutterFlowTheme.of(context).primary.withValues(alpha: 0.12),
            labelStyle: FlutterFlowTheme.of(context).bodyMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                  color: isSelected
                      ? FlutterFlowTheme.of(context).primary
                      : FlutterFlowTheme.of(context).primaryText,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                ),
            side: BorderSide(
              color: isSelected
                  ? FlutterFlowTheme.of(context).primary
                  : FlutterFlowTheme.of(context).alternate,
              width: 1.0,
            ),
            elevation: 2.0,
            shadowColor: AppCardStyles.shadowColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            padding:
                const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t('Identidade do negócio', 'Business identity'),
          style: FlutterFlowTheme.of(context).titleLarge.override(
                fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                letterSpacing: 0.0,
                useGoogleFonts:
                    !FlutterFlowTheme.of(context).titleLargeIsCustom,
              ),
        ),
        const SizedBox(height: 6.0),
        Text(
          _t(
            _t(
              'Adicione a imagem e os dados principais do seu anúncio.',
              'Add the image and main details of your listing.',
            ),
            'Add the image and main details of your ad.',
          ),
          style: FlutterFlowTheme.of(context).bodySmall.override(
                fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                color: FlutterFlowTheme.of(context).secondaryText,
                letterSpacing: 0.0,
                useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
              ),
        ),
        const SizedBox(height: 18.0),
        _buildPlanSummaryCard(),
        const SizedBox(height: 14.0),
        if (_isLocalPlan) _buildRegionField(),
        if (_isLocalPlan) const SizedBox(height: 14.0),
        const SizedBox(height: 14.0),
        _buildImagePreview(),
        const SizedBox(height: 20.0),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            boxShadow: const [
              BoxShadow(
                color: AppCardStyles.shadowColor,
                offset: AppCardStyles.shadowOffset,
                blurRadius: 2.0,
              ),
            ],
          ),
          child: TextFormField(
            controller: _model.nomeTextController,
            focusNode: _model.nomeFocusNode,
            decoration: InputDecoration(
              labelText: _t('Nome do business', 'Business name'),
              enabledBorder: _globalFieldBorder(),
              focusedBorder: _globalFieldBorder(),
            ),
            onChanged: (_) {
              safeSetState(() {});
              appLog('NOME DIGITADO: "${_model.nomeTextController.text}"');
            },
            validator: _model.nomeTextControllerValidator.asValidator(context),
          ),
        ),
        const SizedBox(height: 16.0),
        Text(
          _t('Categoria', 'Category'),
          style: FlutterFlowTheme.of(context).titleMedium.override(
                fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                letterSpacing: 0.0,
                color: FlutterFlowTheme.of(context).primaryText,
                useGoogleFonts:
                    !FlutterFlowTheme.of(context).titleMediumIsCustom,
              ),
        ),
        const SizedBox(height: 12.0),
        _buildCategoryChips(),
        const SizedBox(height: 16.0),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            boxShadow: const [
              BoxShadow(
                color: AppCardStyles.shadowColor,
                offset: AppCardStyles.shadowOffset,
                blurRadius: 2.0,
              ),
            ],
          ),
          child: TextFormField(
            controller: _model.palavraschavesTextController,
            focusNode: _model.palavraschavesFocusNode,
            decoration: InputDecoration(
              labelText: _t('Palavras-chave (até 7)', 'Keywords (up to 7)'),
              hintText: _t(
                'Adicione até 7 palavras-chave separadas por vírgula para ajudar clientes a encontrar seu negócio.',
                'Add up to 7 comma-separated keywords to help customers find your business.',
              ),
              enabledBorder: _globalFieldBorder(),
              focusedBorder: _globalFieldBorder(),
            ),
            validator: _model.palavraschavesTextControllerValidator
                .asValidator(context),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t('Contato', 'Contact'),
          style: FlutterFlowTheme.of(context).titleLarge.override(
                fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                letterSpacing: 0.0,
                useGoogleFonts:
                    !FlutterFlowTheme.of(context).titleLargeIsCustom,
              ),
        ),
        const SizedBox(height: 6.0),
        Text(
          _t(
            _t(
              'Adicione os canais pelos quais os clientes podem falar com você.',
              'Add the channels your customers can use to contact you.',
            ),
            'Add channels your customers can use to contact you.',
          ),
          style: FlutterFlowTheme.of(context).bodySmall.override(
                fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                color: FlutterFlowTheme.of(context).secondaryText,
                letterSpacing: 0.0,
                useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
              ),
        ),
        const SizedBox(height: 18.0),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            boxShadow: const [
              BoxShadow(
                color: Color(0x567A7A7A),
                offset: Offset(0.0, 2.0),
                blurRadius: 2.0,
              ),
            ],
          ),
          child: TextFormField(
            controller: _model.telefoneTextController,
            focusNode: _model.telefoneFocusNode,
            decoration: InputDecoration(
              labelText: _t('Telefone', 'Phone'),
              hintText: '04xxxxxxxx',
              enabledBorder: _contactFieldBorder(),
              focusedBorder: _contactFieldBorder(),
            ),
            validator:
                _model.telefoneTextControllerValidator.asValidator(context),
          ),
        ),
        const SizedBox(height: 16.0),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            boxShadow: const [
              BoxShadow(
                color: Color(0x567A7A7A),
                offset: Offset(0.0, 2.0),
                blurRadius: 2.0,
              ),
            ],
          ),
          child: TextFormField(
            controller: _model.uRLinstaTextController,
            focusNode: _model.uRLinstaFocusNode,
            decoration: InputDecoration(
              labelText: 'Instagram',
              hintText: _t('seuusuario', 'yourusername'),
              enabledBorder: _contactFieldBorder(),
              focusedBorder: _contactFieldBorder(),
            ),
            validator:
                _model.uRLinstaTextControllerValidator.asValidator(context),
          ),
        ),
        const SizedBox(height: 16.0),
        Text(
          _t('Possui website?', 'Do you have a website?'),
          style: FlutterFlowTheme.of(context).bodyMedium.override(
                fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                letterSpacing: 0.0,
                useGoogleFonts:
                    !FlutterFlowTheme.of(context).bodyMediumIsCustom,
              ),
        ),
        const SizedBox(height: 8.0),
        Wrap(
          spacing: 10.0,
          runSpacing: 8.0,
          children: [
            ChoiceChip(
              label: Text(_t('Sim', 'Yes')),
              selected: _hasWebsite,
              onSelected: (_) {
                safeSetState(() => _hasWebsite = true);
              },
              selectedColor: const Color(0xFFB9F6CA),
              backgroundColor: const Color(0xFFF1F3F4),
              side: BorderSide(
                color: _hasWebsite
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFFDADCE0),
              ),
            ),
            ChoiceChip(
              label: Text(_t('Não', 'No')),
              selected: !_hasWebsite,
              onSelected: (_) {
                safeSetState(() {
                  _hasWebsite = false;
                  _model.websiteTextController?.clear();
                });
              },
              selectedColor: const Color(0xFFB9F6CA),
              backgroundColor: const Color(0xFFF1F3F4),
              side: BorderSide(
                color: !_hasWebsite
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFFDADCE0),
              ),
            ),
          ],
        ),
        if (_hasWebsite) ...[
          const SizedBox(height: 12.0),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.0),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x567A7A7A),
                  offset: Offset(0.0, 2.0),
                  blurRadius: 2.0,
                ),
              ],
            ),
            child: TextFormField(
              controller: _model.websiteTextController,
              focusNode: _model.websiteFocusNode,
              decoration: InputDecoration(
                labelText: 'Website',
                hintText: 'https://',
                enabledBorder: _contactFieldBorder(),
                focusedBorder: _contactFieldBorder(),
              ),
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              onEditingComplete: () {
                _normalizeWebsiteField(showFeedback: true);
                FocusScope.of(context).unfocus();
              },
              onFieldSubmitted: (_) =>
                  _normalizeWebsiteField(showFeedback: true),
              validator: (value) {
                if ((value ?? '').trim().isEmpty) return null;
                if (!isValidWebsiteUrl(value)) {
                  return _t(
                    'Digite um URL de website válido.',
                    'Please enter a valid website URL.',
                  );
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 6.0),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Text(
              _t(
                'Cole o link completo incluindo https:// (ex.: https://example.com)',
                'Paste the full link including https:// (e.g. https://example.com)',
              ),
              maxLines: 2,
              style: FlutterFlowTheme.of(context).bodySmall.override(
                    fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                    color: FlutterFlowTheme.of(context).secondaryText,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).bodySmallIsCustom,
                  ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStep3() {
    final isOnline = _isOnlinePlan || (_model.switchListTileValue ?? false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t('Localização', 'Location'),
          style: FlutterFlowTheme.of(context).titleLarge.override(
                fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                letterSpacing: 0.0,
                useGoogleFonts:
                    !FlutterFlowTheme.of(context).titleLargeIsCustom,
              ),
        ),
        const SizedBox(height: 6.0),
        Text(
          _t(
            _t(
              'Defina como os clientes encontrarão seu business.',
              'Define how customers will find your business.',
            ),
            'Define how customers will find your business.',
          ),
          style: FlutterFlowTheme.of(context).bodySmall.override(
                fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                color: FlutterFlowTheme.of(context).secondaryText,
                letterSpacing: 0.0,
                useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
              ),
        ),
        const SizedBox(height: 16.0),
        if (_isOnlinePlan) ...[
          _buildPlanSummaryCard(),
          const SizedBox(height: 12.0),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14.0),
            decoration: AppCardStyles.highlightedCard(
              context,
              color: FlutterFlowTheme.of(context).secondaryBackground,
            ),
            child: Text(
              _t(
                'Para este plano, seu business será exibido automaticamente conforme a cobertura escolhida. Não é necessário preencher endereço físico para seguir.',
                'For this plan, your business will be shown automatically according to the selected coverage. You do not need to provide a physical address to continue.',
              ),
              style: FlutterFlowTheme.of(context).bodySmall.override(
                    fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                    color: FlutterFlowTheme.of(context).secondaryText,
                    letterSpacing: 0.0,
                    lineHeight: 1.35,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).bodySmallIsCustom,
                  ),
            ),
          ),
        ] else ...[
          Container(
            decoration: _globalFieldContainerDecoration(
              color: FlutterFlowTheme.of(context).secondaryBackground,
            ),
            child: SwitchListTile.adaptive(
              value: isOnline,
              onChanged: (newValue) async {
                safeSetState(() {
                  _model.switchListTileValue = newValue;
                  if (newValue) {
                    _bairroController.clear();
                    _ruaNumeroController.clear();
                    _cidadeController.clear();
                    _model.enderecoTextController.text = 'Online';
                  } else {
                    _model.enderecoTextController.text = _composeAddress();
                  }
                });
              },
              title: Text(
                _t('Meu atendimento é online', 'My service is online'),
                style: FlutterFlowTheme.of(context).bodyMedium.override(
                      fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                    ),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
            ),
          ),
          if (!isOnline) ...[
            const SizedBox(height: 16.0),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x567A7A7A),
                    offset: Offset(0.0, 2.0),
                    blurRadius: 2.0,
                  ),
                ],
              ),
              child: TextFormField(
                controller: _bairroController,
                decoration: InputDecoration(
                  labelText: _t('Bairro', 'Suburb'),
                  hintText: 'Petersham',
                  enabledBorder: _contactFieldBorder(),
                  focusedBorder: _contactFieldBorder(),
                ),
                onChanged: (_) {
                  _model.enderecoTextController.text = _composeAddress();
                },
              ),
            ),
            const SizedBox(height: 12.0),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x567A7A7A),
                    offset: Offset(0.0, 2.0),
                    blurRadius: 2.0,
                  ),
                ],
              ),
              child: TextFormField(
                controller: _ruaNumeroController,
                decoration: InputDecoration(
                  labelText: _t('Rua e número', 'Street and number'),
                  hintText: 'Unit 1 - 89-97 Crystal Street',
                  enabledBorder: _contactFieldBorder(),
                  focusedBorder: _contactFieldBorder(),
                ),
                onChanged: (_) {
                  _model.enderecoTextController.text = _composeAddress();
                },
              ),
            ),
            const SizedBox(height: 12.0),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x567A7A7A),
                    offset: Offset(0.0, 2.0),
                    blurRadius: 2.0,
                  ),
                ],
              ),
              child: TextFormField(
                controller: _cidadeController,
                decoration: InputDecoration(
                  labelText: _t('Cidade', 'City'),
                  hintText: 'Sydney',
                  enabledBorder: _contactFieldBorder(),
                  focusedBorder: _contactFieldBorder(),
                ),
                onChanged: (_) {
                  _model.enderecoTextController.text = _composeAddress();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 14.0),
              child: FlutterFlowPlacePicker(
                iOSGoogleMapsApiKey: 'AIzaSyBybq0uTeqjYYcjHQt7li4GXDwn9igT49Q',
                androidGoogleMapsApiKey:
                    'AIzaSyCYvXCDAkBTM_zsq_piAKowKgIRw8Jyv0M',
                webGoogleMapsApiKey: 'AIzaSyBGFU2424O6K-m0tLFmO__6AiVD878RRhY',
                onSelect: (place) async {
                  safeSetState(() => _model.placePickerValue = place);
                  _fillAddressFromPlace(place);
                },
                defaultText:
                    _t('Buscar e marcar no Maps', 'Search and pin on Maps'),
                icon: Icon(
                  Icons.place,
                  color: FlutterFlowTheme.of(context).primary,
                  size: 16.0,
                ),
                buttonOptions: FFButtonOptions(
                  width: double.infinity,
                  height: 44.0,
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  textStyle: FlutterFlowTheme.of(context).bodyMedium.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodyMediumFamily,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                      ),
                  elevation: 1.0,
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(
                    color: AppCardStyles.borderColor,
                    width: 0.07,
                  ),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildStep4() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t('Apresentação final', 'Final presentation'),
          style: FlutterFlowTheme.of(context).titleLarge.override(
                fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                letterSpacing: 0.0,
                useGoogleFonts:
                    !FlutterFlowTheme.of(context).titleLargeIsCustom,
              ),
        ),
        const SizedBox(height: 6.0),
        Text(
          _t(
            _t(
              'Descreva seu negócio e revise as informações antes de continuar.',
              'Describe your business and review the information before continuing.',
            ),
            'Describe your business and review the information before continuing.',
          ),
          style: FlutterFlowTheme.of(context).bodySmall.override(
                fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                color: FlutterFlowTheme.of(context).secondaryText,
                letterSpacing: 0.0,
                useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
              ),
        ),
        const SizedBox(height: 18.0),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            boxShadow: const [
              BoxShadow(
                color: Color(0x567A7A7A),
                offset: Offset(0.0, 2.0),
                blurRadius: 2.0,
              ),
            ],
          ),
          child: TextFormField(
            controller: _model.descricaoTextController,
            focusNode: _model.descricaoFocusNode,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: _t('Descrição', 'Description'),
              hintText: _t(
                _t(
                  'Conte em 1 ou 2 frases o que seu negócio oferece.',
                  'Describe in 1 or 2 sentences what your business offers.',
                ),
                'Describe in 1 or 2 sentences what your business offers.',
              ),
              enabledBorder: _contactFieldBorder(),
              focusedBorder: _contactFieldBorder(),
            ),
            validator:
                _model.descricaoTextControllerValidator.asValidator(context),
          ),
        ),
        const SizedBox(height: 18.0),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            boxShadow: const [
              BoxShadow(
                color: Color(0x567A7A7A),
                offset: Offset(0.0, 2.0),
                blurRadius: 2.0,
              ),
            ],
          ),
          child: TextFormField(
            controller: _businessHoursController,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: _t('Horário de funcionamento (opcional)',
                  'Business hours (optional)'),
              hintText: _t(
                _t(
                  'Ex.: Seg a Sex 9h às 18h | Sáb 9h às 14h',
                  'Ex.: Mon to Fri 9am to 6pm | Sat 9am to 2pm',
                ),
                'E.g.: Mon to Fri 9 AM to 6 PM | Sat 9 AM to 2 PM',
              ),
              enabledBorder: _contactFieldBorder(),
              focusedBorder: _contactFieldBorder(),
            ),
          ),
        ),
        const SizedBox(height: 18.0),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14.0),
          decoration: _globalFieldContainerDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile.adaptive(
                value: _hasGallery,
                onChanged: (value) {
                  safeSetState(() {
                    _hasGallery = value;
                    if (!_hasGallery) _galleryImages.clear();
                  });
                },
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _t('Exibir galeria no perfil', 'Show gallery on profile'),
                  style: FlutterFlowTheme.of(context).bodyMedium,
                ),
                subtitle: Text(
                  _t(
                    _t(
                      'Desative se não quiser mostrar fotos extras no anúncio',
                      'Disable if you do not want to show extra photos on the listing',
                    ),
                    "Disable if you don't want to show extra photos in the ad",
                  ),
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodySmallFamily,
                        color: FlutterFlowTheme.of(context).secondaryText,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      ),
                ),
              ),
              if (_hasGallery) ...[
                const SizedBox(height: 10.0),
                Text(
                  _t('Galeria (até 6 imagens)', 'Gallery (up to 6 images)'),
                  style: FlutterFlowTheme.of(context).titleSmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).titleSmallFamily,
                        color: FlutterFlowTheme.of(context).primaryText,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).titleSmallIsCustom,
                      ),
                ),
                const SizedBox(height: 8.0),
                FFButtonWidget(
                  onPressed: (_isUploadingGallery || _galleryImages.length >= 6)
                      ? null
                      : _pickGalleryImages,
                  text: _isUploadingGallery
                      ? 'Enviando imagens...'
                      : (_galleryImages.isEmpty
                          ? 'Adicionar fotos da galeria'
                          : 'Adicionar mais fotos'),
                  options: FFButtonOptions(
                    width: double.infinity,
                    height: 44.0,
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                    textStyle: FlutterFlowTheme.of(context).bodyMedium,
                    elevation: 0.0,
                    borderSide: BorderSide(
                      color: FlutterFlowTheme.of(context).alternate,
                    ),
                  ),
                ),
                const SizedBox(height: 8.0),
                Text(
                  '${_galleryImages.length}/6 imagens',
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodySmallFamily,
                        color: FlutterFlowTheme.of(context).secondaryText,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      ),
                ),
                if (_galleryImages.isNotEmpty) ...[
                  const SizedBox(height: 10.0),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: List.generate(_galleryImages.length, (index) {
                      final imageUrl = _galleryImages[index];
                      return Stack(
                        children: [
                          ClipRRect(
                            child: Image.network(
                              imageUrl,
                              width: 104.0,
                              height: 78.0,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            right: 2.0,
                            top: 2.0,
                            child: InkWell(
                              onTap: () => _removeGalleryImageAt(index),
                              child: Container(
                                width: 22.0,
                                height: 22.0,
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 14.0,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 18.0),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14.0),
          decoration: _globalFieldContainerDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _t('Divulgação adicional', 'Additional promotion'),
                style: FlutterFlowTheme.of(context).titleSmall.override(
                      fontFamily: FlutterFlowTheme.of(context).titleSmallFamily,
                      color: FlutterFlowTheme.of(context).primaryText,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).titleSmallIsCustom,
                    ),
              ),
              CheckboxListTile(
                value: _highlightOnHomepage,
                onChanged: (value) {
                  safeSetState(() {
                    _highlightOnHomepage = value ?? false;
                    if (_highlightOnHomepage) {
                      _homepageType = 'normal';
                      _homepagePlanDays = 4;
                    } else {
                      _homepageType = null;
                      _homepagePlanDays = null;
                      _uploadedPromoImageUrl = '';
                      _promoImageWidth = null;
                      _promoImageHeight = null;
                      _promoImageValidationMessage = null;
                    }
                  });
                },
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  _t(
                    'Quero contratar divulgação em destaque na página principal',
                    'I want to purchase promotion on the home page',
                  ),
                  style: FlutterFlowTheme.of(context).bodyMedium,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 12.0, top: 2.0),
                child: Text(
                  _t(
                    'Contrate divulgação adicional do seu negócio na página principal do meuBR.',
                    'Purchase additional promotion for your business on the meuBR home page.',
                  ),
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodySmallFamily,
                        color: FlutterFlowTheme.of(context).secondaryText,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      ),
                ),
              ),
              if (_highlightOnHomepage) ...[
                const SizedBox(height: 8.0),
                Wrap(
                  spacing: 10.0,
                  runSpacing: 8.0,
                  children: [
                    ChoiceChip(
                      label: Text(_t('Divulgação na página principal',
                          'Home page promotion')),
                      selected: _homepageType == 'normal',
                      onSelected: (_) {
                        safeSetState(() {
                          _homepageType = 'normal';
                          _homepagePlanDays = null;
                          _uploadedPromoImageUrl = '';
                          _promoImageWidth = null;
                          _promoImageHeight = null;
                          _promoImageValidationMessage = null;
                        });
                      },
                      selectedColor: const Color(0xFFB9F6CA),
                      backgroundColor: const Color(0xFFF1F3F4),
                      side: BorderSide(
                        color: _homepageType == 'normal'
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFFDADCE0),
                      ),
                    ),
                    ChoiceChip(
                      label: Text(_t('Banner Principal da Plataforma 🔥',
                          'Homepage banner 🔥')),
                      selected: _homepageType == 'banner',
                      onSelected: (_) {
                        safeSetState(() {
                          _homepageType = 'banner';
                          _homepagePlanDays = null;
                        });
                      },
                      selectedColor: const Color(0xFFB9F6CA),
                      backgroundColor: const Color(0xFFF1F3F4),
                      side: BorderSide(
                        color: _homepageType == 'banner'
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFFDADCE0),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6.0),
                Text(
                  _homepageType == 'banner'
                      ? _t(
                          'Divulgue seu negócio no banner da página principal para ampliar sua conexão com a comunidade.',
                          'Top visibility on the app’s main screen',
                        )
                      : _t(
                          'Mais divulgação • Mais alcance • Mais oportunidades de contato',
                          'More promotion • More reach • More contact opportunities',
                        ),
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodySmallFamily,
                        color: FlutterFlowTheme.of(context).secondaryText,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  _t(
                    'Mais divulgação • Mais alcance • Mais oportunidades de contato',
                    'More promotion • More reach • More contact opportunities',
                  ),
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodySmallFamily,
                        color: FlutterFlowTheme.of(context).secondaryText,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      ),
                ),
                if (_homepageType == 'banner') ...[
                  const SizedBox(height: 12.0),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12.0),
                    decoration: _globalFieldContainerDecoration(
                      color: FlutterFlowTheme.of(context).secondaryBackground,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('Imagem do banner', 'Banner image'),
                          style: FlutterFlowTheme.of(context)
                              .titleSmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleSmallFamily,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleSmallIsCustom,
                              ),
                        ),
                        const SizedBox(height: 6.0),
                        Text(
                          _t(
                            'Envie uma imagem horizontal para o banner da homepage.',
                            'Upload a horizontal image for the homepage banner.',
                          ),
                          style: FlutterFlowTheme.of(context)
                              .bodySmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodySmallFamily,
                                color:
                                    FlutterFlowTheme.of(context).secondaryText,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodySmallIsCustom,
                              ),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          _t('Formato recomendado: 1500 x 500 px',
                              'Recommended format: 1500 x 500 px'),
                          style: FlutterFlowTheme.of(context)
                              .bodySmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodySmallFamily,
                                color:
                                    FlutterFlowTheme.of(context).secondaryText,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodySmallIsCustom,
                              ),
                        ),
                        Text(
                          _t('Proporção ideal: 3:1', 'Ideal ratio: 3:1'),
                          style: FlutterFlowTheme.of(context)
                              .bodySmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodySmallFamily,
                                color:
                                    FlutterFlowTheme.of(context).secondaryText,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodySmallIsCustom,
                              ),
                        ),
                        Text(
                          _t(
                            'Para melhor resultado, mantenha textos e elementos importantes centralizados.',
                            'For best results, keep important text and elements centered.',
                          ),
                          style: FlutterFlowTheme.of(context)
                              .bodySmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodySmallFamily,
                                color:
                                    FlutterFlowTheme.of(context).secondaryText,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodySmallIsCustom,
                              ),
                        ),
                        const SizedBox(height: 10.0),
                        if (_uploadedPromoImageUrl.isNotEmpty)
                          ClipRRect(
                            child: AspectRatio(
                              aspectRatio: _homepageBannerAspectRatio(),
                              child: Image.network(
                                _uploadedPromoImageUrl,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        if (_uploadedPromoImageUrl.isNotEmpty) ...[
                          const SizedBox(height: 8.0),
                          Text(
                            _t(
                              _t(
                                'A imagem será ajustada automaticamente para o formato do banner. Para evitar cortes ou distorções, recomendamos usar uma imagem horizontal e manter textos e elementos importantes centralizados. O resultado final dependerá da imagem enviada.',
                                'The image will be automatically adjusted to the banner format. To avoid cropping or distortion, we recommend using a horizontal image and keeping important text and elements centered. The final result depends on the uploaded image.',
                              ),
                              'The image will be automatically adjusted to banner format. To avoid cropping or distortion, use a horizontal image and keep important text/elements centered. Final result depends on the uploaded image.',
                            ),
                            style: FlutterFlowTheme.of(context)
                                .bodySmall
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .bodySmallFamily,
                                  color: FlutterFlowTheme.of(context)
                                      .secondaryText,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .bodySmallIsCustom,
                                ),
                          ),
                        ],
                        if (_promoImageWidth != null &&
                            _promoImageHeight != null) ...[
                          const SizedBox(height: 8.0),
                          Text(
                            '${_t('Dimensões detectadas', 'Detected dimensions')}: ${_promoImageWidth!.round()} x ${_promoImageHeight!.round()} px',
                            style: FlutterFlowTheme.of(context).bodySmall,
                          ),
                        ],
                        if (_promoImageValidationMessage != null) ...[
                          const SizedBox(height: 6.0),
                          Text(
                            _promoImageValidationMessage!,
                            style: FlutterFlowTheme.of(context)
                                .bodySmall
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .bodySmallFamily,
                                  color: FlutterFlowTheme.of(context).error,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .bodySmallIsCustom,
                                ),
                          ),
                        ],
                        const SizedBox(height: 10.0),
                        FFButtonWidget(
                          onPressed: _isUploadingPromoBanner
                              ? null
                              : () async {
                                  await _pickPromoBannerImage();
                                },
                          text: _uploadedPromoImageUrl.isEmpty
                              ? _t('Enviar imagem do banner',
                                  'Upload banner image')
                              : _t('Trocar imagem do banner',
                                  'Change banner image'),
                          icon: const Icon(Icons.cloud_upload_outlined,
                              size: 18.0),
                          options: FFButtonOptions(
                            width: double.infinity,
                            height: 44.0,
                            color:
                                FlutterFlowTheme.of(context).primaryBackground,
                            textStyle: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .bodyMediumFamily,
                                  color: FlutterFlowTheme.of(context).primary,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .bodyMediumIsCustom,
                                ),
                            borderSide: BorderSide(
                              color: FlutterFlowTheme.of(context).alternate,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 6.0),
                Wrap(
                  spacing: 10.0,
                  runSpacing: 8.0,
                  children: [
                    ChoiceChip(
                      label: Text(
                        _homepageDurationLabel(4),
                      ),
                      selected: _homepagePlanDays == 4,
                      onSelected: (_) {
                        safeSetState(() => _homepagePlanDays = 4);
                      },
                      selectedColor: const Color(0xFFB9F6CA),
                      backgroundColor: const Color(0xFFF1F3F4),
                      side: BorderSide(
                        color: _homepagePlanDays == 4
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFFDADCE0),
                      ),
                    ),
                    ChoiceChip(
                      label: Text(
                        _homepageDurationLabel(7),
                      ),
                      selected: _homepagePlanDays == 7,
                      onSelected: (_) {
                        safeSetState(() => _homepagePlanDays = 7);
                      },
                      selectedColor: const Color(0xFFB9F6CA),
                      backgroundColor: const Color(0xFFF1F3F4),
                      side: BorderSide(
                        color: _homepagePlanDays == 7
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFFDADCE0),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Text(
                  _t(
                    _t(
                      "A data de início da divulgação na página principal depende da disponibilidade dos espaços promocionais no período selecionado. O período contratado começará a contar somente quando sua publicação for disponibilizada na página principal. Você poderá acompanhar a data de início e término em 'Meus anúncios'.",
                      "Promotion start times depend on promotional slot availability for the selected period. Your selected duration begins only when your publication is displayed on the home page. You can track the start and end dates in 'My Ads'.",
                    ),
                    "Promotion start times depend on promotional slot availability for the selected period. Your selected duration begins only when your publication is displayed on the home page. You can track the start and end dates in “My Ads”.",
                  ),
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodySmallFamily,
                        color: FlutterFlowTheme.of(context).secondaryText,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18.0),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14.0),
          decoration: _globalFieldContainerDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _t('Resumo', 'Summary'),
                style: FlutterFlowTheme.of(context).titleSmall.override(
                      fontFamily: FlutterFlowTheme.of(context).titleSmallFamily,
                      color: FlutterFlowTheme.of(context).primaryText,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).titleSmallIsCustom,
                    ),
              ),
              const SizedBox(height: 10.0),
              Text('${_t('Nome', 'Name')}: ${_model.nomeTextController.text}'),
              Text(
                '${_t('Categoria', 'Category')}: ${_localizedCategoryLabel(_selectedCategory ?? '')}',
              ),
              Text(
                  '${_t('Telefone', 'Phone')}: ${_model.telefoneTextController.text}'),
              Text('${_t('Local', 'Location')}: ${_composeAddress()}'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentStep() {
    switch (_step) {
      case 1:
        return _buildStep1();
      case 2:
        return _buildStep2();
      case 3:
        return _buildStep3();
      case 4:
        return _buildStep4();
      default:
        return _buildStep1();
    }
  }

  Widget _buildStepActions() {
    return Row(
      children: [
        if (_step > 1)
          Expanded(
            child: FFButtonWidget(
              onPressed: () async {
                await _dismissKeyboard();
                safeSetState(() => _step = _step - 1);
              },
              text: _t('Voltar', 'Back'),
              options: FFButtonOptions(
                width: double.infinity,
                height: 50.0,
                padding: const EdgeInsets.all(0.0),
                color: FlutterFlowTheme.of(context).secondary,
                textStyle: FlutterFlowTheme.of(context).titleSmall.override(
                      fontFamily: FlutterFlowTheme.of(context).titleSmallFamily,
                      color: FlutterFlowTheme.of(context).primaryBackground,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).titleSmallIsCustom,
                    ),
                elevation: 0.0,
                borderSide: const BorderSide(
                  color: Colors.transparent,
                  width: 1.0,
                ),
              ),
            ),
          ),
        if (_step > 1) const SizedBox(width: 12.0),
        Expanded(
          child: FFButtonWidget(
            onPressed: () async {
              await _dismissKeyboard();
              if (_step < 4) {
                if (!_canAdvance()) return;
                safeSetState(() => _step = _step + 1);
                return;
              }

              await _submitBusiness();
            },
            text:
                _step < 4 ? _t('Avançar', 'Next') : _t('Continuar', 'Continue'),
            options: FFButtonOptions(
              width: double.infinity,
              height: 50.0,
              padding: const EdgeInsets.all(0.0),
              color: FlutterFlowTheme.of(context).primary,
              textStyle: FlutterFlowTheme.of(context).titleSmall.override(
                    fontFamily: FlutterFlowTheme.of(context).titleSmallFamily,
                    color: Colors.white,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).titleSmallIsCustom,
                  ),
              elevation: 2.0,
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1.0,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final contentBottomPadding = NavigationUiHelper.contentBottomPadding(
      context,
      hasBottomNavigationBar: true,
      extra: 20.0,
    );
    final themedInputDecoration = InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFFFFCF6),
      border: _globalFieldBorder(),
      enabledBorder: _globalFieldBorder(),
      focusedBorder: _globalFieldBorder(),
      errorBorder: _globalFieldBorder(),
      focusedErrorBorder: _globalFieldBorder(),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          elevation: 2.0,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 20.0,
            borderWidth: 1.0,
            buttonSize: 44.0,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
              size: 28.0,
            ),
            onPressed: () async {
              NavigationUiHelper.handleBack(context);
            },
          ),
          title: Text(
            _t('Criar Anúncio', 'Create Ad'),
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleLargeIsCustom,
                ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          top: true,
          child: Theme(
            data: Theme.of(context).copyWith(
              inputDecorationTheme: themedInputDecoration,
            ),
            child: Form(
              key: _model.formKey,
              autovalidateMode: AutovalidateMode.disabled,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(bottom: contentBottomPadding),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    _buildStepHeader(),
                    _buildMainCard(
                      child: _buildCurrentStep(),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 30.0),
                      child: _buildStepActions(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
