import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/firebase_storage/storage.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_place_picker.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/permissions_util.dart';
import '/flutter_flow/upload_data.dart';
import '/pagamento/business/adjust_banner/adjust_banner_widget.dart';
import '/utils/business_plan_utils.dart';
import '/utils/business_category_utils.dart';
import '/utils/region_utils.dart';
import '/widgets/business_banner_frame.dart';
import '/widgets/business_banner_utils.dart';
import '/index.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'editar_business_model.dart';
export 'editar_business_model.dart';

class EditarBusinessWidget extends StatefulWidget {
  const EditarBusinessWidget({
    super.key,
    required this.businessRef,
    this.reactivateFlow = false,
  });

  final DocumentReference? businessRef;
  final bool reactivateFlow;

  static String routeName = 'editarBusiness';
  static String routePath = '/editarBusiness';

  @override
  State<EditarBusinessWidget> createState() => _EditarBusinessWidgetState();
}

class _EditarBusinessWidgetState extends State<EditarBusinessWidget> {
  static const Color _globalBorderColor = Color(0xFFDFB23C);
  static const double _globalBorderWidth = 0.075;
  static const Color _globalShadowColor = Color(0x567A7A7A);
  static const Offset _globalShadowOffset = Offset(0.0, 2.0);

  late EditarBusinessModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  Future<void> _dismissKeyboard() async {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    await Future.delayed(const Duration(milliseconds: 50));
  }

  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _keywordsController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _businessHoursController = TextEditingController();
  final _localController = TextEditingController();
  final _websiteController = TextEditingController();
  final _instagramController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isOnline = false;
  String? _selectedCategory;
  String? _selectedRegionSlug;
  String _imageUrl = '';
  LatLng? _selectedLatLng;
  bool _hasGallery = false;
  bool _isUploadingGallery = false;
  List<String> _galleryImages = const [];
  String _bannerImageUrl = '';
  double _bannerOffsetX = 0.0;
  double _bannerOffsetY = 0.0;
  double _bannerScale = 1.0;
  bool _initialized = false;
  bool _isSaving = false;

  bool _hasBeenPublished(ProfissionaisRecord record) {
    final status =
        ((record.snapshotData['status'] as String?) ?? '').toLowerCase().trim();
    if (record.publico) return true;
    return {
      'approved',
      'active',
      'paused',
      'pause_scheduled',
      'cancel_scheduled',
      'cancelled',
      'expired',
      'archived',
    }.contains(status);
  }

  final List<String> _baseCategories = const [
    'Alimentação',
    'Beleza & Estética',
    'Saúde & Fitness',
    'Serviços Gerais',
    'Educação',
    'Profissional',
    'Acomodação',
    'Outros',
  ];

  String _categoryLabel(String value) {
    switch (value.trim().toLowerCase()) {
      case 'alimentação':
        return _t('Alimentação', 'Food');
      case 'beleza & estética':
        return _t('Beleza & Estética', 'Beauty & Aesthetics');
      case 'saúde & fitness':
        return _t('Saúde & Fitness', 'Health & Fitness');
      case 'serviços gerais':
        return _t('Serviços Gerais', 'General Services');
      case 'educação':
        return _t('Educação', 'Education');
      case 'profissional':
        return _t('Profissional', 'Professional');
      case 'acomodação':
        return _t('Acomodação', 'Accommodation');
      case 'outros':
        return _t('Outros', 'Other');
      default:
        return value;
    }
  }

  int _keywordCount(String raw) {
    return raw
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .length;
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EditarBusinessModel());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _keywordsController.dispose();
    _descriptionController.dispose();
    _businessHoursController.dispose();
    _localController.dispose();
    _websiteController.dispose();
    _instagramController.dispose();
    _phoneController.dispose();
    _model.dispose();
    super.dispose();
  }

  void _fillFromRecord(ProfissionaisRecord record) {
    if (_initialized) return;

    _nameController.text = record.nome;
    _categoryController.text = record.categoria;
    _selectedCategory =
        record.categoria.trim().isNotEmpty ? record.categoria.trim() : null;
    final recordRegion =
        (record.snapshotData['region'] ?? '').toString().trim();
    _selectedRegionSlug =
        recordRegion.isEmpty ? null : normalizeRegionSlug(recordRegion);
    _keywordsController.text = record.palavraschave;
    _descriptionController.text = record.descricao;
    _businessHoursController.text =
        (record.snapshotData['horarioFuncionamento'] ??
                record.snapshotData['horario'] ??
                record.snapshotData['businessHours'] ??
                record.snapshotData['openingHours'] ??
                '')
            .toString();
    _localController.text = record.local;
    _websiteController.text = record.website;
    _instagramController.text = record.instagram;
    _phoneController.text = record.telefone;
    _isOnline = record.online;
    _imageUrl = record.imagem;
    _bannerImageUrl =
        (record.snapshotData['bannerImageUrl'] ?? record.imagem).toString();
    _bannerOffsetX =
        ((record.snapshotData['bannerOffsetX'] as num?) ?? 0).toDouble();
    _bannerOffsetY =
        ((record.snapshotData['bannerOffsetY'] as num?) ?? 0).toDouble();
    _bannerScale = clampBusinessBannerScale(
      ((record.snapshotData['bannerScale'] as num?) ?? 1).toDouble(),
    );
    _selectedLatLng = record.locLatlng;
    _hasGallery = record.snapshotData['hasGallery'] == true;
    final galleryRaw = record.snapshotData['galleryImages'];
    if (galleryRaw is List) {
      _galleryImages = galleryRaw
          .map((e) => (e ?? '').toString().trim())
          .where((e) => e.startsWith('http'))
          .take(6)
          .toList();
    } else {
      _galleryImages = [];
    }
    _initialized = true;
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

      safeSetState(() => _model.isDataUploading_uploadDataUmdd = true);

      try {
        final downloadUrls = (await Future.wait(
          selectedMedia.map(
            (m) async => uploadData(m.storagePath, m.bytes),
          ),
        ))
            .whereType<String>()
            .toList();

        if (downloadUrls.isNotEmpty) {
          safeSetState(() {
            _imageUrl = downloadUrls.first;
            _bannerImageUrl = downloadUrls.first;
            _bannerOffsetX = adjustment.offsetX;
            _bannerOffsetY = adjustment.offsetY;
            _bannerScale = adjustment.scale;
          });
        }
      } finally {
        safeSetState(() => _model.isDataUploading_uploadDataUmdd = false);
      }
    }
  }

  Future<void> _editCurrentBanner() async {
    final imageUrl = _bannerImageUrl.trim().isNotEmpty
        ? _bannerImageUrl.trim()
        : _imageUrl.trim();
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
      final urls = (await Future.wait(
        mediaToUpload.map((m) => uploadData(m.storagePath, m.bytes)),
      ))
          .whereType<String>()
          .where((url) => url.trim().isNotEmpty)
          .toList();
      if (urls.isEmpty) return;

      safeSetState(() {
        final next = [..._galleryImages];
        for (final url in urls) {
          if (!next.contains(url) && next.length < 6) {
            next.add(url);
          }
        }
        _galleryImages = next;
      });
    } finally {
      if (mounted) {
        safeSetState(() => _isUploadingGallery = false);
      }
    }
  }

  void _removeGalleryImageAt(int index) {
    if (index < 0 || index >= _galleryImages.length) return;
    safeSetState(() {
      final next = [..._galleryImages];
      next.removeAt(index);
      _galleryImages = next;
    });
  }

  Future<void> _save(ProfissionaisRecord record) async {
    if (_isSaving) return;
    safeSetState(() => _isSaving = true);
    try {
      String cleanText(String? value) => (value ?? '').trim();
      bool sameLatLng(LatLng? a, LatLng? b) {
        if (a == null && b == null) return true;
        if (a == null || b == null) return false;
        return (a.latitude - b.latitude).abs() < 0.000001 &&
            (a.longitude - b.longitude).abs() < 0.000001;
      }

      final newNome = cleanText(_nameController.text);
      final newCategoria = cleanText(_selectedCategory).isNotEmpty
          ? normalizeBusinessCategory(cleanText(_selectedCategory))
          : normalizeBusinessCategory(cleanText(record.categoria));
      final newPalavrasChave = cleanText(_keywordsController.text);
      final newDescricao = cleanText(_descriptionController.text);
      final newHorarioFuncionamento = cleanText(_businessHoursController.text);
      final newLocal = cleanText(_localController.text);
      final newWebsite = cleanText(_websiteController.text);
      final newInstagram = cleanText(_instagramController.text);
      final newTelefone = cleanText(_phoneController.text);
      final newImagem = cleanText(_imageUrl).isEmpty
          ? cleanText(record.imagem)
          : cleanText(_imageUrl);
      final oldBannerImage = cleanText(
        (record.snapshotData['bannerImageUrl'] ?? record.imagem).toString(),
      );
      final newBannerImage = cleanText(_bannerImageUrl).isEmpty
          ? newImagem
          : cleanText(_bannerImageUrl);
      final oldBannerOffsetX =
          ((record.snapshotData['bannerOffsetX'] as num?) ?? 0).toDouble();
      final oldBannerOffsetY =
          ((record.snapshotData['bannerOffsetY'] as num?) ?? 0).toDouble();
      final oldBannerScale = clampBusinessBannerScale(
        ((record.snapshotData['bannerScale'] as num?) ?? 1).toDouble(),
      );
      final newBannerOffsetX = _bannerOffsetX;
      final newBannerOffsetY = _bannerOffsetY;
      final newBannerScale = clampBusinessBannerScale(_bannerScale);
      final newLocLatLng = _selectedLatLng ?? record.locLatlng;
      final newOnline = _isOnline;
      final oldRegionRaw =
          (record.snapshotData['region'] ?? '').toString().trim();
      final oldRegion =
          oldRegionRaw.isEmpty ? '' : normalizeRegionSlug(oldRegionRaw);
      final newRegion = (_selectedRegionSlug ?? '').trim().isEmpty
          ? oldRegion
          : normalizeRegionSlug(_selectedRegionSlug);
      final oldHasGallery = record.snapshotData['hasGallery'] == true;
      final oldGalleryImagesRaw = record.snapshotData['galleryImages'];
      final oldGalleryImages = oldGalleryImagesRaw is List
          ? oldGalleryImagesRaw
              .map((e) => (e ?? '').toString().trim())
              .where((e) => e.startsWith('http'))
              .take(6)
              .toList()
          : <String>[];
      final newHasGallery = _hasGallery;
      final newGalleryImages = newHasGallery ? [..._galleryImages] : <String>[];

      if (_keywordCount(newPalavrasChave) > 7) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t(
                'Adicione no máximo 7 palavras-chave.',
                'Add up to 7 keywords.',
              ),
            ),
          ),
        );
        return;
      }

      final requestedChanges = <String, dynamic>{};
      final previousValues = <String, dynamic>{};

      void addIfChangedText(String field, String oldValue, String newValue) {
        if (cleanText(oldValue) != cleanText(newValue)) {
          requestedChanges[field] = newValue;
          previousValues[field] = cleanText(oldValue);
        }
      }

      addIfChangedText('nome', record.nome, newNome);
      addIfChangedText('categoria', record.categoria, newCategoria);
      addIfChangedText('palavraschave', record.palavraschave, newPalavrasChave);
      addIfChangedText('descricao', record.descricao, newDescricao);
      addIfChangedText(
        'horarioFuncionamento',
        (record.snapshotData['horarioFuncionamento'] ?? '').toString(),
        newHorarioFuncionamento,
      );
      addIfChangedText('local', record.local, newLocal);
      addIfChangedText('website', record.website, newWebsite);
      addIfChangedText('instagram', record.instagram, newInstagram);
      addIfChangedText('telefone', record.telefone, newTelefone);
      addIfChangedText('imagem', record.imagem, newImagem);
      addIfChangedText('bannerImageUrl', oldBannerImage, newBannerImage);

      if ((oldBannerOffsetX - newBannerOffsetX).abs() > 0.0001) {
        requestedChanges['bannerOffsetX'] = newBannerOffsetX;
        previousValues['bannerOffsetX'] = oldBannerOffsetX;
      }
      if ((oldBannerOffsetY - newBannerOffsetY).abs() > 0.0001) {
        requestedChanges['bannerOffsetY'] = newBannerOffsetY;
        previousValues['bannerOffsetY'] = oldBannerOffsetY;
      }
      if ((oldBannerScale - newBannerScale).abs() > 0.0001) {
        requestedChanges['bannerScale'] = newBannerScale;
        previousValues['bannerScale'] = oldBannerScale;
      }

      if (record.online != newOnline) {
        requestedChanges['online'] = newOnline;
        previousValues['online'] = record.online;
      }

      if (newRegion != oldRegion && newRegion.isNotEmpty) {
        requestedChanges['region'] = newRegion;
        requestedChanges['regionLabel'] = regionLabelFromSlug(newRegion);
        previousValues['region'] = oldRegion;
        previousValues['regionLabel'] = regionLabelFromSlug(oldRegion);
      }

      if (!sameLatLng(record.locLatlng, newLocLatLng)) {
        requestedChanges['locLatlng'] = newLocLatLng;
        previousValues['locLatlng'] = record.locLatlng;
      }

      if (oldHasGallery != newHasGallery) {
        requestedChanges['hasGallery'] = newHasGallery;
        previousValues['hasGallery'] = oldHasGallery;
      }

      final sameGalleryLength =
          oldGalleryImages.length == newGalleryImages.length;
      final sameGalleryItems = sameGalleryLength &&
          oldGalleryImages.asMap().entries.every(
                (entry) => entry.value == newGalleryImages[entry.key],
              );
      if (!sameGalleryItems) {
        requestedChanges['galleryImages'] = newGalleryImages;
        previousValues['galleryImages'] = oldGalleryImages;
      }

      if (requestedChanges.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t(
                'Nenhuma alteração foi identificada.',
                'No changes were identified.',
              ),
            ),
          ),
        );
        return;
      }

      final isPublished = _hasBeenPublished(record);
      if (isPublished) {
        await record.reference.update({
          'editRequested': true,
          'editStatus': 'pending',
          'editSubmittedAt': FieldValue.serverTimestamp(),
          'pendingEditData': requestedChanges,
        });
      } else {
        await record.reference.update({
          ...requestedChanges,
          'status': 'pending',
          'publico': false,
          'editRequested': false,
          'editStatus': FieldValue.delete(),
          'editSubmittedAt': FieldValue.serverTimestamp(),
          'pendingEditData': FieldValue.delete(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      try {
        final requestType = isPublished ? 'business_edit' : 'business_create';
        final requestTitle = isPublished
            ? _t('Atualização de business', 'Business update')
            : _t('Criação de business', 'Business creation');
        final requestSubtitle = isPublished
            ? _t('Alterações enviadas para revisão', 'Changes sent for review')
            : _t(
                'Reenvio para reanálise da criação',
                'Resubmitted for creation review',
              );
        await FirebaseFirestore.instance.collection('admin_requests').add({
          'type': requestType,
          'title': requestTitle,
          'subtitle': requestSubtitle,
          'businessRef': record.reference,
          'userRef': currentUserReference ?? record.userref,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'adminMessage': null,
          'reviewedAt': null,
          'reviewedBy': null,
          'requiresResubmission': false,
          'seenByAdmin': false,
          'requestedChanges': requestedChanges,
          'previousValues': previousValues,
          'region': newRegion.isEmpty ? 'sydney' : newRegion,
          'regionLabel': regionLabelFromSlug(newRegion),
        });
      } on FirebaseException catch (e, st) {
        // Não bloqueia o fluxo do usuário se apenas o registro administrativo falhar.
        appLog(
            'Falha ao criar admin_request (business): ${e.code} - ${e.message}');
        appLogStack(st);
      }

      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: Text(_t('Alterações enviadas', 'Changes sent')),
          content: Text(
            _t(
              "Suas alterações foram enviadas para análise. Nosso time irá revisar as informações e, se estiverem corretas, elas serão atualizadas no perfil público em até 2 dias úteis.\n\nVocê pode acompanhar o status da sua solicitação na seção 'Acompanhar solicitações'.",
              "Your changes were submitted for review. Our team will review the information and, if everything is correct, it will be updated on your public profile within up to 2 business days.\n\nYou can track your request status in 'Track requests'.",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(_t('Continuar', 'Continue')),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (confirmed == true) {
        context.safePop();
      }
    } catch (e, st) {
      appLog(
        _t(
          'Erro ao enviar alteração do business: $e',
          'Error sending business changes: $e',
        ),
      );
      appLogStack(st);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t('Erro ao enviar alterações: $e', 'Error sending changes: $e'),
          ),
        ),
      );
    } finally {
      if (mounted) {
        safeSetState(() => _isSaving = false);
      }
    }
  }

  Future<void> _goToReactivationPayment(ProfissionaisRecord record) async {
    final lat = _selectedLatLng?.latitude;
    final lng = _selectedLatLng?.longitude;
    final planType = normalizeBusinessPlanType(
      (record.snapshotData['planType'] ?? '').toString(),
    );
    final derivedCoverage = businessCoverageFieldsForPlan(
      planType: planType,
      selectedRegion: record.region,
    );
    final country = normalizeCountrySlug(
      (record.snapshotData['country'] ?? '').toString().trim().isNotEmpty
          ? (record.snapshotData['country'] ?? '').toString()
          : derivedCoverage['country']?.toString(),
    );
    final countries =
        normalizeCountrySlugList(record.snapshotData['countries']).isNotEmpty
            ? normalizeCountrySlugList(record.snapshotData['countries'])
            : List<String>.from(derivedCoverage['countries'] as List<dynamic>);
    final regions =
        normalizeRegionSlugList(record.snapshotData['regions']).isNotEmpty
            ? normalizeRegionSlugList(record.snapshotData['regions'])
            : List<String>.from(derivedCoverage['regions'] as List<dynamic>);

    context.pushNamed(
      TermosBusinessWidget.routeName,
      queryParameters: {
        'nome': _nameController.text.trim(),
        'categoria': (_selectedCategory ?? _categoryController.text).trim(),
        'adType': 'Business',
        'isFree': 'false',
        'homepage': 'false',
        'homepageType': '',
        'homepageDays': '',
        'basePrice': businessPlanPriceAud(planType).toStringAsFixed(2),
        'hasGallery': _hasGallery.toString(),
        'galleryImages': jsonEncode(_hasGallery ? _galleryImages : <String>[]),
        'descricao': _descriptionController.text.trim(),
        'horarioFuncionamento': _businessHoursController.text.trim(),
        'imagem': _imageUrl.trim().isEmpty ? record.imagem : _imageUrl.trim(),
        'bannerImageUrl': _bannerImageUrl.trim().isEmpty
            ? (_imageUrl.trim().isEmpty ? record.imagem : _imageUrl.trim())
            : _bannerImageUrl.trim(),
        'bannerOffsetX': _bannerOffsetX.toString(),
        'bannerOffsetY': _bannerOffsetY.toString(),
        'bannerScale': _bannerScale.toString(),
        'site': _websiteController.text.trim(),
        'palavraschave': _keywordsController.text.trim(),
        'telefone': _phoneController.text.trim(),
        'instagram': _instagramController.text.trim(),
        'local': _localController.text.trim(),
        'online': _isOnline.toString(),
        'latitude': lat?.toString() ?? '',
        'longitude': lng?.toString() ?? '',
        'reactivate': 'true',
        'businessRef': record.reference.path,
        'stripeSubscriptionId':
            (record.snapshotData['stripeSubscriptionId'] as String?) ?? '',
        'stripeCustomerId':
            (record.snapshotData['stripeCustomerId'] as String?) ?? '',
        'businessType': (record.snapshotData['businessType'] ??
                derivedCoverage['businessType'] ??
                'local')
            .toString(),
        'coverageType': (record.snapshotData['coverageType'] ??
                derivedCoverage['coverageType'] ??
                'region')
            .toString(),
        'planType': planType,
        'region': normalizeRegionSlug(record.region),
        'regionLabel': record.regionLabel,
        'country': country,
        'countries': jsonEncode(countries),
        'regions': jsonEncode(regions),
      },
    );
  }

  Widget _mainCard({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 14.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18.0),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(
            color: _globalBorderColor,
            width: _globalBorderWidth,
          ),
          boxShadow: const [
            BoxShadow(
              blurRadius: 2.0,
              color: _globalShadowColor,
              offset: _globalShadowOffset,
            ),
          ],
        ),
        child: child,
      ),
    );
  }

  Widget _fieldWrapper({required Widget child, double radius = 14.0}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF6),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: _globalBorderColor,
          width: _globalBorderWidth,
        ),
        boxShadow: const [
          BoxShadow(
            color: _globalShadowColor,
            offset: _globalShadowOffset,
            blurRadius: 2.0,
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFFFFCF6),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16.0),
    );
  }

  Widget _buildCategoryChips() {
    final categoryOptions = <String>[
      ..._baseCategories,
      if ((_selectedCategory ?? '').trim().isNotEmpty &&
          !_baseCategories.contains(_selectedCategory!.trim()))
        _selectedCategory!.trim(),
    ];

    return Wrap(
      spacing: 10.0,
      runSpacing: 10.0,
      children: categoryOptions.map((category) {
        final isSelected = _selectedCategory == category;
        return ChoiceChip(
          label: Text(_categoryLabel(category)),
          selected: isSelected,
          onSelected: (_) {
            safeSetState(() {
              _selectedCategory = category;
              _categoryController.text = category;
            });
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
                : _globalBorderColor,
            width: _globalBorderWidth,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          elevation: 2.0,
          pressElevation: 2.0,
          shadowColor: _globalShadowColor,
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
        );
      }).toList(),
    );
  }

  Widget _buildRegionField() {
    final value = (_selectedRegionSlug ?? '').trim();
    return _fieldWrapper(
      child: DropdownButtonFormField<String>(
        decoration: _inputDecoration(_t('Região', 'Region')),
        items: kRegionOptions
            .map(
              (option) => DropdownMenuItem<String>(
                value: option.slug,
                child: Text(option.label),
              ),
            )
            .toList(growable: false),
        onChanged: (next) => safeSetState(() => _selectedRegionSlug = next),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.businessRef == null) {
      return Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
            ),
            onPressed: () => context.safePop(),
          ),
        ),
        body: Center(
          child: Text(
            _t('Business inválido.', 'Invalid business.'),
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ),
      );
    }

    return StreamBuilder<ProfissionaisRecord>(
      stream: ProfissionaisRecord.getDocument(widget.businessRef!),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
            body: Center(
              child: SizedBox(
                width: 50.0,
                height: 50.0,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    FlutterFlowTheme.of(context).primary,
                  ),
                ),
              ),
            ),
          );
        }

        final record = snapshot.data!;
        _fillFromRecord(record);
        final bottomSafeArea = MediaQuery.viewPaddingOf(context).bottom;
        final bottomScrollSpacing = 110.0 + bottomSafeArea;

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
                  context.safePop();
                },
              ),
              title: Text(
                _t('Editar business', 'Edit business'),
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
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  children: [
                    _mainCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.reactivateFlow) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: FlutterFlowTheme.of(context)
                                    .primary
                                    .withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              child: Text(
                                _t(
                                  'Você poderá revisar suas informações antes de continuar para um novo pagamento.',
                                  'You can review your information before continuing to a new payment.',
                                ),
                                style: FlutterFlowTheme.of(context).bodyMedium,
                              ),
                            ),
                            const SizedBox(height: 12.0),
                          ],
                          Text(
                            _t('Imagem e identificação', 'Image and identity'),
                            style: FlutterFlowTheme.of(context).titleLarge,
                          ),
                          const SizedBox(height: 14.0),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16.0),
                            child: _imageUrl.trim().isNotEmpty
                                ? BusinessBannerFrame(
                                    imageProvider: NetworkImage(
                                      _bannerImageUrl.trim().isNotEmpty
                                          ? _bannerImageUrl.trim()
                                          : _imageUrl.trim(),
                                    ),
                                    offsetX: _bannerOffsetX,
                                    offsetY: _bannerOffsetY,
                                    scale: _bannerScale,
                                    aspectRatio:
                                        kBusinessProfileBannerAspectRatio,
                                    backgroundColor:
                                        FlutterFlowTheme.of(context)
                                            .primaryBackground,
                                  )
                                : AspectRatio(
                                    aspectRatio:
                                        kBusinessProfileBannerAspectRatio,
                                    child: Container(
                                      width: double.infinity,
                                      color: FlutterFlowTheme.of(context)
                                          .primaryBackground,
                                      child: Icon(
                                        Icons.image_outlined,
                                        size: 40.0,
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                      ),
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 12.0),
                          Text(
                            _t(
                              'Adjust your banner to fit',
                              'Adjust your banner to fit',
                            ),
                            style: FlutterFlowTheme.of(context).bodySmall,
                          ),
                          const SizedBox(height: 12.0),
                          Row(
                            children: [
                              Expanded(
                                child: FFButtonWidget(
                                  onPressed: _pickBusinessImage,
                                  text: _t('Trocar imagem', 'Change image'),
                                  options: FFButtonOptions(
                                    width: double.infinity,
                                    height: 46.0,
                                    color: FlutterFlowTheme.of(context).primary,
                                    textStyle: FlutterFlowTheme.of(context)
                                        .titleSmall
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .titleSmallFamily,
                                          color: Colors.white,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .titleSmallIsCustom,
                                        ),
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                ),
                              ),
                              if (_imageUrl.trim().isNotEmpty) ...[
                                const SizedBox(width: 10.0),
                                Expanded(
                                  child: FFButtonWidget(
                                    onPressed: _editCurrentBanner,
                                    text: _t('Ajustar banner', 'Adjust banner'),
                                    options: FFButtonOptions(
                                      width: double.infinity,
                                      height: 46.0,
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryBackground,
                                      textStyle: FlutterFlowTheme.of(context)
                                          .titleSmall
                                          .override(
                                            fontFamily:
                                                FlutterFlowTheme.of(context)
                                                    .titleSmallFamily,
                                            color: FlutterFlowTheme.of(context)
                                                .primary,
                                            useGoogleFonts:
                                                !FlutterFlowTheme.of(context)
                                                    .titleSmallIsCustom,
                                          ),
                                      borderRadius: BorderRadius.circular(12.0),
                                      borderSide: BorderSide(
                                        color: FlutterFlowTheme.of(context)
                                            .alternate,
                                        width: 1.0,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 14.0),
                          _fieldWrapper(
                            child: TextFormField(
                              controller: _nameController,
                              decoration: _inputDecoration(
                                _t('Nome do business', 'Business name'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          Text(
                            _t('Categoria', 'Category'),
                            style: FlutterFlowTheme.of(context)
                                .titleMedium
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .titleMediumFamily,
                                  letterSpacing: 0.0,
                                  color:
                                      FlutterFlowTheme.of(context).primaryText,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .titleMediumIsCustom,
                                ),
                          ),
                          const SizedBox(height: 10.0),
                          _buildCategoryChips(),
                          const SizedBox(height: 12.0),
                          _buildRegionField(),
                        ],
                      ),
                    ),
                    _mainCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _t(
                              'Contato e presença digital',
                              'Contact and digital presence',
                            ),
                            style: FlutterFlowTheme.of(context).titleLarge,
                          ),
                          const SizedBox(height: 14.0),
                          _fieldWrapper(
                            child: TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration:
                                  _inputDecoration(_t('Telefone', 'Phone')),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          _fieldWrapper(
                            child: TextFormField(
                              controller: _websiteController,
                              decoration: _inputDecoration('Website'),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          _fieldWrapper(
                            child: TextFormField(
                              controller: _instagramController,
                              decoration: _inputDecoration('Instagram'),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          _fieldWrapper(
                            child: TextFormField(
                              controller: _keywordsController,
                              decoration: _inputDecoration(_t(
                                      'Palavras-chave (até 7)',
                                      'Keywords (up to 7)'))
                                  .copyWith(
                                hintText: _t(
                                  'Adicione até 7 palavras-chave separadas por vírgula para ajudar clientes a encontrar seu negócio.',
                                  'Add up to 7 comma-separated keywords to help customers find your business.',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _mainCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _t('Local e descrição', 'Location and description'),
                            style: FlutterFlowTheme.of(context).titleLarge,
                          ),
                          const SizedBox(height: 14.0),
                          SwitchListTile.adaptive(
                            value: _isOnline,
                            onChanged: (v) => safeSetState(() => _isOnline = v),
                            title: Text(
                              _t(
                                'Atendimento online / sem local fixo',
                                'Online service / no fixed location',
                              ),
                              style: FlutterFlowTheme.of(context).bodyMedium,
                            ),
                            contentPadding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: 8.0),
                          _fieldWrapper(
                            child: TextFormField(
                              controller: _localController,
                              decoration:
                                  _inputDecoration(_t('Local', 'Location')),
                            ),
                          ),
                          if (!_isOnline && !kIsWeb)
                            Padding(
                              padding: const EdgeInsets.only(top: 10.0),
                              child: FlutterFlowPlacePicker(
                                iOSGoogleMapsApiKey:
                                    'AIzaSyBybq0uTeqjYYcjHQt7li4GXDwn9igT49Q',
                                androidGoogleMapsApiKey:
                                    'AIzaSyCYvXCDAkBTM_zsq_piAKowKgIRw8Jyv0M',
                                webGoogleMapsApiKey:
                                    'AIzaSyBGFU2424O6K-m0tLFmO__6AiVD878RRhY',
                                onSelect: (place) async {
                                  safeSetState(() {
                                    _localController.text = place.address;
                                    _selectedLatLng = place.latLng;
                                  });
                                },
                                defaultText: _t(
                                  'Trocar/Confirmar localização',
                                  'Change/Confirm location',
                                ),
                                icon: Icon(
                                  Icons.place,
                                  color: FlutterFlowTheme.of(context).primary,
                                  size: 16.0,
                                ),
                                buttonOptions: FFButtonOptions(
                                  width: double.infinity,
                                  height: 44.0,
                                  color: FlutterFlowTheme.of(context)
                                      .secondaryBackground,
                                  textStyle:
                                      FlutterFlowTheme.of(context).bodyMedium,
                                  elevation: 0.0,
                                  borderSide: BorderSide(
                                    color: _globalBorderColor,
                                    width: _globalBorderWidth,
                                  ),
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                              ),
                            ),
                          const SizedBox(height: 12.0),
                          _fieldWrapper(
                            child: TextFormField(
                              controller: _descriptionController,
                              maxLines: 5,
                              decoration: _inputDecoration(
                                _t('Descrição', 'Description'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          _fieldWrapper(
                            child: TextFormField(
                              controller: _businessHoursController,
                              minLines: 2,
                              maxLines: 4,
                              decoration: _inputDecoration(
                                _t(
                                  'Horário de funcionamento',
                                  'Business hours',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14.0),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              color: FlutterFlowTheme.of(context)
                                  .primaryBackground,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(
                                color: _globalBorderColor,
                                width: _globalBorderWidth,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: _globalShadowColor,
                                  offset: _globalShadowOffset,
                                  blurRadius: 2.0,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SwitchListTile.adaptive(
                                  value: _hasGallery,
                                  onChanged: (value) {
                                    safeSetState(() {
                                      _hasGallery = value;
                                      if (!_hasGallery) {
                                        _galleryImages = [];
                                      }
                                    });
                                  },
                                  title: Text(
                                    _t(
                                      'Exibir galeria no perfil',
                                      'Show gallery on profile',
                                    ),
                                    style:
                                        FlutterFlowTheme.of(context).bodyMedium,
                                  ),
                                  subtitle: Text(
                                    _t(
                                      'Desative se não quiser mostrar fotos extras no anúncio',
                                      'Disable if you do not want to show extra photos on the listing',
                                    ),
                                    style: FlutterFlowTheme.of(context)
                                        .bodySmall
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .bodySmallFamily,
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryText,
                                          letterSpacing: 0.0,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .bodySmallIsCustom,
                                        ),
                                  ),
                                  contentPadding: EdgeInsets.zero,
                                ),
                                if (_hasGallery) ...[
                                  const SizedBox(height: 8.0),
                                  FFButtonWidget(
                                    onPressed: (_isUploadingGallery ||
                                            _galleryImages.length >= 6)
                                        ? null
                                        : _pickGalleryImages,
                                    text: _isUploadingGallery
                                        ? _t('Enviando imagens...',
                                            'Uploading images...')
                                        : (_galleryImages.isEmpty
                                            ? _t(
                                                'Adicionar fotos da galeria',
                                                'Add gallery photos',
                                              )
                                            : _t(
                                                'Adicionar mais fotos',
                                                'Add more photos',
                                              )),
                                    options: FFButtonOptions(
                                      width: double.infinity,
                                      height: 44.0,
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryBackground,
                                      textStyle: FlutterFlowTheme.of(context)
                                          .bodyMedium,
                                      elevation: 0.0,
                                      borderSide: BorderSide(
                                        color: _globalBorderColor,
                                        width: _globalBorderWidth,
                                      ),
                                      borderRadius: BorderRadius.circular(12.0),
                                    ),
                                  ),
                                  const SizedBox(height: 8.0),
                                  Text(
                                    _t(
                                      '${_galleryImages.length}/6 imagens',
                                      '${_galleryImages.length}/6 images',
                                    ),
                                    style: FlutterFlowTheme.of(context)
                                        .bodySmall
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .bodySmallFamily,
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryText,
                                          letterSpacing: 0.0,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .bodySmallIsCustom,
                                        ),
                                  ),
                                  if (_galleryImages.isNotEmpty) ...[
                                    const SizedBox(height: 10.0),
                                    Wrap(
                                      spacing: 8.0,
                                      runSpacing: 8.0,
                                      children: List.generate(
                                        _galleryImages.length,
                                        (index) {
                                          final imageUrl =
                                              _galleryImages[index];
                                          return Stack(
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(10.0),
                                                child: Image.network(
                                                  imageUrl,
                                                  width: 100.0,
                                                  height: 76.0,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              Positioned(
                                                right: 2.0,
                                                top: 2.0,
                                                child: InkWell(
                                                  onTap: () =>
                                                      _removeGalleryImageAt(
                                                          index),
                                                  child: Container(
                                                    width: 22.0,
                                                    height: 22.0,
                                                    decoration:
                                                        const BoxDecoration(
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
                                        },
                                      ),
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        16.0,
                        0.0,
                        16.0,
                        bottomScrollSpacing,
                      ),
                      child: Column(
                        children: [
                          FFButtonWidget(
                            onPressed: () async {
                              if (_isSaving) return;
                              await _dismissKeyboard();
                              if (widget.reactivateFlow) {
                                await _goToReactivationPayment(record);
                                return;
                              }
                              await _save(record);
                            },
                            text: widget.reactivateFlow
                                ? _t('Continuar para pagamento',
                                    'Continue to payment')
                                : (_isSaving
                                    ? _t('Enviando...', 'Sending...')
                                    : _t('Salvar alterações', 'Save changes')),
                            options: FFButtonOptions(
                              width: double.infinity,
                              height: 50.0,
                              color: FlutterFlowTheme.of(context).primary,
                              textStyle: FlutterFlowTheme.of(context)
                                  .titleSmall
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .titleSmallFamily,
                                    color: Colors.white,
                                  ),
                              borderRadius: BorderRadius.circular(14.0),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 8.0 + bottomSafeArea),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
