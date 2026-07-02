import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/cloud_functions/cloud_functions.dart';
import '/backend/firebase_storage/storage.dart';
import '/backend/stripe/stripe_mode.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/permissions_util.dart';
import '/utils/business_plan_utils.dart';
import '/utils/region_utils.dart';
import '/flutter_flow/upload_data.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class AdminSolicitacaoDetalhesWidget extends StatefulWidget {
  const AdminSolicitacaoDetalhesWidget({
    super.key,
    required this.requestRef,
  });

  final DocumentReference? requestRef;

  static String routeName = 'adminSolicitacaoDetalhes';
  static String routePath = '/adminSolicitacaoDetalhes';

  @override
  State<AdminSolicitacaoDetalhesWidget> createState() =>
      _AdminSolicitacaoDetalhesWidgetState();
}

class _AdminSolicitacaoDetalhesWidgetState
    extends State<AdminSolicitacaoDetalhesWidget> {
  bool _isSaving = false;
  bool _isUploadingCreative = false;
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedCreativeMode;
  String _selectedCreativeImageUrl = '';
  Future<_HighlightScheduleSuggestion>? _scheduleSuggestionFuture;
  String? _scheduleSuggestionCacheKey;
  String? _autoAppliedScheduleRequestPath;
  String? _manualOverrideRequestPath;
  bool _manualScheduleOverrideEnabled = false;
  bool _manualScheduleEdit = false;

  bool get _isAdmin => currentUserIsAdmin;
  static const Set<String> _confirmedHighlightStatuses = {
    'scheduled',
    'approved',
    'active',
    'approved_pending_activation',
  };

  static const int _bannerSlotLimit = 4;
  static const int _normalBusinessSlotLimit = 5;
  static const int _normalEventSlotLimit = 5;

  DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) {
      return value > 1000000000000
          ? DateTime.fromMillisecondsSinceEpoch(value)
          : DateTime.fromMillisecondsSinceEpoch(value * 1000);
    }
    if (value is String && value.trim().isNotEmpty) {
      final asInt = int.tryParse(value.trim());
      if (asInt != null) {
        return asInt > 1000000000000
            ? DateTime.fromMillisecondsSinceEpoch(asInt)
            : DateTime.fromMillisecondsSinceEpoch(asInt * 1000);
      }
      return DateTime.tryParse(value.trim());
    }
    return null;
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, val) => MapEntry(key.toString(), val));
    }
    return <String, dynamic>{};
  }

  Future<bool> _documentExists(DocumentReference? ref) async {
    if (ref == null) return false;
    final snapshot = await ref.get();
    return snapshot.exists;
  }

  bool _isMissingDocumentError(Object error) {
    final text = error.toString().toLowerCase();
    return text.contains('cloud_firestore/not-found') ||
        text.contains('some requested document was not found') ||
        text.contains('no document to update');
  }

  Future<void> _archiveOrphanRequest({
    required DocumentReference requestRef,
    required Map<String, dynamic> data,
  }) async {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    await requestRef.update({
      'status': 'cancelled',
      'orphaned': true,
      'orphanedReason': 'target_missing',
      'adminMessage':
          'Solicitação arquivada automaticamente porque o item vinculado foi removido.',
      'effectiveEndDateTime': FieldValue.serverTimestamp(),
      if (type == 'highlight_banner' || type == 'highlight_normal')
        'homepageStatus': 'cancelled',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  String _resolvedBusinessRegion(
    Map<String, dynamic> requestData,
    Map<String, dynamic> requestedChanges,
    Map<String, dynamic> currentBusinessData,
  ) {
    final requestedRegion =
        (requestedChanges['region'] ?? '').toString().trim();
    if (requestedRegion.isNotEmpty) {
      return normalizeRegionSlug(requestedRegion);
    }

    final requestRegion = (requestData['region'] ?? '').toString().trim();
    if (requestRegion.isNotEmpty) {
      return normalizeRegionSlug(requestRegion);
    }

    final currentRegion =
        (currentBusinessData['region'] ?? '').toString().trim();
    return normalizeRegionSlug(currentRegion);
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'business_create':
        return 'Criação de business';
      case 'event_create':
        return 'Criação de evento';
      case 'business_edit':
        return 'Edição de business';
      case 'event_edit':
        return 'Edição de evento';
      case 'highlight_banner':
        return 'Destaque banner';
      case 'highlight_normal':
        return 'Destaque normal';
      case 'pause_request':
        return 'Solicitação de pausa';
      case 'cancel_request':
        return 'Solicitação de cancelamento';
      default:
        return type;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
      case 'awaiting_approval':
      case 'pause_pending':
      case 'cancel_pending':
      case 'edit_pending':
        return 'Pendente';
      case 'approved_pending_activation':
        return 'Aprovada em ativação';
      case 'scheduled':
      case 'pause_scheduled':
      case 'cancel_scheduled':
        return 'Agendada';
      case 'approved':
      case 'active':
        return 'Aprovada';
      case 'rejected':
        return 'Rejeitada';
      case 'completed':
      case 'cancelled':
      case 'expired':
        return 'Concluída';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    final normalized = status.toLowerCase().trim();
    if ({'approved', 'active', 'approved_pending_activation'}
        .contains(normalized)) {
      return const Color(0xFF1B8E3E);
    }
    if (normalized == 'rejected') {
      return FlutterFlowTheme.of(context).error;
    }
    if ({'completed', 'cancelled', 'expired'}.contains(normalized)) {
      return FlutterFlowTheme.of(context).secondaryText;
    }
    return const Color(0xFFCC8A00);
  }

  String _fieldLabel(String key) {
    switch (key) {
      case 'nome':
      case 'Nome':
        return 'Nome';
      case 'descricao':
      case 'Descricao':
        return 'Descrição';
      case 'categoria':
      case 'Categorias':
        return 'Categoria';
      case 'palavraschave':
        return 'Palavras-chave';
      case 'imagem':
      case 'Imagem':
        return 'Imagem';
      case 'local':
        return 'Local';
      case 'site':
      case 'Site':
      case 'website':
        return 'Site';
      case 'preco':
        return 'Preço';
      case 'telefone':
        return 'Telefone';
      case 'instagram':
        return 'Instagram';
      case 'online':
        return 'Online';
      case 'businessType':
        return 'Tipo do business';
      case 'coverageType':
        return 'Cobertura';
      case 'planType':
        return 'Plano';
      case 'country':
        return 'País';
      case 'countries':
        return 'Países';
      case 'regions':
        return 'Regiões';
      case 'basePrice':
        return 'Preço mensal';
      case 'startDateTime':
        return 'Início';
      case 'endDateTime':
        return 'Fim';
      case 'archiveUntil':
        return 'Arquivar até';
      default:
        return key;
    }
  }

  bool _isNativeStorePaymentProvider(String provider) {
    return provider == 'app_store' || provider == 'google_play';
  }

  bool _hasCapturedApprovalPayment(Map<String, dynamic> data) {
    if (data['approvalPaymentCaptured'] == true) {
      return true;
    }

    final paymentStatus =
        (data['approvalPaymentStatus'] ?? '').toString().toLowerCase().trim();
    if ({
      'paid_pending_approval',
      'paid',
      'captured',
      'charged',
      'subscription_created',
      'subscription_active',
    }.contains(paymentStatus)) {
      return true;
    }

    final provider =
        (data['approvalPaymentProvider'] ?? '').toString().toLowerCase().trim();
    final paymentId = (data['paymentId'] ?? '').toString().trim();
    return _isNativeStorePaymentProvider(provider) && paymentId.isNotEmpty;
  }

  Map<String, dynamic> _capturedApprovalResponse(Map<String, dynamic> data) {
    return <String, dynamic>{
      'success': true,
      'activationSkipped': true,
      'paymentId': (data['paymentId'] ?? '').toString().trim(),
      'stripeCustomerId':
          (data['approvalStripeCustomerId'] ?? '').toString().trim(),
      'paymentProvider':
          (data['approvalPaymentProvider'] ?? '').toString().trim(),
      'approvalPaymentStatus':
          (data['approvalPaymentStatus'] ?? '').toString().trim(),
      'approvalStoreProductId':
          (data['approvalStoreProductId'] ?? '').toString().trim(),
      'stripeSubscriptionId':
          (data['stripeSubscriptionId'] ?? '').toString().trim(),
      'subscriptionStatus':
          (data['subscriptionStatus'] ?? '').toString().trim(),
      'trialStartDateMs': data['trialStartDateMs'],
      'trialEndDateMs': data['trialEndDateMs'],
      'currentPeriodEndMs': data['currentPeriodEndMs'],
      'nextBillingDateMs': data['nextBillingDateMs'],
      'billingCycle': (data['billingCycle'] ?? '').toString().trim(),
    };
  }

  String _requestGroupId(Map<String, dynamic> data) {
    return (data['requestGroupId'] ?? '').toString().trim();
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _requestGroupDocs(
    String groupId,
  ) async {
    if (groupId.isEmpty) return const [];
    final snapshot = await FirebaseFirestore.instance
        .collection('admin_requests')
        .where('requestGroupId', isEqualTo: groupId)
        .get();
    return snapshot.docs;
  }

  Future<Map<String, dynamic>?> _capturedApprovalResponseFromGroup(
    String groupId,
  ) async {
    final docs = await _requestGroupDocs(groupId);
    for (final doc in docs) {
      final siblingData = doc.data();
      if (_hasCapturedApprovalPayment(siblingData)) {
        return _capturedApprovalResponse(siblingData);
      }
    }
    return null;
  }

  Map<String, dynamic> _sharedApprovalUpdateFields(
    Map<String, dynamic> activationResponse,
  ) {
    final fields = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final stripeCustomerId =
        (activationResponse['stripeCustomerId'] ?? '').toString().trim();
    if (stripeCustomerId.isNotEmpty) {
      fields['approvalStripeCustomerId'] = stripeCustomerId;
    }

    final paymentProvider =
        (activationResponse['paymentProvider'] ?? '').toString().trim();
    if (paymentProvider.isNotEmpty) {
      fields['approvalPaymentProvider'] = paymentProvider;
    }

    final paymentStatus =
        (activationResponse['approvalPaymentStatus'] ?? '').toString().trim();
    if (paymentStatus.isNotEmpty) {
      fields['approvalPaymentStatus'] = paymentStatus;
    } else if ((activationResponse['paymentId'] ?? '')
        .toString()
        .trim()
        .isNotEmpty) {
      fields['approvalPaymentStatus'] = 'charged';
    }

    final paymentId = (activationResponse['paymentId'] ?? '').toString().trim();
    if (paymentId.isNotEmpty) {
      fields['paymentId'] = paymentId;
      fields['approvalPaymentCaptured'] = true;
      fields['chargedAt'] = FieldValue.serverTimestamp();
    }

    final approvalStoreProductId =
        (activationResponse['approvalStoreProductId'] ?? '').toString().trim();
    if (approvalStoreProductId.isNotEmpty) {
      fields['approvalStoreProductId'] = approvalStoreProductId;
    }

    final stripeSubscriptionId =
        (activationResponse['stripeSubscriptionId'] ?? '').toString().trim();
    if (stripeSubscriptionId.isNotEmpty) {
      fields['stripeSubscriptionId'] = stripeSubscriptionId;
    }

    final subscriptionStatus =
        (activationResponse['subscriptionStatus'] ?? '').toString().trim();
    if (subscriptionStatus.isNotEmpty) {
      fields['subscriptionStatus'] = subscriptionStatus;
    }

    for (final key in const [
      'trialStartDateMs',
      'trialEndDateMs',
      'currentPeriodEndMs',
      'nextBillingDateMs',
    ]) {
      final value = activationResponse[key];
      if (value != null) {
        fields[key] = value;
      }
    }

    final billingCycle =
        (activationResponse['billingCycle'] ?? '').toString().trim();
    if (billingCycle.isNotEmpty) {
      fields['billingCycle'] = billingCycle;
    }

    return fields;
  }

  Future<void> _syncApprovalPaymentAcrossGroup({
    required String groupId,
    required DocumentReference sourceRequestRef,
    required Map<String, dynamic> activationResponse,
  }) async {
    if (groupId.isEmpty) return;
    final docs = await _requestGroupDocs(groupId);
    if (docs.isEmpty) return;
    final updateFields = _sharedApprovalUpdateFields(activationResponse);
    if (updateFields.length <= 1) return;
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in docs) {
      if (doc.reference.path == sourceRequestRef.path) continue;
      batch.set(doc.reference, updateFields, SetOptions(merge: true));
    }
    await batch.commit();
  }

  Map<String, dynamic> _normalizedEventRequestedChanges(
    Map<String, dynamic> changes,
  ) {
    if (changes.isEmpty) return const <String, dynamic>{};

    final normalized = <String, dynamic>{};
    for (final entry in changes.entries) {
      final key = entry.key.trim();
      final value = entry.value;
      switch (key) {
        case 'nome':
          normalized['Nome'] = value;
          break;
        case 'descricao':
          normalized['Descricao'] = value;
          break;
        case 'data':
          normalized['Data'] = value;
          break;
        case 'imagem':
          normalized['Imagem'] = value;
          break;
        case 'site':
          normalized['Site'] = value;
          break;
        default:
          normalized[key] = value;
      }
    }

    return normalized;
  }

  String _valueText(dynamic value) {
    if (value == null) return '-';
    if (value is bool) return value ? 'Sim' : 'Não';
    if (value is num) return value.toString();
    if (value is Timestamp) {
      return DateFormat('dd/MM/yyyy HH:mm').format(value.toDate());
    }
    if (value is DateTime) {
      return DateFormat('dd/MM/yyyy HH:mm').format(value);
    }
    if (value is DocumentReference) return value.path;
    if (value is LatLng) {
      return '${value.latitude.toStringAsFixed(6)}, ${value.longitude.toStringAsFixed(6)}';
    }
    if (value is List) return value.join(', ');
    return value.toString().trim().isEmpty ? '-' : value.toString().trim();
  }

  bool _isImageField(String key) {
    final normalized = key.toLowerCase().trim();
    return normalized == 'imagem' ||
        normalized == 'bannerimageurl' ||
        normalized == 'organizerimage' ||
        normalized == 'uploadedpromoimage' ||
        normalized == 'homepagecreativeimage' ||
        normalized == 'creativeimageurl';
  }

  bool _looksLikeImageUrl(dynamic value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) return false;
    final lower = text.toLowerCase();
    return (lower.startsWith('http://') || lower.startsWith('https://')) &&
        (lower.contains('.png') ||
            lower.contains('.jpg') ||
            lower.contains('.jpeg') ||
            lower.contains('.webp') ||
            lower.contains('.gif') ||
            lower.contains('firebasestorage.googleapis.com') ||
            lower.contains('alt=media'));
  }

  Widget _beforeAfterImageBlock({
    required String label,
    required dynamic value,
  }) {
    final imageUrl = value?.toString().trim() ?? '';
    if (!_looksLikeImageUrl(imageUrl)) {
      return Text('$label: ${_valueText(value)}');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: FlutterFlowTheme.of(context).bodySmall.override(
                fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.0,
                useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
              ),
        ),
        const SizedBox(height: 6.0),
        ClipRRect(
          borderRadius: BorderRadius.circular(10.0),
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            width: double.infinity,
            height: 170.0,
            fit: BoxFit.cover,
            placeholder: (context, _) => Container(
              width: double.infinity,
              height: 170.0,
              color: FlutterFlowTheme.of(context).primaryBackground,
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, _, __) => Container(
              width: double.infinity,
              height: 170.0,
              color: FlutterFlowTheme.of(context).primaryBackground,
              alignment: Alignment.center,
              child: const Icon(Icons.broken_image_outlined, size: 34.0),
            ),
          ),
        ),
        const SizedBox(height: 6.0),
        SelectableText(
          imageUrl,
          style: FlutterFlowTheme.of(context).bodySmall,
        ),
      ],
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  String _formatDateOnly(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String _formatTimeOnly(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('HH:mm').format(date);
  }

  String _formatDateTimeFriendly(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd MMM yy, HH:mm', 'en_US').format(date);
  }

  DateTime? _highlightStartDateTime(Map<String, dynamic> data) {
    return _startDate ??
        _toDate(data['startDateTime']) ??
        _toDate(data['startDate']);
  }

  DateTime? _highlightEndDateTime(Map<String, dynamic> data) {
    return _endDate ??
        _toDate(data['effectiveEndDateTime']) ??
        _toDate(data['cancelledAt']) ??
        _toDate(data['completedAt']) ??
        _toDate(data['endDateTime']) ??
        _toDate(data['endDate']);
  }

  DateTime _copyDate({
    required DateTime base,
    required DateTime dateSource,
  }) {
    return DateTime(
      dateSource.year,
      dateSource.month,
      dateSource.day,
      base.hour,
      base.minute,
      0,
      0,
    );
  }

  DateTime _copyTime({
    required DateTime base,
    required TimeOfDay timeSource,
  }) {
    return DateTime(
      base.year,
      base.month,
      base.day,
      timeSource.hour,
      timeSource.minute,
      0,
      0,
    );
  }

  DocumentReference? _asDocRef(dynamic value) {
    if (value is DocumentReference) return value;
    if (value is String) {
      final path = value.trim();
      if (path.isNotEmpty) {
        try {
          return FirebaseFirestore.instance.doc(path);
        } catch (_) {}
      }
    }
    return null;
  }

  DocumentReference? _businessRef(Map<String, dynamic> data) {
    return _asDocRef(data['businessRef']) ??
        _asDocRef(data['businessRefPath']) ??
        _asDocRef((data['details'] as Map?)?['businessRefPath']);
  }

  DocumentReference? _eventRef(Map<String, dynamic> data) {
    return _asDocRef(data['eventRef']) ??
        _asDocRef(data['eventRefPath']) ??
        _asDocRef((data['details'] as Map?)?['eventRefPath']);
  }

  DocumentReference? _targetRef(Map<String, dynamic> data) {
    return _businessRef(data) ?? _eventRef(data);
  }

  String _highlightTargetKind(Map<String, dynamic> data) {
    final targetRef = _targetRef(data);
    if (targetRef != null && targetRef.path.startsWith('Eventos/')) {
      return 'event';
    }
    return 'business';
  }

  List<String> _highlightRegions(Map<String, dynamic> data) {
    final regions = effectiveRegionSlugsFromData(
      data,
      fallbackRegion: (data['region'] ?? '').toString(),
    );
    if (regions.isNotEmpty) return regions;

    final rawRegion = (data['region'] ?? '').toString().trim();
    if (rawRegion.isEmpty) return const [];
    return [normalizeRegionSlug(rawRegion)];
  }

  bool _regionsOverlap(Iterable<String> left, Iterable<String> right) {
    final rightSet = right.toSet();
    return left.any(rightSet.contains);
  }

  int _highlightSlotLimit(Map<String, dynamic> data, String placementType) {
    if (placementType == 'highlight_banner') {
      return _bannerSlotLimit;
    }
    return _highlightTargetKind(data) == 'event'
        ? _normalEventSlotLimit
        : _normalBusinessSlotLimit;
  }

  bool _isPauseOrCancelRequest(String type) {
    return type == 'pause_request' || type == 'cancel_request';
  }

  String _targetKindLabel(Map<String, dynamic> data) {
    final targetRef = _targetRef(data);
    if (targetRef != null && targetRef.path.startsWith('Eventos/')) {
      return 'Evento';
    }
    if (targetRef != null && targetRef.path.startsWith('Profissionais/')) {
      return 'Business';
    }
    return 'Item';
  }

  int _resolvedQueuePosition(Map<String, dynamic> data) {
    final raw = data['queuePosition'];
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) {
      final parsed = int.tryParse(raw.trim());
      if (parsed != null) return parsed;
    }
    final createdAt = _toDate(data['createdAt']);
    if (createdAt != null) return createdAt.millisecondsSinceEpoch;
    return DateTime.now().millisecondsSinceEpoch;
  }

  String _normalizedHighlightType(Map<String, dynamic> data) {
    final rawType = (data['type'] ?? '').toString().toLowerCase().trim();
    if (rawType == 'highlight_request') {
      final homepageType =
          (data['highlightType'] ?? data['homepageType'] ?? 'normal')
              .toString()
              .toLowerCase()
              .trim();
      return homepageType == 'banner' ? 'highlight_banner' : 'highlight_normal';
    }
    return rawType;
  }

  int? _requestedHighlightDays(Map<String, dynamic> data) {
    final raw = data['highlightDays'] ?? data['days'] ?? data['homepageDays'];
    if (raw is int && raw > 0) return raw;
    if (raw is num) {
      final parsed = raw.toInt();
      return parsed > 0 ? parsed : null;
    }
    if (raw is String) {
      final parsed = int.tryParse(raw.trim());
      if (parsed != null && parsed > 0) return parsed;
    }
    return null;
  }

  DateTime _defaultScheduleStart() {
    final now = DateTime.now();
    final plus15 = now.add(const Duration(minutes: 15));
    final roundedMinutes = ((plus15.minute + 14) ~/ 15) * 15;
    if (roundedMinutes >= 60) {
      return DateTime(
        plus15.year,
        plus15.month,
        plus15.day,
        plus15.hour + 1,
      );
    }
    return DateTime(
      plus15.year,
      plus15.month,
      plus15.day,
      plus15.hour,
      roundedMinutes,
    );
  }

  Future<_HighlightScheduleSuggestion> _loadHighlightScheduleSuggestion(
    Map<String, dynamic> requestData,
  ) async {
    final placementType = _normalizedHighlightType(requestData);
    if (!_isHighlight(placementType)) {
      return const _HighlightScheduleSuggestion(
        windows: [],
      );
    }

    final currentPath = widget.requestRef?.path;
    final requestRegions = _highlightRegions(requestData);
    final requestTargetKind = _highlightTargetKind(requestData);
    final slotLimit = _highlightSlotLimit(requestData, placementType);
    final docs = await FirebaseFirestore.instance
        .collection('admin_requests')
        .where('type', isEqualTo: placementType)
        .get();

    final windows = <_ScheduleWindow>[];
    DateTime? latestConfirmedEnd;

    for (final doc in docs.docs) {
      if (doc.reference.path == currentPath) continue;
      final data = doc.data();
      final status = (data['status'] ?? '').toString().toLowerCase().trim();
      if (!_confirmedHighlightStatuses.contains(status)) continue;
      final otherRegions = _highlightRegions(data);
      if (!_regionsOverlap(requestRegions, otherRegions)) continue;
      if (placementType == 'highlight_normal' &&
          _highlightTargetKind(data) != requestTargetKind) {
        continue;
      }

      final start =
          _toDate(data['startDateTime']) ?? _toDate(data['startDate']);
      final end = _toDate(data['endDateTime']) ?? _toDate(data['endDate']);
      if (start == null || end == null) continue;
      if (!end.isAfter(start)) continue;

      windows.add(
        _ScheduleWindow(
          requestPath: doc.reference.path,
          start: start,
          end: end,
          regions: otherRegions,
        ),
      );

      if (latestConfirmedEnd == null || end.isAfter(latestConfirmedEnd)) {
        latestConfirmedEnd = end;
      }
    }

    windows.sort((a, b) => a.start.compareTo(b.start));

    final requestedDays = _requestedHighlightDays(requestData);
    final defaultStart = _defaultScheduleStart();
    final overlappingAtDefault = requestRegions.any((region) {
      final overlappingCount = windows.where((window) {
        return window.regions.contains(region) &&
            !defaultStart.isBefore(window.start) &&
            defaultStart.isBefore(window.end);
      }).length;
      return overlappingCount >= slotLimit;
    });
    final suggestedStart =
        placementType == 'highlight_banner' || overlappingAtDefault
            ? (latestConfirmedEnd ?? defaultStart)
            : defaultStart;
    final suggestedEnd = requestedDays != null
        ? suggestedStart.add(Duration(days: requestedDays))
        : null;

    return _HighlightScheduleSuggestion(
      windows: windows,
      requestRegions: requestRegions,
      latestConfirmedEnd: latestConfirmedEnd,
      suggestedStart: suggestedStart,
      suggestedEnd: suggestedEnd,
      durationDays: requestedDays,
      placementType: placementType,
    );
  }

  void _ensureScheduleSuggestion(Map<String, dynamic> requestData) {
    final requestPath = widget.requestRef?.path ?? '';
    final type = _normalizedHighlightType(requestData);
    final key = '$requestPath::$type';
    if (_scheduleSuggestionFuture != null &&
        _scheduleSuggestionCacheKey == key) {
      return;
    }
    _manualOverrideRequestPath = requestPath;
    _manualScheduleOverrideEnabled = false;
    _manualScheduleEdit = false;
    _scheduleSuggestionCacheKey = key;
    _scheduleSuggestionFuture = _loadHighlightScheduleSuggestion(requestData);
  }

  Future<_HighlightScheduleSuggestion> _getScheduleSuggestion(
      Map<String, dynamic> requestData) async {
    _ensureScheduleSuggestion(requestData);
    return _scheduleSuggestionFuture!;
  }

  void _applySuggestedScheduleIfNeeded(
    Map<String, dynamic> requestData,
    _HighlightScheduleSuggestion suggestion,
  ) {
    final requestPath = widget.requestRef?.path ?? '';
    if (requestPath.isEmpty) return;
    if (_manualScheduleEdit) return;
    if (_autoAppliedScheduleRequestPath == requestPath) return;

    final currentStart = _highlightStartDateTime(requestData);
    final currentEnd = _highlightEndDateTime(requestData);

    if (currentStart != null && currentEnd != null) {
      _autoAppliedScheduleRequestPath = requestPath;
      return;
    }

    final suggestedStart = currentStart ?? suggestion.suggestedStart;
    final suggestedEnd = currentEnd ?? suggestion.suggestedEnd;

    // Avoid mutating widget state while this section is still being built.
    _autoAppliedScheduleRequestPath = requestPath;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_manualScheduleEdit) return;
      if ((widget.requestRef?.path ?? '') != requestPath) return;

      safeSetState(() {
        _startDate = suggestedStart;
        _endDate = suggestedEnd;
      });
    });
  }

  String? _validateScheduleOverlap({
    required DateTime startDateTime,
    required DateTime endDateTime,
    required _HighlightScheduleSuggestion suggestion,
    required int slotLimit,
  }) {
    if (!endDateTime.isAfter(startDateTime)) {
      return 'A data final deve ser maior que a inicial.';
    }
    final regions = suggestion.requestRegions.isNotEmpty
        ? suggestion.requestRegions
        : const <String>[];
    for (final region in regions) {
      var overlappingCount = 0;
      for (final window in suggestion.windows) {
        final hasOverlap = window.regions.contains(region) &&
            startDateTime.isBefore(window.end) &&
            endDateTime.isAfter(window.start);
        if (hasOverlap) {
          overlappingCount += 1;
        }
      }
      if (overlappingCount >= slotLimit) {
        if (slotLimit <= 1) {
          return 'This time slot overlaps with an existing scheduled placement.';
        }
        return 'All slots for this placement are already occupied in the selected time window.';
      }
    }
    return null;
  }

  String _resolvedCreativeMode(Map<String, dynamic> data) {
    final existingMode = (data['creativeMode'] ?? '').toString().trim();
    if (existingMode.isNotEmpty) return existingMode;
    final uploaded = (data['uploadedPromoImage'] ?? '').toString().trim();
    if (uploaded.isNotEmpty) return 'uploaded_banner_image';
    return 'default_banner_image';
  }

  String _targetMainImage(Map<String, dynamic> targetDoc) {
    return (targetDoc['imagem'] ?? targetDoc['Imagem'] ?? '').toString().trim();
  }

  String _savedCreativeImage(Map<String, dynamic> requestData) {
    final creative = (requestData['creativeImageUrl'] ?? '').toString().trim();
    if (creative.isNotEmpty) return creative;
    final uploaded =
        (requestData['uploadedPromoImage'] ?? '').toString().trim();
    if (uploaded.isNotEmpty) return uploaded;
    return '';
  }

  String _effectiveCreativeMode(
    Map<String, dynamic> requestData,
    Map<String, dynamic> targetDoc,
  ) {
    if ((_selectedCreativeMode ?? '').trim().isNotEmpty &&
        _selectedCreativeImageUrl.trim().isNotEmpty) {
      return _selectedCreativeMode!.trim();
    }
    final savedMode = (requestData['creativeMode'] ?? '').toString().trim();
    if (savedMode.isNotEmpty && _savedCreativeImage(requestData).isNotEmpty) {
      return savedMode;
    }
    final uploaded =
        (requestData['uploadedPromoImage'] ?? '').toString().trim();
    if (uploaded.isNotEmpty) return 'uploaded_banner_image';
    if (_targetMainImage(targetDoc).isNotEmpty) return 'card_image';
    return _resolvedCreativeMode(requestData);
  }

  String _effectiveCreativeImage(
    Map<String, dynamic> requestData,
    Map<String, dynamic> targetDoc,
  ) {
    if (_selectedCreativeImageUrl.trim().isNotEmpty) {
      return _selectedCreativeImageUrl.trim();
    }
    final saved = _savedCreativeImage(requestData);
    if (saved.isNotEmpty) return saved;
    return _targetMainImage(targetDoc);
  }

  Future<void> _pickCreativeImageFromDevice() async {
    if (_isUploadingCreative) return;
    if (!kIsWeb) {
      await requestPermission(photoLibraryPermission);
    }

    final selectedMedia = await selectMedia(
      mediaSource: MediaSource.photoGallery,
      multiImage: false,
      maxWidth: 1800.0,
      maxHeight: 900.0,
      imageQuality: 95,
    );

    if (selectedMedia == null ||
        selectedMedia.isEmpty ||
        !selectedMedia
            .every((m) => validateFileFormat(m.storagePath, context))) {
      return;
    }

    safeSetState(() => _isUploadingCreative = true);
    try {
      final media = selectedMedia.first;
      final downloadUrl = await uploadData(media.storagePath, media.bytes);
      if (downloadUrl == null || downloadUrl.trim().isEmpty) return;
      if (!mounted) return;
      safeSetState(() {
        _selectedCreativeMode = 'admin_uploaded_image';
        _selectedCreativeImageUrl = downloadUrl.trim();
      });
    } finally {
      if (mounted) {
        safeSetState(() => _isUploadingCreative = false);
      }
    }
  }

  String _creativeModeLabel(String mode) {
    switch (mode) {
      case 'card_image':
        return 'Imagem do card';
      case 'uploaded_banner_image':
        return 'Imagem enviada pelo usuário';
      case 'admin_uploaded_image':
        return 'Upload manual do admin';
      case 'manual_url':
        return 'URL manual';
      default:
        return mode.isEmpty ? '-' : mode;
    }
  }

  Future<void> _setManualCreativeUrl() async {
    var draftUrl = _selectedCreativeImageUrl;
    final newUrl = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('URL da imagem do banner'),
        content: TextFormField(
          initialValue: draftUrl,
          onChanged: (value) => draftUrl = value,
          decoration: const InputDecoration(labelText: 'https://...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(draftUrl.trim()),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (newUrl == null || newUrl.isEmpty) return;
    safeSetState(() {
      _selectedCreativeMode = 'manual_url';
      _selectedCreativeImageUrl = newUrl;
    });
  }

  Future<Map<String, dynamic>> _bannerCreativePayload({
    required Map<String, dynamic> requestData,
    required Map<String, dynamic> targetDoc,
  }) async {
    final creativeImageUrl = _effectiveCreativeImage(requestData, targetDoc);
    final creativeMode = _effectiveCreativeMode(requestData, targetDoc);
    return {
      'creativeImageUrl': creativeImageUrl,
      'creativeMode': creativeMode,
    };
  }

  bool _isHighlight(String type) =>
      type == 'highlight_banner' || type == 'highlight_normal';

  Future<String?> _promptRejectionMessage() async {
    var draftMessage = '';
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Rejeitar solicitação'),
          content: TextFormField(
            initialValue: draftMessage,
            onChanged: (value) => draftMessage = value,
            maxLines: 4,
            minLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Mensagem para o usuário',
              hintText:
                  'Explique o que precisa ser corrigido antes do reenvio.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(draftMessage.trim()),
              child: const Text('Rejeitar solicitação'),
            ),
          ],
        );
      },
    );

    final message = (result ?? '').trim();
    if (message.isEmpty) {
      if (!mounted) return null;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite uma mensagem para o usuário.')),
      );
      return null;
    }
    return message;
  }

  Future<void> _approveRequest({
    required DocumentReference requestRef,
    required Map<String, dynamic> data,
  }) async {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    if (_isPauseOrCancelRequest(type)) {
      await _approveLifecycleRequest(
        requestRef: requestRef,
        data: data,
        isCancel: type == 'cancel_request',
      );
      return;
    }
    final businessRef = _businessRef(data);
    final eventRef = _eventRef(data);
    final requestedChanges = _asMap(data['requestedChanges']);
    Map<String, dynamic> currentBusinessData = const <String, dynamic>{};
    if (businessRef != null &&
        (type == 'business_create' || type == 'business_edit')) {
      final businessSnapshot = await businessRef.get();
      final rawBusinessData = businessSnapshot.data();
      if (rawBusinessData is Map<String, dynamic>) {
        currentBusinessData = rawBusinessData;
      } else if (rawBusinessData is Map) {
        currentBusinessData = rawBusinessData.map(
          (key, value) => MapEntry(key.toString(), value),
        );
      }
    }
    final batch = FirebaseFirestore.instance.batch();
    final activationResponse = await _activateDeferredApprovalPayment(
        requestRef: requestRef, data: data);

    if (type == 'business_create' && businessRef != null) {
      final region = _resolvedBusinessRegion(
        data,
        requestedChanges,
        currentBusinessData,
      );
      batch.update(businessRef, {
        ...requestedChanges,
        'status': 'active',
        'publico': true,
        'region': region,
        'regionLabel': regionLabelFromSlug(region),
        'editRequested': false,
        'editStatus': FieldValue.delete(),
        'pendingEditData': FieldValue.delete(),
        if ((activationResponse['stripeCustomerId'] ?? '')
            .toString()
            .trim()
            .isNotEmpty)
          'stripeCustomerId': activationResponse['stripeCustomerId'],
        if ((activationResponse['stripeSubscriptionId'] ?? '')
            .toString()
            .trim()
            .isNotEmpty)
          'stripeSubscriptionId': activationResponse['stripeSubscriptionId'],
        if ((activationResponse['subscriptionStatus'] ?? '')
            .toString()
            .trim()
            .isNotEmpty)
          'subscriptionStatus': activationResponse['subscriptionStatus'],
        if (activationResponse['trialStartDateMs'] != null)
          'trialStartDate': _toDate(activationResponse['trialStartDateMs']),
        if (activationResponse['trialEndDateMs'] != null)
          'trialEndDate': _toDate(activationResponse['trialEndDateMs']),
        if (activationResponse['currentPeriodEndMs'] != null)
          'currentPeriodEnd': _toDate(activationResponse['currentPeriodEndMs']),
        if (activationResponse['nextBillingDateMs'] != null)
          'nextBillingDate': _toDate(activationResponse['nextBillingDateMs']),
        if ((activationResponse['billingCycle'] ?? '')
            .toString()
            .trim()
            .isNotEmpty)
          'billingCycle': activationResponse['billingCycle'],
        if ((activationResponse['paymentProvider'] ?? '')
            .toString()
            .trim()
            .isNotEmpty)
          'approvalPaymentProvider': activationResponse['paymentProvider'],
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.update(requestRef, {
        'status': 'approved',
        if ((activationResponse['paymentProvider'] ?? '')
            .toString()
            .trim()
            .isNotEmpty)
          'approvalPaymentProvider': activationResponse['paymentProvider'],
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': currentUserEmail.trim().isNotEmpty
            ? currentUserEmail.trim()
            : currentUserUid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else if (type == 'event_create' && eventRef != null) {
      final normalizedEventChanges =
          _normalizedEventRequestedChanges(requestedChanges);
      batch.update(eventRef, {
        ...normalizedEventChanges,
        'status': 'active',
        'publico': true,
        'editRequested': false,
        'editStatus': FieldValue.delete(),
        'pendingEditData': FieldValue.delete(),
        if ((activationResponse['paymentId'] ?? '')
            .toString()
            .trim()
            .isNotEmpty)
          'paymentId': activationResponse['paymentId'],
        if ((activationResponse['stripeCustomerId'] ?? '')
            .toString()
            .trim()
            .isNotEmpty)
          'approvalStripeCustomerId': activationResponse['stripeCustomerId'],
        if ((activationResponse['paymentProvider'] ?? '')
            .toString()
            .trim()
            .isNotEmpty)
          'approvalPaymentProvider': activationResponse['paymentProvider'],
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.update(requestRef, {
        'status': 'approved',
        if ((activationResponse['paymentProvider'] ?? '')
            .toString()
            .trim()
            .isNotEmpty)
          'approvalPaymentProvider': activationResponse['paymentProvider'],
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': currentUserEmail.trim().isNotEmpty
            ? currentUserEmail.trim()
            : currentUserUid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else if (type == 'business_edit' && businessRef != null) {
      final requestedChanges = _asMap(data['requestedChanges']);
      batch.update(businessRef, {
        ...requestedChanges,
        'editRequested': false,
        'editStatus': 'approved',
        'pendingEditData': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.update(requestRef, {
        'status': 'approved',
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': currentUserEmail.trim().isNotEmpty
            ? currentUserEmail.trim()
            : currentUserUid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else if (type == 'event_edit' && eventRef != null) {
      final requestedChanges = _asMap(data['requestedChanges']);
      final normalizedEventChanges =
          _normalizedEventRequestedChanges(requestedChanges);
      batch.update(eventRef, {
        ...normalizedEventChanges,
        'editRequested': false,
        'editStatus': 'approved',
        'pendingEditData': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.update(requestRef, {
        'status': 'approved',
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': currentUserEmail.trim().isNotEmpty
            ? currentUserEmail.trim()
            : currentUserUid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      batch.update(requestRef, {
        'status': 'approved',
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': currentUserEmail.trim().isNotEmpty
            ? currentUserEmail.trim()
            : currentUserUid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    // Normaliza refs na própria request para garantir consultas futuras por ref.
    if (businessRef != null || eventRef != null) {
      batch.update(requestRef, {
        if (businessRef != null) 'businessRef': businessRef,
        if (eventRef != null) 'eventRef': eventRef,
      });
    }

    await batch.commit();
  }

  Future<Map<String, dynamic>> _activateDeferredApprovalPayment({
    required DocumentReference requestRef,
    required Map<String, dynamic> data,
  }) async {
    final paymentMode =
        (data['approvalPaymentMode'] ?? '').toString().toLowerCase().trim();
    if (paymentMode.isEmpty || paymentMode == 'none') {
      return const <String, dynamic>{
        'success': true,
        'activationSkipped': true
      };
    }

    if (_hasCapturedApprovalPayment(data)) {
      return _capturedApprovalResponse(data);
    }

    final requestGroupId = _requestGroupId(data);
    if (requestGroupId.isNotEmpty) {
      final sharedResponse =
          await _capturedApprovalResponseFromGroup(requestGroupId);
      if (sharedResponse != null) {
        await requestRef.set(
          _sharedApprovalUpdateFields(sharedResponse),
          SetOptions(merge: true),
        );
        return sharedResponse;
      }
    }

    final response = await makeCloudCall(
      'activateApprovedRequestPayment',
      {
        'requestRefPath': requestRef.path,
        'isProd': stripeIsProdMode(),
      },
    );
    if (response['success'] == true) {
      if (requestGroupId.isNotEmpty) {
        await _syncApprovalPaymentAcrossGroup(
          groupId: requestGroupId,
          sourceRequestRef: requestRef,
          activationResponse: response,
        );
      }
      return response;
    }

    final code = (response['code'] ?? '').toString().toLowerCase().trim();
    if (code == 'not-found' && paymentMode == 'subscription') {
      final fallbackResponse = await _fallbackActivateBusinessSubscription(
        requestRef: requestRef,
        data: data,
      );
      if (requestGroupId.isNotEmpty) {
        await _syncApprovalPaymentAcrossGroup(
          groupId: requestGroupId,
          sourceRequestRef: requestRef,
          activationResponse: fallbackResponse,
        );
      }
      return fallbackResponse;
    }

    final message =
        (response['error'] ?? response['message'] ?? '').toString().trim();
    if (code == 'not-found') {
      throw Exception(
        'Cloud Function activateApprovedRequestPayment não encontrada. Faça deploy das functions para liberar aprovações com cobrança após aprovação.',
      );
    }
    if (message.isNotEmpty) {
      throw Exception(message);
    }
    throw Exception(
      'Não foi possível ativar a cobrança desta solicitação aprovada.',
    );
  }

  Future<Map<String, dynamic>> _fallbackActivateBusinessSubscription({
    required DocumentReference requestRef,
    required Map<String, dynamic> data,
  }) async {
    final businessRef = _businessRef(data);
    if (businessRef == null) {
      throw Exception(
        'Cloud Function activateApprovedRequestPayment não encontrada e não foi possível localizar o business para fallback.',
      );
    }

    final businessSnapshot = await businessRef.get();
    final businessData = _asMap(businessSnapshot.data());
    final customerEmail = (businessData['userEmail'] ??
            data['userEmail'] ??
            data['customerEmail'] ??
            '')
        .toString()
        .trim();
    final customerName = (businessData['nome'] ??
            data['customerName'] ??
            data['name'] ??
            'MeuBR Business')
        .toString()
        .trim();
    final setupIntentId = (data['approvalSetupIntentId'] ??
            businessData['approvalSetupIntentId'] ??
            '')
        .toString()
        .trim();
    final stripeCustomerId = (data['approvalStripeCustomerId'] ??
            businessData['approvalStripeCustomerId'] ??
            businessData['stripeCustomerId'] ??
            '')
        .toString()
        .trim();

    if (customerEmail.isEmpty ||
        setupIntentId.isEmpty ||
        stripeCustomerId.isEmpty) {
      throw Exception(
        'A aprovação precisa da nova Cloud Function publicada. Os dados de cobrança salvos estão incompletos para usar o fallback.',
      );
    }

    Map<String, dynamic> subscriptionResponse = await makeCloudCall(
      'createBusinessSubscriptionWithTrialV2',
      {
        'email': customerEmail,
        'name': customerName,
        'businessRefPath': businessRef.path,
        'trialMonths': 3,
        'isProd': stripeIsProdMode(),
        'setupIntentId': setupIntentId,
        'stripeCustomerId': stripeCustomerId,
      },
    );

    if ((subscriptionResponse['code'] ?? '').toString().trim() == 'not-found') {
      subscriptionResponse = await makeCloudCall(
        'createBusinessSubscriptionWithTrial',
        {
          'email': customerEmail,
          'name': customerName,
          'businessRefPath': businessRef.path,
          'trialMonths': 3,
          'isProd': stripeIsProdMode(),
          'setupIntentId': setupIntentId,
          'stripeCustomerId': stripeCustomerId,
        },
      );
    }

    if (subscriptionResponse['success'] == true) {
      await requestRef.set(
        {
          'approvalPaymentStatus': 'subscription_created',
          'stripeSubscriptionId': subscriptionResponse['stripeSubscriptionId'],
          'subscriptionStatus': subscriptionResponse['subscriptionStatus'],
          'trialStartDateMs': subscriptionResponse['trialStartDateMs'],
          'trialEndDateMs': subscriptionResponse['trialEndDateMs'],
          'currentPeriodEndMs': subscriptionResponse['currentPeriodEndMs'],
          'nextBillingDateMs': subscriptionResponse['nextBillingDateMs'],
          'billingCycle': subscriptionResponse['billingCycle'] ?? 'monthly',
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      return subscriptionResponse;
    }

    final fallbackMessage =
        (subscriptionResponse['error'] ?? subscriptionResponse['message'] ?? '')
            .toString()
            .trim();
    if (fallbackMessage.isNotEmpty) {
      throw Exception(fallbackMessage);
    }
    throw Exception(
      'Não foi possível criar a assinatura no fallback de aprovação.',
    );
  }

  Future<void> _approveLifecycleRequest({
    required DocumentReference requestRef,
    required Map<String, dynamic> data,
    required bool isCancel,
  }) async {
    final targetRef = _targetRef(data);
    if (targetRef == null) {
      throw Exception('Não foi possível localizar o item desta solicitação.');
    }
    if (!await _documentExists(targetRef)) {
      throw Exception(
        'O item vinculado foi removido. Limpe a solicitação órfã antes de continuar.',
      );
    }

    final targetSnap = await targetRef.get();
    final targetData = _asMap(targetSnap.data());
    final stripeSubscriptionId = (data['stripeSubscriptionId'] ??
            targetData['stripeSubscriptionId'] ??
            targetData['subscriptionId'] ??
            '')
        .toString()
        .trim();

    final response = await makeCloudCall(
      isCancel ? 'adminCancelListingRequest' : 'adminPauseListingRequest',
      {
        'requestRefPath': requestRef.path,
        'targetRefPath': targetRef.path,
        if (_businessRef(data) != null)
          'businessRefPath': _businessRef(data)!.path,
        if (_eventRef(data) != null) 'eventRefPath': _eventRef(data)!.path,
        if (stripeSubscriptionId.isNotEmpty)
          'stripeSubscriptionId': stripeSubscriptionId,
        'isProd': stripeIsProdMode(),
      },
    );

    if (response['success'] != true) {
      final message = (response['error'] ??
              response['message'] ??
              (isCancel
                  ? 'Não foi possível cancelar a publicação.'
                  : 'Não foi possível suspender a publicação.'))
          .toString();
      throw Exception(message);
    }
  }

  Future<void> _rejectRequest({
    required DocumentReference requestRef,
    required Map<String, dynamic> data,
  }) async {
    final adminMessage = await _promptRejectionMessage();
    if (adminMessage == null) throw const _ActionCancelled();

    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    final normalizedType = _normalizedHighlightType(data);
    final isHighlightRequest = normalizedType == 'highlight_banner' ||
        normalizedType == 'highlight_normal';
    final requestGroupId = _requestGroupId(data);
    final groupDocs = isHighlightRequest && requestGroupId.isNotEmpty
        ? await _requestGroupDocs(requestGroupId)
        : const <QueryDocumentSnapshot<Map<String, dynamic>>>[];
    final businessRef = _businessRef(data);
    final eventRef = _eventRef(data);
    final targetRef = businessRef ?? eventRef;
    final targetExists =
        targetRef != null ? await _documentExists(targetRef) : false;
    Map<String, dynamic> currentTargetData = const <String, dynamic>{};
    if (_isPauseOrCancelRequest(type) && targetRef != null && targetExists) {
      final targetSnapshot = await targetRef.get();
      final rawTargetData = targetSnapshot.data();
      if (rawTargetData is Map<String, dynamic>) {
        currentTargetData = rawTargetData;
      } else if (rawTargetData is Map) {
        currentTargetData = rawTargetData.map(
          (key, value) => MapEntry(key.toString(), value),
        );
      }
    }
    final batch = FirebaseFirestore.instance.batch();
    final reviewer = currentUserEmail.trim().isNotEmpty
        ? currentUserEmail.trim()
        : currentUserUid;

    if (type == 'business_edit' && businessRef != null && targetExists) {
      batch.update(businessRef, {
        'editRequested': false,
        'editStatus': 'rejected',
        'pendingEditData': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    if (type == 'event_edit' && eventRef != null && targetExists) {
      batch.update(eventRef, {
        'editRequested': false,
        'editStatus': 'rejected',
        'pendingEditData': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    if (type == 'business_create' && businessRef != null && targetExists) {
      batch.update(businessRef, {
        'status': 'rejected',
        'publico': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    if (type == 'event_create' && eventRef != null && targetExists) {
      batch.update(eventRef, {
        'status': 'rejected',
        'publico': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    if (isHighlightRequest && targetRef != null && targetExists) {
      batch.update(targetRef, {
        'homepage': false,
        'homepageRequested': false,
        'homepageStatus': 'rejected',
        'highlightStatus': 'rejected',
        'adminMessage': adminMessage,
        'requiresResubmission': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    if (type == 'pause_request' && targetRef != null && targetExists) {
      final currentStatus =
          (currentTargetData['status'] ?? '').toString().toLowerCase().trim();
      final targetUpdate = <String, dynamic>{
        'pauseRequested': false,
        'pauseRequestedAt': FieldValue.delete(),
        'pauseReason': FieldValue.delete(),
        'pauseNote': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if ({
        'pause_pending',
        'pause_scheduled',
        'cancel_scheduled',
      }.contains(currentStatus)) {
        targetUpdate['status'] = 'active';
        targetUpdate['publico'] = true;
      }
      batch.update(targetRef, targetUpdate);
    }
    if (type == 'cancel_request' && targetRef != null && targetExists) {
      final currentStatus =
          (currentTargetData['status'] ?? '').toString().toLowerCase().trim();
      final targetUpdate = <String, dynamic>{
        'cancelRequested': false,
        'cancelRequestedAt': FieldValue.delete(),
        'pauseReason': FieldValue.delete(),
        'pauseNote': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if ({'cancel_pending', 'cancel_scheduled'}.contains(currentStatus)) {
        targetUpdate['status'] = 'active';
        targetUpdate['publico'] = true;
      }
      batch.update(targetRef, targetUpdate);
    }

    final rejectionUpdate = <String, dynamic>{
      'status': 'rejected',
      'adminMessage': adminMessage,
      'reviewedAt': FieldValue.serverTimestamp(),
      'reviewedBy': reviewer,
      'requiresResubmission': true,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (groupDocs.isNotEmpty) {
      for (final doc in groupDocs) {
        batch.set(doc.reference, rejectionUpdate, SetOptions(merge: true));
      }
    } else {
      batch.update(requestRef, rejectionUpdate);
    }

    await batch.commit();
  }

  Future<void> _scheduleHighlight({
    required DocumentReference requestRef,
    required Map<String, dynamic> data,
    required DateTime startDateTime,
    required DateTime endDateTime,
    String? selectedCreativeMode,
    String? selectedCreativeImageUrl,
  }) async {
    final targetRef = _targetRef(data);
    if (targetRef != null && !await _documentExists(targetRef)) {
      throw Exception(
        'O item vinculado foi removido. Limpe a solicitação órfã antes de agendar.',
      );
    }
    final requestTypeRaw = (data['type'] ?? '').toString().toLowerCase().trim();
    final homepageType = (data['highlightType'] ??
            data['homepageType'] ??
            ((data['type'] ?? '') == 'highlight_banner' ? 'banner' : 'normal'))
        .toString()
        .toLowerCase()
        .trim();
    final requestType = requestTypeRaw == 'highlight_request'
        ? (homepageType == 'banner' ? 'highlight_banner' : 'highlight_normal')
        : requestTypeRaw;
    final userRef = data['userRef'];
    final now = DateTime.now();
    final startsNowOrEarlier = !startDateTime.isAfter(now);
    final endsAfterNow = endDateTime.isAfter(now);
    final isActiveWindow = startsNowOrEarlier && endsAfterNow;
    final activationResponse = await _activateDeferredApprovalPayment(
        requestRef: requestRef, data: data);

    final uploadedPromoImage =
        (data['uploadedPromoImage'] ?? '').toString().trim();
    var creativeImageUrl = (selectedCreativeImageUrl ?? '').toString().trim();
    var creativeMode = (selectedCreativeMode ?? '').toString().trim();
    if (creativeImageUrl.isNotEmpty && creativeMode.isEmpty) {
      creativeMode = 'manual_url';
    }
    if (creativeImageUrl.isEmpty) {
      creativeImageUrl = (data['creativeImageUrl'] ?? '').toString().trim();
    }
    if (creativeImageUrl.isEmpty && uploadedPromoImage.isNotEmpty) {
      creativeImageUrl = uploadedPromoImage;
      if (creativeMode.isEmpty) {
        creativeMode = 'uploaded_banner_image';
      }
    }
    if (creativeImageUrl.isEmpty && targetRef != null) {
      final targetSnapshot = await targetRef.get();
      final targetData = targetSnapshot.data();
      if (targetData is Map<String, dynamic>) {
        creativeImageUrl =
            (targetData['imagem'] ?? targetData['Imagem'] ?? '').toString();
        if (creativeImageUrl.trim().isNotEmpty && creativeMode.isEmpty) {
          creativeMode = 'card_image';
        }
      }
    }
    if (creativeMode.isEmpty) {
      creativeMode = _resolvedCreativeMode(data);
    }

    final requestUpdate = <String, dynamic>{
      'type': requestType,
      'status': isActiveWindow ? 'active' : 'scheduled',
      'startDate': Timestamp.fromDate(startDateTime),
      'endDate': Timestamp.fromDate(endDateTime),
      'startDateTime': Timestamp.fromDate(startDateTime),
      'endDateTime': Timestamp.fromDate(endDateTime),
      'creativeMode': creativeMode,
      'queuePosition': _resolvedQueuePosition(data),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (creativeImageUrl.isNotEmpty) {
      requestUpdate['creativeImageUrl'] = creativeImageUrl;
    }
    if ((activationResponse['paymentId'] ?? '').toString().trim().isNotEmpty) {
      requestUpdate['paymentId'] = activationResponse['paymentId'];
    }
    if ((activationResponse['paymentProvider'] ?? '')
        .toString()
        .trim()
        .isNotEmpty) {
      requestUpdate['approvalPaymentProvider'] =
          activationResponse['paymentProvider'];
    }
    if ((activationResponse['approvalPaymentStatus'] ?? '')
        .toString()
        .trim()
        .isNotEmpty) {
      requestUpdate['approvalPaymentStatus'] =
          activationResponse['approvalPaymentStatus'];
    }
    if ((activationResponse['approvalStoreProductId'] ?? '')
        .toString()
        .trim()
        .isNotEmpty) {
      requestUpdate['approvalStoreProductId'] =
          activationResponse['approvalStoreProductId'];
    }
    if ((activationResponse['stripeCustomerId'] ?? '')
        .toString()
        .trim()
        .isNotEmpty) {
      requestUpdate['approvalStripeCustomerId'] =
          activationResponse['stripeCustomerId'];
    }
    if (targetRef != null) {
      if (targetRef.path.startsWith('Profissionais/')) {
        requestUpdate['businessRef'] = targetRef;
      } else if (targetRef.path.startsWith('Eventos/')) {
        requestUpdate['eventRef'] = targetRef;
      }
    }
    if (userRef is DocumentReference) {
      requestUpdate['userRef'] = userRef;
    }

    final batch = FirebaseFirestore.instance.batch();
    batch.update(requestRef, requestUpdate);

    if (targetRef != null) {
      final isBusinessTarget = targetRef.path.startsWith('Profissionais/');
      final targetUpdate = <String, dynamic>{
        'homepageRequested': true,
        'homepage': isActiveWindow,
        'homepageType': homepageType,
        'homepageStatus': isActiveWindow ? 'active' : 'scheduled',
        'homepageStartDate': Timestamp.fromDate(startDateTime),
        'homepageEndDate': Timestamp.fromDate(endDateTime),
        'homepageStartDateTime': Timestamp.fromDate(startDateTime),
        'homepageEndDateTime': Timestamp.fromDate(endDateTime),
        'highlightStatus': isActiveWindow ? 'active' : 'scheduled',
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (isBusinessTarget) {
        targetUpdate['frontpage'] = isActiveWindow;
      }
      if (creativeImageUrl.isNotEmpty) {
        targetUpdate['homepageCreativeImage'] = creativeImageUrl;
      }
      if ((activationResponse['paymentId'] ?? '')
          .toString()
          .trim()
          .isNotEmpty) {
        targetUpdate['highlightPaymentId'] = activationResponse['paymentId'];
      }
      if ((activationResponse['paymentProvider'] ?? '')
          .toString()
          .trim()
          .isNotEmpty) {
        targetUpdate['approvalPaymentProvider'] =
            activationResponse['paymentProvider'];
      }
      if ((activationResponse['stripeCustomerId'] ?? '')
          .toString()
          .trim()
          .isNotEmpty) {
        targetUpdate['approvalStripeCustomerId'] =
            activationResponse['stripeCustomerId'];
      }
      batch.update(targetRef, targetUpdate);
    }
    await batch.commit();
  }

  Future<void> _completeHighlight({
    required DocumentReference requestRef,
    required Map<String, dynamic> data,
  }) async {
    final targetRef = _targetRef(data);
    final targetExists =
        targetRef != null ? await _documentExists(targetRef) : false;
    final batch = FirebaseFirestore.instance.batch();

    batch.update(requestRef, {
      'status': 'completed',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (targetRef != null && targetExists) {
      final isBusinessTarget = targetRef.path.startsWith('Profissionais/');
      batch.update(targetRef, {
        'homepage': false,
        'homepageRequested': false,
        'homepageStatus': 'completed',
        'homepageCreativeImage': FieldValue.delete(),
        'highlightStatus': 'completed',
        if (isBusinessTarget) 'frontpage': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  Future<void> _cancelScheduledHighlight({
    required DocumentReference requestRef,
    required Map<String, dynamic> data,
  }) async {
    final targetRef = _targetRef(data);
    final targetExists =
        targetRef != null ? await _documentExists(targetRef) : false;
    final batch = FirebaseFirestore.instance.batch();
    final cancelledAt = Timestamp.fromDate(DateTime.now());

    batch.update(requestRef, {
      'status': 'cancelled',
      'cancelledAt': FieldValue.serverTimestamp(),
      'effectiveEndDateTime': cancelledAt,
      'endDateTime': cancelledAt,
      'endDate': cancelledAt,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (targetRef != null && targetExists) {
      final isBusinessTarget = targetRef.path.startsWith('Profissionais/');
      batch.update(targetRef, {
        'homepage': false,
        'homepageRequested': false,
        'homepageStatus': 'cancelled',
        'homepageCreativeImage': FieldValue.delete(),
        'homepageEndDate': cancelledAt,
        'homepageEndDateTime': cancelledAt,
        'highlightStatus': 'cancelled',
        if (isBusinessTarget) 'frontpage': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<void> _updateActiveBannerCreative({
    required DocumentReference requestRef,
    required Map<String, dynamic> data,
    required String creativeImageUrl,
    required String creativeMode,
  }) async {
    final targetRef = _targetRef(data);
    final targetExists =
        targetRef != null ? await _documentExists(targetRef) : false;
    final batch = FirebaseFirestore.instance.batch();
    batch.update(requestRef, {
      'creativeImageUrl': creativeImageUrl,
      'creativeMode': creativeMode,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (targetRef != null && targetExists) {
      batch.update(targetRef, {
        'homepageCreativeImage': creativeImageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<void> _handleAction(Future<void> Function() action) async {
    if (_isSaving) return;
    safeSetState(() => _isSaving = true);
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Solicitação atualizada com sucesso.')),
      );
    } on _ActionCancelled {
      // Usuário cancelou a ação intencionalmente.
    } catch (e) {
      if (!mounted) return;
      final message = _isMissingDocumentError(e)
          ? 'O item desta solicitação foi removido do Firestore. Use "Limpar solicitação órfã" para tirar isso da fila.'
          : 'Erro ao atualizar solicitação: $e';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) {
        safeSetState(() => _isSaving = false);
      }
    }
  }

  Widget _section({
    String? title,
    required Widget child,
  }) {
    final hasTitle = (title ?? '').trim().isNotEmpty;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(
          color: FlutterFlowTheme.of(context).alternate,
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            blurRadius: 6.0,
            color: Color(0x12000000),
            offset: Offset(0.0, 2.0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasTitle) ...[
            Text(
              title!,
              style: FlutterFlowTheme.of(context).titleMedium.override(
                    fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                    color: FlutterFlowTheme.of(context).primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).titleMediumIsCustom,
                  ),
            ),
            const SizedBox(height: 10.0),
          ],
          child,
        ],
      ),
    );
  }

  Widget _beforeAfterSection(Map<String, dynamic> data) {
    final requestedChanges = _asMap(data['requestedChanges']);
    final previousValues = _asMap(data['previousValues']);
    if (requestedChanges.isEmpty) {
      return Text(
        'Nenhuma alteração detalhada foi enviada.',
        style: FlutterFlowTheme.of(context).bodyMedium,
      );
    }

    final keys = requestedChanges.keys.toList()..sort();
    return Column(
      children: keys.map((key) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 8.0),
          padding: const EdgeInsets.all(10.0),
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).primaryBackground,
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(
              color: FlutterFlowTheme.of(context).alternate,
              width: 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _fieldLabel(key),
                style: FlutterFlowTheme.of(context).bodyMedium.override(
                      fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                    ),
              ),
              const SizedBox(height: 4.0),
              if (_isImageField(key) ||
                  _looksLikeImageUrl(previousValues[key]) ||
                  _looksLikeImageUrl(requestedChanges[key])) ...[
                _beforeAfterImageBlock(
                  label: 'Antes',
                  value: previousValues[key],
                ),
                const SizedBox(height: 10.0),
                _beforeAfterImageBlock(
                  label: 'Depois',
                  value: requestedChanges[key],
                ),
              ] else ...[
                Text('Antes: ${_valueText(previousValues[key])}'),
                const SizedBox(height: 4.0),
                Text('Depois: ${_valueText(requestedChanges[key])}'),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _renderAllData(Map<String, dynamic> doc) {
    final keys = doc.keys.toList()..sort();
    return Column(
      children: keys.map((key) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 120.0,
                child: Text(
                  _fieldLabel(key),
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodySmallFamily,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      ),
                ),
              ),
              Expanded(
                child: Text(
                  _valueText(doc[key]),
                  style: FlutterFlowTheme.of(context).bodySmall,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _createDataSection(Map<String, dynamic> data) {
    final targetRef = _targetRef(data);
    if (targetRef == null) {
      return Text(
        'Referência do documento principal não encontrada.',
        style: FlutterFlowTheme.of(context).bodyMedium,
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: targetRef
          .withConverter<Map<String, dynamic>>(
            fromFirestore: (snapshot, _) =>
                snapshot.data() ?? <String, dynamic>{},
            toFirestore: (value, _) => value,
          )
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.data!.exists) {
          return Text(
            'Documento principal não encontrado.',
            style: FlutterFlowTheme.of(context).bodyMedium,
          );
        }

        final doc = snapshot.data!.data() ?? <String, dynamic>{};
        final imageUrl =
            (doc['imagem'] ?? doc['Imagem'] ?? '').toString().trim();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10.0),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  width: double.infinity,
                  height: 180.0,
                  fit: BoxFit.cover,
                  errorWidget: (context, _, __) => Container(
                    width: double.infinity,
                    height: 180.0,
                    color: FlutterFlowTheme.of(context).primaryBackground,
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: FlutterFlowTheme.of(context).secondaryText,
                    ),
                  ),
                ),
              ),
            if (imageUrl.isNotEmpty) const SizedBox(height: 10.0),
            _renderAllData(doc),
          ],
        );
      },
    );
  }

  Widget _highlightSection(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase();
    final daysRaw =
        data['highlightDays'] ?? data['days'] ?? data['homepageDays'];
    final days =
        daysRaw is int ? daysRaw : int.tryParse(daysRaw?.toString() ?? '');
    final paymentId = (data['paymentId'] ?? '').toString().trim();
    final creativeMode = (data['creativeMode'] ?? '').toString().trim();
    final creativeImageUrl =
        ((data['creativeImageUrl'] ?? '').toString().trim().isNotEmpty)
            ? (data['creativeImageUrl'] ?? '').toString().trim()
            : (data['uploadedPromoImage'] ?? '').toString().trim();
    final startDate = _highlightStartDateTime(data);
    final endDate = _highlightEndDateTime(data);
    final status = (data['status'] ?? '').toString().toLowerCase().trim();
    final timingLine = status == 'scheduled'
        ? 'Agendado para ${_formatDateTimeFriendly(startDate)}'
        : status == 'active'
            ? 'Ativo até ${_formatDateTimeFriendly(endDate)}'
            : '';

    final approvalAmountRaw = data['approvalAmountCents'];
    final approvalAmountCents = approvalAmountRaw is int
        ? approvalAmountRaw
        : approvalAmountRaw is num
            ? approvalAmountRaw.toInt()
            : int.tryParse(approvalAmountRaw?.toString() ?? '');
    final price = approvalAmountCents != null && approvalAmountCents > 0
        ? approvalAmountCents / 100.0
        : days == null
            ? 0.0
            : businessHighlightPriceAud(
                planType: (data['planType'] ?? '').toString(),
                type: type == 'highlight_banner' ? 'banner' : 'normal',
                days: days,
              );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _highlightTargetSummaryCard(data),
        const SizedBox(height: 12.0),
        Text('Tipo: ${_typeLabel(type)}'),
        if (days != null) ...[
          const SizedBox(height: 4.0),
          Text('Duração: $days dias'),
        ],
        if (price > 0) ...[
          const SizedBox(height: 4.0),
          Text('Preço: AUD \$${price.toStringAsFixed(2)}'),
        ],
        if (paymentId.isNotEmpty) ...[
          const SizedBox(height: 4.0),
          Text('Payment ID: $paymentId'),
        ],
        if (creativeMode.isNotEmpty) ...[
          const SizedBox(height: 4.0),
          Text('Creative mode: $creativeMode'),
        ],
        if (creativeImageUrl.isNotEmpty) ...[
          const SizedBox(height: 8.0),
          ClipRRect(
            borderRadius: BorderRadius.circular(10.0),
            child: Image.network(
              creativeImageUrl,
              width: double.infinity,
              height: 160.0,
              fit: BoxFit.cover,
            ),
          ),
        ],
        const SizedBox(height: 10.0),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: [
            OutlinedButton.icon(
              onPressed: _isSaving
                  ? null
                  : () async {
                      final now = DateTime.now();
                      final base = startDate ?? now;
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: base,
                        firstDate: now.subtract(const Duration(days: 365)),
                        lastDate: now.add(const Duration(days: 3650)),
                      );
                      if (picked != null && mounted) {
                        safeSetState(
                          () => _startDate =
                              _copyDate(base: base, dateSource: picked),
                        );
                      }
                    },
              icon: const Icon(Icons.calendar_today),
              label: Text('Data início: ${_formatDateOnly(startDate)}'),
            ),
            OutlinedButton.icon(
              onPressed: _isSaving
                  ? null
                  : () async {
                      final base = startDate ?? DateTime.now();
                      final picked = await showTimePicker(
                        context: context,
                        initialTime:
                            TimeOfDay(hour: base.hour, minute: base.minute),
                      );
                      if (picked != null && mounted) {
                        safeSetState(
                          () => _startDate =
                              _copyTime(base: base, timeSource: picked),
                        );
                      }
                    },
              icon: const Icon(Icons.schedule),
              label: Text('Hora início: ${_formatTimeOnly(startDate)}'),
            ),
            OutlinedButton.icon(
              onPressed: _isSaving
                  ? null
                  : () async {
                      final now = DateTime.now();
                      final base = endDate ??
                          startDate ??
                          now.add(const Duration(hours: 1));
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: base,
                        firstDate: now.subtract(const Duration(days: 365)),
                        lastDate: now.add(const Duration(days: 3650)),
                      );
                      if (picked != null && mounted) {
                        safeSetState(
                          () => _endDate =
                              _copyDate(base: base, dateSource: picked),
                        );
                      }
                    },
              icon: const Icon(Icons.event),
              label: Text('Data fim: ${_formatDateOnly(endDate)}'),
            ),
            OutlinedButton.icon(
              onPressed: _isSaving
                  ? null
                  : () async {
                      final base = endDate ??
                          startDate?.add(const Duration(hours: 1)) ??
                          DateTime.now().add(const Duration(hours: 1));
                      final picked = await showTimePicker(
                        context: context,
                        initialTime:
                            TimeOfDay(hour: base.hour, minute: base.minute),
                      );
                      if (picked != null && mounted) {
                        safeSetState(
                          () => _endDate =
                              _copyTime(base: base, timeSource: picked),
                        );
                      }
                    },
              icon: const Icon(Icons.schedule_outlined),
              label: Text('Hora fim: ${_formatTimeOnly(endDate)}'),
            ),
          ],
        ),
        const SizedBox(height: 8.0),
        Text('Início: ${_formatDateTimeFriendly(startDate)}'),
        Text('Fim: ${_formatDateTimeFriendly(endDate)}'),
        if (timingLine.isNotEmpty) Text(timingLine),
      ],
    );
  }

  Widget _highlightTargetSummaryCard(Map<String, dynamic> data) {
    final targetRef = _targetRef(data);
    if (targetRef == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: targetRef
          .withConverter<Map<String, dynamic>>(
            fromFirestore: (snapshot, _) =>
                snapshot.data() ?? <String, dynamic>{},
            toFirestore: (value, _) => value,
          )
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: FlutterFlowTheme.of(context).secondaryBackground,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(
                color: FlutterFlowTheme.of(context).alternate,
                width: 1.0,
              ),
            ),
            child: Text(
              'Resumo do perfil não disponível.',
              style: FlutterFlowTheme.of(context).bodySmall,
            ),
          );
        }

        final doc = snapshot.data!.data() ?? <String, dynamic>{};
        final name = (doc['nome'] ?? doc['Nome'] ?? 'Sem nome').toString();
        final description =
            (doc['descricao'] ?? doc['Descricao'] ?? '').toString().trim();
        final category =
            (doc['categoria'] ?? doc['Categorias'] ?? '').toString().trim();
        final local = (doc['local'] ?? '').toString().trim();
        final imageUrl =
            (doc['imagem'] ?? doc['Imagem'] ?? '').toString().trim();
        final status = (doc['status'] ?? '').toString().trim();
        final isEvent = targetRef.path.startsWith('Eventos/');
        final planType = normalizeBusinessPlanType(
          (doc['planType'] ?? '').toString(),
        );
        final coverageSummary = businessCoverageSummaryFromData(
          doc,
          english: !FFLocalizations.of(context)
              .languageCode
              .toLowerCase()
              .startsWith('pt'),
        );
        final countriesSummary = businessCountriesSummary(doc);
        final regionsSummary = businessRegionsSummary(doc);
        final basePrice = (doc['basePrice'] ?? '').toString().trim();
        final subtitlePrimary = isEvent
            ? (local.isNotEmpty ? local : 'Evento')
            : (category.isNotEmpty ? category : 'Business');
        final subtitleSecondary = description.isNotEmpty
            ? description
            : (local.isNotEmpty ? local : '-');
        final statusText = status.isNotEmpty ? status : 'sem status';

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).secondaryBackground,
            borderRadius: BorderRadius.circular(20.0),
            border: Border.all(
              color: FlutterFlowTheme.of(context).alternate,
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                blurRadius: 10.0,
                color: Colors.black.withValues(alpha: 0.06),
                offset: const Offset(0.0, 4.0),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20.0),
                  bottomLeft: Radius.circular(20.0),
                ),
                child: Container(
                  width: 110.0,
                  height: 110.0,
                  color: FlutterFlowTheme.of(context).primaryBackground,
                  child: imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          errorWidget: (context, _, __) => Icon(
                            Icons.image_outlined,
                            color: FlutterFlowTheme.of(context).secondaryText,
                            size: 28.0,
                          ),
                        )
                      : Icon(
                          Icons.image_outlined,
                          color: FlutterFlowTheme.of(context).secondaryText,
                          size: 28.0,
                        ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12.0, 10.0, 12.0, 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: FlutterFlowTheme.of(context).titleSmall.override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).titleSmallFamily,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .titleSmallIsCustom,
                            ),
                      ),
                      const SizedBox(height: 6.0),
                      Text(
                        subtitlePrimary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FlutterFlowTheme.of(context).bodySmall,
                      ),
                      const SizedBox(height: 3.0),
                      Text(
                        subtitleSecondary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FlutterFlowTheme.of(context).bodySmall.override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).bodySmallFamily,
                              color: FlutterFlowTheme.of(context).secondaryText,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .bodySmallIsCustom,
                            ),
                      ),
                      if (!isEvent) const SizedBox(height: 6.0),
                      if (!isEvent)
                        Text(
                          'Plano: ${businessPlanTitle(planType, english: !FFLocalizations.of(context).languageCode.toLowerCase().startsWith('pt'))}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FlutterFlowTheme.of(context).bodySmall,
                        ),
                      if (!isEvent)
                        Text(
                          'Cobertura: $coverageSummary',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: FlutterFlowTheme.of(context).bodySmall,
                        ),
                      if (!isEvent && countriesSummary != '-')
                        Text(
                          'Países: $countriesSummary',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FlutterFlowTheme.of(context).bodySmall,
                        ),
                      if (!isEvent && regionsSummary != '-')
                        Text(
                          'Regiões: $regionsSummary',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FlutterFlowTheme.of(context).bodySmall,
                        ),
                      if (!isEvent && basePrice.isNotEmpty)
                        Text(
                          'Preço: AUD \$$basePrice/mês',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FlutterFlowTheme.of(context).bodySmall,
                        ),
                      const SizedBox(height: 8.0),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                          vertical: 3.0,
                        ),
                        decoration: BoxDecoration(
                          color:
                              _statusColor(statusText).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999.0),
                          border: Border.all(color: _statusColor(statusText)),
                        ),
                        child: Text(
                          _statusLabel(statusText),
                          style: FlutterFlowTheme.of(context)
                              .bodySmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodySmallFamily,
                                color: _statusColor(statusText),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodySmallIsCustom,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  int _compareBannerQueue(
    QueryDocumentSnapshot<Map<String, dynamic>> a,
    QueryDocumentSnapshot<Map<String, dynamic>> b,
  ) {
    final aq = _resolvedQueuePosition(a.data());
    final bq = _resolvedQueuePosition(b.data());
    if (aq != bq) return aq.compareTo(bq);
    final ad = _toDate(a.data()['createdAt']);
    final bd = _toDate(b.data()['createdAt']);
    if (ad == null && bd == null) return 0;
    if (ad == null) return 1;
    if (bd == null) return -1;
    return ad.compareTo(bd);
  }

  int? _durationDays(DateTime? startDate, DateTime? endDate) {
    if (startDate == null || endDate == null) return null;
    if (endDate.isBefore(startDate)) return null;
    return endDate.difference(startDate).inDays + 1;
  }

  Widget _bannerHeaderSection({
    required Map<String, dynamic> requestData,
    required Map<String, dynamic> targetDoc,
  }) {
    final status =
        (requestData['status'] ?? 'pending').toString().toLowerCase().trim();
    final createdAt = _toDate(requestData['createdAt']);
    final title =
        (targetDoc['nome'] ?? targetDoc['Nome'] ?? 'Business/Evento sem nome')
            .toString();

    return _section(
      title: 'Header',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tipo: Banner'),
          const SizedBox(height: 6.0),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: _statusColor(status).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999.0),
              border: Border.all(color: _statusColor(status)),
            ),
            child: Text(
              _statusLabel(status),
              style: FlutterFlowTheme.of(context).bodySmall.override(
                    fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                    color: _statusColor(status),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).bodySmallIsCustom,
                  ),
            ),
          ),
          const SizedBox(height: 6.0),
          Text('Anúncio: $title'),
          const SizedBox(height: 6.0),
          Text('Data da solicitação: ${_formatDate(createdAt)}'),
        ],
      ),
    );
  }

  Widget _bannerSummarySection({
    required Map<String, dynamic> requestData,
    required Map<String, dynamic> targetDoc,
  }) {
    final name =
        (targetDoc['nome'] ?? targetDoc['Nome'] ?? 'Sem nome').toString();
    final daysRaw = requestData['highlightDays'] ??
        requestData['days'] ??
        requestData['homepageDays'];
    final requestedDays =
        daysRaw is int ? daysRaw : int.tryParse(daysRaw?.toString() ?? '');
    final paymentId = (requestData['paymentId'] ?? '').toString().trim();
    final queuePosition = _resolvedQueuePosition(requestData);

    return _section(
      title: 'Resumo',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Nome do anúncio: $name'),
          const SizedBox(height: 6.0),
          Text(
              'Duração solicitada: ${requestedDays != null ? "$requestedDays dias" : "-"}'),
          if (paymentId.isNotEmpty) ...[
            const SizedBox(height: 6.0),
            Text('Payment ID: $paymentId'),
          ],
          const SizedBox(height: 6.0),
          Text('Posição atual da fila: $queuePosition'),
        ],
      ),
    );
  }

  Widget _bannerCreativeSection({
    required Map<String, dynamic> requestData,
    required Map<String, dynamic> targetDoc,
  }) {
    final cardImage = _targetMainImage(targetDoc);
    final uploadedImage =
        (requestData['uploadedPromoImage'] ?? '').toString().trim();

    final effectiveMode = _effectiveCreativeMode(requestData, targetDoc);
    final effectiveImage = _effectiveCreativeImage(requestData, targetDoc);

    Widget optionTile({
      required String mode,
      required String title,
      required String imageUrl,
      required bool enabled,
    }) {
      final selected = effectiveMode == mode && effectiveImage == imageUrl;
      return InkWell(
        onTap: !enabled
            ? null
            : () {
                safeSetState(() {
                  _selectedCreativeMode = mode;
                  _selectedCreativeImageUrl = imageUrl;
                });
              },
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 8.0),
          padding: const EdgeInsets.all(10.0),
          decoration: BoxDecoration(
            color: selected
                ? FlutterFlowTheme.of(context).primary.withValues(alpha: 0.08)
                : FlutterFlowTheme.of(context).primaryBackground,
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(
              color: selected
                  ? FlutterFlowTheme.of(context).primary
                  : FlutterFlowTheme.of(context).alternate,
              width: 1.0,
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
                size: 20.0,
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Text(
                  enabled ? title : '$title (indisponível)',
                  style: FlutterFlowTheme.of(context).bodyMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final ratio =
        (MediaQuery.sizeOf(context).width / 210.0).clamp(1.4, 2.4).toDouble();

    return _section(
      title: 'Escolha da imagem',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          optionTile(
            mode: 'card_image',
            title: '1. Imagem do card (business/evento)',
            imageUrl: cardImage,
            enabled: cardImage.isNotEmpty,
          ),
          optionTile(
            mode: 'uploaded_banner_image',
            title: '2. Imagem enviada pelo usuário',
            imageUrl: uploadedImage,
            enabled: uploadedImage.isNotEmpty,
          ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isUploadingCreative
                      ? null
                      : _pickCreativeImageFromDevice,
                  icon: _isUploadingCreative
                      ? const SizedBox(
                          width: 16.0,
                          height: 16.0,
                          child: CircularProgressIndicator(strokeWidth: 2.0),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: const Text('3. Upload manual pelo admin'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _setManualCreativeUrl,
              icon: const Icon(Icons.link),
              label: const Text('Definir URL manual'),
            ),
          ),
          const SizedBox(height: 8.0),
          Text('Creative mode: ${_creativeModeLabel(effectiveMode)}'),
          const SizedBox(height: 8.0),
          if (effectiveImage.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(10.0),
              child: AspectRatio(
                aspectRatio: ratio,
                child: Image.network(
                  effectiveImage,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).primaryBackground,
                borderRadius: BorderRadius.circular(10.0),
                border:
                    Border.all(color: FlutterFlowTheme.of(context).alternate),
              ),
              child: Text(
                'Nenhuma imagem selecionada.',
                style: FlutterFlowTheme.of(context).bodySmall,
              ),
            ),
        ],
      ),
    );
  }

  Widget _bannerScheduleSection(Map<String, dynamic> requestData) {
    _ensureScheduleSuggestion(requestData);
    return _section(
      title: 'Agendamento',
      child: FutureBuilder<_HighlightScheduleSuggestion>(
        future: _scheduleSuggestionFuture,
        builder: (context, snapshot) {
          final suggestion = snapshot.data;
          if (suggestion != null) {
            _applySuggestedScheduleIfNeeded(requestData, suggestion);
          }
          final requestPath = widget.requestRef?.path ?? '';
          final isScopedOverrideRequest =
              _manualOverrideRequestPath == requestPath;
          final canEditSchedule =
              isScopedOverrideRequest && _manualScheduleOverrideEnabled;
          final startDate = _highlightStartDateTime(requestData);
          final endDate = _highlightEndDateTime(requestData);
          final duration = _durationDays(startDate, endDate);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (suggestion != null) ...[
                Text(
                    'Último agendamento confirmado termina em: ${_formatDateTimeFriendly(suggestion.latestConfirmedEnd)}'),
                Text(
                    'Início sugerido: ${_formatDateTimeFriendly(suggestion.suggestedStart)}'),
                Text(
                    'Fim sugerido: ${_formatDateTimeFriendly(suggestion.suggestedEnd)}'),
                Text(
                    'Duração da compra: ${suggestion.durationDays != null ? "${suggestion.durationDays} dia(s)" : "-"}'),
                const SizedBox(height: 8.0),
                OutlinedButton.icon(
                  onPressed: _isSaving
                      ? null
                      : () {
                          safeSetState(() {
                            _startDate = suggestion.suggestedStart;
                            _endDate = suggestion.suggestedEnd;
                            _manualScheduleOverrideEnabled = false;
                            _manualScheduleEdit = false;
                          });
                        },
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Usar horário sugerido'),
                ),
                const SizedBox(height: 8.0),
                OutlinedButton.icon(
                  onPressed: _isSaving
                      ? null
                      : () {
                          safeSetState(() {
                            _manualScheduleOverrideEnabled =
                                !_manualScheduleOverrideEnabled;
                          });
                        },
                  icon: Icon(
                    canEditSchedule ? Icons.lock_open : Icons.lock_outline,
                  ),
                  label: Text(
                    canEditSchedule
                        ? 'Manual override habilitado'
                        : 'Habilitar edição manual',
                  ),
                ),
                const SizedBox(height: 8.0),
              ],
              if (!canEditSchedule)
                Text(
                  'Horários em modo automático. Ative a edição manual apenas se necessário.',
                  style: FlutterFlowTheme.of(context).bodySmall,
                ),
              if (!canEditSchedule) const SizedBox(height: 8.0),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: [
                  OutlinedButton.icon(
                    onPressed: _isSaving || !canEditSchedule
                        ? null
                        : () async {
                            final now = DateTime.now();
                            final base = startDate ?? now;
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: base,
                              firstDate:
                                  now.subtract(const Duration(days: 365)),
                              lastDate: now.add(const Duration(days: 3650)),
                            );
                            if (picked != null && mounted) {
                              safeSetState(() {
                                _startDate =
                                    _copyDate(base: base, dateSource: picked);
                                _manualScheduleEdit = true;
                              });
                            }
                          },
                    icon: const Icon(Icons.calendar_today),
                    label: Text('Data início: ${_formatDateOnly(startDate)}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isSaving || !canEditSchedule
                        ? null
                        : () async {
                            final base = startDate ?? DateTime.now();
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(
                                  hour: base.hour, minute: base.minute),
                            );
                            if (picked != null && mounted) {
                              safeSetState(() {
                                _startDate =
                                    _copyTime(base: base, timeSource: picked);
                                _manualScheduleEdit = true;
                              });
                            }
                          },
                    icon: const Icon(Icons.schedule),
                    label: Text('Hora início: ${_formatTimeOnly(startDate)}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isSaving || !canEditSchedule
                        ? null
                        : () async {
                            final now = DateTime.now();
                            final base = endDate ??
                                startDate ??
                                now.add(const Duration(hours: 1));
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: base,
                              firstDate:
                                  now.subtract(const Duration(days: 365)),
                              lastDate: now.add(const Duration(days: 3650)),
                            );
                            if (picked != null && mounted) {
                              safeSetState(() {
                                _endDate =
                                    _copyDate(base: base, dateSource: picked);
                                _manualScheduleEdit = true;
                              });
                            }
                          },
                    icon: const Icon(Icons.event),
                    label: Text('Data fim: ${_formatDateOnly(endDate)}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isSaving || !canEditSchedule
                        ? null
                        : () async {
                            final base = endDate ??
                                startDate?.add(const Duration(hours: 1)) ??
                                DateTime.now().add(const Duration(hours: 1));
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(
                                  hour: base.hour, minute: base.minute),
                            );
                            if (picked != null && mounted) {
                              safeSetState(() {
                                _endDate =
                                    _copyTime(base: base, timeSource: picked);
                                _manualScheduleEdit = true;
                              });
                            }
                          },
                    icon: const Icon(Icons.schedule_outlined),
                    label: Text('Hora fim: ${_formatTimeOnly(endDate)}'),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              Text('Início: ${_formatDateTimeFriendly(startDate)}'),
              Text('Fim: ${_formatDateTimeFriendly(endDate)}'),
              const SizedBox(height: 8.0),
              Text(
                  'Duração calculada: ${duration != null ? "$duration dia(s)" : "-"}'),
            ],
          );
        },
      ),
    );
  }

  Widget _bannerQueueSection(DocumentReference requestRef) {
    return _section(
      title: 'Fila',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('admin_requests')
            .where('type', isEqualTo: 'highlight_banner')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs.where((doc) {
            final status =
                (doc.data()['status'] ?? '').toString().toLowerCase().trim();
            return {
              'pending',
              'scheduled',
              'approved',
              'active',
            }.contains(status);
          }).toList()
            ..sort(_compareBannerQueue);

          final currentIndex = docs.indexWhere(
              (element) => element.reference.path == requestRef.path);
          if (currentIndex < 0) {
            return Text(
              'Solicitação atual não está na fila.',
              style: FlutterFlowTheme.of(context).bodySmall,
            );
          }

          final prevItems =
              docs.take(currentIndex).toList().reversed.take(2).toList();
          final nextItems = docs.skip(currentIndex + 1).take(2).toList();

          Widget queueItem(
            QueryDocumentSnapshot<Map<String, dynamic>> item,
            String prefix,
          ) {
            final data = item.data();
            final status = (data['status'] ?? '').toString();
            final ref = _targetRef(data);
            return Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: InkWell(
                borderRadius: BorderRadius.circular(8.0),
                onTap: () {
                  context.pushNamed(
                    AdminSolicitacaoDetalhesWidget.routeName,
                    queryParameters: {
                      'requestRef': serializeParam(
                        item.reference,
                        ParamType.DocumentReference,
                      ),
                    }.withoutNulls,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6.0,
                    vertical: 4.0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$prefix ${item.id.substring(0, 6)} • ${_statusLabel(status)} • ${ref?.path ?? '-'}',
                          style: FlutterFlowTheme.of(context).bodySmall,
                        ),
                      ),
                      Icon(
                        Icons.open_in_new_rounded,
                        size: 16.0,
                        color: FlutterFlowTheme.of(context).secondaryText,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Posição na fila: ${currentIndex + 1} de ${docs.length}'),
              const SizedBox(height: 8.0),
              Text('Referências anteriores:',
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodySmallFamily,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      )),
              const SizedBox(height: 4.0),
              if (prevItems.isEmpty)
                Text('Nenhuma', style: FlutterFlowTheme.of(context).bodySmall)
              else
                ...prevItems.map((item) => queueItem(item, '•')),
              const SizedBox(height: 8.0),
              Text('Próximas referências:',
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodySmallFamily,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      )),
              const SizedBox(height: 4.0),
              if (nextItems.isEmpty)
                Text('Nenhuma', style: FlutterFlowTheme.of(context).bodySmall)
              else
                ...nextItems.map((item) => queueItem(item, '•')),
            ],
          );
        },
      ),
    );
  }

  Widget _orphanRequestSection({
    required DocumentReference requestRef,
    required Map<String, dynamic> requestData,
  }) {
    return _section(
      title: 'Limpeza',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'O item vinculado a esta solicitação foi removido do Firestore. Você pode arquivar esta solicitação órfã para ela sair da fila e do painel.',
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
          const SizedBox(height: 10.0),
          ElevatedButton.icon(
            onPressed: _isSaving
                ? null
                : () => _handleAction(
                      () => _archiveOrphanRequest(
                        requestRef: requestRef,
                        data: requestData,
                      ),
                    ),
            icon: const Icon(Icons.cleaning_services_outlined),
            label: const Text('Limpar solicitação órfã'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFCC8A00),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pauseCancelSection(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    final reason =
        (data['reason'] ?? data['pauseReason'] ?? data['pauseNote'] ?? '-')
            .toString();
    final requestStatus =
        (data['status'] ?? 'pending').toString().toLowerCase().trim();
    final targetRef = _targetRef(data);
    final requestedAt = _toDate(data['createdAt']);
    final activeUntil = _toDate(data['activeUntil']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tipo: ${_typeLabel(type)}'),
        const SizedBox(height: 4.0),
        Text('Status da solicitação: ${_statusLabel(requestStatus)}'),
        const SizedBox(height: 4.0),
        Text('Data da solicitação: ${_formatDate(requestedAt)}'),
        const SizedBox(height: 4.0),
        Text('Motivo: $reason'),
        if (activeUntil != null) ...[
          const SizedBox(height: 4.0),
          Text('Ativo até: ${DateFormat('dd/MM/yyyy').format(activeUntil)}'),
        ],
        if (targetRef != null) ...[
          const SizedBox(height: 10.0),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: targetRef
                .withConverter<Map<String, dynamic>>(
                  fromFirestore: (snapshot, _) =>
                      snapshot.data() ?? <String, dynamic>{},
                  toFirestore: (value, _) => value,
                )
                .snapshots(),
            builder: (context, snapshot) {
              final targetData = snapshot.data?.data() ?? <String, dynamic>{};
              final targetName = (targetData['nome'] ??
                      targetData['Nome'] ??
                      targetRef.path.split('/').last)
                  .toString()
                  .trim();
              final targetStatus =
                  (targetData['status'] ?? '').toString().trim();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${_targetKindLabel(data)} relacionado: $targetName'),
                  const SizedBox(height: 4.0),
                  Text(
                    'Status atual do item: ${targetStatus.isEmpty ? '-' : _statusLabel(targetStatus.toLowerCase())}',
                  ),
                  const SizedBox(height: 4.0),
                  Text('Referência: ${targetRef.path}'),
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _contentSection(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    if (type == 'business_edit' || type == 'event_edit') {
      return _beforeAfterSection(data);
    }
    if (type == 'business_create' || type == 'event_create') {
      return _createDataSection(data);
    }
    if (_isHighlight(type)) {
      return _highlightSection(data);
    }
    if (type == 'pause_request' || type == 'cancel_request') {
      return _pauseCancelSection(data);
    }
    return Text(
      'Sem conteúdo detalhado para este tipo.',
      style: FlutterFlowTheme.of(context).bodyMedium,
    );
  }

  Widget _bannerActionButtons({
    required DocumentReference requestRef,
    required Map<String, dynamic> requestData,
    required Map<String, dynamic> targetDoc,
  }) {
    final status =
        (requestData['status'] ?? 'pending').toString().toLowerCase().trim();

    Future<void> approveAndSchedule() async {
      final suggestion = await _getScheduleSuggestion(requestData);
      final startDate =
          _highlightStartDateTime(requestData) ?? suggestion.suggestedStart;
      final endDate =
          _highlightEndDateTime(requestData) ?? suggestion.suggestedEnd;
      if (startDate == null || endDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Defina data e hora de início e fim.')),
        );
        return;
      }
      final overlapError = _validateScheduleOverlap(
        startDateTime: startDate,
        endDateTime: endDate,
        suggestion: suggestion,
        slotLimit: _highlightSlotLimit(
            requestData, _normalizedHighlightType(requestData)),
      );
      if (overlapError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(overlapError)),
        );
        return;
      }

      final payload = await _bannerCreativePayload(
        requestData: requestData,
        targetDoc: targetDoc,
      );
      final image = (payload['creativeImageUrl'] ?? '').toString().trim();
      final mode = (payload['creativeMode'] ?? '').toString().trim();
      if (image.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Selecione uma imagem de banner antes de agendar.'),
          ),
        );
        return;
      }
      await _scheduleHighlight(
        requestRef: requestRef,
        data: requestData,
        startDateTime: startDate,
        endDateTime: endDate,
        selectedCreativeImageUrl: image,
        selectedCreativeMode: mode,
      );
    }

    Future<void> saveScheduledChanges() async {
      await approveAndSchedule();
    }

    Future<void> replaceActiveImage() async {
      final payload = await _bannerCreativePayload(
        requestData: requestData,
        targetDoc: targetDoc,
      );
      final image = (payload['creativeImageUrl'] ?? '').toString().trim();
      final mode = (payload['creativeMode'] ?? '').toString().trim();
      if (image.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Selecione uma imagem de banner para trocar.'),
          ),
        );
        return;
      }
      await _updateActiveBannerCreative(
        requestRef: requestRef,
        data: requestData,
        creativeImageUrl: image,
        creativeMode: mode.isEmpty ? 'manual_url' : mode,
      );
    }

    final isPending = status == 'pending' || status == 'awaiting_approval';
    final isScheduled = status == 'scheduled';
    final isActive = status == 'active' ||
        status == 'approved' ||
        status == 'approved_pending_activation';

    return _section(
      title: 'Ações',
      child: Wrap(
        spacing: 10.0,
        runSpacing: 10.0,
        children: [
          if (isPending)
            ElevatedButton.icon(
              onPressed:
                  _isSaving ? null : () => _handleAction(approveAndSchedule),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Aprovar e agendar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B8E3E),
                foregroundColor: Colors.white,
              ),
            ),
          if (isPending)
            OutlinedButton.icon(
              onPressed: _isSaving
                  ? null
                  : () => _handleAction(
                        () => _rejectRequest(
                            requestRef: requestRef, data: requestData),
                      ),
              icon: const Icon(Icons.close),
              label: const Text('Rejeitar'),
            ),
          if (isScheduled)
            ElevatedButton.icon(
              onPressed:
                  _isSaving ? null : () => _handleAction(saveScheduledChanges),
              icon: const Icon(Icons.save_outlined),
              label: const Text('Salvar alterações'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFCC8A00),
                foregroundColor: Colors.white,
              ),
            ),
          if (isActive)
            ElevatedButton.icon(
              onPressed:
                  _isSaving ? null : () => _handleAction(saveScheduledChanges),
              icon: const Icon(Icons.edit_calendar_outlined),
              label: const Text('Salvar datas'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFCC8A00),
                foregroundColor: Colors.white,
              ),
            ),
          if (isScheduled)
            OutlinedButton.icon(
              onPressed: _isSaving
                  ? null
                  : () => _handleAction(
                        () => _cancelScheduledHighlight(
                          requestRef: requestRef,
                          data: requestData,
                        ),
                      ),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancelar'),
            ),
          if (isActive)
            OutlinedButton.icon(
              onPressed:
                  _isSaving ? null : () => _handleAction(replaceActiveImage),
              icon: const Icon(Icons.image_outlined),
              label: const Text('Trocar imagem'),
            ),
          if (isActive)
            ElevatedButton.icon(
              onPressed: _isSaving
                  ? null
                  : () => _handleAction(
                        () => _completeHighlight(
                          requestRef: requestRef,
                          data: requestData,
                        ),
                      ),
              icon: const Icon(Icons.stop_circle_outlined),
              label: const Text('Encerrar agora'),
              style: ElevatedButton.styleFrom(
                backgroundColor: FlutterFlowTheme.of(context).error,
                foregroundColor: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  Widget _actionButtons({
    required DocumentReference requestRef,
    required Map<String, dynamic> data,
  }) {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    final status =
        (data['status'] ?? 'pending').toString().toLowerCase().trim();

    final canApprove = !_isHighlight(type) &&
        {
          'pending',
          'awaiting_approval',
          'pause_pending',
          'cancel_pending',
          'edit_pending',
        }.contains(status);
    final canReject = {
      'pending',
      'awaiting_approval',
      'pause_pending',
      'cancel_pending',
      'edit_pending',
      'scheduled',
    }.contains(status);
    final canSchedule = _isHighlight(type) &&
        {
          'pending',
          'awaiting_approval',
          'approved',
          'approved_pending_activation',
          'active',
        }.contains(status);
    final canComplete = _isHighlight(type) &&
        {'scheduled', 'approved', 'approved_pending_activation', 'active'}
            .contains(status);

    if (!canApprove && !canReject && !canSchedule && !canComplete) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 10.0,
      runSpacing: 10.0,
      children: [
        if (canApprove)
          ElevatedButton.icon(
            onPressed: _isSaving
                ? null
                : () => _handleAction(
                      () => _approveRequest(requestRef: requestRef, data: data),
                    ),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Aprovar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B8E3E),
              foregroundColor: Colors.white,
            ),
          ),
        if (canReject)
          OutlinedButton.icon(
            onPressed: _isSaving
                ? null
                : () => _handleAction(
                      () => _rejectRequest(requestRef: requestRef, data: data),
                    ),
            icon: const Icon(Icons.close),
            label: const Text('Rejeitar'),
          ),
        if (canSchedule)
          ElevatedButton.icon(
            onPressed: _isSaving
                ? null
                : () {
                    final startDate = _highlightStartDateTime(data);
                    final endDate = _highlightEndDateTime(data);
                    if (startDate == null || endDate == null) {
                      _handleAction(() async {
                        final suggestion = await _getScheduleSuggestion(data);
                        final resolvedStart =
                            startDate ?? suggestion.suggestedStart;
                        final resolvedEnd = endDate ?? suggestion.suggestedEnd;
                        if (resolvedStart == null || resolvedEnd == null) {
                          throw Exception(
                              'Defina data e hora de início e fim para agendar.');
                        }
                        final overlapError = _validateScheduleOverlap(
                          startDateTime: resolvedStart,
                          endDateTime: resolvedEnd,
                          suggestion: suggestion,
                          slotLimit: _highlightSlotLimit(
                              data, _normalizedHighlightType(data)),
                        );
                        if (overlapError != null) {
                          throw Exception(overlapError);
                        }
                        await _scheduleHighlight(
                          requestRef: requestRef,
                          data: data,
                          startDateTime: resolvedStart,
                          endDateTime: resolvedEnd,
                        );
                      });
                      return;
                    }
                    _handleAction(
                      () async {
                        final suggestion = await _getScheduleSuggestion(data);
                        final overlapError = _validateScheduleOverlap(
                          startDateTime: startDate,
                          endDateTime: endDate,
                          suggestion: suggestion,
                          slotLimit: _highlightSlotLimit(
                              data, _normalizedHighlightType(data)),
                        );
                        if (overlapError != null) {
                          throw Exception(overlapError);
                        }
                        await _scheduleHighlight(
                          requestRef: requestRef,
                          data: data,
                          startDateTime: startDate,
                          endDateTime: endDate,
                        );
                      },
                    );
                  },
            icon: const Icon(Icons.calendar_month),
            label: const Text('Agendar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFCC8A00),
              foregroundColor: Colors.white,
            ),
          ),
        if (canComplete)
          ElevatedButton.icon(
            onPressed: _isSaving
                ? null
                : () => _handleAction(
                      () => _completeHighlight(
                          requestRef: requestRef, data: data),
                    ),
            icon: const Icon(Icons.task_alt),
            label: const Text('Concluir'),
          ),
      ],
    );
  }

  Widget _buildBlocked() {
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
        title: const Text('Detalhes da solicitação'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Text(
            'Acesso restrito. Esta área é exclusiva para administradores.',
            textAlign: TextAlign.center,
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdmin) {
      return _buildBlocked();
    }
    if (widget.requestRef == null) {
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
          title: const Text('Detalhes da solicitação'),
          centerTitle: true,
        ),
        body: Center(
          child: Text(
            'Solicitação inválida.',
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: widget.requestRef!
          .withConverter<Map<String, dynamic>>(
            fromFirestore: (snapshot, _) =>
                snapshot.data() ?? <String, dynamic>{},
            toFirestore: (value, _) => value,
          )
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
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
              title: const Text('Detalhes da solicitação'),
              centerTitle: true,
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.data!.exists) {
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
              title: const Text('Detalhes da solicitação'),
              centerTitle: true,
            ),
            body: Center(
              child: Text(
                'Solicitação não encontrada.',
                style: FlutterFlowTheme.of(context).bodyMedium,
              ),
            ),
          );
        }

        final data = snapshot.data!.data() ?? <String, dynamic>{};
        final type = (data['type'] ?? '').toString().toLowerCase().trim();
        final status = (data['status'] ?? 'pending').toString().toLowerCase();
        final createdAt = _toDate(data['createdAt']);
        final targetRef = _targetRef(data);

        if (type == 'highlight_banner') {
          final targetStream = targetRef == null
              ? const Stream<DocumentSnapshot<Map<String, dynamic>>>.empty()
              : targetRef
                  .withConverter<Map<String, dynamic>>(
                    fromFirestore: (doc, _) =>
                        doc.data() ?? <String, dynamic>{},
                    toFirestore: (value, _) => value,
                  )
                  .snapshots();

          return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: targetStream,
            builder: (context, targetSnapshot) {
              final targetData =
                  targetSnapshot.data?.data() ?? <String, dynamic>{};
              final targetMissing = targetRef != null &&
                  targetSnapshot.hasData &&
                  !(targetSnapshot.data?.exists ?? false);
              return Scaffold(
                backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
                appBar: AppBar(
                  backgroundColor:
                      FlutterFlowTheme.of(context).secondaryBackground,
                  leading: IconButton(
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: FlutterFlowTheme.of(context).primary,
                    ),
                    onPressed: () => context.safePop(),
                  ),
                  title: const Text('Detalhes do banner'),
                  centerTitle: true,
                ),
                body: SafeArea(
                  top: true,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      16.0,
                      14.0,
                      16.0,
                      120.0 + MediaQuery.of(context).padding.bottom,
                    ),
                    children: [
                      _bannerHeaderSection(
                        requestData: data,
                        targetDoc: targetData,
                      ),
                      _bannerSummarySection(
                        requestData: data,
                        targetDoc: targetData,
                      ),
                      _bannerCreativeSection(
                        requestData: data,
                        targetDoc: targetData,
                      ),
                      _bannerScheduleSection(data),
                      _bannerQueueSection(widget.requestRef!),
                      if (targetMissing)
                        _orphanRequestSection(
                          requestRef: widget.requestRef!,
                          requestData: data,
                        )
                      else
                        _bannerActionButtons(
                          requestRef: widget.requestRef!,
                          requestData: data,
                          targetDoc: targetData,
                        ),
                      if (targetMissing)
                        _section(
                          title: 'Status',
                          child: Text(
                            'Item vinculado removido. As ações normais foram desabilitadas para evitar o erro de documento não encontrado.',
                            style: FlutterFlowTheme.of(context).bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        }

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
            title: const Text('Detalhes da solicitação'),
            centerTitle: true,
          ),
          body: SafeArea(
            top: true,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                16.0,
                14.0,
                16.0,
                120.0 + MediaQuery.of(context).padding.bottom,
              ),
              children: [
                _section(
                  title: 'Resumo',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tipo: ${_typeLabel(type)}'),
                      const SizedBox(height: 6.0),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                          vertical: 4.0,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor(status).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999.0),
                          border: Border.all(color: _statusColor(status)),
                        ),
                        child: Text(
                          _statusLabel(status),
                          style: FlutterFlowTheme.of(context)
                              .bodySmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodySmallFamily,
                                color: _statusColor(status),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodySmallIsCustom,
                              ),
                        ),
                      ),
                      const SizedBox(height: 6.0),
                      Text('Data: ${_formatDate(createdAt)}'),
                      const SizedBox(height: 6.0),
                      Text(
                          'Referência: ${targetRef?.path ?? 'Sem referência'}'),
                    ],
                  ),
                ),
                _section(
                  title: 'Conteúdo da solicitação',
                  child: _contentSection(data),
                ),
                if (_isHighlight(type)) _bannerScheduleSection(data),
                if (targetRef != null)
                  StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: targetRef
                        .withConverter<Map<String, dynamic>>(
                          fromFirestore: (snapshot, _) =>
                              snapshot.data() ?? <String, dynamic>{},
                          toFirestore: (value, _) => value,
                        )
                        .snapshots(),
                    builder: (context, targetSnapshot) {
                      final targetMissing = targetSnapshot.hasData &&
                          !(targetSnapshot.data?.exists ?? false);
                      if (!targetMissing) return const SizedBox.shrink();
                      return _orphanRequestSection(
                        requestRef: widget.requestRef!,
                        requestData: data,
                      );
                    },
                  ),
                _section(
                  title: 'Ações administrativas',
                  child: _actionButtons(
                    requestRef: widget.requestRef!,
                    data: data,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ActionCancelled implements Exception {
  const _ActionCancelled();
}

class _ScheduleWindow {
  const _ScheduleWindow({
    required this.requestPath,
    required this.start,
    required this.end,
    required this.regions,
  });

  final String requestPath;
  final DateTime start;
  final DateTime end;
  final List<String> regions;
}

class _HighlightScheduleSuggestion {
  const _HighlightScheduleSuggestion({
    required this.windows,
    this.requestRegions = const <String>[],
    this.latestConfirmedEnd,
    this.suggestedStart,
    this.suggestedEnd,
    this.durationDays,
    this.placementType,
  });

  final List<_ScheduleWindow> windows;
  final List<String> requestRegions;
  final DateTime? latestConfirmedEnd;
  final DateTime? suggestedStart;
  final DateTime? suggestedEnd;
  final int? durationDays;
  final String? placementType;
}
