import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import '/utils/listing_attention_seen_store.dart';
import '/widgets/app_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'meusservicos_model.dart';
export 'meusservicos_model.dart';

class MeusservicosWidget extends StatefulWidget {
  const MeusservicosWidget({super.key});

  static String routeName = 'meusservicos';
  static String routePath = '/meusservicos';

  @override
  State<MeusservicosWidget> createState() => _MeusservicosWidgetState();
}

class _MeusservicosWidgetState extends State<MeusservicosWidget>
    with TickerProviderStateMixin {
  late MeusservicosModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  BoxDecoration _myAdsCardDecoration(BuildContext context) {
    return BoxDecoration(
      color: FlutterFlowTheme.of(context).secondaryBackground,
      boxShadow: const [
        BoxShadow(
          blurRadius: 0.0,
          color: Color(0x567A7A7A),
          offset: Offset(0.0, 2.0),
        )
      ],
      borderRadius: BorderRadius.circular(10.0),
      border: Border.all(
        color: const Color(0xFFDFB23C),
        width: 0.2,
      ),
    );
  }

  DocumentReference? _focusEventRefFromRoute(BuildContext context) {
    final raw =
        (GoRouterState.of(context).uri.queryParameters['focusEventRef'] ?? '')
            .trim();
    if (raw.isEmpty) return null;
    try {
      return FirebaseFirestore.instance.doc(Uri.decodeComponent(raw));
    } catch (_) {
      return null;
    }
  }

  DocumentReference? _focusBusinessRefFromRoute(BuildContext context) {
    final raw =
        (GoRouterState.of(context).uri.queryParameters['focusBusinessRef'] ??
                '')
            .trim();
    if (raw.isEmpty) return null;
    try {
      return FirebaseFirestore.instance.doc(Uri.decodeComponent(raw));
    } catch (_) {
      return null;
    }
  }

  List<EventosRecord> _visibleEvents(
    List<EventosRecord> records,
    DocumentReference? focusEventRef,
  ) {
    final filtered = records
        .where((record) => !_isDeletedItem(record.snapshotData))
        .toList();
    if (focusEventRef == null) return filtered;
    return [
      ...filtered
          .where((record) => record.reference.path == focusEventRef.path),
      ...filtered
          .where((record) => record.reference.path != focusEventRef.path),
    ];
  }

  List<ProfissionaisRecord> _visibleBusinesses(
    List<ProfissionaisRecord> records,
    DocumentReference? focusBusinessRef,
  ) {
    final filtered = records
        .where((record) => !_isDeletedItem(record.snapshotData))
        .toList();
    if (focusBusinessRef == null) return filtered;
    return [
      ...filtered
          .where((record) => record.reference.path == focusBusinessRef.path),
      ...filtered
          .where((record) => record.reference.path != focusBusinessRef.path),
    ];
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => MeusservicosModel());
    ListingAttentionSeenStore.prime().then((_) {
      if (!mounted) return;
      safeSetState(() {});
    });
    ListingAttentionSeenStore.prime().then((_) {
      if (!mounted) return;
      safeSetState(() {});
    });

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      FFAppState().searchActive = false;
      safeSetState(() {});
    });

    _model.tabBarController = TabController(
      vsync: this,
      length: 2,
      initialIndex: 0,
    )..addListener(() => safeSetState(() {}));

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  String _resolveStatusLabel(Map<String, dynamic> data, bool publico) {
    if (_needsPaymentAttention(data)) {
      return _t('Pagamento pendente', 'Payment pending');
    }
    final rawStatus = (data['status'] as String?)?.toLowerCase().trim();
    if (rawStatus == 'active') {
      return _t('Ativo', 'Active');
    }
    if (rawStatus == 'paused') {
      return _t('Pausado', 'Paused');
    }
    if (rawStatus == 'cancel_scheduled' || rawStatus == 'pause_scheduled') {
      return _t('Cancelamento agendado', 'Cancellation scheduled');
    }
    if (rawStatus == 'pending') {
      return _t('Em análise', 'Under review');
    }
    if (rawStatus == 'approved') {
      return _t('Aprovado', 'Approved');
    }
    if (rawStatus == 'rejected') {
      return _t('Rejeitado', 'Rejected');
    }
    if (rawStatus == 'expired') {
      return _t('Expirado', 'Expired');
    }
    if (rawStatus == 'archived') {
      return _t('Arquivado', 'Archived');
    }
    if (rawStatus == 'deleted') {
      return _t('Excluído', 'Deleted');
    }
    return publico ? _t('Ativo', 'Active') : _t('Em análise', 'Under review');
  }

  Color _resolveStatusColor(
    BuildContext context,
    Map<String, dynamic> data,
    bool publico,
  ) {
    if (_needsPaymentAttention(data)) {
      return FlutterFlowTheme.of(context).error;
    }
    final label = _resolveStatusLabel(data, publico);
    if (label == _t('Ativo', 'Active')) {
      return FlutterFlowTheme.of(context).accent4;
    }
    if (label == _t('Aprovado', 'Approved')) {
      return const Color(0xFF1B8E3E);
    }
    if (label == _t('Em análise', 'Under review')) {
      return const Color(0xFFB35A00);
    }
    if (label == _t('Pausado', 'Paused')) {
      return FlutterFlowTheme.of(context).secondaryText;
    }
    if (label == _t('Rejeitado', 'Rejected')) {
      return FlutterFlowTheme.of(context).error;
    }
    if (label == _t('Cancelamento agendado', 'Cancellation scheduled')) {
      return FlutterFlowTheme.of(context).secondaryText;
    }
    if (label == _t('Expirado', 'Expired') ||
        label == _t('Arquivado', 'Archived') ||
        label == _t('Excluído', 'Deleted')) {
      return FlutterFlowTheme.of(context).secondaryText;
    }
    return FlutterFlowTheme.of(context).error;
  }

  DateTime? _requestSortDate(Map<String, dynamic> data) {
    DateTime? toDate(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      if (value is Timestamp) return value.toDate();
      if (value is int) {
        if (value > 1000000000000) {
          return DateTime.fromMillisecondsSinceEpoch(value);
        }
        return DateTime.fromMillisecondsSinceEpoch(value * 1000);
      }
      if (value is String && value.trim().isNotEmpty) {
        final asInt = int.tryParse(value.trim());
        if (asInt != null) {
          if (asInt > 1000000000000) {
            return DateTime.fromMillisecondsSinceEpoch(asInt);
          }
          return DateTime.fromMillisecondsSinceEpoch(asInt * 1000);
        }
        return DateTime.tryParse(value.trim());
      }
      return null;
    }

    return toDate(data['reviewedAt']) ??
        toDate(data['updatedAt']) ??
        toDate(data['createdAt']);
  }

  String _requestTypeNormalized(Map<String, dynamic> data) {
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

  bool _requestAffectsListingStatus(Map<String, dynamic> data) {
    final type = _requestTypeNormalized(data);
    return type == 'business_create' ||
        type == 'event_create' ||
        type == 'business_edit' ||
        type == 'event_edit' ||
        type == 'pause_request' ||
        type == 'cancel_request';
  }

  bool _isActionableRejection(Map<String, dynamic> data) {
    if (!_requestAffectsListingStatus(data)) return false;
    final status = (data['status'] ?? '').toString().toLowerCase().trim();
    final adminMessage = (data['adminMessage'] ?? '').toString().trim();
    final needsAction = data['requiresResubmission'] != false;
    final seenByUser = data['seenByUser'] == true;
    return status == 'rejected' &&
        adminMessage.isNotEmpty &&
        needsAction &&
        !seenByUser;
  }

  bool _isDeletedItem(Map<String, dynamic> data) {
    final status = (data['status'] ?? '').toString().toLowerCase().trim();
    return status == 'deleted';
  }

  Map<String, dynamic>? _latestActionableRequest(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (docs.isEmpty) return null;
    final sorted = [...docs];
    sorted.sort((a, b) {
      final ad = _requestSortDate(a.data());
      final bd = _requestSortDate(b.data());
      if (ad == null && bd == null) return 0;
      if (ad == null) return 1;
      if (bd == null) return -1;
      return bd.compareTo(ad);
    });
    final latest = sorted.first.data();
    if (_isActionableRejection(latest)) return latest;
    return null;
  }

  Map<String, dynamic>? _latestRequest(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final relevant =
        docs.where((doc) => _requestAffectsListingStatus(doc.data())).toList();
    if (relevant.isEmpty) return null;
    final sorted = [...relevant];
    sorted.sort((a, b) {
      final ad = _requestSortDate(a.data());
      final bd = _requestSortDate(b.data());
      if (ad == null && bd == null) return 0;
      if (ad == null) return 1;
      if (bd == null) return -1;
      return bd.compareTo(ad);
    });
    return sorted.first.data();
  }

  String _resolveStatusLabelForCard(
    Map<String, dynamic> data,
    bool publico, {
    Map<String, dynamic>? rejectedRequest,
    Map<String, dynamic>? latestRequest,
  }) {
    final rawStatus = (data['status'] as String?)?.toLowerCase().trim() ?? '';
    final isPublishedLike =
        publico || rawStatus == 'approved' || rawStatus == 'active';
    final latestStatus =
        ((latestRequest?['status'] as String?) ?? '').toLowerCase().trim();
    if (latestStatus == 'approved') return _t('Aprovado', 'Approved');
    if (latestStatus == 'active') return _t('Ativo', 'Active');
    if (latestStatus == 'pending' ||
        latestStatus == 'scheduled' ||
        latestStatus == 'edit_pending' ||
        latestStatus == 'pause_pending' ||
        latestStatus == 'cancel_pending') {
      return _t('Em análise', 'Under review');
    }
    if (isPublishedLike) {
      return rawStatus == 'active'
          ? _t('Ativo', 'Active')
          : _t('Aprovado', 'Approved');
    }
    if (rejectedRequest != null) return _t('Rejeitado', 'Rejected');
    return _resolveStatusLabel(data, publico);
  }

  Color _resolveStatusColorForCard(
    BuildContext context,
    Map<String, dynamic> data,
    bool publico, {
    Map<String, dynamic>? rejectedRequest,
    Map<String, dynamic>? latestRequest,
  }) {
    if (rejectedRequest != null) return FlutterFlowTheme.of(context).error;
    final label = _resolveStatusLabelForCard(
      data,
      publico,
      latestRequest: latestRequest,
    );
    if (label == _t('Aprovado', 'Approved')) return const Color(0xFF1B8E3E);
    if (label == _t('Ativo', 'Active')) {
      return FlutterFlowTheme.of(context).accent4;
    }
    if (label == _t('Em análise', 'Under review')) {
      return const Color(0xFFB35A00);
    }
    return _resolveStatusColor(context, data, publico);
  }

  bool _needsPaymentAttention(Map<String, dynamic> data) {
    return data['paymentAttention'] == true;
  }

  bool _hasRequestUpdatesAttention(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    for (final doc in docs) {
      final data = doc.data();
      final seenByUser = data['seenByUser'] == true;
      final reviewedAt = _requestSortDate(data);
      final adminMessage = (data['adminMessage'] ?? '').toString().trim();
      if (!seenByUser && (reviewedAt != null || adminMessage.isNotEmpty)) {
        return true;
      }
    }
    return false;
  }

  bool _hasUpdateAttention(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (docs.isEmpty) return false;
    for (final doc in docs) {
      if (_isActionableExpiredUpdate(doc.data())) {
        return true;
      }
    }
    return false;
  }

  String _updatesAttentionSignature(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final expired = docs
        .where((doc) => _isActionableExpiredUpdate(doc.data()))
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return expired.map((doc) => doc.reference.path).join('||');
  }

  bool _isActionableExpiredUpdate(Map<String, dynamic> data) {
    final expiresAt = _readUpdateExpiresAt(data);
    if (expiresAt == null || !expiresAt.isBefore(DateTime.now())) {
      return false;
    }
    final isActive = data['isActive'];
    if (isActive is bool) {
      return isActive;
    }
    return true;
  }

  String _requestAttentionSignature(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final relevant = docs.where((doc) {
      final data = doc.data();
      final seenByUser = data['seenByUser'] == true;
      final reviewedAt = _requestSortDate(data);
      final adminMessage = (data['adminMessage'] ?? '').toString().trim();
      return !seenByUser && (reviewedAt != null || adminMessage.isNotEmpty);
    }).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return relevant.map((doc) => doc.reference.path).join('||');
  }

  bool _shouldShowListingAttention({
    required DocumentReference targetRef,
    required Map<String, dynamic> targetData,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> requestDocs,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> updateDocs,
  }) {
    if (_needsPaymentAttention(targetData)) return true;

    final requestAttention = _hasRequestUpdatesAttention(requestDocs);
    if (requestAttention) {
      final seen = ListingAttentionSeenStore.isSeenSync(
        userId: currentUserUid,
        targetPath: targetRef.path,
        kind: 'requests',
        signature: _requestAttentionSignature(requestDocs),
      );
      if (!seen) return true;
    }

    final updateAttention = _hasUpdateAttention(updateDocs);
    if (updateAttention) {
      final seen = ListingAttentionSeenStore.isSeenSync(
        userId: currentUserUid,
        targetPath: targetRef.path,
        kind: 'updates',
        signature: _updatesAttentionSignature(updateDocs),
      );
      if (!seen) return true;
    }

    return false;
  }

  int _aggregateListingsAttentionCount({
    required List<EventosRecord> events,
    required List<ProfissionaisRecord> businesses,
    required QuerySnapshot<Map<String, dynamic>> requestsSnapshot,
    required QuerySnapshot<Map<String, dynamic>> updatesSnapshot,
  }) {
    final requestsByTarget =
        <String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};
    final updatesByTarget =
        <String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};

    for (final doc in requestsSnapshot.docs) {
      final data = doc.data();
      final businessRef = data['businessRef'] as DocumentReference?;
      final eventRef = data['eventRef'] as DocumentReference?;
      final targetPath = businessRef?.path ?? eventRef?.path;
      if (targetPath == null || targetPath.isEmpty) continue;
      requestsByTarget.putIfAbsent(targetPath, () => []).add(doc);
    }

    for (final doc in updatesSnapshot.docs) {
      final data = doc.data();
      final businessRef = data['businessRef'] as DocumentReference?;
      final eventRef = data['eventRef'] as DocumentReference?;
      final targetPath = businessRef?.path ?? eventRef?.path;
      if (targetPath == null || targetPath.isEmpty) continue;
      updatesByTarget.putIfAbsent(targetPath, () => []).add(doc);
    }

    var count = 0;
    for (final event in events) {
      if (_shouldShowListingAttention(
        targetRef: event.reference,
        targetData: event.snapshotData,
        requestDocs: requestsByTarget[event.reference.path] ?? const [],
        updateDocs: updatesByTarget[event.reference.path] ?? const [],
      )) {
        count++;
      }
    }
    for (final business in businesses) {
      if (_shouldShowListingAttention(
        targetRef: business.reference,
        targetData: business.snapshotData,
        requestDocs: requestsByTarget[business.reference.path] ?? const [],
        updateDocs: updatesByTarget[business.reference.path] ?? const [],
      )) {
        count++;
      }
    }
    return count;
  }

  Widget _listingAttentionBadge(BuildContext context) {
    return Container(
      width: 22.0,
      height: 22.0,
      decoration: const BoxDecoration(
        color: Color(0xFFFF3B1F),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildListingCardAttention({
    required BuildContext context,
    required DocumentReference targetRef,
    required Map<String, dynamic> targetData,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> requestDocs,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> updateDocs,
  }) {
    final shouldShow = _shouldShowListingAttention(
      targetRef: targetRef,
      targetData: targetData,
      requestDocs: requestDocs,
      updateDocs: updateDocs,
    );
    if (!shouldShow) {
      return const SizedBox.shrink();
    }
    return Positioned(
      top: 10.0,
      right: 10.0,
      child: _listingAttentionBadge(context),
    );
  }

  DateTime? _readUpdateExpiresAt(Map<String, dynamic> data) {
    final value = data['expiresAt'];
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is int) {
      if (value > 1000000000000) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.fromMillisecondsSinceEpoch(value * 1000);
    }
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim());
    }
    return null;
  }

  DateTime? _readPeriodEnd(Map<String, dynamic> data) {
    final candidates = [
      'activeUntil',
      'currentPeriodEnd',
      'periodEnd',
      'subscriptionCurrentPeriodEnd',
      'expiresAt',
      'expirationDate',
      'expiryDate',
      'billingPeriodEnd',
      'featuredUntil',
      'endDateTime',
      'archiveUntil',
      'Data',
    ];

    for (final key in candidates) {
      final value = data[key];
      if (value == null) continue;
      if (value is DateTime) return value;
      if (value is Timestamp) return value.toDate();
      if (value is int) {
        // seconds or milliseconds
        if (value > 1000000000000) {
          return DateTime.fromMillisecondsSinceEpoch(value);
        }
        return DateTime.fromMillisecondsSinceEpoch(value * 1000);
      }
      if (value is String && value.trim().isNotEmpty) {
        final parsed = DateTime.tryParse(value.trim());
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  String _expirationLabel(Map<String, dynamic> data) {
    final periodEnd = _readPeriodEnd(data);
    if (periodEnd == null) return '';

    final now = DateTime.now();
    final formatted = DateFormat('dd MMM yy', 'en_US').format(periodEnd);
    if (periodEnd.isBefore(now)) {
      return _t('Expirado', 'Expired');
    }

    final status = (data['status'] as String?)?.toLowerCase().trim();
    final pauseRequested = data['pauseRequested'] == true;
    if (status == 'cancel_scheduled' ||
        status == 'pause_scheduled' ||
        pauseRequested) {
      return _t('Ativo até $formatted', 'Active until $formatted');
    }
    return _t('Expira em $formatted', 'Expires on $formatted');
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();
    final focusEventRef = _focusEventRefFromRoute(context);
    final focusBusinessRef = _focusBusinessRefFromRoute(context);

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          automaticallyImplyLeading: false,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 30.0,
            borderWidth: 1.0,
            buttonSize: 60.0,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
              size: 30.0,
            ),
            onPressed: () async {
              context.safePop();
            },
          ),
          title: Align(
            alignment: AlignmentDirectional(-0.2, 0.0),
            child: Text(
              _t('Meus Anúncios', 'My Ads'),
              style: FlutterFlowTheme.of(context).headlineSmall.override(
                    fontFamily:
                        FlutterFlowTheme.of(context).headlineSmallFamily,
                    color: FlutterFlowTheme.of(context).primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).headlineSmallIsCustom,
                  ),
            ),
          ),
          actions: [],
          centerTitle: false,
          elevation: 2.0,
        ),
        body: SafeArea(
          top: true,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: StreamBuilder<List<EventosRecord>>(
                  stream: queryEventosRecord(
                    queryBuilder: (eventosRecord) => eventosRecord.where(
                      'userRef',
                      isEqualTo: currentUserReference,
                    ),
                  ),
                  builder: (context, eventsSnapshot) {
                    if (!eventsSnapshot.hasData) {
                      return Center(
                        child: SizedBox(
                          width: 40.0,
                          height: 40.0,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              FlutterFlowTheme.of(context).primary,
                            ),
                          ),
                        ),
                      );
                    }

                    final visibleEvents = _visibleEvents(
                      eventsSnapshot.data!,
                      focusEventRef,
                    );
                    final hasEvents = visibleEvents.isNotEmpty;

                    return StreamBuilder<List<ProfissionaisRecord>>(
                      stream: queryProfissionaisRecord(
                        queryBuilder: (profissionaisRecord) =>
                            profissionaisRecord.where(
                          'userref',
                          isEqualTo: currentUserReference,
                        ),
                      ),
                      builder: (context, businessSnapshot) {
                        if (!businessSnapshot.hasData) {
                          return Center(
                            child: SizedBox(
                              width: 40.0,
                              height: 40.0,
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  FlutterFlowTheme.of(context).primary,
                                ),
                              ),
                            ),
                          );
                        }

                        final visibleBusinesses = _visibleBusinesses(
                          businessSnapshot.data!,
                          focusBusinessRef,
                        );
                        final hasServices = visibleBusinesses.isNotEmpty;
                        final hasAnyTab = hasEvents || hasServices;
                        final hasBothTabs = hasEvents && hasServices;

                        if (hasEvents &&
                            !hasServices &&
                            _model.tabBarController != null &&
                            _model.tabBarController!.index != 0) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted && _model.tabBarController != null) {
                              _model.tabBarController!.animateTo(0);
                            }
                          });
                        }
                        if (!hasEvents &&
                            hasServices &&
                            _model.tabBarController != null &&
                            _model.tabBarController!.index != 1) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted && _model.tabBarController != null) {
                              _model.tabBarController!.animateTo(1);
                            }
                          });
                        }

                        return StreamBuilder<
                            QuerySnapshot<Map<String, dynamic>>>(
                          stream: FirebaseFirestore.instance
                              .collection('updates')
                              .snapshots(),
                          builder: (context, listingUpdatesSnapshot) {
                            return StreamBuilder<
                                QuerySnapshot<Map<String, dynamic>>>(
                              stream: FirebaseFirestore.instance
                                  .collection('admin_requests')
                                  .where('userRef',
                                      isEqualTo: currentUserReference)
                                  .snapshots(),
                              builder: (context, listingRequestsSnapshot) {
                                final requestsByTarget = <String,
                                    List<
                                        QueryDocumentSnapshot<
                                            Map<String, dynamic>>>>{};
                                final updatesByTarget = <String,
                                    List<
                                        QueryDocumentSnapshot<
                                            Map<String, dynamic>>>>{};
                                if (listingUpdatesSnapshot.hasData &&
                                    listingRequestsSnapshot.hasData) {
                                  for (final doc
                                      in listingRequestsSnapshot.data!.docs) {
                                    final data = doc.data();
                                    final businessRef = data['businessRef']
                                        as DocumentReference?;
                                    final eventRef =
                                        data['eventRef'] as DocumentReference?;
                                    final targetPath =
                                        businessRef?.path ?? eventRef?.path;
                                    if (targetPath == null ||
                                        targetPath.isEmpty) {
                                      continue;
                                    }
                                    requestsByTarget
                                        .putIfAbsent(targetPath, () => [])
                                        .add(doc);
                                  }

                                  for (final doc
                                      in listingUpdatesSnapshot.data!.docs) {
                                    final data = doc.data();
                                    final businessRef = data['businessRef']
                                        as DocumentReference?;
                                    final eventRef =
                                        data['eventRef'] as DocumentReference?;
                                    final targetPath =
                                        businessRef?.path ?? eventRef?.path;
                                    if (targetPath == null ||
                                        targetPath.isEmpty) {
                                      continue;
                                    }
                                    updatesByTarget
                                        .putIfAbsent(targetPath, () => [])
                                        .add(doc);
                                  }

                                  final count =
                                      _aggregateListingsAttentionCount(
                                    events: visibleEvents,
                                    businesses: visibleBusinesses,
                                    requestsSnapshot:
                                        listingRequestsSnapshot.data!,
                                    updatesSnapshot:
                                        listingUpdatesSnapshot.data!,
                                  );
                                  if (FFAppState().myListingsAttentionCount !=
                                      count) {
                                    WidgetsBinding.instance
                                        .addPostFrameCallback((_) {
                                      FFAppState().update(() {
                                        FFAppState().myListingsAttentionCount =
                                            count;
                                      });
                                    });
                                  }
                                }

                                return Column(
                                  children: [
                                    Align(
                                      alignment: Alignment(0.0, 0),
                                      child: hasBothTabs
                                          ? TabBar(
                                              labelColor:
                                                  FlutterFlowTheme.of(context)
                                                      .primaryText,
                                              unselectedLabelColor:
                                                  FlutterFlowTheme.of(context)
                                                      .secondaryText,
                                              labelStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .titleMedium
                                                      .override(
                                                        fontFamily:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleMediumFamily,
                                                        letterSpacing: 0.0,
                                                        useGoogleFonts:
                                                            !FlutterFlowTheme
                                                                    .of(context)
                                                                .titleMediumIsCustom,
                                                      ),
                                              unselectedLabelStyle: TextStyle(),
                                              indicatorColor:
                                                  FlutterFlowTheme.of(context)
                                                      .primary,
                                              padding: EdgeInsets.all(4.0),
                                              tabs: [
                                                Tab(
                                                  text: _t('Eventos', 'Events'),
                                                ),
                                                Tab(
                                                  text: _t(
                                                      'Serviços', 'Services'),
                                                ),
                                              ],
                                              controller:
                                                  _model.tabBarController,
                                              onTap: (i) async {
                                                [() async {}, () async {}][i]();
                                              },
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                    if (!hasAnyTab)
                                      Expanded(
                                        child: Center(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 24),
                                            child: Text(
                                              _t(
                                                'Você ainda não tem anúncios cadastrados.',
                                                'You do not have any listings yet.',
                                              ),
                                              textAlign: TextAlign.center,
                                              style:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium,
                                            ),
                                          ),
                                        ),
                                      )
                                    else
                                      Expanded(
                                        child: TabBarView(
                                          physics: hasBothTabs
                                              ? null
                                              : const NeverScrollableScrollPhysics(),
                                          controller: _model.tabBarController,
                                          children: [
                                            Column(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                if (!FFAppState().searchActive)
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .fromLTRB(
                                                        8.0, 8.0, 8.0, 0.0),
                                                    child: StreamBuilder<
                                                        List<
                                                            ProfissionaisRecord>>(
                                                      stream:
                                                          queryProfissionaisRecord(
                                                        queryBuilder:
                                                            (profissionaisRecord) =>
                                                                profissionaisRecord
                                                                    .where(
                                                                      'userref',
                                                                      isEqualTo:
                                                                          currentUserReference,
                                                                    )
                                                                    .where(
                                                                      'paymentAttention',
                                                                      isEqualTo:
                                                                          true,
                                                                    ),
                                                        limit: 1,
                                                      ),
                                                      builder:
                                                          (context, snapshot) {
                                                        if (!snapshot.hasData ||
                                                            snapshot.data ==
                                                                null ||
                                                            snapshot.data!
                                                                .isEmpty) {
                                                          return const SizedBox
                                                              .shrink();
                                                        }
                                                        final targetBusiness =
                                                            snapshot
                                                                .data!.first;
                                                        return Container(
                                                          width:
                                                              double.infinity,
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(14.0),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .error
                                                                .withValues(
                                                                    alpha:
                                                                        0.08),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12.0),
                                                            border: Border.all(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .error,
                                                            ),
                                                          ),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Text(
                                                                _t('Atenção necessária',
                                                                    'Action needed'),
                                                                style: FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleSmall
                                                                    .override(
                                                                      fontFamily:
                                                                          FlutterFlowTheme.of(context)
                                                                              .titleSmallFamily,
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .error,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      letterSpacing:
                                                                          0.0,
                                                                      useGoogleFonts:
                                                                          !FlutterFlowTheme.of(context)
                                                                              .titleSmallIsCustom,
                                                                    ),
                                                              ),
                                                              const SizedBox(
                                                                  height: 6.0),
                                                              Text(
                                                                _t(
                                                                  'Identificamos um problema de pagamento em um dos seus anúncios. Atualize a forma de pagamento para reativar seu business.',
                                                                  'We found a payment issue on one of your ads. Update your payment method to reactivate your business.',
                                                                ),
                                                                style: FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodySmall,
                                                              ),
                                                              const SizedBox(
                                                                  height: 10.0),
                                                              Align(
                                                                alignment: Alignment
                                                                    .centerLeft,
                                                                child:
                                                                    TextButton(
                                                                  onPressed:
                                                                      () async {
                                                                    await context
                                                                        .pushNamed(
                                                                      GerenciarAnuncioBusinessWidget
                                                                          .routeName,
                                                                      queryParameters:
                                                                          {
                                                                        'businessRef':
                                                                            serializeParam(
                                                                          targetBusiness
                                                                              .reference,
                                                                          ParamType
                                                                              .DocumentReference,
                                                                        ),
                                                                      }.withoutNulls,
                                                                    );
                                                                    if (!mounted) {
                                                                      return;
                                                                    }
                                                                    safeSetState(
                                                                        () {});
                                                                  },
                                                                  child: Text(
                                                                    _t(
                                                                      _t(
                                                                        'Atualizar pagamento',
                                                                        'Update payment',
                                                                      ),
                                                                      'Update payment',
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                if (!FFAppState().searchActive)
                                                  Expanded(
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  8.0,
                                                                  8.0,
                                                                  8.0,
                                                                  0.0),
                                                      child: ListView.builder(
                                                        padding:
                                                            EdgeInsets.only(
                                                          bottom: MediaQuery
                                                                      .viewPaddingOf(
                                                                          context)
                                                                  .bottom +
                                                              152.0,
                                                        ),
                                                        scrollDirection:
                                                            Axis.vertical,
                                                        itemCount: visibleEvents
                                                            .length,
                                                        itemBuilder: (context,
                                                            listViewIndex) {
                                                          final listViewEventosRecord =
                                                              visibleEvents[
                                                                  listViewIndex];
                                                          return Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        0.0,
                                                                        0.0,
                                                                        0.0,
                                                                        8.0),
                                                            child: InkWell(
                                                              splashColor: Colors
                                                                  .transparent,
                                                              focusColor: Colors
                                                                  .transparent,
                                                              hoverColor: Colors
                                                                  .transparent,
                                                              highlightColor:
                                                                  Colors
                                                                      .transparent,
                                                              onTap: () async {
                                                                final requestDocs = requestsByTarget[listViewEventosRecord
                                                                        .reference
                                                                        .path] ??
                                                                    const <QueryDocumentSnapshot<
                                                                        Map<String,
                                                                            dynamic>>>[];
                                                                final updateDocs = updatesByTarget[listViewEventosRecord
                                                                        .reference
                                                                        .path] ??
                                                                    const <QueryDocumentSnapshot<
                                                                        Map<String,
                                                                            dynamic>>>[];

                                                                final requestSignature =
                                                                    _requestAttentionSignature(
                                                                  requestDocs,
                                                                );
                                                                if (_hasRequestUpdatesAttention(
                                                                      requestDocs,
                                                                    ) &&
                                                                    requestSignature
                                                                        .isNotEmpty) {
                                                                  await ListingAttentionSeenStore
                                                                      .markSeen(
                                                                    userId:
                                                                        currentUserUid,
                                                                    targetPath:
                                                                        listViewEventosRecord
                                                                            .reference
                                                                            .path,
                                                                    kind:
                                                                        'requests',
                                                                    signature:
                                                                        requestSignature,
                                                                  );
                                                                }

                                                                final updateSignature =
                                                                    _updatesAttentionSignature(
                                                                  updateDocs,
                                                                );
                                                                if (_hasUpdateAttention(
                                                                      updateDocs,
                                                                    ) &&
                                                                    updateSignature
                                                                        .isNotEmpty) {
                                                                  await ListingAttentionSeenStore
                                                                      .markSeen(
                                                                    userId:
                                                                        currentUserUid,
                                                                    targetPath:
                                                                        listViewEventosRecord
                                                                            .reference
                                                                            .path,
                                                                    kind:
                                                                        'updates',
                                                                    signature:
                                                                        updateSignature,
                                                                  );
                                                                }
                                                                await context
                                                                    .pushNamed(
                                                                  GerenciarAnuncioEventoWidget
                                                                      .routeName,
                                                                  queryParameters:
                                                                      {
                                                                    'eventRef':
                                                                        serializeParam(
                                                                      listViewEventosRecord
                                                                          .reference,
                                                                      ParamType
                                                                          .DocumentReference,
                                                                    ),
                                                                  }.withoutNulls,
                                                                );
                                                                if (!mounted)
                                                                  return;
                                                                safeSetState(
                                                                    () {});
                                                              },
                                                              child: Stack(
                                                                children: [
                                                                  Container(
                                                                    width: double
                                                                        .infinity,
                                                                    decoration:
                                                                        _myAdsCardDecoration(
                                                                      context,
                                                                    ),
                                                                    child:
                                                                        Padding(
                                                                      padding:
                                                                          EdgeInsets.all(
                                                                              8.0),
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        children: [
                                                                          AppNetworkImage(
                                                                            imageUrl:
                                                                                listViewEventosRecord.imagem,
                                                                            width:
                                                                                80.0,
                                                                            height:
                                                                                80.0,
                                                                            fit:
                                                                                BoxFit.cover,
                                                                            borderRadius:
                                                                                BorderRadius.circular(10.0),
                                                                            errorIconColor:
                                                                                FlutterFlowTheme.of(context).secondaryText,
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                Column(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                              children: [
                                                                                Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(12.0, 0.0, 0.0, 0.0),
                                                                                  child: Text(
                                                                                    listViewEventosRecord.nome,
                                                                                    style: FlutterFlowTheme.of(context).titleMedium.override(
                                                                                          fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                                                                                          color: FlutterFlowTheme.of(context).primaryText,
                                                                                          letterSpacing: 0.0,
                                                                                          useGoogleFonts: !FlutterFlowTheme.of(context).titleMediumIsCustom,
                                                                                        ),
                                                                                  ),
                                                                                ),
                                                                                Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(12.0, 8.0, 0.0, 0.0),
                                                                                  child: Text(
                                                                                    listViewEventosRecord.categorias,
                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                          fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                                                                                          color: FlutterFlowTheme.of(context).secondaryText,
                                                                                          letterSpacing: 0.0,
                                                                                          useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                                                                                        ),
                                                                                  ),
                                                                                ),
                                                                                if (_expirationLabel(listViewEventosRecord.snapshotData).isNotEmpty)
                                                                                  Padding(
                                                                                    padding: EdgeInsetsDirectional.fromSTEB(12.0, 6.0, 0.0, 0.0),
                                                                                    child: Text(
                                                                                      _expirationLabel(
                                                                                        listViewEventosRecord.snapshotData,
                                                                                      ),
                                                                                      style: FlutterFlowTheme.of(context).bodySmall.override(
                                                                                            fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                                                                                            color: FlutterFlowTheme.of(context).secondaryText,
                                                                                            letterSpacing: 0.0,
                                                                                            useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
                                                                                          ),
                                                                                    ),
                                                                                  ),
                                                                                if (focusEventRef != null && listViewEventosRecord.reference.path == focusEventRef.path)
                                                                                  Padding(
                                                                                    padding: const EdgeInsetsDirectional.fromSTEB(12.0, 6.0, 0.0, 0.0),
                                                                                    child: Container(
                                                                                      padding: const EdgeInsets.symmetric(
                                                                                        horizontal: 10.0,
                                                                                        vertical: 4.0,
                                                                                      ),
                                                                                      decoration: BoxDecoration(
                                                                                        color: FlutterFlowTheme.of(context).error.withValues(alpha: 0.12),
                                                                                        borderRadius: BorderRadius.circular(999.0),
                                                                                        border: Border.all(
                                                                                          color: FlutterFlowTheme.of(context).error,
                                                                                        ),
                                                                                      ),
                                                                                      child: Text(
                                                                                        _t('Rejeição recente', 'Recent rejection'),
                                                                                        style: FlutterFlowTheme.of(context).bodySmall.override(
                                                                                              fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                                                                                              color: FlutterFlowTheme.of(context).error,
                                                                                              fontWeight: FontWeight.w700,
                                                                                              letterSpacing: 0.0,
                                                                                              useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
                                                                                            ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                          Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                0.0,
                                                                                0.0,
                                                                                4.0,
                                                                                0.0),
                                                                            child:
                                                                                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                                                                              stream: FirebaseFirestore.instance
                                                                                  .collection('admin_requests')
                                                                                  .where(
                                                                                    'eventRef',
                                                                                    isEqualTo: listViewEventosRecord.reference,
                                                                                  )
                                                                                  .snapshots(),
                                                                              builder: (context, requestSnapshot) {
                                                                                final latestRequest = requestSnapshot.hasData ? _latestRequest(requestSnapshot.data!.docs) : null;
                                                                                final rejected = requestSnapshot.hasData ? _latestActionableRequest(requestSnapshot.data!.docs) : null;
                                                                                final statusLabel = _resolveStatusLabelForCard(
                                                                                  listViewEventosRecord.snapshotData,
                                                                                  listViewEventosRecord.publico,
                                                                                  rejectedRequest: rejected,
                                                                                  latestRequest: latestRequest,
                                                                                );
                                                                                final statusColor = _resolveStatusColorForCard(
                                                                                  context,
                                                                                  listViewEventosRecord.snapshotData,
                                                                                  listViewEventosRecord.publico,
                                                                                  rejectedRequest: rejected,
                                                                                  latestRequest: latestRequest,
                                                                                );
                                                                                final hasAdminMessage = ((rejected?['adminMessage'] ?? '').toString().trim().isNotEmpty);

                                                                                return Column(
                                                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                                                  children: [
                                                                                    Text(
                                                                                      statusLabel,
                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                            fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                                                                                            color: statusColor,
                                                                                            letterSpacing: 0.0,
                                                                                            useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                                                                                          ),
                                                                                    ),
                                                                                    if (rejected != null && hasAdminMessage)
                                                                                      Text(
                                                                                        _t('Mensagem disponível', 'Message available'),
                                                                                        style: FlutterFlowTheme.of(context).bodySmall.override(
                                                                                              fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                                                                                              color: FlutterFlowTheme.of(context).secondaryText,
                                                                                              letterSpacing: 0.0,
                                                                                              useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
                                                                                            ),
                                                                                      ),
                                                                                  ],
                                                                                );
                                                                              },
                                                                            ),
                                                                          ),
                                                                          Card(
                                                                            clipBehavior:
                                                                                Clip.antiAliasWithSaveLayer,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).primaryBackground,
                                                                            elevation:
                                                                                1.0,
                                                                            shape:
                                                                                RoundedRectangleBorder(
                                                                              borderRadius: BorderRadius.circular(40.0),
                                                                            ),
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsets.all(4.0),
                                                                              child: Icon(
                                                                                Icons.keyboard_arrow_right_rounded,
                                                                                color: FlutterFlowTheme.of(context).secondaryText,
                                                                                size: 24.0,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  _buildListingCardAttention(
                                                                    context:
                                                                        context,
                                                                    targetRef:
                                                                        listViewEventosRecord
                                                                            .reference,
                                                                    targetData:
                                                                        listViewEventosRecord
                                                                            .snapshotData,
                                                                    requestDocs: requestsByTarget[listViewEventosRecord
                                                                            .reference
                                                                            .path] ??
                                                                        const [],
                                                                    updateDocs: updatesByTarget[listViewEventosRecord
                                                                            .reference
                                                                            .path] ??
                                                                        const [],
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            Column(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                if (!FFAppState().searchActive)
                                                  Expanded(
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  8.0,
                                                                  8.0,
                                                                  8.0,
                                                                  0.0),
                                                      child: ListView.builder(
                                                        padding:
                                                            EdgeInsets.only(
                                                          bottom: MediaQuery
                                                                      .viewPaddingOf(
                                                                          context)
                                                                  .bottom +
                                                              152.0,
                                                        ),
                                                        scrollDirection:
                                                            Axis.vertical,
                                                        itemCount:
                                                            visibleBusinesses
                                                                .length,
                                                        itemBuilder: (context,
                                                            listViewIndex) {
                                                          final listViewProfissionaisRecord =
                                                              visibleBusinesses[
                                                                  listViewIndex];
                                                          return Padding(
                                                            padding:
                                                                EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                        0.0,
                                                                        0.0,
                                                                        0.0,
                                                                        8.0),
                                                            child: InkWell(
                                                              splashColor: Colors
                                                                  .transparent,
                                                              focusColor: Colors
                                                                  .transparent,
                                                              hoverColor: Colors
                                                                  .transparent,
                                                              highlightColor:
                                                                  Colors
                                                                      .transparent,
                                                              onTap: () async {
                                                                final requestDocs = requestsByTarget[listViewProfissionaisRecord
                                                                        .reference
                                                                        .path] ??
                                                                    const <QueryDocumentSnapshot<
                                                                        Map<String,
                                                                            dynamic>>>[];
                                                                final updateDocs = updatesByTarget[listViewProfissionaisRecord
                                                                        .reference
                                                                        .path] ??
                                                                    const <QueryDocumentSnapshot<
                                                                        Map<String,
                                                                            dynamic>>>[];

                                                                final requestSignature =
                                                                    _requestAttentionSignature(
                                                                  requestDocs,
                                                                );
                                                                if (_hasRequestUpdatesAttention(
                                                                      requestDocs,
                                                                    ) &&
                                                                    requestSignature
                                                                        .isNotEmpty) {
                                                                  await ListingAttentionSeenStore
                                                                      .markSeen(
                                                                    userId:
                                                                        currentUserUid,
                                                                    targetPath:
                                                                        listViewProfissionaisRecord
                                                                            .reference
                                                                            .path,
                                                                    kind:
                                                                        'requests',
                                                                    signature:
                                                                        requestSignature,
                                                                  );
                                                                }

                                                                final updateSignature =
                                                                    _updatesAttentionSignature(
                                                                  updateDocs,
                                                                );
                                                                if (_hasUpdateAttention(
                                                                      updateDocs,
                                                                    ) &&
                                                                    updateSignature
                                                                        .isNotEmpty) {
                                                                  await ListingAttentionSeenStore
                                                                      .markSeen(
                                                                    userId:
                                                                        currentUserUid,
                                                                    targetPath:
                                                                        listViewProfissionaisRecord
                                                                            .reference
                                                                            .path,
                                                                    kind:
                                                                        'updates',
                                                                    signature:
                                                                        updateSignature,
                                                                  );
                                                                }
                                                                await context
                                                                    .pushNamed(
                                                                  GerenciarAnuncioBusinessWidget
                                                                      .routeName,
                                                                  queryParameters:
                                                                      {
                                                                    'businessRef':
                                                                        serializeParam(
                                                                      listViewProfissionaisRecord
                                                                          .reference,
                                                                      ParamType
                                                                          .DocumentReference,
                                                                    ),
                                                                  }.withoutNulls,
                                                                );
                                                                if (!mounted)
                                                                  return;
                                                                safeSetState(
                                                                    () {});
                                                              },
                                                              child: Stack(
                                                                children: [
                                                                  Container(
                                                                    width: double
                                                                        .infinity,
                                                                    decoration:
                                                                        _myAdsCardDecoration(
                                                                      context,
                                                                    ),
                                                                    child:
                                                                        Padding(
                                                                      padding:
                                                                          EdgeInsets.all(
                                                                              8.0),
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.max,
                                                                        children: [
                                                                          AppNetworkImage(
                                                                            imageUrl:
                                                                                listViewProfissionaisRecord.imagem,
                                                                            width:
                                                                                80.0,
                                                                            height:
                                                                                80.0,
                                                                            fit:
                                                                                BoxFit.cover,
                                                                            borderRadius:
                                                                                BorderRadius.circular(10.0),
                                                                            errorIconColor:
                                                                                FlutterFlowTheme.of(context).secondaryText,
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                Column(
                                                                              mainAxisSize: MainAxisSize.max,
                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                              children: [
                                                                                Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(12.0, 0.0, 0.0, 0.0),
                                                                                  child: Text(
                                                                                    listViewProfissionaisRecord.nome,
                                                                                    style: FlutterFlowTheme.of(context).titleMedium.override(
                                                                                          fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                                                                                          color: FlutterFlowTheme.of(context).primaryText,
                                                                                          letterSpacing: 0.0,
                                                                                          useGoogleFonts: !FlutterFlowTheme.of(context).titleMediumIsCustom,
                                                                                        ),
                                                                                  ),
                                                                                ),
                                                                                Padding(
                                                                                  padding: EdgeInsetsDirectional.fromSTEB(12.0, 8.0, 0.0, 0.0),
                                                                                  child: Text(
                                                                                    listViewProfissionaisRecord.categoria,
                                                                                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                          fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                                                                                          color: FlutterFlowTheme.of(context).secondaryText,
                                                                                          letterSpacing: 0.0,
                                                                                          useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                                                                                        ),
                                                                                  ),
                                                                                ),
                                                                                if (_needsPaymentAttention(listViewProfissionaisRecord.snapshotData))
                                                                                  Padding(
                                                                                    padding: const EdgeInsetsDirectional.fromSTEB(12.0, 6.0, 0.0, 0.0),
                                                                                    child: Container(
                                                                                      padding: const EdgeInsets.symmetric(
                                                                                        horizontal: 10.0,
                                                                                        vertical: 4.0,
                                                                                      ),
                                                                                      decoration: BoxDecoration(
                                                                                        color: FlutterFlowTheme.of(context).error.withValues(alpha: 0.12),
                                                                                        borderRadius: BorderRadius.circular(999.0),
                                                                                        border: Border.all(
                                                                                          color: FlutterFlowTheme.of(context).error,
                                                                                        ),
                                                                                      ),
                                                                                      child: Text(
                                                                                        _t('Ação necessária', 'Action needed'),
                                                                                        style: FlutterFlowTheme.of(context).bodySmall.override(
                                                                                              fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                                                                                              color: FlutterFlowTheme.of(context).error,
                                                                                              fontWeight: FontWeight.w700,
                                                                                              letterSpacing: 0.0,
                                                                                              useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
                                                                                            ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                if (_expirationLabel(listViewProfissionaisRecord.snapshotData).isNotEmpty)
                                                                                  Padding(
                                                                                    padding: EdgeInsetsDirectional.fromSTEB(12.0, 6.0, 0.0, 0.0),
                                                                                    child: Text(
                                                                                      _expirationLabel(
                                                                                        listViewProfissionaisRecord.snapshotData,
                                                                                      ),
                                                                                      style: FlutterFlowTheme.of(context).bodySmall.override(
                                                                                            fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                                                                                            color: FlutterFlowTheme.of(context).secondaryText,
                                                                                            letterSpacing: 0.0,
                                                                                            useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
                                                                                          ),
                                                                                    ),
                                                                                  ),
                                                                                if (focusBusinessRef != null && listViewProfissionaisRecord.reference.path == focusBusinessRef.path)
                                                                                  Padding(
                                                                                    padding: const EdgeInsetsDirectional.fromSTEB(12.0, 6.0, 0.0, 0.0),
                                                                                    child: Container(
                                                                                      padding: const EdgeInsets.symmetric(
                                                                                        horizontal: 10.0,
                                                                                        vertical: 4.0,
                                                                                      ),
                                                                                      decoration: BoxDecoration(
                                                                                        color: FlutterFlowTheme.of(context).error.withValues(alpha: 0.12),
                                                                                        borderRadius: BorderRadius.circular(999.0),
                                                                                        border: Border.all(
                                                                                          color: FlutterFlowTheme.of(context).error,
                                                                                        ),
                                                                                      ),
                                                                                      child: Text(
                                                                                        _t('Rejeição recente', 'Recent rejection'),
                                                                                        style: FlutterFlowTheme.of(context).bodySmall.override(
                                                                                              fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                                                                                              color: FlutterFlowTheme.of(context).error,
                                                                                              fontWeight: FontWeight.w700,
                                                                                              letterSpacing: 0.0,
                                                                                              useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
                                                                                            ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                          Padding(
                                                                            padding: EdgeInsetsDirectional.fromSTEB(
                                                                                0.0,
                                                                                0.0,
                                                                                4.0,
                                                                                0.0),
                                                                            child:
                                                                                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                                                                              stream: FirebaseFirestore.instance
                                                                                  .collection('admin_requests')
                                                                                  .where(
                                                                                    'businessRef',
                                                                                    isEqualTo: listViewProfissionaisRecord.reference,
                                                                                  )
                                                                                  .snapshots(),
                                                                              builder: (context, requestSnapshot) {
                                                                                final latestRequest = requestSnapshot.hasData ? _latestRequest(requestSnapshot.data!.docs) : null;
                                                                                final rejected = requestSnapshot.hasData ? _latestActionableRequest(requestSnapshot.data!.docs) : null;
                                                                                final statusLabel = _resolveStatusLabelForCard(
                                                                                  listViewProfissionaisRecord.snapshotData,
                                                                                  listViewProfissionaisRecord.publico,
                                                                                  rejectedRequest: rejected,
                                                                                  latestRequest: latestRequest,
                                                                                );
                                                                                final statusColor = _resolveStatusColorForCard(
                                                                                  context,
                                                                                  listViewProfissionaisRecord.snapshotData,
                                                                                  listViewProfissionaisRecord.publico,
                                                                                  rejectedRequest: rejected,
                                                                                  latestRequest: latestRequest,
                                                                                );
                                                                                final hasAdminMessage = ((rejected?['adminMessage'] ?? '').toString().trim().isNotEmpty);

                                                                                return Column(
                                                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                                                  children: [
                                                                                    Text(
                                                                                      statusLabel,
                                                                                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                                                                                            fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                                                                                            color: statusColor,
                                                                                            letterSpacing: 0.0,
                                                                                            useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                                                                                          ),
                                                                                    ),
                                                                                    if (rejected != null && hasAdminMessage)
                                                                                      Text(
                                                                                        _t('Mensagem disponível', 'Message available'),
                                                                                        style: FlutterFlowTheme.of(context).bodySmall.override(
                                                                                              fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                                                                                              color: FlutterFlowTheme.of(context).secondaryText,
                                                                                              letterSpacing: 0.0,
                                                                                              useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
                                                                                            ),
                                                                                      ),
                                                                                  ],
                                                                                );
                                                                              },
                                                                            ),
                                                                          ),
                                                                          Card(
                                                                            clipBehavior:
                                                                                Clip.antiAliasWithSaveLayer,
                                                                            color:
                                                                                FlutterFlowTheme.of(context).primaryBackground,
                                                                            elevation:
                                                                                1.0,
                                                                            shape:
                                                                                RoundedRectangleBorder(
                                                                              borderRadius: BorderRadius.circular(40.0),
                                                                            ),
                                                                            child:
                                                                                Padding(
                                                                              padding: EdgeInsets.all(4.0),
                                                                              child: Icon(
                                                                                Icons.keyboard_arrow_right_rounded,
                                                                                color: FlutterFlowTheme.of(context).secondaryText,
                                                                                size: 24.0,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  _buildListingCardAttention(
                                                                    context:
                                                                        context,
                                                                    targetRef:
                                                                        listViewProfissionaisRecord
                                                                            .reference,
                                                                    targetData:
                                                                        listViewProfissionaisRecord
                                                                            .snapshotData,
                                                                    requestDocs: requestsByTarget[listViewProfissionaisRecord
                                                                            .reference
                                                                            .path] ??
                                                                        const [],
                                                                    updateDocs: updatesByTarget[listViewProfissionaisRecord
                                                                            .reference
                                                                            .path] ??
                                                                        const [],
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
