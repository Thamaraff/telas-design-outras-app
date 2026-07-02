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
import '/utils/region_utils.dart';
import '/utils/url_input_utils.dart';
import '/index.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'cadastrar_evento_model.dart';
export 'cadastrar_evento_model.dart';

class CadastrarEventoWidget extends StatefulWidget {
  const CadastrarEventoWidget({super.key});

  static String routeName = 'cadastrarEvento';
  static String routePath = '/cadastrarEvento';

  @override
  State<CadastrarEventoWidget> createState() => _CadastrarEventoWidgetState();
}

class _CadastrarEventoWidgetState extends State<CadastrarEventoWidget> {
  late CadastrarEventoModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  int _step = 1;
  bool? _isFreeEvent;
  bool _highlightOnHomepage = false;
  String? _homepageType;
  int? _homepagePlanDays;
  bool _isUploadingPromoBanner = false;
  String _uploadedPromoImageUrl = '';
  double? _promoImageWidth;
  double? _promoImageHeight;
  String? _promoImageValidationMessage;
  bool _isRepublishFlow = false;
  late TextEditingController _bairroController;
  late TextEditingController _ruaNumeroController;
  late TextEditingController _cidadeController;
  late TextEditingController _endTimeController;
  late TextEditingController _startDateController;
  late TextEditingController _endDateController;
  bool _prefillApplied = false;
  bool _isMultiDayEvent = false;
  String? _selectedRegionSlug;
  String _organizerImageUrl = '';
  bool _isUploadingOrganizerImage = false;
  String _t(String pt, String en) =>
      FFLocalizations.of(context).getVariableText(ptText: pt, enText: en);

  Future<void> _dismissKeyboard() async {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    await Future.delayed(const Duration(milliseconds: 50));
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CadastrarEventoModel());
    _bairroController = TextEditingController();
    _ruaNumeroController = TextEditingController();
    _cidadeController = TextEditingController();
    _endTimeController = TextEditingController();
    _startDateController = TextEditingController();
    _endDateController = TextEditingController();

    _model.nomedoEventoTextController ??= TextEditingController();
    _model.nomedoEventoFocusNode ??= FocusNode();
    _model.organizerNameTextController ??= TextEditingController();
    _model.organizerNameFocusNode ??= FocusNode();
    _model.organizerInstagramTextController ??= TextEditingController();
    _model.organizerInstagramFocusNode ??= FocusNode();

    _model.horarioTextController ??= TextEditingController();
    _model.horarioFocusNode ??= FocusNode();

    _model.palavraChaveTextController ??= TextEditingController();
    _model.palavraChaveFocusNode ??= FocusNode();

    _model.websiteTextController ??= TextEditingController();
    _model.websiteFocusNode ??= FocusNode();

    _model.enderecoTextController ??= TextEditingController();
    _model.enderecoFocusNode ??= FocusNode();

    _model.descricaoTextController ??= TextEditingController();
    _model.descricaoFocusNode ??= FocusNode();

    _model.valorTextController ??= TextEditingController();
    _model.valorFocusNode ??= FocusNode();

    _model.switchListTileValue ??= false;
    _model.checkboxValue ??= false;
    _selectedRegionSlug = normalizeRegionSlug(FFAppState().selectedRegion);

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefillApplied) return;
    _prefillApplied = true;
    _applyPrefillFromQuery();
  }

  @override
  void dispose() {
    _bairroController.dispose();
    _ruaNumeroController.dispose();
    _cidadeController.dispose();
    _endTimeController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _model.dispose();
    super.dispose();
  }

  DateTime? _parseStartDateTime() {
    final startDate =
        _parseDateFlexible(_startDateController.text) ?? _model.datePicked;
    if (startDate == null) return null;
    final parsedTime =
        _parseTimeOfDay((_model.horarioTextController?.text ?? ''));
    if (parsedTime == null) return null;
    return DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
      parsedTime.hour,
      parsedTime.minute,
    );
  }

  DateTime? _parseDateFlexible(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;

    final br = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$').firstMatch(value);
    if (br != null) {
      final day = int.tryParse(br.group(1)!);
      final month = int.tryParse(br.group(2)!);
      final year = int.tryParse(br.group(3)!);
      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }
    return null;
  }

  bool _toBool(String? raw, {bool fallback = false}) {
    final v = (raw ?? '').trim().toLowerCase();
    if (v == 'true' || v == '1' || v == 'yes' || v == 'sim') return true;
    if (v == 'false' || v == '0' || v == 'no' || v == 'nao' || v == 'não') {
      return false;
    }
    return fallback;
  }

  void _applyPrefillFromQuery() {
    final qp = GoRouterState.of(context).uri.queryParameters;
    if (qp.isEmpty) return;
    if (_toBool(qp['republish'], fallback: false) != true) return;
    _isRepublishFlow = true;

    final nome = (qp['nome'] ?? '').trim();
    final descricao = (qp['descricao'] ?? '').trim();
    final dataRaw = (qp['data'] ?? '').trim();
    final endDataRaw = (qp['endData'] ?? '').trim();
    final horario = (qp['horario'] ?? '').trim();
    final endHorario = (qp['endHorario'] ?? '').trim();
    final imagem = (qp['imagem'] ?? '').trim();
    final uploadedPromoImage = (qp['uploadedPromoImage'] ?? '').trim();
    final site = (qp['site'] ?? '').trim();
    final preco = (qp['preco'] ?? '').trim();
    final local = (qp['local'] ?? '').trim();
    final palavras = (qp['palavraschave'] ?? '').trim();
    final organizerName = (qp['organizerName'] ?? '').trim();
    final organizerInstagram = (qp['organizerInstagram'] ?? '').trim();
    final organizerImage = (qp['organizerImage'] ?? '').trim();
    final onlineParam = _toBool(qp['online'], fallback: false);
    final region = normalizeRegionSlug(qp['region']);
    if (region.isNotEmpty) _selectedRegionSlug = region;
    _isMultiDayEvent = _toBool(qp['isMultiDayEvent'], fallback: false);
    final isOnline = onlineParam || local.toLowerCase() == 'online';

    if (nome.isNotEmpty) _model.nomedoEventoTextController.text = nome;
    if (descricao.isNotEmpty) _model.descricaoTextController.text = descricao;
    if (horario.isNotEmpty) _model.horarioTextController.text = horario;
    if (endHorario.isNotEmpty) _endTimeController.text = endHorario;
    if (site.isNotEmpty) _model.websiteTextController.text = site;
    if (preco.isNotEmpty) _model.valorTextController.text = preco;
    if (palavras.isNotEmpty) _model.palavraChaveTextController.text = palavras;
    if (imagem.isNotEmpty) _model.uploadedFileUrl_uploadData69f = imagem;
    if (organizerName.isNotEmpty)
      _model.organizerNameTextController.text = organizerName;
    if (organizerInstagram.isNotEmpty)
      _model.organizerInstagramTextController.text = organizerInstagram;
    if (organizerImage.isNotEmpty) _organizerImageUrl = organizerImage;
    if (uploadedPromoImage.isNotEmpty)
      _uploadedPromoImageUrl = uploadedPromoImage;

    final parsedDate = _parseDateFlexible(dataRaw);
    if (parsedDate != null) {
      _model.datePicked =
          DateTime(parsedDate.year, parsedDate.month, parsedDate.day);
      _startDateController.text = _formatDateDdMmYyyy(_model.datePicked!);
      final parsedEnd = _parseDateFlexible(endDataRaw);
      _endDateController.text = parsedEnd != null
          ? _formatDateDdMmYyyy(parsedEnd)
          : _startDateController.text;
    }

    _isFreeEvent = false;
    _model.switchListTileValue = isOnline;
    _model.enderecoTextController.text = isOnline ? 'Online' : local;

    if (!isOnline && local.isNotEmpty) {
      final parts = local
          .split('-')
          .map((p) => p.trim())
          .where((p) => p.isNotEmpty)
          .toList();
      if (parts.isNotEmpty) {
        _ruaNumeroController.text = parts.first;
      }
      if (parts.length > 1) {
        _bairroController.text = parts[1];
      }
      if (parts.length > 2) {
        _cidadeController.text = parts.sublist(2).join(' - ');
      }
    }

    safeSetState(() {});
  }

  DateTime? _parseEndDateTime() {
    final startDate =
        _parseDateFlexible(_startDateController.text) ?? _model.datePicked;
    if (startDate == null) return null;
    final endDate = _isMultiDayEvent
        ? (_parseDateFlexible(_endDateController.text) ?? startDate)
        : startDate;
    final parsedTime = _parseTimeOfDay(_endTimeController.text);
    if (parsedTime == null) return null;
    return DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
      parsedTime.hour,
      parsedTime.minute,
    );
  }

  String _formatDateDdMmYyyy(DateTime date) {
    final dd = date.day.toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final yyyy = date.year.toString().padLeft(4, '0');
    return '$dd-$mm-$yyyy';
  }

  TimeOfDay? _parseTimeOfDay(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;

    final normalized = value.toUpperCase();
    final twelve =
        RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$').firstMatch(normalized);
    if (twelve != null) {
      final hourRaw = int.tryParse(twelve.group(1)!);
      final minute = int.tryParse(twelve.group(2)!);
      final suffix = twelve.group(3)!;
      if (hourRaw == null || minute == null) return null;
      if (hourRaw < 1 || hourRaw > 12 || minute < 0 || minute > 59) return null;
      var hour = hourRaw % 12;
      if (suffix == 'PM') hour += 12;
      return TimeOfDay(hour: hour, minute: minute);
    }

    final twentyFour = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(value);
    if (twentyFour != null) {
      final hour = int.tryParse(twentyFour.group(1)!);
      final minute = int.tryParse(twentyFour.group(2)!);
      if (hour == null || minute == null) return null;
      if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
      return TimeOfDay(hour: hour, minute: minute);
    }
    return null;
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour12 = ((time.hour + 11) % 12) + 1;
    final hh = hour12.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    final suffix = time.hour >= 12 ? 'PM' : 'AM';
    return '$hh:$mm $suffix';
  }

  Future<void> _pickStartDate() async {
    final current = _parseDateFlexible(_startDateController.text) ??
        _model.datePicked ??
        getCurrentTimestamp;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime(2050),
    );
    if (picked == null) return;
    safeSetState(() {
      _model.datePicked = DateTime(picked.year, picked.month, picked.day);
      _startDateController.text = _formatDateDdMmYyyy(_model.datePicked!);
      if (!_isMultiDayEvent || _endDateController.text.trim().isEmpty) {
        _endDateController.text = _startDateController.text;
      }
    });
  }

  Future<void> _pickEndDate() async {
    final startDate = _parseDateFlexible(_startDateController.text) ??
        _model.datePicked ??
        getCurrentTimestamp;
    final current = _parseDateFlexible(_endDateController.text) ?? startDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(startDate) ? startDate : current,
      firstDate: startDate,
      lastDate: DateTime(2050),
    );
    if (picked == null) return;
    safeSetState(() {
      _endDateController.text = _formatDateDdMmYyyy(picked);
    });
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime:
          _parseTimeOfDay((_model.horarioTextController?.text ?? '')) ??
              TimeOfDay.now(),
    );
    if (picked == null) return;
    safeSetState(() {
      _model.horarioTextController.text = _formatTimeOfDay(picked);
    });
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parseTimeOfDay(_endTimeController.text) ?? TimeOfDay.now(),
    );
    if (picked == null) return;
    safeSetState(() {
      _endTimeController.text = _formatTimeOfDay(picked);
    });
  }

  Future<void> _pickEventImage() async {
    if (!kIsWeb) {
      await requestPermission(photoLibraryPermission);
    }

    final selectedMedia = await selectMedia(
      maxWidth: 1200.0,
      maxHeight: 1200.0,
      imageQuality: 100,
      mediaSource: MediaSource.photoGallery,
      multiImage: false,
    );

    if (selectedMedia != null &&
        selectedMedia
            .every((m) => validateFileFormat(m.storagePath, context))) {
      safeSetState(() => _model.isDataUploading_uploadData69f = true);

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
        _model.isDataUploading_uploadData69f = false;
      }

      if (selectedUploadedFiles.length == selectedMedia.length &&
          downloadUrls.length == selectedMedia.length) {
        safeSetState(() {
          _model.uploadedLocalFile_uploadData69f = selectedUploadedFiles.first;
          _model.uploadedFileUrl_uploadData69f = downloadUrls.first;
        });
      } else {
        safeSetState(() {});
      }
    }
  }

  Future<void> _pickOrganizerImage() async {
    final selectedMedia = await selectMediaWithSourceBottomSheet(
      context: context,
      maxWidth: 900.0,
      maxHeight: 900.0,
      imageQuality: 95,
      allowPhoto: true,
      pickerFontFamily: 'Outfit',
    );
    if (selectedMedia == null ||
        selectedMedia.any((m) => !validateFileFormat(m.storagePath, context))) {
      return;
    }

    safeSetState(() => _isUploadingOrganizerImage = true);
    try {
      final media = selectedMedia.first;
      final downloadUrl = await uploadData(media.storagePath, media.bytes);
      if (downloadUrl != null && downloadUrl.isNotEmpty) {
        safeSetState(() => _organizerImageUrl = downloadUrl);
      }
    } finally {
      if (mounted) safeSetState(() => _isUploadingOrganizerImage = false);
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

  int _keywordCount(String raw) {
    return raw
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .length;
  }

  bool _validateStep1() {
    if (_isFreeEvent == null) {
      _showSnack(
        _t('Selecione se o evento é gratuito ou pago.',
            'Select whether the event is free or paid.'),
      );
      return false;
    }
    return true;
  }

  bool _validateStep2() {
    final eventName = (_model.nomedoEventoTextController?.text ?? '').trim();

    if (eventName.isEmpty) {
      _showSnack(_t('Adicione o nome do evento.', 'Add the event name.'));
      return false;
    }
    if ((_selectedRegionSlug ?? '').trim().isEmpty) {
      _showSnack(_t('Escolha a região do evento.', 'Choose the event region.'));
      return false;
    }

    return true;
  }

  bool _validateStep3() {
    final startDate =
        _parseDateFlexible(_startDateController.text) ?? _model.datePicked;
    if (startDate == null) {
      _showSnack(_t('Selecione a data de início do evento.',
          'Select the event start date.'));
      return false;
    }
    if (_startDateController.text.trim().isEmpty) {
      _startDateController.text = _formatDateDdMmYyyy(startDate);
    }

    final endDate = _isMultiDayEvent
        ? _parseDateFlexible(_endDateController.text)
        : startDate;
    if (endDate == null) {
      _showSnack(_t('Selecione a data de término do evento.',
          'Select the event end date.'));
      return false;
    }

    final eventTime = (_model.horarioTextController?.text ?? '').trim();
    if (eventTime.isEmpty) {
      _showSnack(_t('Adicione o horário de início do evento.',
          'Add the event start time.'));
      return false;
    }

    final endTime = _endTimeController.text.trim();
    if (endTime.isEmpty) {
      _showSnack(_t('Adicione o horário de término do evento.',
          'Add the event end time.'));
      return false;
    }

    final start = _parseStartDateTime();
    final end = _parseEndDateTime();
    if (start == null || end == null) {
      _showSnack(_t('Use horário no formato HH:MM AM/PM.',
          'Use time in HH:MM AM/PM format.'));
      return false;
    }
    if (!end.isAfter(start)) {
      _showSnack(
        _t('O horário de término deve ser maior que o horário de início.',
            'End time must be after start time.'),
      );
      return false;
    }
    if (_keywordCount(_model.palavraChaveTextController.text) > 7) {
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

  bool _validateStep4() {
    if (_model.switchListTileValue ?? false) return true;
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
        (_model.switchListTileValue ?? false)) {
      return 'Online';
    }
    return [ruaNumero, bairro, cidade].where((e) => e.isNotEmpty).join(' - ');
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

  bool _validateStep5() {
    final description = (_model.descricaoTextController?.text ?? '').trim();

    if (description.isEmpty) {
      _showSnack(
          _t('Adicione uma descrição do evento.', 'Add an event description.'));
      return false;
    }

    if (_isFreeEvent == false &&
        (_model.valorTextController?.text ?? '').trim().isEmpty) {
      _showSnack('Adicione o valor do evento pago.');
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
    if (normalizedWebsite.isNotEmpty && !isValidWebsiteUrl(normalizedWebsite)) {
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

  double _homepagePrice() {
    if (!_highlightOnHomepage ||
        _homepageType == null ||
        _homepagePlanDays == null) {
      return 0.0;
    }
    if (_homepageType == 'normal') {
      if (_homepagePlanDays == 4) return 4.99;
      if (_homepagePlanDays == 7) return 8.99;
    }
    if (_homepageType == 'banner') {
      if (_homepagePlanDays == 4) return 12.99;
      if (_homepagePlanDays == 7) return 19.99;
    }
    return 0.0;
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
      case 5:
        return _validateStep5();
      default:
        return true;
    }
  }

  Future<void> _submitEvent() async {
    await _dismissKeyboard();
    if (!_validateStep5()) return;
    if (_isRepublishFlow && _isFreeEvent == true) {
      _showSnack(
        _t('Republicação exige novo pagamento. Selecione evento pago.',
            'Republishing requires a new payment. Select paid event.'),
      );
      return;
    }
    final canProceed = await ensureEmailVerifiedOrShowDialog(context);
    if (!canProceed) return;
    final normalizedWebsite = _normalizeWebsiteField(showFeedback: true);

    context.pushNamed(
      TermosEventoWidget.routeName,
      queryParameters: {
        'isFree': (_isFreeEvent == true).toString(),
        'nome': _model.nomedoEventoTextController.text,
        'descricao': _model.descricaoTextController.text,
        'data': _startDateController.text.trim(),
        'endData': _isMultiDayEvent
            ? _endDateController.text.trim()
            : _startDateController.text.trim(),
        'imagem': _model.uploadedFileUrl_uploadData69f,
        'organizerName': _model.organizerNameTextController.text.trim(),
        'organizerInstagram':
            _model.organizerInstagramTextController.text.trim(),
        'organizerImage': _organizerImageUrl.trim(),
        'site': normalizedWebsite,
        'preco': _model.valorTextController.text,
        'local': _composeAddress(),
        'horario': _model.horarioTextController.text,
        'endHorario': _endTimeController.text,
        'startDateTime': _parseStartDateTime()?.toIso8601String() ?? '',
        'endDateTime': _parseEndDateTime()?.toIso8601String() ?? '',
        'isMultiDayEvent': _isMultiDayEvent.toString(),
        'palavraschave': _model.palavraChaveTextController.text,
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
        'region': normalizeRegionSlug(_selectedRegionSlug),
        'regionLabel': regionLabelFromSlug(_selectedRegionSlug),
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
        items: kRegionOptions
            .map(
              (option) => DropdownMenuItem<String>(
                value: option.slug,
                child: Text(option.label),
              ),
            )
            .toList(),
        onChanged: (value) => safeSetState(() => _selectedRegionSlug = value),
      ),
    );
  }

  Widget _buildStepHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 8.0),
      child: Column(
        children: [
          Text(
            _t('Cadastre seu Evento', 'Register your Event'),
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
                'Preencha as informações do seu evento em poucos passos.',
                'Fill in your event details in a few steps.',
              ),
              'Fill in your event information in a few steps.',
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
              5,
              (index) => Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index < 4 ? 6.0 : 0.0),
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
            _t('Passo $_step de 5', 'Step $_step of 5'),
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

  OutlineInputBorder _detailsFieldBorder() {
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
    final Uint8List? localBytes = _model.uploadedLocalFile_uploadData69f.bytes;
    final bool hasLocalImage = localBytes != null && localBytes.isNotEmpty;
    final bool hasRemoteImage = _model.uploadedFileUrl_uploadData69f.isNotEmpty;

    return Center(
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360.0),
            child: AspectRatio(
              aspectRatio: 16 / 9,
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
                child: hasLocalImage
                    ? Image.memory(
                        localBytes,
                        fit: BoxFit.cover,
                      )
                    : hasRemoteImage
                        ? Image.network(
                            _model.uploadedFileUrl_uploadData69f,
                            fit: BoxFit.cover,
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
                                    'Prévia da imagem do evento',
                                    'Event image preview',
                                  ),
                                  'Event image preview',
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
              ),
            ),
          ),
          const SizedBox(height: 14.0),
          FFButtonWidget(
            onPressed: _pickEventImage,
            text: (hasLocalImage || hasRemoteImage)
                ? _t('Trocar imagem', 'Change image')
                : _t('Selecionar imagem', 'Select image'),
            options: FFButtonOptions(
              width: 220.0,
              height: 46.0,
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
        ],
      ),
    );
  }

  Widget _buildTypeOption({
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.0),
          color: selected
              ? FlutterFlowTheme.of(context).primary.withValues(alpha: 0.08)
              : FlutterFlowTheme.of(context).primaryBackground,
          border: Border.all(
            color: selected
                ? FlutterFlowTheme.of(context).primary
                : FlutterFlowTheme.of(context).alternate,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off_outlined,
              color: selected
                  ? FlutterFlowTheme.of(context).primary
                  : FlutterFlowTheme.of(context).secondaryText,
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: FlutterFlowTheme.of(context).titleMedium.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).titleMediumFamily,
                          color: FlutterFlowTheme.of(context).primaryText,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).titleMediumIsCustom,
                        ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    subtitle,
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t('Tipo do evento', 'Event type'),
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
              'Escolha se o evento será gratuito ou pago.',
              'Choose whether the event will be free or paid.',
            ),
            'Choose whether the event is free or paid.',
          ),
          style: FlutterFlowTheme.of(context).bodySmall.override(
                fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                color: FlutterFlowTheme.of(context).secondaryText,
                letterSpacing: 0.0,
                useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
              ),
        ),
        const SizedBox(height: 18.0),
        _buildTypeOption(
          title: _t('Evento gratuito', 'Free event'),
          subtitle: _t(
            _t(
              'Seu evento será enviado para análise e você poderá acompanhar no perfil.',
              'Your event will be submitted for review and you can track it in your profile.',
            ),
            'Your event will be sent for review and you can track it in your profile.',
          ),
          selected: _isFreeEvent == true,
          onTap: () {
            safeSetState(() => _isFreeEvent = true);
          },
        ),
        const SizedBox(height: 12.0),
        _buildTypeOption(
          title: _t('Evento pago', 'Paid event'),
          subtitle: _t(
            _t(
              'Após concluir o cadastro, você seguirá para a etapa de pagamento.',
              'After completing registration, you will continue to the payment step.',
            ),
            'After registration, you will continue to the payment step.',
          ),
          selected: _isFreeEvent == false,
          onTap: () {
            safeSetState(() => _isFreeEvent = false);
          },
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t('Identidade do evento', 'Event identity'),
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
            'Adicione a imagem e o nome principal do seu evento.',
            'Add the image and main name of your event.',
          ),
          style: FlutterFlowTheme.of(context).bodySmall.override(
                fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                color: FlutterFlowTheme.of(context).secondaryText,
                letterSpacing: 0.0,
                useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
              ),
        ),
        const SizedBox(height: 18.0),
        _buildRegionField(),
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
            controller: _model.nomedoEventoTextController,
            focusNode: _model.nomedoEventoFocusNode,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: _t('Nome do evento', 'Event name'),
              enabledBorder: _globalFieldBorder(),
              focusedBorder: _globalFieldBorder(),
            ),
            onChanged: (_) => safeSetState(() {}),
            validator:
                _model.nomedoEventoTextControllerValidator.asValidator(context),
          ),
        ),
        const SizedBox(height: 14.0),
        Text(
          _t('Organizador', 'Organizer'),
          style: FlutterFlowTheme.of(context).titleSmall.override(
                fontFamily: FlutterFlowTheme.of(context).titleSmallFamily,
                color: FlutterFlowTheme.of(context).primaryText,
                letterSpacing: 0.0,
                useGoogleFonts:
                    !FlutterFlowTheme.of(context).titleSmallIsCustom,
              ),
        ),
        const SizedBox(height: 8.0),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 90.0,
              height: 90.0,
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).secondaryBackground,
                borderRadius: BorderRadius.circular(10.0),
                border: const Border.fromBorderSide(
                  BorderSide(
                    color: Color(0xFFDFB23C),
                    width: 0.075,
                  ),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x567A7A7A),
                    offset: Offset(0.0, 2.0),
                    blurRadius: 2.0,
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: _organizerImageUrl.trim().isNotEmpty
                  ? Image.network(
                      _organizerImageUrl,
                      fit: BoxFit.cover,
                    )
                  : Icon(
                      Icons.person_outline_rounded,
                      color: FlutterFlowTheme.of(context).secondaryText,
                      size: 34.0,
                    ),
            ),
            const SizedBox(width: 10.0),
            Expanded(
              child: FFButtonWidget(
                onPressed:
                    _isUploadingOrganizerImage ? null : _pickOrganizerImage,
                text: _organizerImageUrl.trim().isEmpty
                    ? _t(
                        'Selecionar foto do organizador',
                        'Select organizer photo',
                      )
                    : _t(
                        'Trocar foto do organizador',
                        'Change organizer photo',
                      ),
                options: FFButtonOptions(
                  height: 42.0,
                  color: FlutterFlowTheme.of(context).primary,
                  textStyle: FlutterFlowTheme.of(context).bodyMedium.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodyMediumFamily,
                        color: Colors.white,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                      ),
                  elevation: 2.0,
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
            ),
          ],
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
            controller: _model.organizerNameTextController,
            focusNode: _model.organizerNameFocusNode,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: _t('Nome do organizador', 'Organizer name'),
              enabledBorder: _globalFieldBorder(),
              focusedBorder: _globalFieldBorder(),
            ),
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
            controller: _model.organizerInstagramTextController,
            focusNode: _model.organizerInstagramFocusNode,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: _t('Instagram do organizador', 'Organizer Instagram'),
              hintText: _t('usuario', 'username'),
              enabledBorder: _globalFieldBorder(),
              focusedBorder: _globalFieldBorder(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t('Detalhes do evento', 'Event details'),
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
              'Defina a data, horário e informações principais.',
              'Set the date, time, and key information.',
            ),
            'Set date, time, and key information.',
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
            controller: _startDateController,
            readOnly: true,
            onTap: _pickStartDate,
            decoration: InputDecoration(
              labelText: _t('Data de início', 'Start date'),
              hintText: _t('Selecionar data', 'Select date'),
              suffixIcon: IconButton(
                onPressed: _pickStartDate,
                icon: Icon(
                  Icons.date_range_rounded,
                  color: FlutterFlowTheme.of(context).primary,
                ),
              ),
              enabledBorder: _detailsFieldBorder(),
              focusedBorder: _detailsFieldBorder(),
            ),
          ),
        ),
        const SizedBox(height: 12.0),
        Container(
          decoration: _globalFieldContainerDecoration(),
          child: SwitchListTile.adaptive(
            value: _isMultiDayEvent,
            onChanged: (value) {
              safeSetState(() {
                _isMultiDayEvent = value;
                if (!_isMultiDayEvent) {
                  _endDateController.text = _startDateController.text;
                } else if (_endDateController.text.trim().isEmpty) {
                  _endDateController.text = _startDateController.text;
                }
              });
            },
            contentPadding: const EdgeInsets.symmetric(horizontal: 12.0),
            title: Text(
              _t('Evento com mais de um dia', 'Event with more than one day'),
              style: FlutterFlowTheme.of(context).bodyMedium,
            ),
          ),
        ),
        if (_isMultiDayEvent) ...[
          const SizedBox(height: 12.0),
          TextFormField(
            controller: _endDateController,
            readOnly: true,
            onTap: _pickEndDate,
            decoration: InputDecoration(
              labelText: _t('Data de término', 'End date'),
              hintText: _t('Selecionar data', 'Select date'),
              suffixIcon: IconButton(
                onPressed: _pickEndDate,
                icon: Icon(
                  Icons.event_available_rounded,
                  color: FlutterFlowTheme.of(context).primary,
                ),
              ),
              enabledBorder: _globalFieldBorder(),
              focusedBorder: _globalFieldBorder(),
            ),
          ),
        ],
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
            controller: _model.horarioTextController,
            focusNode: _model.horarioFocusNode,
            readOnly: true,
            onTap: _pickStartTime,
            decoration: InputDecoration(
              labelText: _t('Horário de início', 'Start time'),
              hintText: 'Ex.: 3:30 PM',
              suffixIcon: IconButton(
                onPressed: _pickStartTime,
                icon: Icon(
                  Icons.schedule_rounded,
                  color: FlutterFlowTheme.of(context).primary,
                ),
              ),
              enabledBorder: _detailsFieldBorder(),
              focusedBorder: _detailsFieldBorder(),
            ),
            validator:
                _model.horarioTextControllerValidator.asValidator(context),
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
            controller: _endTimeController,
            readOnly: true,
            onTap: _pickEndTime,
            decoration: InputDecoration(
              labelText: _t('Horário de término', 'End time'),
              hintText: 'Ex.: 9:30 PM',
              suffixIcon: IconButton(
                onPressed: _pickEndTime,
                icon: Icon(
                  Icons.alarm_on_rounded,
                  color: FlutterFlowTheme.of(context).primary,
                ),
              ),
              enabledBorder: _detailsFieldBorder(),
              focusedBorder: _detailsFieldBorder(),
            ),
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
            controller: _model.palavraChaveTextController,
            focusNode: _model.palavraChaveFocusNode,
            decoration: InputDecoration(
              labelText: _t('Palavras-chave (até 7)', 'Keywords (up to 7)'),
              hintText: _t(
                'Adicione até 7 palavras-chave separadas por vírgula para ajudar o público a encontrar seu evento.',
                'Add up to 7 comma-separated keywords to help people find your event.',
              ),
              enabledBorder: _detailsFieldBorder(),
              focusedBorder: _detailsFieldBorder(),
            ),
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
            controller: _model.websiteTextController,
            focusNode: _model.websiteFocusNode,
            decoration: InputDecoration(
              labelText:
                  _t('Link do evento ou ingresso', 'Event or ticket link'),
              hintText: 'https://',
              enabledBorder: _detailsFieldBorder(),
              focusedBorder: _detailsFieldBorder(),
            ),
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            onEditingComplete: () {
              _normalizeWebsiteField(showFeedback: true);
              FocusScope.of(context).unfocus();
            },
            onFieldSubmitted: (_) => _normalizeWebsiteField(showFeedback: true),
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
    );
  }

  Widget _buildStep4() {
    final isOnline = _model.switchListTileValue ?? false;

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
              'Defina se o evento é online ou presencial.',
              'Set whether the event is online or in person.',
            ),
            'Define whether your event is online or in person.',
          ),
          style: FlutterFlowTheme.of(context).bodySmall.override(
                fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                color: FlutterFlowTheme.of(context).secondaryText,
                letterSpacing: 0.0,
                useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
              ),
        ),
        const SizedBox(height: 16.0),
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
              _t('Meu evento é online', 'My event is online'),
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
                enabledBorder: _detailsFieldBorder(),
                focusedBorder: _detailsFieldBorder(),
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
                enabledBorder: _detailsFieldBorder(),
                focusedBorder: _detailsFieldBorder(),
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
                enabledBorder: _detailsFieldBorder(),
                focusedBorder: _detailsFieldBorder(),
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
                safeSetState(() => _model.mApsValue = place);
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
                      fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                    ),
                elevation: 1.0,
                borderRadius: BorderRadius.circular(10.0),
                borderSide: const BorderSide(
                  color: AppCardStyles.borderColor,
                  width: 0.07,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStep5() {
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
          _isFreeEvent == true
              ? _t(
                  _t(
                    'Descreva o evento e revise as informações antes de enviar para análise.',
                    'Describe the event and review the information before submitting for review.',
                  ),
                  'Describe the event and review the information before sending it for review.',
                )
              : _t(
                  'Descreva o evento, informe o valor e siga para o pagamento.',
                  'Describe the event, set the price, and continue to payment.',
                ),
          style: FlutterFlowTheme.of(context).bodySmall.override(
                fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                color: FlutterFlowTheme.of(context).secondaryText,
                letterSpacing: 0.0,
                useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
              ),
        ),
        const SizedBox(height: 18.0),
        if (_isFreeEvent == false) ...[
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
              controller: _model.valorTextController,
              focusNode: _model.valorFocusNode,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: _t('Valor', 'Price'),
                hintText: _t('Ex.: 25.00', 'E.g.: 25.00'),
                enabledBorder: _detailsFieldBorder(),
                focusedBorder: _detailsFieldBorder(),
              ),
            ),
          ),
          const SizedBox(height: 16.0),
        ],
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
                'Conte em 1 ou 2 frases o que esperar do evento.',
                'Describe in 1 or 2 sentences what to expect from the event.',
              ),
              enabledBorder: _detailsFieldBorder(),
              focusedBorder: _detailsFieldBorder(),
            ),
            validator:
                _model.descricaoTextControllerValidator.asValidator(context),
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
                    'Contrate divulgação adicional do seu evento na página principal do meuBR.',
                    'Purchase additional promotion for your event on the meuBR home page.',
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
                      label: Text(_t('Divulgação na página principal', 'Home page promotion')),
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
                      label:
                          Text(_t('Banner Principal da Plataforma 🔥', 'Homepage banner 🔥')),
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
                          'Divulgue seu evento no banner da página principal para ampliar sua conexão com a comunidade.',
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
                        _homepageType == 'banner'
                            ? '4 dias — \$12.99'
                            : '4 dias — \$4.99',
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
                        _homepageType == 'banner'
                            ? '7 dias — \$19.99'
                            : '7 dias — \$8.99',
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
                'Resumo',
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
              Text('Evento: ${_model.nomedoEventoTextController.text}'),
              Text(
                'Tipo: ${_isFreeEvent == true ? 'Gratuito' : 'Pago'}',
              ),
              Text(
                '${_t('Data início', 'Start date')}: ${_startDateController.text}',
              ),
              Text(
                '${_t('Data término', 'End date')}: ${_isMultiDayEvent ? _endDateController.text : _startDateController.text}',
              ),
              Text(
                  '${_t('Horário início', 'Start time')}: ${_model.horarioTextController.text}'),
              Text(
                  '${_t('Horário término', 'End time')}: ${_endTimeController.text}'),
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
      case 5:
        return _buildStep5();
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
              if (_step < 5) {
                if (!_canAdvance()) return;
                safeSetState(() => _step = _step + 1);
                return;
              }

              await _submitEvent();
            },
            text: _step < 5
                ? _t('Avançar', 'Next')
                : (_isFreeEvent == true
                    ? _t('Enviar para análise', 'Send for review')
                    : _t('Continuar', 'Continue')),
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
            _t('Criar Evento', 'Create Event'),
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
