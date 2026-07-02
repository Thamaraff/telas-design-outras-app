import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/firebase_storage/storage.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_place_picker.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import '/utils/region_utils.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'editar_event_model.dart';
export 'editar_event_model.dart';

class EditarEventWidget extends StatefulWidget {
  const EditarEventWidget({
    super.key,
    required this.eventDetailsRef,
  });

  final DocumentReference? eventDetailsRef;

  static String routeName = 'EditarEvent';
  static String routePath = '/editarEvent';

  @override
  State<EditarEventWidget> createState() => _EditarEventWidgetState();
}

class _EditarEventWidgetState extends State<EditarEventWidget> {
  late EditarEventModel _model;

  static const Color _cardBorderColor = Color(0xFFDFB23C);
  static const double _cardBorderWidth = 0.075;
  static const Color _cardShadowColor = Color(0x567A7A7A);
  static const Offset _cardShadowOffset = Offset(0.0, 2.0);

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final _nameController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _timeController = TextEditingController();
  final _endTimeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _localController = TextEditingController();
  final _priceController = TextEditingController();
  final _siteController = TextEditingController();
  final _keywordsController = TextEditingController();
  final _organizerNameController = TextEditingController();
  final _organizerInstagramController = TextEditingController();

  bool _isOnline = false;
  bool _isMultiDayEvent = false;
  String? _selectedRegionSlug;
  String _imageUrl = '';
  bool _initialized = false;
  bool _isSaving = false;

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  Future<void> _dismissKeyboard() async {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    await Future.delayed(const Duration(milliseconds: 50));
  }

  bool _hasBeenPublished(EventosRecord record) {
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
    _model = createModel(context, () => EditarEventModel());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _timeController.dispose();
    _endTimeController.dispose();
    _descriptionController.dispose();
    _localController.dispose();
    _priceController.dispose();
    _siteController.dispose();
    _keywordsController.dispose();
    _organizerNameController.dispose();
    _organizerInstagramController.dispose();
    _model.dispose();
    super.dispose();
  }

  void _fillFromRecord(EventosRecord record) {
    if (_initialized) return;
    _nameController.text = record.nome;
    final startParsed = _parseDate(record.snapshotData['startDateTime']) ??
        _parseDate(record.data);
    final endParsed =
        _parseDate(record.snapshotData['endDateTime']) ?? startParsed;
    if (startParsed != null) {
      _startDateController.text =
          _normalizeDateToDdMmYyyy(startParsed.toIso8601String());
    } else {
      _startDateController.text = _normalizeDateToDdMmYyyy(record.data);
    }
    if (endParsed != null) {
      _endDateController.text =
          _normalizeDateToDdMmYyyy(endParsed.toIso8601String());
    } else {
      _endDateController.text = _startDateController.text;
    }
    final isFlagMulti = record.snapshotData['isMultiDayEvent'] == true;
    _isMultiDayEvent = isFlagMulti ||
        (_startDateController.text.trim().isNotEmpty &&
            _startDateController.text.trim() != _endDateController.text.trim());
    _timeController.text = _normalizeTimeToAmPm(record.horario);
    final endDateTime = _parseDate(record.snapshotData['endDateTime']);
    if (endDateTime != null) {
      _endTimeController.text = _formatTimeAmPm(
        TimeOfDay(hour: endDateTime.hour, minute: endDateTime.minute),
      );
    } else {
      final startParsed = _parseDate(record.snapshotData['startDateTime']);
      final fallback = (startParsed ?? _parseDate(record.data))
          ?.add(const Duration(hours: 1));
      if (fallback != null) {
        _endTimeController.text = _formatTimeAmPm(
          TimeOfDay(hour: fallback.hour, minute: fallback.minute),
        );
      }
    }
    _descriptionController.text = record.descricao;
    _localController.text = record.local;
    _priceController.text = record.preco == 0.0 ? '' : record.preco.toString();
    _siteController.text = record.site;
    _keywordsController.text = record.palavraschave;
    _organizerNameController.text = record.organizerName;
    _organizerInstagramController.text = record.organizerInstagram;
    _isOnline = record.online;
    final recordRegion =
        (record.snapshotData['region'] ?? '').toString().trim();
    _selectedRegionSlug =
        recordRegion.isEmpty ? null : normalizeRegionSlug(recordRegion);
    _imageUrl = record.imagem;
    _organizerImageUrl = record.organizerImage;
    _initialized = true;
  }

  String _organizerImageUrl = '';
  bool _isUploadingOrganizerImage = false;

  Future<void> _pickEventImage() async {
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
      safeSetState(() => _model.isDataUploading_uploadDataUmddg = true);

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
          });
        }
      } finally {
        safeSetState(() => _model.isDataUploading_uploadDataUmddg = false);
      }
    }
  }

  Future<void> _pickOrganizerImage() async {
    final selectedMedia = await selectMedia(
      maxWidth: 900.0,
      maxHeight: 900.0,
      imageQuality: 95,
      mediaSource: MediaSource.photoGallery,
      multiImage: false,
    );

    if (selectedMedia == null ||
        selectedMedia.any((m) => !validateFileFormat(m.storagePath, context))) {
      return;
    }

    safeSetState(() => _isUploadingOrganizerImage = true);
    try {
      final media = selectedMedia.first;
      final url = await uploadData(media.storagePath, media.bytes);
      if (url != null && url.isNotEmpty) {
        safeSetState(() => _organizerImageUrl = url);
      }
    } finally {
      if (mounted) safeSetState(() => _isUploadingOrganizerImage = false);
    }
  }

  String _formatTimeAmPm(TimeOfDay time) {
    final hour12 = ((time.hour + 11) % 12) + 1;
    final hh = hour12.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    final suffix = time.hour >= 12 ? 'PM' : 'AM';
    return '$hh:$mm $suffix';
  }

  String _normalizeTimeToAmPm(String raw) {
    final input = raw.trim();
    if (input.isEmpty) return '';

    final twelveHourRegex =
        RegExp(r'^\d{1,2}:\d{2}\s?(AM|PM)$', caseSensitive: false);
    if (twelveHourRegex.hasMatch(input)) {
      final parts = input.split(RegExp(r'\s+'));
      final timePart = parts.first;
      final suffix = parts.length > 1
          ? parts[1].toUpperCase()
          : input.substring(input.length - 2).toUpperCase();
      final hhmm = timePart.split(':');
      final hh = hhmm.first.padLeft(2, '0');
      final mm = hhmm.length > 1 ? hhmm[1].padLeft(2, '0') : '00';
      return '$hh:$mm $suffix';
    }

    final twentyFourRegex = RegExp(r'^(\d{1,2}):(\d{2})$');
    final match = twentyFourRegex.firstMatch(input);
    if (match != null) {
      final hour = int.tryParse(match.group(1)!);
      final minute = int.tryParse(match.group(2)!);
      if (hour != null &&
          minute != null &&
          hour >= 0 &&
          hour < 24 &&
          minute >= 0 &&
          minute < 60) {
        return _formatTimeAmPm(TimeOfDay(hour: hour, minute: minute));
      }
    }

    return input;
  }

  String _normalizeDateToDdMmYyyy(String raw) {
    final input = raw.trim();
    if (input.isEmpty) return '';

    DateTime? parsed;
    final direct = DateTime.tryParse(input);
    if (direct != null) {
      parsed = direct;
    } else {
      final datePart = input.split(' ').first.trim();
      final ymd = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(datePart);
      if (ymd != null) {
        parsed = DateTime(
          int.parse(ymd.group(1)!),
          int.parse(ymd.group(2)!),
          int.parse(ymd.group(3)!),
        );
      }
    }

    if (parsed == null) return input;
    final dd = parsed.day.toString().padLeft(2, '0');
    final mm = parsed.month.toString().padLeft(2, '0');
    final yyyy = parsed.year.toString().padLeft(4, '0');
    return '$dd-$mm-$yyyy';
  }

  DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    if (raw is Timestamp) return raw.toDate();
    if (raw is String && raw.trim().isNotEmpty) {
      final direct = DateTime.tryParse(raw.trim());
      if (direct != null) return direct;
      final match = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$').firstMatch(raw.trim());
      if (match != null) {
        return DateTime(
          int.parse(match.group(3)!),
          int.parse(match.group(2)!),
          int.parse(match.group(1)!),
        );
      }
    }
    return null;
  }

  TimeOfDay? _parseTimeOfDay(String raw) {
    final input = raw.trim().toUpperCase();
    if (input.isEmpty) return null;
    final twelve = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$').firstMatch(input);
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
    final twentyFour = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(input);
    if (twentyFour != null) {
      final hour = int.tryParse(twentyFour.group(1)!);
      final minute = int.tryParse(twentyFour.group(2)!);
      if (hour == null || minute == null) return null;
      if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
      return TimeOfDay(hour: hour, minute: minute);
    }
    return null;
  }

  DateTime? _composeDateTime(String dateText, String timeText) {
    final date = _parseDate(dateText);
    final time = _parseTimeOfDay(timeText);
    if (date == null || time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      safeSetState(() {
        _timeController.text = _formatTimeAmPm(picked);
      });
    }
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      safeSetState(() {
        _endTimeController.text = _formatTimeAmPm(picked);
      });
    }
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _parseDate(_startDateController.text) ?? getCurrentTimestamp,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      final formatted =
          '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year.toString().padLeft(4, '0')}';
      safeSetState(() {
        _startDateController.text = formatted;
        if (!_isMultiDayEvent || _endDateController.text.trim().isEmpty) {
          _endDateController.text = formatted;
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final startDate =
        _parseDate(_startDateController.text) ?? getCurrentTimestamp;
    final picked = await showDatePicker(
      context: context,
      initialDate: _parseDate(_endDateController.text) ?? startDate,
      firstDate: startDate,
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      final formatted =
          '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year.toString().padLeft(4, '0')}';
      safeSetState(() {
        _endDateController.text = formatted;
      });
    }
  }

  double _toDouble(String value) {
    final sanitized =
        value.replaceAll(',', '.').replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(sanitized) ?? 0.0;
  }

  Future<void> _save(EventosRecord record) async {
    if (_isSaving) return;
    safeSetState(() => _isSaving = true);
    try {
      String cleanText(String? value) => (value ?? '').trim();
      bool sameDouble(double a, double b) => (a - b).abs() < 0.0001;

      final newNome = cleanText(_nameController.text);
      final newDescricao = cleanText(_descriptionController.text);
      final newStartData = cleanText(_startDateController.text);
      final newEndData = _isMultiDayEvent
          ? cleanText(_endDateController.text)
          : cleanText(_startDateController.text);
      final newHorario = cleanText(_timeController.text);
      final newEndHorario = cleanText(_endTimeController.text);
      final newLocal = cleanText(_localController.text);
      final newImagem = cleanText(_imageUrl).isEmpty
          ? cleanText(record.imagem)
          : cleanText(_imageUrl);
      final newSite = cleanText(_siteController.text);
      final newPreco = _toDouble(_priceController.text);
      final newPalavras = cleanText(_keywordsController.text);
      final newOrganizerName = cleanText(_organizerNameController.text);
      final newOrganizerInstagram =
          cleanText(_organizerInstagramController.text);
      final newOrganizerImage = cleanText(_organizerImageUrl);
      final newOnline = _isOnline;
      final newIsMultiDayEvent = _isMultiDayEvent;
      final oldRegionRaw =
          (record.snapshotData['region'] ?? '').toString().trim();
      final oldRegion =
          oldRegionRaw.isEmpty ? '' : normalizeRegionSlug(oldRegionRaw);
      final newRegion = (_selectedRegionSlug ?? '').trim().isEmpty
          ? oldRegion
          : normalizeRegionSlug(_selectedRegionSlug);

      final composedStart = _composeDateTime(newStartData, newHorario);
      final composedEnd = _composeDateTime(newEndData, newEndHorario);
      if (composedStart == null || composedEnd == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_t('Defina horários válidos de início e término.',
                'Set valid start and end times.')),
          ),
        );
        return;
      }
      if (!composedEnd.isAfter(composedStart)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_t(
                'O horário de término deve ser maior que o de início.',
                'End time must be later than start time.')),
          ),
        );
        return;
      }
      if (_keywordCount(newPalavras) > 7) {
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
      addIfChangedText('descricao', record.descricao, newDescricao);
      addIfChangedText('data', record.data, newStartData);
      addIfChangedText(
        'endData',
        cleanText((record.snapshotData['endData'] as String?) ?? ''),
        newEndData,
      );
      addIfChangedText('horario', record.horario, newHorario);
      addIfChangedText('local', record.local, newLocal);
      addIfChangedText('imagem', record.imagem, newImagem);
      addIfChangedText('site', record.site, newSite);
      addIfChangedText('palavraschave', record.palavraschave, newPalavras);
      addIfChangedText('organizerName', record.organizerName, newOrganizerName);
      addIfChangedText('organizerInstagram', record.organizerInstagram,
          newOrganizerInstagram);
      addIfChangedText(
          'organizerImage', record.organizerImage, newOrganizerImage);

      if (!sameDouble(record.preco, newPreco)) {
        requestedChanges['preco'] = newPreco;
        previousValues['preco'] = record.preco;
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
      final oldIsMultiDayEvent = record.snapshotData['isMultiDayEvent'] == true;
      if (oldIsMultiDayEvent != newIsMultiDayEvent) {
        requestedChanges['isMultiDayEvent'] = newIsMultiDayEvent;
        previousValues['isMultiDayEvent'] = oldIsMultiDayEvent;
      }

      final oldStart = _parseDate(record.snapshotData['startDateTime']);
      final oldEnd = _parseDate(record.snapshotData['endDateTime']);
      if (oldStart?.toIso8601String() != composedStart.toIso8601String()) {
        requestedChanges['startDateTime'] = composedStart;
        previousValues['startDateTime'] = oldStart;
      }
      if (oldEnd?.toIso8601String() != composedEnd.toIso8601String()) {
        requestedChanges['endDateTime'] = composedEnd;
        previousValues['endDateTime'] = oldEnd;
      }
      requestedChanges['archiveUntil'] =
          composedEnd.add(const Duration(days: 30));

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
        final requestType = isPublished ? 'event_edit' : 'event_create';
        final requestTitle = isPublished
            ? _t('Atualização de evento', 'Event update')
            : _t('Criação de evento', 'Event creation');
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
          'eventRef': record.reference,
          'userRef': currentUserReference ?? record.userRef,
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
        appLog(
            'Falha ao criar admin_request (event): ${e.code} - ${e.message}');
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
      appLog(_t('Erro ao enviar alteração do evento: $e',
          'Error sending event changes: $e'));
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

  Widget _mainCard({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 14.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18.0),
        decoration: BoxDecoration(
          color: FlutterFlowTheme.of(context).secondaryBackground,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(
            color: _cardBorderColor,
            width: _cardBorderWidth,
          ),
          boxShadow: [
            BoxShadow(
              blurRadius: 2.0,
              color: _cardShadowColor,
              offset: _cardShadowOffset,
            ),
          ],
        ),
        child: child,
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String labelText,
    Widget? suffixIcon,
    String? hintText,
  }) =>
      InputDecoration(
        labelText: labelText,
        hintText: hintText,
        suffixIcon: suffixIcon,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding:
            const EdgeInsetsDirectional.fromSTEB(20.0, 18.0, 20.0, 18.0),
      );

  Widget _shadowField({required Widget child}) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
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
        ),
        child: child,
      );

  Widget _buildRegionField() {
    final value = (_selectedRegionSlug ?? '').trim();
    return _shadowField(
      child: DropdownButtonFormField<String>(
        decoration: _fieldDecoration(labelText: _t('Região', 'Region')),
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
    if (widget.eventDetailsRef == null) {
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
            _t('Evento inválido.', 'Invalid event.'),
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ),
      );
    }

    return StreamBuilder<EventosRecord>(
      stream: EventosRecord.getDocument(widget.eventDetailsRef!),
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
                _t('Editar evento', 'Edit event'),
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
                          Text(
                            _t('Imagem e nome', 'Image and name'),
                            style: FlutterFlowTheme.of(context).titleLarge,
                          ),
                          const SizedBox(height: 14.0),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16.0),
                            child: _imageUrl.trim().isNotEmpty
                                ? Image.network(
                                    _imageUrl,
                                    width: double.infinity,
                                    height: 210.0,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: double.infinity,
                                    height: 210.0,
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
                          const SizedBox(height: 12.0),
                          FFButtonWidget(
                            onPressed: _pickEventImage,
                            text: _t('Trocar imagem', 'Change image'),
                            options: FFButtonOptions(
                              width: double.infinity,
                              height: 46.0,
                              color: FlutterFlowTheme.of(context).primary,
                              textStyle: FlutterFlowTheme.of(context)
                                  .titleSmall
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .titleSmallFamily,
                                    color: Colors.white,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .titleSmallIsCustom,
                                  ),
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                          const SizedBox(height: 14.0),
                          _shadowField(
                            child: TextFormField(
                              controller: _nameController,
                              decoration: _fieldDecoration(
                                labelText: _t('Nome do evento', 'Event name'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14.0),
                          Text(
                            _t('Organizador', 'Organizer'),
                            style: FlutterFlowTheme.of(context).titleSmall,
                          ),
                          const SizedBox(height: 8.0),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 90.0,
                                height: 90.0,
                                decoration: BoxDecoration(
                                  color: FlutterFlowTheme.of(context)
                                      .secondaryBackground,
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
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        size: 34.0,
                                      ),
                              ),
                              const SizedBox(width: 10.0),
                              Expanded(
                                child: FFButtonWidget(
                                  onPressed: _isUploadingOrganizerImage
                                      ? null
                                      : _pickOrganizerImage,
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
                                    textStyle: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .bodyMediumFamily,
                                          color: Colors.white,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .bodyMediumIsCustom,
                                        ),
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12.0),
                          _shadowField(
                            child: TextFormField(
                              controller: _organizerNameController,
                              decoration: _fieldDecoration(
                                labelText:
                                    _t('Nome do organizador', 'Organizer name'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          _shadowField(
                            child: TextFormField(
                              controller: _organizerInstagramController,
                              decoration: _fieldDecoration(
                                labelText: _t('Instagram do organizador',
                                    'Organizer Instagram'),
                                hintText: 'usuario',
                              ),
                            ),
                          ),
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
                            _t('Detalhes', 'Details'),
                            style: FlutterFlowTheme.of(context).titleLarge,
                          ),
                          const SizedBox(height: 14.0),
                          _shadowField(
                            child: TextFormField(
                              controller: _startDateController,
                              readOnly: true,
                              onTap: _pickStartDate,
                              decoration: _fieldDecoration(
                                labelText: _t('Data de início (DD-MM-AAAA)',
                                    'Start date (DD-MM-YYYY)'),
                                suffixIcon: IconButton(
                                  onPressed: _pickStartDate,
                                  icon: Icon(
                                    Icons.date_range_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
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
                            ),
                            child: SwitchListTile.adaptive(
                              value: _isMultiDayEvent,
                              onChanged: (v) => safeSetState(() {
                                _isMultiDayEvent = v;
                                if (!_isMultiDayEvent) {
                                  _endDateController.text =
                                      _startDateController.text;
                                } else if (_endDateController.text
                                    .trim()
                                    .isEmpty) {
                                  _endDateController.text =
                                      _startDateController.text;
                                }
                              }),
                              title: Text(
                                _t('Evento com mais de um dia',
                                    'Multi-day event'),
                                style: FlutterFlowTheme.of(context).bodyMedium,
                              ),
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 12.0),
                            ),
                          ),
                          if (_isMultiDayEvent) ...[
                            const SizedBox(height: 12.0),
                            TextFormField(
                              controller: _endDateController,
                              readOnly: true,
                              onTap: _pickEndDate,
                              decoration: _fieldDecoration(
                                labelText: _t('Data de término (DD-MM-AAAA)',
                                    'End date (DD-MM-YYYY)'),
                                suffixIcon: IconButton(
                                  onPressed: _pickEndDate,
                                  icon: Icon(
                                    Icons.event_available_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12.0),
                          _shadowField(
                            child: TextFormField(
                              controller: _timeController,
                              readOnly: true,
                              onTap: _pickTime,
                              decoration: _fieldDecoration(
                                labelText: _t('Horário de início (HH:MM AM/PM)',
                                    'Start time (HH:MM AM/PM)'),
                                suffixIcon: IconButton(
                                  onPressed: _pickTime,
                                  icon: Icon(
                                    Icons.schedule_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          _shadowField(
                            child: TextFormField(
                              controller: _endTimeController,
                              readOnly: true,
                              onTap: _pickEndTime,
                              decoration: _fieldDecoration(
                                labelText: _t(
                                    'Horário de término (HH:MM AM/PM)',
                                    'End time (HH:MM AM/PM)'),
                                suffixIcon: IconButton(
                                  onPressed: _pickEndTime,
                                  icon: Icon(
                                    Icons.alarm_on_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          _shadowField(
                            child: TextFormField(
                              controller: _keywordsController,
                              decoration: _fieldDecoration(
                                labelText: _t('Palavras-chave (até 7)',
                                    'Keywords (up to 7)'),
                                hintText: _t(
                                  'Adicione até 7 palavras-chave separadas por vírgula para ajudar o público a encontrar seu evento.',
                                  'Add up to 7 comma-separated keywords to help people find your event.',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          _shadowField(
                            child: TextFormField(
                              controller: _siteController,
                              decoration: _fieldDecoration(
                                labelText: _t('Link do evento', 'Event link'),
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
                            _t('Localização e descrição',
                                'Location and description'),
                            style: FlutterFlowTheme.of(context).titleLarge,
                          ),
                          const SizedBox(height: 14.0),
                          SwitchListTile.adaptive(
                            value: _isOnline,
                            onChanged: (v) => safeSetState(() => _isOnline = v),
                            title: Text(
                              _t('Evento online / sem local fixo',
                                  'Online event / no fixed location'),
                              style: FlutterFlowTheme.of(context).bodyMedium,
                            ),
                            contentPadding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: 8.0),
                          _shadowField(
                            child: TextFormField(
                              controller: _localController,
                              decoration: _fieldDecoration(
                                labelText: _t('Local', 'Location'),
                              ),
                            ),
                          ),
                          if (!_isOnline && !kIsWeb)
                            Padding(
                              padding: const EdgeInsets.only(top: 10.0),
                              child: _shadowField(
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
                                    color: Colors.white,
                                    textStyle:
                                        FlutterFlowTheme.of(context).bodyMedium,
                                    elevation: 0.0,
                                    borderSide: BorderSide.none,
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 12.0),
                          _shadowField(
                            child: TextFormField(
                              controller: _priceController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: _fieldDecoration(
                                labelText: 'Valor do ingresso',
                              ),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          _shadowField(
                            child: TextFormField(
                              controller: _descriptionController,
                              maxLines: 5,
                              decoration: _fieldDecoration(
                                labelText: _t('Descrição', 'Description'),
                              ),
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
                              await _save(record);
                            },
                            text: _isSaving
                                ? _t('Enviando...', 'Sending...')
                                : _t('Salvar alterações', 'Save changes'),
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
