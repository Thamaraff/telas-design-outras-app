import '/auth/firebase_auth/auth_util.dart';
import '/backend/firebase_storage/storage.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/permissions_util.dart';
import '/flutter_flow/upload_data.dart';
import '/utils/region_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CriarAtualizacaoWidget extends StatefulWidget {
  const CriarAtualizacaoWidget({
    super.key,
    this.updateRef,
    this.businessRef,
    this.eventRef,
    this.targetName,
    this.initialRegion,
  });

  final DocumentReference? updateRef;
  final DocumentReference? businessRef;
  final DocumentReference? eventRef;
  final String? targetName;
  final String? initialRegion;

  @override
  State<CriarAtualizacaoWidget> createState() => _CriarAtualizacaoWidgetState();
}

class _CriarAtualizacaoWidgetState extends State<CriarAtualizacaoWidget> {
  static const Color _cardBorderColor = Color(0xFFDFB23C);
  static const double _cardBorderWidth = 0.075;
  static const Color _cardShadowColor = Color(0x567A7A7A);
  static const Offset _cardShadowOffset = Offset(0.0, 2.0);

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isSaving = false;
  bool _isUploadingImage = false;
  bool _isLoadingExisting = false;
  bool _isCheckingPublishWindow = false;
  DateTime? _nextPublishAt;
  DateTime? _expiresAt;
  String _selectedType = '';
  String _uploadedImageUrl = '';
  bool _existingIsActive = true;

  bool get _isEvent => widget.eventRef != null;
  bool get _isEditMode => widget.updateRef != null;

  List<DropdownMenuItem<String>> get _typeItems {
    final options = _isEvent
        ? [
            ('price_change', _t('Mudança de preço', 'Price update')),
            ('last_tickets', _t('Últimos ingressos', 'Last tickets')),
            ('announcement', _t('Aviso do evento', 'Update')),
          ]
        : [
            ('promotion', _t('Promoção', 'Promotion')),
            ('announcement', _t('Aviso do business', 'Update')),
          ];

    return options
        .map(
          (entry) => DropdownMenuItem<String>(
            value: entry.$1,
            child: Text(entry.$2),
          ),
        )
        .toList(growable: false);
  }

  bool _isAllowedUpdateType(String type) {
    final normalized = type.trim().toLowerCase();
    final allowed = _typeItems.map((item) => item.value ?? '').toSet();
    return allowed.contains(normalized);
  }

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  bool get _isPublishBlocked {
    if (_nextPublishAt == null) return false;
    return DateTime.now().isBefore(_nextPublishAt!);
  }

  String _formatNextPublishLabel(DateTime value) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    final locale = lang.startsWith('pt') ? 'pt_BR' : 'en_US';
    final pattern = lang.startsWith('pt') ? 'EEEE, HH:mm' : 'EEEE, h:mm a';
    final text = DateFormat(pattern, locale).format(value);
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  BoxDecoration _cardDecoration({Color? backgroundColor}) => BoxDecoration(
        color:
            backgroundColor ?? FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: _cardBorderColor,
          width: _cardBorderWidth,
        ),
        boxShadow: const [
          BoxShadow(
            color: _cardShadowColor,
            offset: _cardShadowOffset,
            blurRadius: 2.0,
          ),
        ],
      );

  InputDecoration _fieldDecoration({
    required String labelText,
    String? hintText,
    Widget? suffixIcon,
    Color fillColor = const Color(0xFFFFFCF6),
  }) =>
      InputDecoration(
        labelText: labelText,
        hintText: hintText,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: fillColor,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding:
            const EdgeInsetsDirectional.fromSTEB(20.0, 18.0, 20.0, 18.0),
      );

  @override
  void initState() {
    super.initState();
    _selectedType = _isEvent ? 'announcement' : 'promotion';
    if (_isEditMode) {
      _loadExistingUpdate();
    } else {
      _refreshPublishWindow();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    await requestPermission(photoLibraryPermission);
    final selectedMedia = await selectMediaWithSourceBottomSheet(
      context: context,
      allowPhoto: true,
      imageQuality: 80,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (selectedMedia == null || selectedMedia.isEmpty) return;
    if (!selectedMedia
        .every((m) => validateFileFormat(m.storagePath, context))) {
      return;
    }

    safeSetState(() => _isUploadingImage = true);
    try {
      final first = selectedMedia.first;
      final url = await uploadData(first.storagePath, first.bytes);
      if (url != null && url.trim().isNotEmpty) {
        safeSetState(() => _uploadedImageUrl = url.trim());
      }
    } finally {
      safeSetState(() => _isUploadingImage = false);
    }
  }

  Future<void> _pickExpiresAt() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _expiresAt ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (pickedDate == null) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _expiresAt != null
          ? TimeOfDay.fromDateTime(_expiresAt!)
          : TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
    );
    if (pickedTime == null) return;

    safeSetState(() {
      _expiresAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  DateTime? _asDateTime(dynamic value) {
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    return null;
  }

  Future<void> _loadExistingUpdate() async {
    final ref = widget.updateRef;
    if (ref == null) return;
    safeSetState(() => _isLoadingExisting = true);
    try {
      final snap = await ref.get();
      final rawData = snap.data();
      final data =
          rawData is Map<String, dynamic> ? rawData : <String, dynamic>{};
      if (!snap.exists || data.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(_t('Atualização não encontrada.', 'Update not found.')),
          ),
        );
        Navigator.of(context).pop();
        return;
      }

      safeSetState(() {
        final loadedType = (data['updateType'] ?? _selectedType).toString();
        final normalizedLoadedType = loadedType.trim().toLowerCase();
        _selectedType = normalizedLoadedType.isEmpty
            ? _selectedType
            : (_isAllowedUpdateType(normalizedLoadedType)
                ? normalizedLoadedType
                : 'announcement');
        _titleController.text = (data['title'] ?? '').toString();
        _descriptionController.text = (data['description'] ?? '').toString();
        _uploadedImageUrl = (data['imageUrl'] ?? '').toString().trim();
        _expiresAt = _asDateTime(data['expiresAt']);
        _existingIsActive = data['isActive'] != false;
      });
    } finally {
      if (mounted) safeSetState(() => _isLoadingExisting = false);
    }
    await _refreshPublishWindow();
  }

  Future<void> _refreshPublishWindow() async {
    if (_isEditMode ||
        (widget.businessRef == null && widget.eventRef == null)) {
      if (mounted) safeSetState(() => _nextPublishAt = null);
      return;
    }

    safeSetState(() => _isCheckingPublishWindow = true);
    try {
      Query<Map<String, dynamic>> query =
          FirebaseFirestore.instance.collection('updates');
      if (widget.businessRef != null) {
        query = query.where('businessRef', isEqualTo: widget.businessRef);
      } else if (widget.eventRef != null) {
        query = query.where('eventRef', isEqualTo: widget.eventRef);
      }

      final latest = await query.limit(25).get();

      DateTime? next;
      if (latest.docs.isNotEmpty) {
        DateTime? mostRecent;
        for (final doc in latest.docs) {
          final data = doc.data();
          final createdAt = _asDateTime(data['createdAt']);
          final updatedAt = _asDateTime(data['updatedAt']);
          final createdAtClient = _asDateTime(data['createdAtClient']);
          final candidate = createdAt ?? updatedAt ?? createdAtClient;
          if (candidate == null) continue;
          if (mostRecent == null || candidate.isAfter(mostRecent)) {
            mostRecent = candidate;
          }
        }
        if (mostRecent != null) {
          next = mostRecent.add(const Duration(days: 7));
        }
      }

      if (!mounted) return;
      safeSetState(() => _nextPublishAt = next);
    } catch (_) {
      // Fail-safe: if we cannot validate, keep publishing blocked.
      if (!mounted) return;
      safeSetState(() =>
          _nextPublishAt = DateTime.now().add(const Duration(minutes: 1)));
    } finally {
      if (mounted) safeSetState(() => _isCheckingPublishWindow = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.businessRef == null && widget.eventRef == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_t('Referência inválida.', 'Invalid reference.'))),
      );
      return;
    }

    if (!_isEditMode) {
      await _refreshPublishWindow();
      if (_isPublishBlocked) {
        if (!mounted) return;
        final nextLabel = _nextPublishAt != null
            ? _formatNextPublishLabel(_nextPublishAt!)
            : '--';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t(
                'Você já publicou uma atualização esta semana. Disponível novamente em: $nextLabel',
                'You have already published an update this week. Available again on: $nextLabel',
              ),
            ),
          ),
        );
        return;
      }
    }

    safeSetState(() => _isSaving = true);
    try {
      final region = normalizeRegionSlug(
          widget.initialRegion ?? FFAppState().selectedRegion);
      final data = <String, dynamic>{
        'businessRef': widget.businessRef,
        'eventRef': widget.eventRef,
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'imageUrl':
            _uploadedImageUrl.trim().isEmpty ? null : _uploadedImageUrl.trim(),
        'expiresAt': _expiresAt,
        'region': region,
        'regionLabel': regionLabelFromSlug(region),
        'updateType': _selectedType,
      };

      if (_isEditMode) {
        final updateData = <String, dynamic>{
          ...data,
          'isActive': _existingIsActive,
          'updatedAt': FieldValue.serverTimestamp(),
        };
        await widget.updateRef!.update(updateData);
      } else {
        final createData = <String, dynamic>{
          ...data,
          'createdAt': FieldValue.serverTimestamp(),
          'createdAtClient': DateTime.now(),
          'createdBy': currentUserEmail,
          'createdByUid': currentUserUid,
          'isActive': true,
          // Future monetization hooks (kept neutral for this release).
          'billingState': 'not_required',
          'isSponsored': false,
          'monetizationModel': _isEvent ? 'event_update' : 'business_news',
        }..removeWhere((_, value) => value == null);
        await FirebaseFirestore.instance.collection('updates').add(createData);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? _t('Atualização salva com sucesso.',
                    'Update saved successfully.')
                : _t('Atualização publicada com sucesso.',
                    'Update published successfully.'),
          ),
        ),
      );
      if (!_isEditMode) {
        await _refreshPublishWindow();
      }
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('${_t('Erro ao publicar', 'Publish error')}: $e')),
      );
    } finally {
      if (mounted) safeSetState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final weeklyRuleMessage = _t(
      'Seu negócio pode publicar apenas uma atualização por semana.',
      'Your business can publish only one update per week.',
    );
    final blockedMessage = _t(
      'Você já publicou uma atualização esta semana.',
      'You have already published an update this week.',
    );
    final availableAgainPrefix = _t(
      'Disponível novamente em:',
      'Available again on:',
    );
    final expiresLabel = _expiresAt == null
        ? _t('Sem validade', 'No expiration')
        : DateFormat('dd MMM yy, HH:mm', 'en_US').format(_expiresAt!);

    return Scaffold(
      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
      appBar: AppBar(
        backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(_isEditMode
            ? _t('Editar atualização', 'Edit update')
            : _t('Criar atualização', 'Create update')),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isLoadingExisting
            ? Center(
                child: SizedBox(
                  width: 40.0,
                  height: 40.0,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      FlutterFlowTheme.of(context).primary,
                    ),
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16.0,
                  16.0,
                  16.0,
                  MediaQuery.viewInsetsOf(context).bottom + 24.0,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!_isEditMode) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12.0),
                          decoration: _cardDecoration(
                            backgroundColor: const Color(0xFFFFFCF6),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                weeklyRuleMessage,
                                style: FlutterFlowTheme.of(context)
                                    .bodyMedium
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodyMediumFamily,
                                      color: FlutterFlowTheme.of(context)
                                          .primaryText,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodyMediumIsCustom,
                                    ),
                              ),
                              if (_isPublishBlocked) ...[
                                const SizedBox(height: 8.0),
                                Text(
                                  blockedMessage,
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodyMediumFamily,
                                        color:
                                            FlutterFlowTheme.of(context).error,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodyMediumIsCustom,
                                      ),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  '$availableAgainPrefix ${_nextPublishAt != null ? _formatNextPublishLabel(_nextPublishAt!) : '--'}',
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodyMediumFamily,
                                        color: FlutterFlowTheme.of(context)
                                            .primaryText,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodyMediumIsCustom,
                                      ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14.0),
                      ],
                      Text(
                        widget.targetName?.trim().isNotEmpty == true
                            ? widget.targetName!.trim()
                            : (_isEvent
                                ? _t('Evento', 'Event')
                                : _t('Business', 'Business')),
                        style: FlutterFlowTheme.of(context)
                            .titleMedium
                            .override(
                              fontFamily: FlutterFlowTheme.of(context)
                                  .titleMediumFamily,
                              color: FlutterFlowTheme.of(context).primaryText,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .titleMediumIsCustom,
                            ),
                      ),
                      const SizedBox(height: 16.0),
                      Container(
                        decoration: _cardDecoration(
                          backgroundColor: const Color(0xFFFFFCF6),
                        ),
                        child: DropdownButtonFormField<String>(
                          decoration: _fieldDecoration(
                            labelText: _t('Tipo da atualização', 'Update type'),
                          ),
                          items: _typeItems,
                          onChanged: (value) => safeSetState(
                              () => _selectedType = value ?? _selectedType),
                        ),
                      ),
                      const SizedBox(height: 14.0),
                      Container(
                        decoration: _cardDecoration(
                          backgroundColor: const Color(0xFFFFFCF6),
                        ),
                        child: TextFormField(
                          controller: _titleController,
                          decoration: _fieldDecoration(
                            labelText: _t('Título', 'Title'),
                            hintText: _isEvent
                                ? _t('Ex.: Nova atualização disponível',
                                    'Example: New event update available')
                                : _t('Ex.: Promoção da semana',
                                    'Example: Weekly promotion'),
                          ),
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) {
                              return _t('Informe um título.',
                                  'Please provide a title.');
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 14.0),
                      Container(
                        decoration: _cardDecoration(
                          backgroundColor: const Color(0xFFFFFCF6),
                        ),
                        child: TextFormField(
                          controller: _descriptionController,
                          minLines: 4,
                          maxLines: 7,
                          decoration: _fieldDecoration(
                            labelText: _t('Descrição', 'Description'),
                            hintText: _t(
                              'Escreva os detalhes da atualização para os usuários.',
                              'Write update details for users.',
                            ),
                          ),
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) {
                              return _t('Informe uma descrição.',
                                  'Please provide a description.');
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 14.0),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: _cardDecoration(
                                backgroundColor: FlutterFlowTheme.of(context)
                                    .secondaryBackground,
                              ),
                              child: OutlinedButton.icon(
                                onPressed:
                                    _isUploadingImage ? null : _pickImage,
                                icon: Icon(
                                  _isUploadingImage
                                      ? Icons.hourglass_top
                                      : Icons.image_outlined,
                                  color:
                                      FlutterFlowTheme.of(context).primaryText,
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor:
                                      FlutterFlowTheme.of(context).primaryText,
                                  side: BorderSide.none,
                                  minimumSize: const Size.fromHeight(44.0),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                ),
                                label: Text(
                                  _isUploadingImage
                                      ? _t('Enviando imagem...',
                                          'Uploading image...')
                                      : (_uploadedImageUrl.isEmpty
                                          ? _t('Adicionar imagem (opcional)',
                                              'Add image (optional)')
                                          : _t(
                                              'Trocar imagem', 'Change image')),
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodyMediumFamily,
                                        color: FlutterFlowTheme.of(context)
                                            .primaryText,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodyMediumIsCustom,
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_uploadedImageUrl.isNotEmpty) ...[
                        const SizedBox(height: 10.0),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12.0),
                          child: Image.network(
                            _uploadedImageUrl,
                            width: double.infinity,
                            height: 160.0,
                            fit: BoxFit.cover,
                            errorBuilder: (context, _, __) => Container(
                              height: 120,
                              color: FlutterFlowTheme.of(context)
                                  .primaryBackground,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.broken_image_outlined,
                                color:
                                    FlutterFlowTheme.of(context).secondaryText,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14.0),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12.0),
                        decoration: _cardDecoration(
                          backgroundColor:
                              FlutterFlowTheme.of(context).secondaryBackground,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _t('Validade (opcional)',
                                  'Expiration (optional)'),
                              style: FlutterFlowTheme.of(context).bodyMedium,
                            ),
                            const SizedBox(height: 6.0),
                            Text(
                              expiresLabel,
                              style: FlutterFlowTheme.of(context).bodySmall,
                            ),
                            const SizedBox(height: 8.0),
                            Wrap(
                              spacing: 8.0,
                              runSpacing: 8.0,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFFFFF),
                                    borderRadius: BorderRadius.circular(8.0),
                                    border: const Border.fromBorderSide(
                                      BorderSide(
                                        color: _cardBorderColor,
                                        width: _cardBorderWidth,
                                      ),
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: _cardShadowColor,
                                        offset: _cardShadowOffset,
                                        blurRadius: 2.0,
                                      ),
                                    ],
                                  ),
                                  child: OutlinedButton(
                                    onPressed: _pickExpiresAt,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor:
                                          FlutterFlowTheme.of(context)
                                              .primaryText,
                                      backgroundColor: const Color(0xFFFFFFFF),
                                      side: BorderSide.none,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                      ),
                                    ),
                                    child: Text(_t(
                                        'Definir validade', 'Set expiration')),
                                  ),
                                ),
                                if (_expiresAt != null)
                                  TextButton(
                                    onPressed: () =>
                                        safeSetState(() => _expiresAt = null),
                                    child: Text(
                                      _t('Remover', 'Clear'),
                                      style: TextStyle(
                                        color: FlutterFlowTheme.of(context)
                                            .primaryText,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18.0),
                      FFButtonWidget(
                        onPressed: (_isSaving ||
                                _isCheckingPublishWindow ||
                                (!_isEditMode && _isPublishBlocked))
                            ? null
                            : _save,
                        text: _isSaving
                            ? (_isEditMode
                                ? _t('Salvando...', 'Saving...')
                                : _t('Publicando...', 'Publishing...'))
                            : (_isEditMode
                                ? _t('Salvar alterações', 'Save changes')
                                : _t('Publicar atualização', 'Publish update')),
                        options: FFButtonOptions(
                          width: double.infinity,
                          height: 48.0,
                          color: FlutterFlowTheme.of(context).primary,
                          textStyle: FlutterFlowTheme.of(context)
                              .titleSmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleSmallFamily,
                                color: Colors.white,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleSmallIsCustom,
                              ),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
