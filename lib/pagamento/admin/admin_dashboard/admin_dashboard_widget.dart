import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/firebase_storage/storage.dart';
import '/flutter_flow/app_card_styles.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/permissions_util.dart';
import '/flutter_flow/upload_data.dart';
import '/index.dart';
import '/utils/business_plan_utils.dart';
import '/utils/region_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class AdminDashboardWidget extends StatefulWidget {
  const AdminDashboardWidget({super.key});

  static String routeName = 'adminDashboard';
  static String routePath = '/adminDashboard';

  @override
  State<AdminDashboardWidget> createState() => _AdminDashboardWidgetState();
}

class _AdminDashboardWidgetState extends State<AdminDashboardWidget>
    with TickerProviderStateMixin {
  static const List<String> _requestTabs = <String>[
    'Todas',
    'Pendentes',
    'Agendadas',
    'Aprovadas',
    'Rejeitadas',
    'Concluídas',
  ];

  late TabController _mainTabController;
  late TabController _requestsTabController;
  String? _quickFilter;
  String _selectedRegionFilter = 'all';
  bool _isSavingQuickAction = false;
  bool _supportSectionExpanded = false;
  bool _quickSummaryExpanded = false;
  bool _activeBannersExpanded = false;
  bool _businessHighlightsExpanded = false;
  bool _eventHighlightsExpanded = false;

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: 2, vsync: this);
    _requestsTabController =
        TabController(length: _requestTabs.length, vsync: this);
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _requestsTabController.dispose();
    super.dispose();
  }

  bool get _isAdmin => currentUserIsAdmin;

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  String _normalizedType(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    if (type == 'highlight_request') {
      final hType =
          (data['highlightType'] ?? '').toString().toLowerCase().trim();
      return hType == 'banner' ? 'highlight_banner' : 'highlight_normal';
    }
    return type;
  }

  String _normalizedStatus(Map<String, dynamic> data) {
    return (data['status'] ?? 'pending').toString().toLowerCase().trim();
  }

  String _requestRegionSlug(Map<String, dynamic> data) {
    return normalizeRegionSlug((data['region'] ?? '').toString());
  }

  String _requestRegionLabel(Map<String, dynamic> data) {
    return regionLabelFromSlug(_requestRegionSlug(data));
  }

  Map<String, dynamic> _requestDetailsMap(Map<String, dynamic> data) {
    final raw = data['details'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    return <String, dynamic>{};
  }

  String _requestStringValue(
    Map<String, dynamic> data,
    String key,
  ) {
    final direct = (data[key] ?? '').toString().trim();
    if (direct.isNotEmpty) return direct;
    final details = _requestDetailsMap(data);
    return (details[key] ?? '').toString().trim();
  }

  bool _isBusinessRequest(Map<String, dynamic> data) {
    final type = _normalizedType(data);
    return type.contains('business') ||
        (data['businessRef'] as DocumentReference?) != null;
  }

  String _requestPlanLabel(Map<String, dynamic> data) {
    final planType =
        normalizeBusinessPlanType(_requestStringValue(data, 'planType'));
    return businessPlanTitle(
      planType,
      english: !FFLocalizations.of(context)
          .languageCode
          .toLowerCase()
          .startsWith('pt'),
    );
  }

  String _requestCoverageSummary(Map<String, dynamic> data) {
    final details = _requestDetailsMap(data);
    final cached = (details['coverageSummary'] ?? '').toString().trim();
    if (cached.isNotEmpty) return cached;
    return businessCoverageSummaryFromData(
      {
        'planType': _requestStringValue(data, 'planType'),
        'coverageType': _requestStringValue(data, 'coverageType'),
        'country': _requestStringValue(data, 'country'),
        'countries': data['countries'] ?? details['countries'],
        'region': _requestStringValue(data, 'region'),
        'regions': data['regions'] ?? details['regions'],
      },
      english: !FFLocalizations.of(context)
          .languageCode
          .toLowerCase()
          .startsWith('pt'),
    );
  }

  String _formatOverviewDateTime(DateTime? date) {
    if (date == null) return '-';
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt')
        ? DateFormat('dd/MM/yyyy HH:mm').format(date)
        : DateFormat('dd MMM yyyy, HH:mm', 'en_US').format(date);
  }

  DateTime? _nextAvailableSlotDate(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    DateTime? nextDate;
    for (final doc in docs) {
      final endDate = _highlightEndDateTime(doc.data());
      if (endDate == null) continue;
      if (nextDate == null || endDate.isBefore(nextDate)) {
        nextDate = endDate;
      }
    }
    return nextDate;
  }

  String _nextAvailableSlotLabel(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final nextDate = _nextAvailableSlotDate(docs);
    if (nextDate == null) {
      return _t(
        'Próxima vaga disponível: disponível agora',
        'Next available slot: available now',
      );
    }
    return _t(
      'Próxima vaga disponível: ${_formatOverviewDateTime(nextDate)}',
      'Next available slot: ${_formatOverviewDateTime(nextDate)}',
    );
  }

  String _nextAvailableSlotLabelFromDates(Iterable<DateTime?> dates) {
    DateTime? nextDate;
    for (final date in dates) {
      if (date == null) continue;
      if (nextDate == null || date.isBefore(nextDate)) {
        nextDate = date;
      }
    }
    if (nextDate == null) {
      return _t(
        'Próxima vaga disponível: disponível agora',
        'Next available slot: available now',
      );
    }
    return _t(
      'Próxima vaga disponível: ${_formatOverviewDateTime(nextDate)}',
      'Next available slot: ${_formatOverviewDateTime(nextDate)}',
    );
  }

  bool _matchesRegionFilter(Map<String, dynamic> data) {
    if (_selectedRegionFilter == 'all') return true;
    return _requestRegionSlug(data) == _selectedRegionFilter;
  }

  bool _matchesTargetRegionFilter(Map<String, dynamic> data) {
    if (_selectedRegionFilter == 'all') return true;
    final region = normalizeRegionSlug((data['region'] ?? '').toString());
    return region == _selectedRegionFilter;
  }

  bool _isPendingStatus(String status) {
    return {
      'pending',
      'awaiting_approval',
      'pause_pending',
      'cancel_pending',
      'edit_pending',
    }.contains(status);
  }

  bool _isScheduledStatus(String status) {
    return {
      'scheduled',
      'pause_scheduled',
      'cancel_scheduled',
    }.contains(status);
  }

  bool _isApprovedStatus(String status) {
    return {'approved', 'active', 'approved_pending_activation'}
        .contains(status);
  }

  bool _isCompletedStatus(String status) {
    return {'completed', 'cancelled', 'expired'}.contains(status);
  }

  bool _isPublicEventStatus(String? raw) {
    final status = (raw ?? '').trim().toLowerCase();
    return status == 'active' ||
        status == 'approved' ||
        status == 'approved_pending_activation';
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'business_create':
        return 'Novo business';
      case 'event_create':
        return 'Novo evento';
      case 'business_edit':
        return 'Edição de business';
      case 'event_edit':
        return 'Edição de evento';
      case 'highlight_banner':
        return 'Impulsionamento banner';
      case 'highlight_normal':
        return 'Impulsionamento normal';
      case 'pause_request':
        return 'Pausar anúncio';
      case 'cancel_request':
        return 'Cancelar anúncio';
      default:
        return type.isEmpty ? 'Solicitação' : type;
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
        return status.isEmpty ? 'Pendente' : status;
    }
  }

  Color _statusColor(BuildContext context, String status) {
    if (_isApprovedStatus(status)) {
      return const Color(0xFF1B8E3E);
    }
    if (status == 'rejected') {
      return FlutterFlowTheme.of(context).error;
    }
    if (_isCompletedStatus(status)) {
      return FlutterFlowTheme.of(context).secondaryText;
    }
    return const Color(0xFFCC8A00);
  }

  bool _supportNeedsReply(Map<String, dynamic> data) {
    final status = (data['status'] ?? 'open').toString().toLowerCase().trim();
    return status == 'open' || status == 'in_progress';
  }

  String _supportPreviewLabel(int count) {
    if (count <= 0) return 'Nenhuma mensagem pendente';
    if (count == 1) return '1 mensagem sem resposta';
    return '$count mensagens sem resposta';
  }

  bool _matchesRequestTab(String tab, String status) {
    switch (tab) {
      case 'Pendentes':
        return _isPendingStatus(status);
      case 'Agendadas':
        return _isScheduledStatus(status);
      case 'Aprovadas':
        return _isApprovedStatus(status);
      case 'Rejeitadas':
        return status == 'rejected';
      case 'Concluídas':
        return _isCompletedStatus(status);
      case 'Todas':
      default:
        return true;
    }
  }

  bool _matchesQuickFilter(Map<String, dynamic> data) {
    if (_quickFilter == null || _quickFilter == 'all') return true;
    final type = _normalizedType(data);

    switch (_quickFilter) {
      case 'business_create_pending':
        return type == 'business_create';
      case 'event_create_pending':
        return type == 'event_create';
      case 'business_edit_pending':
        return type == 'business_edit';
      case 'event_edit_pending':
        return type == 'event_edit';
      case 'highlight_banner_pending':
        return type == 'highlight_banner';
      case 'highlight_normal_pending':
        return type == 'highlight_normal';
      case 'pause_request_pending':
        return type == 'pause_request';
      case 'cancel_request_pending':
        return type == 'cancel_request';
      case 'edits_pending':
        return type == 'business_edit' || type == 'event_edit';
      default:
        return true;
    }
  }

  DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) {
      return value > 1000000000000
          ? DateTime.fromMillisecondsSinceEpoch(value)
          : DateTime.fromMillisecondsSinceEpoch(value * 1000);
    }
    return null;
  }

  String _dateText(dynamic createdAt) {
    final date = _toDate(createdAt);
    if (date == null) return '-';
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  String _dateTimeFriendly(dynamic value) {
    final date = _toDate(value);
    if (date == null) return '-';
    return DateFormat('dd MMM yy, HH:mm', 'en_US').format(date);
  }

  DateTime? _highlightStartDateTime(Map<String, dynamic> data) {
    return _toDate(data['startDateTime']) ?? _toDate(data['startDate']);
  }

  DateTime? _highlightEndDateTime(Map<String, dynamic> data) {
    return _toDate(data['effectiveEndDateTime']) ??
        _toDate(data['cancelledAt']) ??
        _toDate(data['completedAt']) ??
        _toDate(data['endDateTime']) ??
        _toDate(data['endDate']);
  }

  String _highlightStatusLine(Map<String, dynamic> data, String status) {
    final startDateTime = _highlightStartDateTime(data);
    final endDateTime = _highlightEndDateTime(data);
    if (_isHighlightLiveNow(data)) {
      return 'Ativo até ${_dateTimeFriendly(endDateTime)}';
    }
    if (status == 'scheduled') {
      return 'Agendado para ${_dateTimeFriendly(startDateTime)}';
    }
    if (status == 'active') {
      return 'Ativo até ${_dateTimeFriendly(endDateTime)}';
    }
    return '';
  }

  bool _isHighlightLiveNow(Map<String, dynamic> data) {
    final startDateTime = _highlightStartDateTime(data);
    final endDateTime = _highlightEndDateTime(data);
    if (startDateTime == null || endDateTime == null) return false;
    final now = DateTime.now();
    return !startDateTime.isAfter(now) && endDateTime.isAfter(now);
  }

  bool _isHighlightActiveForOverview(Map<String, dynamic> data) {
    final status = _normalizedStatus(data);
    return _isApprovedStatus(status) ||
        (_isScheduledStatus(status) && _isHighlightLiveNow(data));
  }

  bool _isHighlightQueuedForOverview(Map<String, dynamic> data) {
    final status = _normalizedStatus(data);
    if (_isPendingStatus(status)) return true;
    if (_isScheduledStatus(status)) {
      return !_isHighlightLiveNow(data);
    }
    return false;
  }

  bool _isFeaturedNormalRequest(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    if (type == 'highlight_normal') {
      return _targetRef(data) != null;
    }
    if (type == 'highlight_request') {
      final highlightType =
          (data['highlightType'] ?? data['homepageType'] ?? '')
              .toString()
              .toLowerCase()
              .trim();
      return highlightType == 'normal' && _targetRef(data) != null;
    }
    return false;
  }

  bool _isFeaturedRequestStatusVisible(String status) {
    return {
          'active',
          'approved',
          'approved_pending_activation',
        }.contains(status) ||
        ({
          'scheduled',
          'pause_scheduled',
          'cancel_scheduled',
        }.contains(status));
  }

  bool _isFeaturedRequestLive(Map<String, dynamic> data) {
    final status = _normalizedStatus(data);
    if (!_isFeaturedRequestStatusVisible(status)) return false;
    final start = _highlightStartDateTime(data);
    final end = _highlightEndDateTime(data);
    final now = DateTime.now();
    if (start != null && start.isAfter(now)) return false;
    if (end != null && !end.isAfter(now)) return false;
    return true;
  }

  String _actualHighlightStatus(Map<String, dynamic> data) {
    final rawStatus = ((data['homepageStatus'] as String?) ??
            (data['highlightStatus'] as String?) ??
            '')
        .toLowerCase()
        .trim();
    if (rawStatus == 'approved') return 'active';
    if (rawStatus.isEmpty && data['homepage'] == true) return 'active';
    return rawStatus;
  }

  bool _hasActualHighlightType(Map<String, dynamic> data, String type) {
    final homepageType =
        (data['homepageType'] ?? '').toString().toLowerCase().trim();
    final homepageRequested = data['homepageRequested'] == true;
    final homepage = data['homepage'] == true;
    final homepageStatus =
        ((data['homepageStatus'] as String?) ?? '').toLowerCase().trim();
    final highlightStatus =
        ((data['highlightStatus'] as String?) ?? '').toLowerCase().trim();
    final hasHighlightSignals = homepageRequested ||
        homepage ||
        homepageStatus.isNotEmpty ||
        highlightStatus.isNotEmpty;
    if (!hasHighlightSignals) return false;

    if (homepageType == type) return true;

    // Backward compatibility: older active/scheduled homepage highlights may not
    // have `homepageType` persisted. Treat them as normal highlights unless they
    // are explicitly banner placements.
    if (type == 'normal' && homepageType.isEmpty) {
      return true;
    }

    return false;
  }

  DateTime? _actualHighlightStartDate(Map<String, dynamic> data) {
    for (final key in const [
      'homepageStartDate',
      'startDate',
      'highlightStartDate',
      'featuredFrom',
    ]) {
      final parsed = _toDate(data[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  DateTime? _actualHighlightEndDate(Map<String, dynamic> data) {
    for (final key in const [
      'homepageEndDate',
      'endDate',
      'highlightEndDate',
      'featuredUntil',
      'activeUntil',
    ]) {
      final parsed = _toDate(data[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  bool _isActualHighlightLiveNow(Map<String, dynamic> data) {
    final start = _actualHighlightStartDate(data);
    final end = _actualHighlightEndDate(data);
    if (start == null || end == null) return false;
    final now = DateTime.now();
    return !start.isAfter(now) && end.isAfter(now);
  }

  bool _isActualHighlightExpired(Map<String, dynamic> data) {
    final end = _actualHighlightEndDate(data);
    if (end == null) return false;
    return !end.isAfter(DateTime.now());
  }

  bool _isHomepageBusinessVisible(Map<String, dynamic> data) {
    final homepageStatus =
        (data['homepageStatus'] ?? '').toString().toLowerCase().trim();
    final highlightStatus =
        (data['highlightStatus'] ?? '').toString().toLowerCase().trim();
    final isVisibleByStatus = {
          'active',
          'approved',
          'approved_pending_activation'
        }.contains(homepageStatus) ||
        {'active', 'approved', 'approved_pending_activation'}
            .contains(highlightStatus);
    final hasLegacyHomepageFlag = data['homepage'] == true;

    if (data['frontpage'] == true && homepageStatus != 'scheduled') return true;
    if (hasLegacyHomepageFlag &&
        homepageStatus.isEmpty &&
        highlightStatus.isEmpty) {
      return true;
    }

    return isVisibleByStatus;
  }

  bool _isHomepageEventVisible(Map<String, dynamic> data) {
    final homepageStatus =
        (data['homepageStatus'] ?? '').toString().toLowerCase().trim();
    final highlightStatus =
        (data['highlightStatus'] ?? '').toString().toLowerCase().trim();
    final isVisibleByStatus = {
          'active',
          'approved',
          'approved_pending_activation'
        }.contains(homepageStatus) ||
        {'active', 'approved', 'approved_pending_activation'}
            .contains(highlightStatus);
    final hasLegacyHomepageFlag = data['homepage'] == true;

    if (data['frontpage'] == true && homepageStatus != 'scheduled') return true;
    if (hasLegacyHomepageFlag &&
        homepageStatus.isEmpty &&
        highlightStatus.isEmpty) {
      return true;
    }

    return isVisibleByStatus;
  }

  bool _isActualHighlightActive(Map<String, dynamic> data, String type) {
    if (!_hasActualHighlightType(data, type)) return false;
    if (_isActualHighlightExpired(data)) return false;
    final start = _actualHighlightStartDate(data);
    final now = DateTime.now();
    if (start != null && start.isAfter(now)) return false;

    return _isHomepageBusinessVisible(data) || _isHomepageEventVisible(data);
  }

  bool _isActualHighlightScheduled(Map<String, dynamic> data, String type) {
    if (!_hasActualHighlightType(data, type)) return false;
    if (_isActualHighlightExpired(data)) return false;
    final status = _actualHighlightStatus(data);
    final start = _actualHighlightStartDate(data);
    final now = DateTime.now();
    return status == 'scheduled' &&
        start != null &&
        start.isAfter(now) &&
        !_isActualHighlightLiveNow(data);
  }

  String _actualTargetStatusLine(Map<String, dynamic> data) {
    final status = _actualHighlightStatus(data);
    final start = _actualHighlightStartDate(data);
    final end = _actualHighlightEndDate(data);
    if (status == 'scheduled') {
      return _t(
        'Agendado para ${_formatOverviewDateTime(start)}',
        'Scheduled for ${_formatOverviewDateTime(start)}',
      );
    }
    if (status == 'active') {
      return _t(
        'Ativo até ${_formatOverviewDateTime(end)}',
        'Active until ${_formatOverviewDateTime(end)}',
      );
    }
    return '';
  }

  Widget _buildActualHighlightCard({
    required Map<String, dynamic> data,
    required String targetKind,
  }) {
    final name = (data['nome'] ?? data['Nome'] ?? 'Sem nome').toString().trim();
    final imageUrl = (data['imagem'] ?? data['Imagem'] ?? '').toString().trim();
    final regionLabel = regionLabelFromSlug(
        normalizeRegionSlug((data['region'] ?? '').toString()));
    final startDate = _actualHighlightStartDate(data);
    final endDate = _actualHighlightEndDate(data);
    final days = startDate != null && endDate != null
        ? endDate.difference(startDate).inDays
        : int.tryParse((data['homepageDays'] ?? '').toString());
    final status = _actualHighlightStatus(data);

    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).primaryBackground,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: FlutterFlowTheme.of(context).alternate),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.0),
            child: Container(
              width: 64.0,
              height: 64.0,
              color: FlutterFlowTheme.of(context).secondaryBackground,
              child: imageUrl.isNotEmpty
                  ? CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover)
                  : Icon(
                      Icons.image_outlined,
                      color: FlutterFlowTheme.of(context).secondaryText,
                    ),
            ),
          ),
          const SizedBox(width: 10.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? 'Sem nome' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FlutterFlowTheme.of(context).titleSmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).titleSmallFamily,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).titleSmallIsCustom,
                      ),
                ),
                if (days != null)
                  Text('Duração: $days dias',
                      style: FlutterFlowTheme.of(context).bodySmall),
                Text('Tipo: $targetKind',
                    style: FlutterFlowTheme.of(context).bodySmall),
                Text('Região: $regionLabel',
                    style: FlutterFlowTheme.of(context).bodySmall),
                if (_isBusinessRequest(data))
                  Text(
                    'Plano: ${_requestPlanLabel(data)}',
                    style: FlutterFlowTheme.of(context).bodySmall,
                  ),
                if (_isBusinessRequest(data))
                  Text(
                    'Cobertura: ${_requestCoverageSummary(data)}',
                    style: FlutterFlowTheme.of(context).bodySmall,
                  ),
                Text('Início: ${_dateTimeFriendly(startDate)}',
                    style: FlutterFlowTheme.of(context).bodySmall),
                Text('Término: ${_dateTimeFriendly(endDate)}',
                    style: FlutterFlowTheme.of(context).bodySmall),
                if (_actualTargetStatusLine(data).isNotEmpty)
                  Text(_actualTargetStatusLine(data),
                      style: FlutterFlowTheme.of(context).bodySmall),
                Text('Status: ${_statusLabel(status)}',
                    style: FlutterFlowTheme.of(context).bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveHighlightRequestCard(
    QueryDocumentSnapshot<Map<String, dynamic>> requestDoc,
  ) {
    final data = requestDoc.data();
    final targetRef = _targetRef(data);
    if (targetRef == null) return const SizedBox.shrink();

    final status = _normalizedStatus(data);
    final startDate = _highlightStartDateTime(data);
    final endDate = _highlightEndDateTime(data);
    final targetKind = _highlightTargetKind(data);
    final regionLabel = _requestRegionLabel(data);
    final days = startDate != null && endDate != null
        ? endDate.difference(startDate).inDays
        : int.tryParse(
            (data['highlightDays'] ?? data['days'] ?? data['homepageDays'])
                .toString(),
          );

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: targetRef
          .withConverter<Map<String, dynamic>>(
            fromFirestore: (snapshot, _) =>
                snapshot.data() ?? <String, dynamic>{},
            toFirestore: (value, _) => value,
          )
          .snapshots(),
      builder: (context, snapshot) {
        final target = snapshot.data?.data() ?? <String, dynamic>{};
        final name =
            (target['nome'] ?? target['Nome'] ?? 'Sem nome').toString();
        final targetImageUrl =
            (target['imagem'] ?? target['Imagem'] ?? '').toString().trim();
        final imageUrl = _creativeImageFromRequest(data).isNotEmpty
            ? _creativeImageFromRequest(data)
            : targetImageUrl;

        return Container(
          margin: const EdgeInsets.only(bottom: 10.0),
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).primaryBackground,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: FlutterFlowTheme.of(context).alternate),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10.0),
                child: Container(
                  width: 64.0,
                  height: 64.0,
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  child: imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                        )
                      : Icon(
                          Icons.image_outlined,
                          color: FlutterFlowTheme.of(context).secondaryText,
                        ),
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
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
                    if (days != null)
                      Text(
                        'Duração: $days dias',
                        style: FlutterFlowTheme.of(context).bodySmall,
                      ),
                    Text(
                      'Tipo: $targetKind',
                      style: FlutterFlowTheme.of(context).bodySmall,
                    ),
                    Text(
                      'Região: $regionLabel',
                      style: FlutterFlowTheme.of(context).bodySmall,
                    ),
                    Text(
                      'Início: ${_dateTimeFriendly(startDate)}',
                      style: FlutterFlowTheme.of(context).bodySmall,
                    ),
                    Text(
                      'Término: ${_dateTimeFriendly(endDate)}',
                      style: FlutterFlowTheme.of(context).bodySmall,
                    ),
                    if (_highlightStatusLine(data, status).isNotEmpty)
                      Text(
                        _highlightStatusLine(data, status),
                        style: FlutterFlowTheme.of(context).bodySmall,
                      ),
                    Text(
                      'Status: ${_statusLabel(status)}',
                      style: FlutterFlowTheme.of(context).bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _highlightTargetKind(Map<String, dynamic> data) {
    final targetRef = _targetRef(data);
    if (targetRef == null) return 'Item';
    if (targetRef.path.startsWith('Eventos/')) return 'Evento';
    if (targetRef.path.startsWith('Profissionais/')) return 'Business';
    return 'Item';
  }

  String _buildSubtitle(Map<String, dynamic> data) {
    final subtitle = (data['subtitle'] ?? '').toString().trim();
    if (subtitle.isNotEmpty) return subtitle;
    final type = _normalizedType(data);
    switch (type) {
      case 'business_create':
      case 'event_create':
        return 'Aguardando análise da publicação.';
      case 'business_edit':
      case 'event_edit':
        return 'Alterações pendentes de revisão.';
      case 'highlight_banner':
      case 'highlight_normal':
        return 'Definir período e aprovar impulsionamento.';
      case 'pause_request':
        return 'Pedido de pausa aguardando decisão.';
      case 'cancel_request':
        return 'Pedido de cancelamento aguardando decisão.';
      default:
        return 'Solicitação administrativa.';
    }
  }

  DocumentReference? _targetRef(Map<String, dynamic> data) {
    final businessRef = data['businessRef'];
    if (businessRef is DocumentReference) return businessRef;
    final eventRef = data['eventRef'];
    if (eventRef is DocumentReference) return eventRef;
    return null;
  }

  bool _isHighlightRequestType(String type) {
    return type == 'highlight_banner' || type == 'highlight_normal';
  }

  String _highlightRequestContextKey(Map<String, dynamic> data) {
    final type = _normalizedType(data);
    final target = _targetRef(data)?.path ?? '';
    return '$type|$target';
  }

  DateTime? _requestSortDate(Map<String, dynamic> data) {
    return _toDate(data['updatedAt']) ?? _toDate(data['createdAt']);
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>>
      _dedupeOpenHighlightRequests(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final latestByContext =
        <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};

    for (final doc in docs) {
      final data = doc.data();
      final type = _normalizedType(data);
      final status = _normalizedStatus(data);
      if (!_isHighlightRequestType(type) ||
          !_isPendingStatus(status) &&
              !_isScheduledStatus(status) &&
              !_isApprovedStatus(status)) {
        continue;
      }

      final key = _highlightRequestContextKey(data);
      if (key.endsWith('|')) continue;

      final prev = latestByContext[key];
      if (prev == null) {
        latestByContext[key] = doc;
        continue;
      }

      final currentDate = _requestSortDate(data);
      final prevDate = _requestSortDate(prev.data());
      if (currentDate == null && prevDate != null) continue;
      if (currentDate != null &&
          (prevDate == null || currentDate.isAfter(prevDate))) {
        latestByContext[key] = doc;
      }
    }

    return docs.where((doc) {
      final data = doc.data();
      final type = _normalizedType(data);
      final status = _normalizedStatus(data);
      if (!_isHighlightRequestType(type) ||
          !_isPendingStatus(status) &&
              !_isScheduledStatus(status) &&
              !_isApprovedStatus(status)) {
        return true;
      }
      final key = _highlightRequestContextKey(data);
      if (key.endsWith('|')) return true;
      return latestByContext[key]?.reference.path == doc.reference.path;
    }).toList(growable: false);
  }

  String _creativeImageFromRequest(Map<String, dynamic> data) {
    final creative = (data['creativeImageUrl'] ?? '').toString().trim();
    if (creative.isNotEmpty) return creative;
    final uploaded = (data['uploadedPromoImage'] ?? '').toString().trim();
    if (uploaded.isNotEmpty) return uploaded;
    return '';
  }

  int _queueOrderFor(Map<String, dynamic> data) {
    final queue = data['queuePosition'];
    if (queue is int) return queue;
    if (queue is num) return queue.toInt();
    if (queue is String) {
      return int.tryParse(queue.trim()) ?? 9999999;
    }
    return 9999999;
  }

  int _compareByQueueOrDate(
    QueryDocumentSnapshot<Map<String, dynamic>> a,
    QueryDocumentSnapshot<Map<String, dynamic>> b,
  ) {
    final aq = _queueOrderFor(a.data());
    final bq = _queueOrderFor(b.data());
    if (aq != bq) return aq.compareTo(bq);
    final ad = _toDate(a.data()['createdAt']);
    final bd = _toDate(b.data()['createdAt']);
    if (ad == null && bd == null) return 0;
    if (ad == null) return 1;
    if (bd == null) return -1;
    return ad.compareTo(bd);
  }

  void _openRequestsWithFilter(String filter) {
    safeSetState(() {
      _quickFilter = filter;
    });
    _mainTabController.animateTo(1);
    if (filter.endsWith('_pending')) {
      _requestsTabController.animateTo(1);
    } else {
      _requestsTabController.animateTo(0);
    }
  }

  void _openRequestDetails(DocumentReference requestRef) {
    context.pushNamed(
      AdminSolicitacaoDetalhesWidget.routeName,
      queryParameters: {
        'requestRef': serializeParam(
          requestRef,
          ParamType.DocumentReference,
        ),
      }.withoutNulls,
    );
  }

  Future<void> _completeHighlightRequest(
    QueryDocumentSnapshot<Map<String, dynamic>> requestDoc,
  ) async {
    final data = requestDoc.data();
    final targetRef = _targetRef(data);
    final batch = FirebaseFirestore.instance.batch();

    batch.update(requestDoc.reference, {
      'status': 'completed',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (targetRef != null) {
      batch.update(targetRef, {
        'homepage': false,
        'homepageRequested': false,
        'homepageStatus': 'completed',
        'homepageCreativeImage': FieldValue.delete(),
        'highlightStatus': 'completed',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<void> _promptReplaceImage(
    QueryDocumentSnapshot<Map<String, dynamic>> requestDoc,
    Map<String, dynamic> data,
  ) async {
    final targetRef = _targetRef(data);
    if (targetRef == null) return;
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

    final media = selectedMedia.first;
    final newUrl = await uploadData(media.storagePath, media.bytes);
    if (newUrl == null || newUrl.trim().isEmpty) {
      throw Exception('Não foi possível enviar a nova imagem.');
    }

    final requestUpdate = <String, dynamic>{
      'creativeImageUrl': newUrl.trim(),
      'creativeMode': 'admin_uploaded_image',
      'updatedAt': FieldValue.serverTimestamp(),
    };
    await requestDoc.reference.update(requestUpdate);

    final status = _normalizedStatus(data);
    final targetUpdate = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (status == 'active') {
      targetUpdate['homepageCreativeImage'] = newUrl.trim();
    }
    if (status == 'active' || status == 'scheduled') {
      targetUpdate['homepageRequested'] = true;
      targetUpdate['homepageType'] = 'banner';
    }
    await targetRef.update(targetUpdate);
  }

  Future<void> _handleQuickAction(Future<void> Function() action) async {
    if (_isSavingQuickAction) return;
    safeSetState(() => _isSavingQuickAction = true);
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ação executada com sucesso.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro na ação: $e')),
      );
    } finally {
      if (mounted) {
        safeSetState(() => _isSavingQuickAction = false);
      }
    }
  }

  Widget _targetName(Map<String, dynamic> data) {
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
        final doc = snapshot.data?.data() ?? <String, dynamic>{};
        final name = (doc['nome'] ?? doc['Nome'] ?? '').toString().trim();
        if (name.isEmpty) {
          final parts = targetRef.path.split('/');
          final fallback = parts.isNotEmpty ? parts.last : targetRef.path;
          return Text(
            fallback,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FlutterFlowTheme.of(context).bodySmall,
          );
        }
        return Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: FlutterFlowTheme.of(context).bodySmall.override(
                fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.0,
                useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
              ),
        );
      },
    );
  }

  Widget _targetMiniCard(
      QueryDocumentSnapshot<Map<String, dynamic>> requestDoc) {
    final data = requestDoc.data();
    final targetRef = _targetRef(data);
    if (targetRef == null) return const SizedBox.shrink();

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: targetRef
          .withConverter<Map<String, dynamic>>(
            fromFirestore: (snapshot, _) =>
                snapshot.data() ?? <String, dynamic>{},
            toFirestore: (value, _) => value,
          )
          .snapshots(),
      builder: (context, snapshot) {
        final doc = snapshot.data?.data() ?? <String, dynamic>{};
        final name = (doc['nome'] ?? doc['Nome'] ?? 'Sem nome').toString();
        final imageUrl =
            (doc['imagem'] ?? doc['Imagem'] ?? '').toString().trim();
        final status = _normalizedStatus(data);
        final endDate = _highlightEndDateTime(data);
        final statusLine = _highlightStatusLine(data, status);
        final daysRaw =
            data['highlightDays'] ?? data['days'] ?? data['homepageDays'];
        final days =
            daysRaw is int ? daysRaw : int.tryParse(daysRaw?.toString() ?? '');
        final regionLabel = _requestRegionLabel(data);
        final targetKind = _highlightTargetKind(data);

        return InkWell(
          borderRadius: BorderRadius.circular(14.0),
          onTap: () => _openRequestDetails(requestDoc.reference),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10.0),
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: FlutterFlowTheme.of(context).secondaryBackground,
              borderRadius: BorderRadius.circular(14.0),
              border: Border.all(
                color: FlutterFlowTheme.of(context).alternate,
                width: 1.0,
              ),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.0),
                  child: Container(
                    width: 64.0,
                    height: 64.0,
                    color: FlutterFlowTheme.of(context).primaryBackground,
                    child: imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                          )
                        : Icon(
                            Icons.image_outlined,
                            color: FlutterFlowTheme.of(context).secondaryText,
                          ),
                  ),
                ),
                const SizedBox(width: 10.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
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
                      if (days != null)
                        Text(
                          'Duração: $days dias',
                          style: FlutterFlowTheme.of(context).bodySmall,
                        ),
                      Text(
                        'Tipo: $targetKind',
                        style: FlutterFlowTheme.of(context).bodySmall,
                      ),
                      Text(
                        'Região: $regionLabel',
                        style: FlutterFlowTheme.of(context).bodySmall,
                      ),
                      if (_isBusinessRequest(data))
                        Text(
                          'Plano: ${_requestPlanLabel(data)}',
                          style: FlutterFlowTheme.of(context).bodySmall,
                        ),
                      if (_isBusinessRequest(data))
                        Text(
                          'Cobertura: ${_requestCoverageSummary(data)}',
                          style: FlutterFlowTheme.of(context).bodySmall,
                        ),
                      if (statusLine.isNotEmpty)
                        Text(
                          statusLine,
                          style: FlutterFlowTheme.of(context).bodySmall,
                        )
                      else if (endDate != null)
                        Text(
                          'Até: ${DateFormat('dd/MM/yyyy HH:mm').format(endDate)}',
                          style: FlutterFlowTheme.of(context).bodySmall,
                        ),
                      Text(
                        'Status: ${_statusLabel(status)}',
                        style: FlutterFlowTheme.of(context).bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8.0),
                Icon(
                  Icons.chevron_right_rounded,
                  color: FlutterFlowTheme.of(context).secondaryText,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _section({
    required String title,
    required Widget child,
    String? actionText,
    VoidCallback? onActionTap,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 12.0),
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
            blurRadius: 8.0,
            color: Color(0x12000000),
            offset: Offset(0.0, 2.0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppCardStyles.cardTitleStyle(context).override(
                    fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                    fontWeight: FontWeight.w700,
                    fontSize: 22.0,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).titleLargeIsCustom,
                  ),
                ),
              ),
              if (actionText != null && onActionTap != null)
                TextButton(
                  onPressed: onActionTap,
                  style: TextButton.styleFrom(
                    foregroundColor: FlutterFlowTheme.of(context).primaryText,
                  ),
                  child: Text(
                    actionText,
                    style: AppCardStyles.cardActionStyle(context),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10.0),
          child,
        ],
      ),
    );
  }

  Widget _buildQuickCard({
    required String label,
    required int count,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.0),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: FlutterFlowTheme.of(context).primaryBackground,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: FlutterFlowTheme.of(context).alternate,
            width: 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: FlutterFlowTheme.of(context).primary, size: 20.0),
            const SizedBox(width: 8.0),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: FlutterFlowTheme.of(context).bodySmall,
              ),
            ),
            const SizedBox(width: 8.0),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context)
                    .primary
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999.0),
              ),
              child: Text(
                '$count',
                style: FlutterFlowTheme.of(context).bodySmall.override(
                      fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                      fontWeight: FontWeight.w700,
                      color: FlutterFlowTheme.of(context).primary,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodySmallIsCustom,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandableActiveSection({
    required String title,
    required String availabilityLabel,
    required bool expanded,
    required VoidCallback onToggle,
    required Widget expandedChild,
  }) {
    return _section(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            availabilityLabel,
            style: AppCardStyles.cardBodyStyle(context).override(
              fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.0,
              useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
            ),
          ),
          const SizedBox(height: 8.0),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onToggle,
              style: TextButton.styleFrom(
                foregroundColor: FlutterFlowTheme.of(context).primaryText,
              ),
              icon: Icon(
                expanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
              ),
              label: Text(
                expanded
                    ? _t('Mostrar menos', 'Show less')
                    : _t('Mostrar mais', 'Show more'),
                style: AppCardStyles.cardActionStyle(context),
              ),
            ),
          ),
          if (expanded) ...[
            const SizedBox(height: 8.0),
            expandedChild,
          ],
        ],
      ),
    );
  }

  Widget _buildHighlightTypeSection({
    required String title,
    required String availabilityLabel,
    required bool expanded,
    required VoidCallback onToggle,
    required Widget activeContent,
    required Widget queueContent,
  }) {
    return _section(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            availabilityLabel,
            style: AppCardStyles.cardBodyStyle(context).override(
              fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.0,
              useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
            ),
          ),
          const SizedBox(height: 8.0),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onToggle,
              style: TextButton.styleFrom(
                foregroundColor: FlutterFlowTheme.of(context).primaryText,
              ),
              icon: Icon(
                expanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
              ),
              label: Text(
                expanded
                    ? _t('Mostrar menos', 'Show less')
                    : _t('Mostrar mais', 'Show more'),
                style: AppCardStyles.cardActionStyle(context),
              ),
            ),
          ),
          if (expanded) ...[
            const SizedBox(height: 8.0),
            Text(
              _t('Ativos no momento', 'Active right now'),
              style: AppCardStyles.cardTitleStyle(context).override(
                fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.0,
                useGoogleFonts:
                    !FlutterFlowTheme.of(context).titleMediumIsCustom,
              ),
            ),
            const SizedBox(height: 8.0),
            activeContent,
            const SizedBox(height: 12.0),
            Text(
              _t('Próximos destaques na fila',
                  'Next featured placements in queue'),
              style: AppCardStyles.cardTitleStyle(context).override(
                fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.0,
                useGoogleFonts:
                    !FlutterFlowTheme.of(context).titleMediumIsCustom,
              ),
            ),
            const SizedBox(height: 8.0),
            queueContent,
          ],
        ],
      ),
    );
  }

  Widget _buildExpandableQuickSummary({
    required List<Widget> activeCards,
    required List<Widget> allCards,
  }) {
    final hasOpenRequests = activeCards.isNotEmpty;
    final visibleCards = _quickSummaryExpanded
        ? allCards
        : (hasOpenRequests ? activeCards : allCards.take(1).toList());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                hasOpenRequests
                    ? '${activeCards.length} linha(s) com solicitações abertas'
                    : 'Nenhuma solicitação aberta no momento.',
                style: AppCardStyles.cardBodyStyle(context).override(
                  fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                safeSetState(() {
                  _quickSummaryExpanded = !_quickSummaryExpanded;
                });
              },
              style: TextButton.styleFrom(
                foregroundColor: FlutterFlowTheme.of(context).primaryText,
              ),
              icon: Icon(
                _quickSummaryExpanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
              ),
              label: Text(
                _quickSummaryExpanded ? 'Mostrar menos' : 'Mostrar tudo',
                style: AppCardStyles.cardActionStyle(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8.0),
        ...visibleCards.expand((card) => [
              card,
              const SizedBox(height: 8.0),
            ]),
      ],
    );
  }

  Widget _buildCompactSupportRow(
    QueryDocumentSnapshot<Map<String, dynamic>> doc, {
    required int index,
  }) {
    final data = doc.data();
    final subject = (data['subject'] ?? '').toString().trim();
    final userName = (data['userName'] ?? '').toString().trim();
    final createdAt = _toDate(data['createdAt']);
    final readByAdmin = data['readByAdmin'] == true;

    return InkWell(
      onTap: () {
        context.pushNamed(
          SupportRequestDetalhesWidget.routeName,
          queryParameters: {
            'supportRequestRef': serializeParam(
              doc.reference,
              ParamType.DocumentReference,
            ),
          }.withoutNulls,
        );
      },
      borderRadius: BorderRadius.circular(14.0),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10.0),
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: FlutterFlowTheme.of(context).primaryBackground,
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(
            color: FlutterFlowTheme.of(context).alternate,
            width: 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30.0,
              height: 30.0,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFCC8A00).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999.0),
              ),
              child: Text(
                '$index',
                style: FlutterFlowTheme.of(context).bodySmall.override(
                      fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                      color: const Color(0xFFCC8A00),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodySmallIsCustom,
                    ),
              ),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject.isEmpty ? 'Sem assunto' : subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).bodyMediumFamily,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                        ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    userName.isEmpty ? 'Usuário sem nome' : userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FlutterFlowTheme.of(context).bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8.0),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!readByAdmin)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 4.0,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCC8A00).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999.0),
                    ),
                    child: Text(
                      'Nova',
                      style: FlutterFlowTheme.of(context).bodySmall.override(
                            fontFamily:
                                FlutterFlowTheme.of(context).bodySmallFamily,
                            color: const Color(0xFFCC8A00),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.0,
                            useGoogleFonts:
                                !FlutterFlowTheme.of(context).bodySmallIsCustom,
                          ),
                    ),
                  ),
                const SizedBox(height: 4.0),
                Text(
                  createdAt == null
                      ? '-'
                      : DateFormat('dd/MM HH:mm').format(createdAt),
                  style: FlutterFlowTheme.of(context).bodySmall,
                ),
              ],
            ),
            const SizedBox(width: 6.0),
            Icon(
              Icons.chevron_right_rounded,
              color: FlutterFlowTheme.of(context).secondaryText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportOverviewSection() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('support_requests')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;
        final unansweredDocs = docs
            .where((doc) => _supportNeedsReply(doc.data()))
            .toList(growable: false);
        final unreadCount = unansweredDocs
            .where((doc) => doc.data()['readByAdmin'] != true)
            .length;
        final previewLimit =
            _supportSectionExpanded ? unansweredDocs.length : 3;
        final visibleDocs =
            unansweredDocs.take(previewLimit).toList(growable: false);

        if (docs.isEmpty) {
          return Text(
            'Nenhuma mensagem de suporte no momento.',
            style: FlutterFlowTheme.of(context).bodyMedium,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _supportPreviewLabel(unansweredDocs.length),
              style: FlutterFlowTheme.of(context).bodyMedium.override(
                    fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                  ),
            ),
            const SizedBox(height: 8.0),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 8.0,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFCC8A00).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999.0),
                  ),
                  child: Text(
                    '$unreadCount novas',
                    style: FlutterFlowTheme.of(context).bodySmall.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).bodySmallFamily,
                          color: const Color(0xFFCC8A00),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).bodySmallIsCustom,
                        ),
                  ),
                ),
                const Spacer(),
                if (unansweredDocs.length > 3)
                  TextButton.icon(
                    onPressed: () {
                      safeSetState(() {
                        _supportSectionExpanded = !_supportSectionExpanded;
                      });
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: FlutterFlowTheme.of(context).primaryText,
                    ),
                    icon: Icon(
                      _supportSectionExpanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                    ),
                    label: Text(
                      _supportSectionExpanded
                          ? 'Mostrar menos'
                          : 'Mostrar mais',
                      style: AppCardStyles.cardActionStyle(context),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12.0),
            if (unansweredDocs.isEmpty)
              Text(
                'Nenhuma mensagem aguardando resposta no momento.',
                style: FlutterFlowTheme.of(context).bodyMedium,
              )
            else
              ...visibleDocs
                  .asMap()
                  .entries
                  .map(
                    (entry) => _buildCompactSupportRow(
                      entry.value,
                      index: entry.key + 1,
                    ),
                  )
                  .toList(growable: false),
          ],
        );
      },
    );
  }

  Widget _buildOverview(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    List<ProfissionaisRecord> businesses,
    List<EventosRecord> events,
  ) {
    final effectiveDocs = _dedupeOpenHighlightRequests(docs);

    final pendingBusinessCreate = effectiveDocs.where((doc) {
      final data = doc.data();
      return _normalizedType(data) == 'business_create' &&
          _isPendingStatus(_normalizedStatus(data));
    }).toList();
    final pendingEventCreate = effectiveDocs.where((doc) {
      final data = doc.data();
      return _normalizedType(data) == 'event_create' &&
          _isPendingStatus(_normalizedStatus(data));
    }).toList();
    final pendingBusinessEdit = effectiveDocs.where((doc) {
      final data = doc.data();
      return _normalizedType(data) == 'business_edit' &&
          _isPendingStatus(_normalizedStatus(data));
    }).toList();
    final pendingEventEdit = effectiveDocs.where((doc) {
      final data = doc.data();
      return _normalizedType(data) == 'event_edit' &&
          _isPendingStatus(_normalizedStatus(data));
    }).toList();
    final pendingBanner = effectiveDocs.where((doc) {
      final data = doc.data();
      return _normalizedType(data) == 'highlight_banner' &&
          _isPendingStatus(_normalizedStatus(data));
    }).toList()
      ..sort(_compareByQueueOrDate);
    final pendingHighlight = effectiveDocs.where((doc) {
      final data = doc.data();
      return _normalizedType(data) == 'highlight_normal' &&
          _isPendingStatus(_normalizedStatus(data));
    }).toList()
      ..sort(_compareByQueueOrDate);
    final pendingPause = effectiveDocs.where((doc) {
      final data = doc.data();
      return _normalizedType(data) == 'pause_request' &&
          _isPendingStatus(_normalizedStatus(data));
    }).toList()
      ..sort(_compareByQueueOrDate);
    final pendingCancel = effectiveDocs.where((doc) {
      final data = doc.data();
      return _normalizedType(data) == 'cancel_request' &&
          _isPendingStatus(_normalizedStatus(data));
    }).toList()
      ..sort(_compareByQueueOrDate);

    final quickSummaryCards = <Widget>[
      _buildQuickCard(
        label: 'Novos business pendentes',
        count: pendingBusinessCreate.length,
        icon: Icons.storefront_outlined,
        onTap: () => _openRequestsWithFilter('business_create_pending'),
      ),
      _buildQuickCard(
        label: 'Novos eventos pendentes',
        count: pendingEventCreate.length,
        icon: Icons.event_note_outlined,
        onTap: () => _openRequestsWithFilter('event_create_pending'),
      ),
      _buildQuickCard(
        label: 'Alterações de business pendentes',
        count: pendingBusinessEdit.length,
        icon: Icons.edit_note_outlined,
        onTap: () => _openRequestsWithFilter('business_edit_pending'),
      ),
      _buildQuickCard(
        label: 'Alterações de evento pendentes',
        count: pendingEventEdit.length,
        icon: Icons.edit_calendar_outlined,
        onTap: () => _openRequestsWithFilter('event_edit_pending'),
      ),
      _buildQuickCard(
        label: 'Banners pendentes',
        count: pendingBanner.length,
        icon: Icons.view_carousel_outlined,
        onTap: () => _openRequestsWithFilter('highlight_banner_pending'),
      ),
      _buildQuickCard(
        label: 'Destaques pendentes',
        count: pendingHighlight.length,
        icon: Icons.auto_awesome_outlined,
        onTap: () => _openRequestsWithFilter('highlight_normal_pending'),
      ),
      _buildQuickCard(
        label: 'Suspensões pendentes',
        count: pendingPause.length,
        icon: Icons.pause_circle_outline_rounded,
        onTap: () => _openRequestsWithFilter('pause_request_pending'),
      ),
      _buildQuickCard(
        label: 'Cancelamentos pendentes',
        count: pendingCancel.length,
        icon: Icons.cancel_outlined,
        onTap: () => _openRequestsWithFilter('cancel_request_pending'),
      ),
    ];
    final activeQuickSummaryCards = <Widget>[
      if (pendingBusinessCreate.isNotEmpty) quickSummaryCards[0],
      if (pendingEventCreate.isNotEmpty) quickSummaryCards[1],
      if (pendingBusinessEdit.isNotEmpty) quickSummaryCards[2],
      if (pendingEventEdit.isNotEmpty) quickSummaryCards[3],
      if (pendingBanner.isNotEmpty) quickSummaryCards[4],
      if (pendingHighlight.isNotEmpty) quickSummaryCards[5],
      if (pendingPause.isNotEmpty) quickSummaryCards[6],
      if (pendingCancel.isNotEmpty) quickSummaryCards[7],
    ];

    final activeBanner = effectiveDocs.where((doc) {
      final data = doc.data();
      return _normalizedType(data) == 'highlight_banner' &&
          _isHighlightActiveForOverview(data);
    }).toList()
      ..sort((a, b) {
        final ad = _highlightEndDateTime(a.data());
        final bd = _highlightEndDateTime(b.data());
        if (ad == null && bd == null) return 0;
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });
    final queuedBanner = effectiveDocs.where((doc) {
      final data = doc.data();
      return _normalizedType(data) == 'highlight_banner' &&
          _isHighlightQueuedForOverview(data);
    }).toList()
      ..sort(_compareByQueueOrDate);

    final queuedHighlights = effectiveDocs.where((doc) {
      final data = doc.data();
      return _normalizedType(data) == 'highlight_normal' &&
          _isHighlightQueuedForOverview(data);
    }).toList()
      ..sort(_compareByQueueOrDate);
    final activeBusinessRequestHighlights = effectiveDocs.where((doc) {
      final data = doc.data();
      return _isFeaturedNormalRequest(data) &&
          _highlightTargetKind(data) == 'Business' &&
          _matchesRegionFilter(data) &&
          _isFeaturedRequestLive(data);
    }).toList()
      ..sort((a, b) {
        final queueCompare =
            _queueOrderFor(a.data()).compareTo(_queueOrderFor(b.data()));
        if (queueCompare != 0) return queueCompare;
        final ad = _highlightStartDateTime(a.data());
        final bd = _highlightStartDateTime(b.data());
        if (ad == null && bd == null) return 0;
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });
    final activeEventRequestHighlights = effectiveDocs.where((doc) {
      final data = doc.data();
      return _isFeaturedNormalRequest(data) &&
          _highlightTargetKind(data) == 'Evento' &&
          _matchesRegionFilter(data) &&
          _isFeaturedRequestLive(data);
    }).toList()
      ..sort((a, b) {
        final queueCompare =
            _queueOrderFor(a.data()).compareTo(_queueOrderFor(b.data()));
        if (queueCompare != 0) return queueCompare;
        final ad = _highlightStartDateTime(a.data());
        final bd = _highlightStartDateTime(b.data());
        if (ad == null && bd == null) return 0;
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });
    final actualBusinessHighlights = businesses
        .where((item) =>
            _matchesTargetRegionFilter(item.snapshotData) &&
            isPublicBusinessStatus(item.snapshotData['status'] as String?) &&
            _isHomepageBusinessVisible(item.snapshotData) &&
            _isActualHighlightActive(item.snapshotData, 'normal'))
        .toList(growable: false)
      ..sort((a, b) {
        final ad = _actualHighlightEndDate(a.snapshotData);
        final bd = _actualHighlightEndDate(b.snapshotData);
        if (ad == null && bd == null) return 0;
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });
    final actualEventHighlights = events
        .where((item) =>
            _matchesTargetRegionFilter(item.snapshotData) &&
            _isPublicEventStatus(item.snapshotData['status'] as String?) &&
            _isHomepageEventVisible(item.snapshotData) &&
            _isActualHighlightActive(item.snapshotData, 'normal'))
        .toList(growable: false)
      ..sort((a, b) {
        final ad = _actualHighlightEndDate(a.snapshotData);
        final bd = _actualHighlightEndDate(b.snapshotData);
        if (ad == null && bd == null) return 0;
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });
    final scheduledBusinessHighlights = businesses
        .where((item) =>
            _matchesTargetRegionFilter(item.snapshotData) &&
            isPublicBusinessStatus(item.snapshotData['status'] as String?) &&
            _isHomepageBusinessVisible(item.snapshotData) &&
            _isActualHighlightScheduled(item.snapshotData, 'normal'))
        .toList(growable: false)
      ..sort((a, b) {
        final ad = _actualHighlightStartDate(a.snapshotData);
        final bd = _actualHighlightStartDate(b.snapshotData);
        if (ad == null && bd == null) return 0;
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });
    final scheduledEventHighlights = events
        .where((item) =>
            _matchesTargetRegionFilter(item.snapshotData) &&
            _isPublicEventStatus(item.snapshotData['status'] as String?) &&
            _isHomepageEventVisible(item.snapshotData) &&
            _isActualHighlightScheduled(item.snapshotData, 'normal'))
        .toList(growable: false)
      ..sort((a, b) {
        final ad = _actualHighlightStartDate(a.snapshotData);
        final bd = _actualHighlightStartDate(b.snapshotData);
        if (ad == null && bd == null) return 0;
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });
    final requestQueuedBusinessHighlights = queuedHighlights
        .where((doc) => _highlightTargetKind(doc.data()) == 'business')
        .toList(growable: false);
    final requestQueuedEventHighlights = queuedHighlights
        .where((doc) => _highlightTargetKind(doc.data()) == 'event')
        .toList(growable: false);

    final pendingEdits = [
      ...pendingBusinessEdit,
      ...pendingEventEdit,
    ]..sort((a, b) {
        final ad = _toDate(a.data()['createdAt']);
        final bd = _toDate(b.data()['createdAt']);
        if (ad == null && bd == null) return 0;
        if (ad == null) return 1;
        if (bd == null) return -1;
        return bd.compareTo(ad);
      });

    final nextBannerDoc = queuedBanner.isNotEmpty ? queuedBanner.first : null;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        0.0,
        12.0,
        0.0,
        120.0 + MediaQuery.of(context).padding.bottom,
      ),
      children: [
        _section(
          title: 'Resumo rápido',
          child: _buildExpandableQuickSummary(
            activeCards: activeQuickSummaryCards,
            allCards: quickSummaryCards,
          ),
        ),
        _section(
          title: 'Mensagens de suporte',
          child: _buildSupportOverviewSection(),
        ),
        _buildExpandableActiveSection(
          title: _t('Banners ativos no momento', 'Active banners right now'),
          availabilityLabel: _nextAvailableSlotLabel(activeBanner),
          expanded: _activeBannersExpanded,
          onToggle: () {
            safeSetState(() {
              _activeBannersExpanded = !_activeBannersExpanded;
            });
          },
          expandedChild: activeBanner.isEmpty
              ? Text(
                  _t(
                    'Nenhum banner ativo no momento.',
                    'No active banners right now.',
                  ),
                  style: FlutterFlowTheme.of(context).bodyMedium,
                )
              : Column(
                  children: activeBanner
                      .take(4)
                      .map(_buildActiveBannerCard)
                      .toList(growable: false),
                ),
        ),
        _section(
          title: 'Próximos banners na fila',
          child: nextBannerDoc == null
              ? Text(
                  'Nenhum banner na fila.',
                  style: FlutterFlowTheme.of(context).bodyMedium,
                )
              : Column(
                  children: queuedBanner
                      .take(6)
                      .map(_targetMiniCard)
                      .toList(growable: false),
                ),
        ),
        _buildHighlightTypeSection(
          title: _t('Destaques Business', 'Business featured placements'),
          availabilityLabel: activeBusinessRequestHighlights.isNotEmpty
              ? _nextAvailableSlotLabel(activeBusinessRequestHighlights)
              : _nextAvailableSlotLabelFromDates(
                  actualBusinessHighlights.map(
                    (item) => _actualHighlightEndDate(item.snapshotData),
                  ),
                ),
          expanded: _businessHighlightsExpanded,
          onToggle: () {
            safeSetState(() {
              _businessHighlightsExpanded = !_businessHighlightsExpanded;
            });
          },
          activeContent: activeBusinessRequestHighlights.isNotEmpty
              ? Column(
                  children: activeBusinessRequestHighlights
                      .map(_buildLiveHighlightRequestCard)
                      .toList(growable: false),
                )
              : actualBusinessHighlights.isEmpty
                  ? Text(
                      _t(
                        'Nenhum destaque de business ativo no momento.',
                        'No active business featured placements right now.',
                      ),
                      style: FlutterFlowTheme.of(context).bodyMedium,
                    )
                  : Column(
                      children: actualBusinessHighlights
                          .map(
                            (item) => _buildActualHighlightCard(
                              data: item.snapshotData,
                              targetKind: 'Business',
                            ),
                          )
                          .toList(growable: false),
                    ),
          queueContent: (scheduledBusinessHighlights.isEmpty &&
                  requestQueuedBusinessHighlights.isEmpty)
              ? Text(
                  _t(
                    'Nenhum destaque de business na fila.',
                    'No business featured placements in queue.',
                  ),
                  style: FlutterFlowTheme.of(context).bodyMedium,
                )
              : Column(
                  children: [
                    if (requestQueuedBusinessHighlights.isEmpty)
                      ...scheduledBusinessHighlights.map(
                        (item) => _buildActualHighlightCard(
                          data: item.snapshotData,
                          targetKind: 'Business',
                        ),
                      ),
                    ...requestQueuedBusinessHighlights.map(_targetMiniCard),
                  ],
                ),
        ),
        _buildHighlightTypeSection(
          title: _t('Destaques Evento', 'Event featured placements'),
          availabilityLabel: activeEventRequestHighlights.isNotEmpty
              ? _nextAvailableSlotLabel(activeEventRequestHighlights)
              : _nextAvailableSlotLabelFromDates(
                  actualEventHighlights.map(
                    (item) => _actualHighlightEndDate(item.snapshotData),
                  ),
                ),
          expanded: _eventHighlightsExpanded,
          onToggle: () {
            safeSetState(() {
              _eventHighlightsExpanded = !_eventHighlightsExpanded;
            });
          },
          activeContent: activeEventRequestHighlights.isNotEmpty
              ? Column(
                  children: activeEventRequestHighlights
                      .map(_buildLiveHighlightRequestCard)
                      .toList(growable: false),
                )
              : actualEventHighlights.isEmpty
                  ? Text(
                      _t(
                        'Nenhum destaque de evento ativo no momento.',
                        'No active event featured placements right now.',
                      ),
                      style: FlutterFlowTheme.of(context).bodyMedium,
                    )
                  : Column(
                      children: actualEventHighlights
                          .map(
                            (item) => _buildActualHighlightCard(
                              data: item.snapshotData,
                              targetKind: 'Evento',
                            ),
                          )
                          .toList(growable: false),
                    ),
          queueContent: (scheduledEventHighlights.isEmpty &&
                  requestQueuedEventHighlights.isEmpty)
              ? Text(
                  _t(
                    'Nenhum destaque de evento na fila.',
                    'No event featured placements in queue.',
                  ),
                  style: FlutterFlowTheme.of(context).bodyMedium,
                )
              : Column(
                  children: [
                    if (requestQueuedEventHighlights.isEmpty)
                      ...scheduledEventHighlights.map(
                        (item) => _buildActualHighlightCard(
                          data: item.snapshotData,
                          targetKind: 'Evento',
                        ),
                      ),
                    ...requestQueuedEventHighlights.map(_targetMiniCard),
                  ],
                ),
        ),
        _section(
          title: 'Alterações pendentes',
          actionText: 'Ver alterações',
          onActionTap: () => _openRequestsWithFilter('edits_pending'),
          child: pendingEdits.isEmpty
              ? Text(
                  'Sem alterações pendentes.',
                  style: FlutterFlowTheme.of(context).bodyMedium,
                )
              : Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${pendingEdits.length} solicitações aguardando revisão',
                        style: FlutterFlowTheme.of(context).bodyMedium,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    ...pendingEdits
                        .take(4)
                        .map((doc) => _buildSimpleRequestRow(doc))
                        .toList(growable: false),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildSimpleRequestRow(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final type = _normalizedType(data);
    final status = _normalizedStatus(data);
    return InkWell(
      onTap: () {
        context.pushNamed(
          AdminSolicitacaoDetalhesWidget.routeName,
          queryParameters: {
            'requestRef': serializeParam(
              doc.reference,
              ParamType.DocumentReference,
            ),
          }.withoutNulls,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 6.0),
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: FlutterFlowTheme.of(context).primaryBackground,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(color: FlutterFlowTheme.of(context).alternate),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _typeLabel(type),
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).bodyMediumFamily,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                        ),
                  ),
                  Text(
                    'Região: ${_requestRegionLabel(data)}',
                    style: FlutterFlowTheme.of(context).bodySmall,
                  ),
                  _targetName(data),
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
              decoration: BoxDecoration(
                color: _statusColor(context, status).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999.0),
                border: Border.all(color: _statusColor(context, status)),
              ),
              child: Text(
                _statusLabel(status),
                style: FlutterFlowTheme.of(context).bodySmall.override(
                      fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                      color: _statusColor(context, status),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodySmallIsCustom,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveBannerCard(
      QueryDocumentSnapshot<Map<String, dynamic>> requestDoc) {
    final data = requestDoc.data();
    final targetRef = _targetRef(data);
    final status = _normalizedStatus(data);
    final startDate = _highlightStartDateTime(data);
    final endDate = _highlightEndDateTime(data);

    String expiryText() {
      if (endDate == null) return 'Expira em: -';
      final now = DateTime.now();
      final diff = endDate.difference(now).inDays;
      if (diff >= 0) {
        return 'Expira em: $diff dia(s)';
      }
      return 'Encerrado há ${diff.abs()} dia(s)';
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: targetRef == null
          ? const Stream.empty()
          : targetRef
              .withConverter<Map<String, dynamic>>(
                fromFirestore: (snapshot, _) =>
                    snapshot.data() ?? <String, dynamic>{},
                toFirestore: (value, _) => value,
              )
              .snapshots(),
      builder: (context, snapshot) {
        final target = snapshot.data?.data() ?? <String, dynamic>{};
        final name = (target['nome'] ?? target['Nome'] ?? '-').toString();
        final targetImageUrl =
            (target['imagem'] ?? target['Imagem'] ?? '').toString().trim();
        final imageUrl = _creativeImageFromRequest(data).isNotEmpty
            ? _creativeImageFromRequest(data)
            : targetImageUrl;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).primaryBackground,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: FlutterFlowTheme.of(context).alternate),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10.0),
                child: Container(
                  width: double.infinity,
                  height: 160.0,
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  child: imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl, fit: BoxFit.cover)
                      : Icon(
                          Icons.image_outlined,
                          color: FlutterFlowTheme.of(context).secondaryText,
                        ),
                ),
              ),
              const SizedBox(height: 10.0),
              Text(
                name,
                style: FlutterFlowTheme.of(context).titleMedium.override(
                      fontFamily:
                          FlutterFlowTheme.of(context).titleMediumFamily,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).titleMediumIsCustom,
                    ),
              ),
              const SizedBox(height: 6.0),
              Text('Status: ${_statusLabel(status)}'),
              Text('Região: ${_requestRegionLabel(data)}'),
              Text('Início: ${_dateTimeFriendly(startDate)}'),
              Text('Término: ${_dateTimeFriendly(endDate)}'),
              if (_highlightStatusLine(data, status).isNotEmpty)
                Text(_highlightStatusLine(data, status)),
              Text(expiryText()),
              const SizedBox(height: 10.0),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: [
                  OutlinedButton(
                    onPressed: () => _openRequestDetails(requestDoc.reference),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: FlutterFlowTheme.of(context).primaryText,
                    ),
                    child: const Text('Ver solicitação'),
                  ),
                  OutlinedButton(
                    onPressed: () => _openRequestDetails(requestDoc.reference),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: FlutterFlowTheme.of(context).primaryText,
                    ),
                    child: const Text('Ajustar datas'),
                  ),
                  OutlinedButton(
                    onPressed: _isSavingQuickAction
                        ? null
                        : () => _handleQuickAction(
                              () => _promptReplaceImage(requestDoc, data),
                            ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: FlutterFlowTheme.of(context).primaryText,
                    ),
                    child: const Text('Trocar imagem'),
                  ),
                  ElevatedButton(
                    onPressed: _isSavingQuickAction
                        ? null
                        : () => _handleQuickAction(
                              () => _completeHighlightRequest(requestDoc),
                            ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: FlutterFlowTheme.of(context).error,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Encerrar'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRequestList(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final effectiveDocs = _dedupeOpenHighlightRequests(docs);

    return Column(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12.0, 10.0, 12.0, 6.0),
          scrollDirection: Axis.horizontal,
          child: Wrap(
            spacing: 8.0,
            children: [
              ChoiceChip(
                label: const Text('Todos os tipos'),
                selected: _quickFilter == null || _quickFilter == 'all',
                onSelected: (_) {
                  safeSetState(() => _quickFilter = null);
                },
              ),
              ChoiceChip(
                label: const Text('Business novos'),
                selected: _quickFilter == 'business_create_pending',
                onSelected: (_) => safeSetState(
                    () => _quickFilter = 'business_create_pending'),
              ),
              ChoiceChip(
                label: const Text('Eventos novos'),
                selected: _quickFilter == 'event_create_pending',
                onSelected: (_) =>
                    safeSetState(() => _quickFilter = 'event_create_pending'),
              ),
              ChoiceChip(
                label: const Text('Alterações'),
                selected: _quickFilter == 'edits_pending',
                onSelected: (_) =>
                    safeSetState(() => _quickFilter = 'edits_pending'),
              ),
              ChoiceChip(
                label: const Text('Banners pendentes'),
                selected: _quickFilter == 'highlight_banner_pending',
                onSelected: (_) => safeSetState(
                    () => _quickFilter = 'highlight_banner_pending'),
              ),
              ChoiceChip(
                label: const Text('Destaques pendentes'),
                selected: _quickFilter == 'highlight_normal_pending',
                onSelected: (_) => safeSetState(
                    () => _quickFilter = 'highlight_normal_pending'),
              ),
              ChoiceChip(
                label: const Text('Suspensões'),
                selected: _quickFilter == 'pause_request_pending',
                onSelected: (_) =>
                    safeSetState(() => _quickFilter = 'pause_request_pending'),
              ),
              ChoiceChip(
                label: const Text('Cancelamentos'),
                selected: _quickFilter == 'cancel_request_pending',
                onSelected: (_) =>
                    safeSetState(() => _quickFilter = 'cancel_request_pending'),
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _requestsTabController,
            children: _requestTabs.map((tab) {
              final filtered = effectiveDocs.where((doc) {
                final data = doc.data();
                final status = _normalizedStatus(data);
                return _matchesRequestTab(tab, status) &&
                    _matchesQuickFilter(data);
              }).toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    'Nenhuma solicitação neste filtro.',
                    style: FlutterFlowTheme.of(context).bodyMedium,
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  12.0,
                  12.0,
                  12.0,
                  120.0 + MediaQuery.of(context).padding.bottom,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final requestDoc = filtered[index];
                  final data = requestDoc.data();
                  final type = _normalizedType(data);
                  final title =
                      (data['title'] ?? '').toString().trim().isNotEmpty
                          ? data['title'].toString().trim()
                          : _typeLabel(type);
                  final subtitle = _buildSubtitle(data);
                  final status = _normalizedStatus(data);
                  final statusColor = _statusColor(context, status);

                  return InkWell(
                    onTap: () {
                      context.pushNamed(
                        AdminSolicitacaoDetalhesWidget.routeName,
                        queryParameters: {
                          'requestRef': serializeParam(
                            requestDoc.reference,
                            ParamType.DocumentReference,
                          ),
                        }.withoutNulls,
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10.0),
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
                            blurRadius: 8.0,
                            color: Color(0x14000000),
                            offset: Offset(0.0, 2.0),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: FlutterFlowTheme.of(context)
                                      .titleSmall
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .titleSmallFamily,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .titleSmallIsCustom,
                                      ),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: FlutterFlowTheme.of(context).bodySmall,
                                ),
                                const SizedBox(height: 8.0),
                                Text(
                                  'Região: ${_requestRegionLabel(data)}',
                                  style: FlutterFlowTheme.of(context).bodySmall,
                                ),
                                if (_isBusinessRequest(data))
                                  Text(
                                    'Plano: ${_requestPlanLabel(data)}',
                                    style:
                                        FlutterFlowTheme.of(context).bodySmall,
                                  ),
                                if (_isBusinessRequest(data))
                                  Text(
                                    'Cobertura: ${_requestCoverageSummary(data)}',
                                    style:
                                        FlutterFlowTheme.of(context).bodySmall,
                                  ),
                                const SizedBox(height: 4.0),
                                _targetName(data),
                                const SizedBox(height: 8.0),
                                Wrap(
                                  spacing: 8.0,
                                  runSpacing: 8.0,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10.0,
                                        vertical: 4.0,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            statusColor.withValues(alpha: 0.12),
                                        borderRadius:
                                            BorderRadius.circular(999.0),
                                        border: Border.all(color: statusColor),
                                      ),
                                      child: Text(
                                        _statusLabel(status),
                                        style: FlutterFlowTheme.of(context)
                                            .bodySmall
                                            .override(
                                              fontFamily:
                                                  FlutterFlowTheme.of(context)
                                                      .bodySmallFamily,
                                              color: statusColor,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.0,
                                              useGoogleFonts:
                                                  !FlutterFlowTheme.of(context)
                                                      .bodySmallIsCustom,
                                            ),
                                      ),
                                    ),
                                    Text(
                                      _dateText(data['createdAt']),
                                      style: FlutterFlowTheme.of(context)
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_right_rounded,
                            color: FlutterFlowTheme.of(context).secondaryText,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          ),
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
        title: const Text('Dashboard Admin'),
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
        title: const Text('Dashboard Admin'),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Filtrar por região',
            onSelected: (value) {
              safeSetState(() => _selectedRegionFilter = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'all',
                child: Text('Todas as regiões'),
              ),
              ...kRegionOptions.map(
                (option) => PopupMenuItem<String>(
                  value: option.slug,
                  child: Text(option.label),
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.only(right: 72.0),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: FlutterFlowTheme.of(context)
                        .primary
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _selectedRegionFilter == 'all'
                        ? 'Todas regiões'
                        : regionLabelFromSlug(_selectedRegionFilter),
                    style: FlutterFlowTheme.of(context).bodySmall.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).bodySmallFamily,
                          fontWeight: FontWeight.w700,
                          color: FlutterFlowTheme.of(context).primary,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).bodySmallIsCustom,
                        ),
                  ),
                ),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _mainTabController,
          labelColor: FlutterFlowTheme.of(context).primary,
          unselectedLabelColor: FlutterFlowTheme.of(context).secondaryText,
          indicatorColor: FlutterFlowTheme.of(context).primary,
          tabs: const [
            Tab(text: 'Visão geral'),
            Tab(text: 'Solicitações'),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('admin_requests')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, requestsSnapshot) {
          if (requestsSnapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  'Erro ao carregar solicitações: ${requestsSnapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!requestsSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return StreamBuilder<List<ProfissionaisRecord>>(
            stream: queryProfissionaisRecord(),
            builder: (context, businessSnapshot) {
              if (!businessSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return StreamBuilder<List<EventosRecord>>(
                stream: queryEventosRecord(),
                builder: (context, eventSnapshot) {
                  if (!eventSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = requestsSnapshot.data!.docs;
                  final regionDocs = docs
                      .where((doc) => _matchesRegionFilter(doc.data()))
                      .toList(growable: false);
                  return TabBarView(
                    controller: _mainTabController,
                    children: [
                      _buildOverview(
                        regionDocs,
                        businessSnapshot.data!,
                        eventSnapshot.data!,
                      ),
                      Column(
                        children: [
                          Material(
                            color: FlutterFlowTheme.of(context)
                                .secondaryBackground,
                            child: TabBar(
                              controller: _requestsTabController,
                              isScrollable: true,
                              labelColor: FlutterFlowTheme.of(context).primary,
                              unselectedLabelColor:
                                  FlutterFlowTheme.of(context).secondaryText,
                              indicatorColor:
                                  FlutterFlowTheme.of(context).primary,
                              tabs: _requestTabs
                                  .map((tab) => Tab(text: tab))
                                  .toList(),
                            ),
                          ),
                          Expanded(child: _buildRequestList(regionDocs)),
                        ],
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
