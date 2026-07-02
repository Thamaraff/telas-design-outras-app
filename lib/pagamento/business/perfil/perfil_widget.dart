import 'dart:async';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/permissions_util.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/pagamento/business/termosde_servicos/termosde_servicos_widget.dart';
import '/utils/listing_attention_seen_store.dart';
import '/utils/region_utils.dart';
import '/utils/update_notification_utils.dart';
import '/index.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'perfil_model.dart';
export 'perfil_model.dart';

class PerfilWidget extends StatefulWidget {
  const PerfilWidget({super.key});

  static String routeName = 'perfil';
  static String routePath = '/perfil';

  @override
  State<PerfilWidget> createState() => _PerfilWidgetState();
}

class _PerfilWidgetState extends State<PerfilWidget> {
  late PerfilModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isLoadingNotificationStatus = true;
  bool _appNotificationsEnabled = true;
  bool _systemNotificationsEnabled = true;
  bool _hasShownAdminRequestsAlert = false;
  final Set<String> _persistedHiddenFavoriteUpdatePaths = <String>{};
  final Set<String> _updateNotificationCleanupInProgressPaths = <String>{};
  String _lastUpdateNotificationsCleanupSignature = '';

  static const Set<String> _adminPendingStatuses = {
    'pending',
    'pause_pending',
    'cancel_pending',
    'edit_pending',
    'scheduled',
  };

  BoxDecoration _profileActionCardDecoration(BuildContext context) {
    return BoxDecoration(
      color: FlutterFlowTheme.of(context).secondaryBackground,
      boxShadow: const [
        BoxShadow(
          blurRadius: 0.0,
          color: Color(0x567A7A7A),
          offset: Offset(0.0, 2.0),
        )
      ],
      border: Border.all(
        color: const Color(0xFFDFB23C),
        width: 0.2,
      ),
      borderRadius: BorderRadius.circular(10.0),
      shape: BoxShape.rectangle,
    );
  }

  Future<void> _refreshNotificationStatus() async {
    final appEnabled =
        (currentUserDocument?.snapshotData['notificationsEnabled'] as bool?) ??
            true;
    bool systemEnabled = true;
    try {
      systemEnabled = await getPermissionStatus(notificationsPermission);
    } catch (_) {
      systemEnabled = true;
    }

    if (!mounted) return;
    safeSetState(() {
      _appNotificationsEnabled = appEnabled;
      _systemNotificationsEnabled = systemEnabled;
      _isLoadingNotificationStatus = false;
    });
  }

  Future<void> _markAdminRequestsAsSeen() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('admin_requests')
          .where('status', whereIn: _adminPendingStatuses.toList())
          .limit(120)
          .get();

      final docsToUpdate = snapshot.docs
          .where((doc) => (doc.data()['seenByAdmin'] as bool?) != true)
          .toList();
      if (docsToUpdate.isEmpty) return;

      final firestore = FirebaseFirestore.instance;
      final chunkSize = 450;
      for (var i = 0; i < docsToUpdate.length; i += chunkSize) {
        final end = (i + chunkSize > docsToUpdate.length)
            ? docsToUpdate.length
            : i + chunkSize;
        final batch = firestore.batch();
        for (final doc in docsToUpdate.sublist(i, end)) {
          batch.update(doc.reference, {
            'seenByAdmin': true,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }
    } catch (e) {
      appLog('Failed to mark admin requests as seen: $e');
    }
  }

  Future<void> _openAdminDashboard() async {
    await _markAdminRequestsAsSeen();
    if (!mounted) return;
    context.pushNamed(AdminDashboardWidget.routeName);
  }

  void _maybeShowAdminRequestsAlert(int unseenCount) {
    if (!mounted) return;
    if (_hasShownAdminRequestsAlert || unseenCount <= 0) return;
    _hasShownAdminRequestsAlert = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            unseenCount == 1
                ? FFLocalizations.of(context).getVariableText(
                    ptText: 'Você tem 1 nova solicitação para revisar.',
                    enText: 'You have 1 new request to review.',
                  )
                : FFLocalizations.of(context).getVariableText(
                    ptText:
                        'Você tem $unseenCount novas solicitações para revisar.',
                    enText: 'You have $unseenCount new requests to review.',
                  ),
          ),
          action: SnackBarAction(
            label: FFLocalizations.of(context).getVariableText(
              ptText: 'Checar',
              enText: 'Review',
            ),
            onPressed: () async {
              await _openAdminDashboard();
            },
          ),
        ),
      );
    });
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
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

  DateTime? _requestSortDate(Map<String, dynamic> data) {
    return _parseDate(data['reviewedAt']) ??
        _parseDate(data['updatedAt']) ??
        _parseDate(data['createdAt']);
  }

  bool _isActionableRejection(Map<String, dynamic> data) {
    final status = (data['status'] ?? '').toString().toLowerCase().trim();
    final adminMessage = (data['adminMessage'] ?? '').toString().trim();
    final needsAction = data['requiresResubmission'] != false;
    final seenByUser = data['seenByUser'] == true;
    return status == 'rejected' &&
        adminMessage.isNotEmpty &&
        needsAction &&
        !seenByUser;
  }

  String _requestContextKey(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    final businessRef = data['businessRef'];
    final eventRef = data['eventRef'];
    String target = '';
    if (businessRef is DocumentReference) {
      target = businessRef.path;
    } else if (eventRef is DocumentReference) {
      target = eventRef.path;
    }
    return '${target.isEmpty ? 'global' : target}::${type.isEmpty ? 'generic' : type}';
  }

  int _actionableRequestCountByContext(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final latestByContext =
        <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    for (final doc in snapshot.docs) {
      final key = _requestContextKey(doc.data());
      final prev = latestByContext[key];
      if (prev == null) {
        latestByContext[key] = doc;
        continue;
      }
      final currentDate = _requestSortDate(doc.data());
      final prevDate = _requestSortDate(prev.data());
      if (currentDate == null && prevDate != null) continue;
      if (currentDate != null &&
          (prevDate == null || currentDate.isAfter(prevDate))) {
        latestByContext[key] = doc;
      }
    }
    return latestByContext.values
        .where((doc) => _isActionableRejection(doc.data()))
        .length;
  }

  bool _matchesSelectedRegion(Map<String, dynamic> data) {
    return regionMatches(data, FFAppState().selectedRegion);
  }

  bool _isVisibleFavoriteUpdate(Map<String, dynamic> data) {
    if (data['isActive'] != true) return false;
    if (!_matchesSelectedRegion(data)) return false;
    final expiresAt = _parseDate(data['expiresAt']);
    if (expiresAt != null && !expiresAt.isAfter(DateTime.now())) {
      return false;
    }
    return true;
  }

  bool _needsPaymentAttention(Map<String, dynamic> data) {
    return data['paymentAttention'] == true;
  }

  bool _hasListingUpdateAttention(Map<String, dynamic> data) {
    final expiresAt = _parseDate(data['expiresAt']);
    if (expiresAt == null || !expiresAt.isBefore(DateTime.now())) {
      return false;
    }
    final isActive = data['isActive'];
    if (isActive is bool) {
      return isActive;
    }
    return true;
  }

  bool _hasRequestUpdatesAttention(Map<String, dynamic> data) {
    final seenByUser = data['seenByUser'] == true;
    final reviewedAt = _requestSortDate(data);
    final adminMessage = (data['adminMessage'] ?? '').toString().trim();
    return !seenByUser && (reviewedAt != null || adminMessage.isNotEmpty);
  }

  String _requestAttentionSignature(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final relevant = docs
        .where((doc) => _hasRequestUpdatesAttention(doc.data()))
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return relevant.map((doc) => doc.reference.path).join('||');
  }

  String _updateAttentionSignature(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final relevant = docs
        .where((doc) => _hasListingUpdateAttention(doc.data()))
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return relevant.map((doc) => doc.reference.path).join('||');
  }

  int _listingAttentionCount({
    required List<EventosRecord> events,
    required List<ProfissionaisRecord> businesses,
    required QuerySnapshot<Map<String, dynamic>> updatesSnapshot,
    required QuerySnapshot<Map<String, dynamic>> requestsSnapshot,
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

    bool shouldCountTarget(
      String targetPath,
      Map<String, dynamic> targetData,
    ) {
      if (_needsPaymentAttention(targetData)) return true;

      final requestDocs = requestsByTarget[targetPath] ?? const [];
      final requestAttention =
          requestDocs.any((doc) => _hasRequestUpdatesAttention(doc.data()));
      if (requestAttention) {
        final seen = ListingAttentionSeenStore.isSeenSync(
          userId: currentUserUid,
          targetPath: targetPath,
          kind: 'requests',
          signature: _requestAttentionSignature(requestDocs),
        );
        if (!seen) return true;
      }

      final updateDocs = updatesByTarget[targetPath] ?? const [];
      final updateAttention =
          updateDocs.any((doc) => _hasListingUpdateAttention(doc.data()));
      if (updateAttention) {
        final seen = ListingAttentionSeenStore.isSeenSync(
          userId: currentUserUid,
          targetPath: targetPath,
          kind: 'updates',
          signature: _updateAttentionSignature(updateDocs),
        );
        if (!seen) return true;
      }

      return false;
    }

    var count = 0;
    for (final event in events) {
      if (shouldCountTarget(event.reference.path, event.snapshotData)) {
        count++;
      }
    }
    for (final business in businesses) {
      if (shouldCountTarget(
        business.reference.path,
        business.snapshotData,
      )) {
        count++;
      }
    }
    return count;
  }

  String _dismissedUpdatesPrefsKey() {
    final uid = currentUserUid.trim();
    return uid.isEmpty
        ? 'dismissed_favorite_updates_guest'
        : 'dismissed_favorite_updates_$uid';
  }

  Future<void> _loadPersistedDismissedUpdates() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_dismissedUpdatesPrefsKey()) ?? const [];
    if (!mounted) return;
    safeSetState(() {
      _persistedHiddenFavoriteUpdatePaths
        ..clear()
        ..addAll(stored);
    });
  }

  Set<String> _hiddenUpdatePathsFromNotifications(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final hidden = <String>{};
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final updateRef = data['updateRef'] as DocumentReference?;
      if (updateRef == null) continue;
      if (data['isRead'] == true || data['dismissedAt'] != null) {
        hidden.add(updateRef.path);
      }
    }
    return hidden;
  }

  String _updateNotificationsCleanupSignature(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final parts = docs.map((doc) {
      final updateRef = doc.data()['updateRef'] as DocumentReference?;
      return '${doc.id}:${updateRef?.path ?? ''}';
    }).toList()
      ..sort();
    return parts.join('||');
  }

  void _maybeCleanupStaleUpdateNotifications(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (docs.isEmpty) {
      _lastUpdateNotificationsCleanupSignature = '';
      return;
    }
    final signature = _updateNotificationsCleanupSignature(docs);
    if (signature == _lastUpdateNotificationsCleanupSignature) {
      return;
    }
    _lastUpdateNotificationsCleanupSignature = signature;
    unawaited(
      cleanupStaleUpdateNotifications(
        docs: docs,
        inProgressPaths: _updateNotificationCleanupInProgressPaths,
        onError: appLog,
      ),
    );
  }

  int _favoriteVisibleUpdatesCount(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> favorites,
    QuerySnapshot<Map<String, dynamic>> updatesSnapshot,
    Set<String> hiddenUpdatePaths,
  ) {
    final favoriteBusinessPaths = <String>{};
    final favoriteEventPaths = <String>{};

    for (final doc in favorites) {
      final data = doc.data();
      final businessRef =
          (data['businessRef'] ?? data['profRef']) as DocumentReference?;
      final eventRef = data['eventRef'] as DocumentReference?;
      if (businessRef != null) favoriteBusinessPaths.add(businessRef.path);
      if (eventRef != null) favoriteEventPaths.add(eventRef.path);
    }

    var count = 0;
    for (final doc in updatesSnapshot.docs) {
      final data = doc.data();
      if (!_isVisibleFavoriteUpdate(data)) continue;
      if (hiddenUpdatePaths.contains(doc.reference.path)) continue;

      final businessRef = data['businessRef'] as DocumentReference?;
      final eventRef = data['eventRef'] as DocumentReference?;

      if (businessRef != null &&
          favoriteBusinessPaths.contains(businessRef.path)) {
        count++;
        continue;
      }

      if (eventRef != null && favoriteEventPaths.contains(eventRef.path)) {
        count++;
      }
    }

    return count;
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PerfilModel());
    ListingAttentionSeenStore.prime().then((_) {
      if (!mounted) return;
      safeSetState(() {});
    });
    _refreshNotificationStatus();
    unawaited(_loadPersistedDismissedUpdates());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              context.pushNamed(PrimeirapagWidget.routeName);
            },
          ),
          title: Text(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Meu Perfil',
              enText: 'My Profile',
            ),
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).headlineMediumFamily,
                  fontSize: 22.0,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).headlineMediumIsCustom,
                ),
          ),
          actions: [],
          centerTitle: true,
          elevation: 2.0,
        ),
        body: SafeArea(
          top: true,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 60.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding:
                            EdgeInsetsDirectional.fromSTEB(8.0, 12.0, 8.0, 8.0),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: FlutterFlowTheme.of(context)
                                .secondaryBackground,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 3.0,
                                color: Color(0x33000000),
                                offset: Offset(
                                  0.0,
                                  1.0,
                                ),
                              )
                            ],
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Container(
                                  width: 120.0,
                                  height: 120.0,
                                  decoration: BoxDecoration(
                                    color: FlutterFlowTheme.of(context)
                                        .primaryBackground,
                                    boxShadow: [
                                      BoxShadow(
                                        blurRadius: 4.0,
                                        color: Color(0x12000000),
                                        offset: Offset(
                                          0.0,
                                          3.0,
                                        ),
                                      )
                                    ],
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: FlutterFlowTheme.of(context)
                                          .alternate,
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(2.0),
                                    child: AuthUserStreamWidget(
                                      builder: (context) {
                                        final String? imagemUrl =
                                            currentUserPhoto.isNotEmpty
                                                ? currentUserPhoto
                                                : null;
                                        return ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(60.0),
                                          child: (imagemUrl != null &&
                                                  imagemUrl.isNotEmpty)
                                              ? CachedNetworkImage(
                                                  fadeInDuration: Duration(
                                                      milliseconds: 500),
                                                  fadeOutDuration: Duration(
                                                      milliseconds: 500),
                                                  imageUrl: imagemUrl,
                                                  width: 65.0,
                                                  height: 65.0,
                                                  fit: BoxFit.cover,
                                                )
                                              : Container(
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .primaryBackground,
                                                  child: Icon(
                                                    Icons.image_outlined,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .secondaryText,
                                                  ),
                                                ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                Align(
                                  alignment: AlignmentDirectional(-1.0, 0.0),
                                  child: Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(
                                        0.0, 0.0, 8.0, 0.0),
                                    child: Container(
                                      width: 203.0,
                                      height: 100.0,
                                      decoration: BoxDecoration(
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryBackground,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          AuthUserStreamWidget(
                                            builder: (context) => Text(
                                              currentUserDisplayName,
                                              style:
                                                  FlutterFlowTheme.of(context)
                                                      .headlineSmall
                                                      .override(
                                                        fontFamily:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .headlineSmallFamily,
                                                        letterSpacing: 0.0,
                                                        useGoogleFonts:
                                                            !FlutterFlowTheme
                                                                    .of(context)
                                                                .headlineSmallIsCustom,
                                                      ),
                                            ),
                                          ),
                                          Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    8.0, 8.0, 8.0, 0.0),
                                            child: Text(
                                              currentUserEmail,
                                              style:
                                                  FlutterFlowTheme.of(context)
                                                      .labelMedium
                                                      .override(
                                                        fontFamily:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelMediumFamily,
                                                        fontSize: 12.0,
                                                        letterSpacing: 0.0,
                                                        useGoogleFonts:
                                                            !FlutterFlowTheme
                                                                    .of(context)
                                                                .labelMediumIsCustom,
                                                      ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            16.0, 16.0, 0.0, 0.0),
                        child: Text(
                          'Geral',
                          style: FlutterFlowTheme.of(context)
                              .labelLarge
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .labelLargeFamily,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .labelLargeIsCustom,
                              ),
                        ),
                      ),
                      Padding(
                        padding:
                            EdgeInsetsDirectional.fromSTEB(8.0, 12.0, 8.0, 0.0),
                        child: InkWell(
                          splashColor: Colors.transparent,
                          focusColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          onTap: () async {
                            if (loggedIn) {
                              context.pushNamed(
                                  EscolhaPlanoBusinessWidget.routeName);
                            } else {
                              context.pushNamed(SelecioneOpcaoWidget.routeName);
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            height: 60.0,
                            decoration: _profileActionCardDecoration(context),
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Icon(
                                    Icons.assignment_add,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24.0,
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          12.0, 0.0, 0.0, 0.0),
                                      child: Text(
                                        FFLocalizations.of(context)
                                            .getVariableText(
                                          ptText: 'Anunciar Business / Eventos',
                                          enText: 'Advertise Business / Events',
                                        ),
                                        style: FlutterFlowTheme.of(context)
                                            .bodyLarge
                                            .override(
                                              fontFamily:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyLargeFamily,
                                              letterSpacing: 0.0,
                                              useGoogleFonts:
                                                  !FlutterFlowTheme.of(context)
                                                      .bodyLargeIsCustom,
                                            ),
                                      ),
                                    ),
                                  ),
                                  Card(
                                    clipBehavior: Clip.antiAliasWithSaveLayer,
                                    color: FlutterFlowTheme.of(context)
                                        .primaryBackground,
                                    elevation: 3.0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(40.0),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(4.0),
                                      child: Icon(
                                        Icons.keyboard_arrow_right,
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        size: 24.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      FutureBuilder<List<dynamic>>(
                        future: currentUserReference == null
                            ? Future.value([])
                            : Future.wait([
                                queryEventosRecordOnce(
                                  queryBuilder: (eventosRecord) =>
                                      eventosRecord.where(
                                    'userRef',
                                    isEqualTo: currentUserReference,
                                  ),
                                ),
                                queryProfissionaisRecordOnce(
                                  queryBuilder: (profissionaisRecord) =>
                                      profissionaisRecord.where(
                                    'userref',
                                    isEqualTo: currentUserReference,
                                  ),
                                ),
                                queryProfissionaisRecordOnce(
                                  queryBuilder: (profissionaisRecord) =>
                                      profissionaisRecord
                                          .where(
                                            'userref',
                                            isEqualTo: currentUserReference,
                                          )
                                          .where(
                                            'paymentAttention',
                                            isEqualTo: true,
                                          ),
                                  limit: 1,
                                ),
                                FirebaseFirestore.instance
                                    .collection('admin_requests')
                                    .where('userRef',
                                        isEqualTo: currentUserReference)
                                    .where('status', isEqualTo: 'rejected')
                                    .limit(120)
                                    .get(),
                              ]),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return SizedBox.shrink();
                          }

                          final hasEvents =
                              (snapshot.data![0] as List<EventosRecord>)
                                  .isNotEmpty;
                          final hasBusinesses =
                              (snapshot.data![1] as List<ProfissionaisRecord>)
                                  .isNotEmpty;
                          final userEvents =
                              snapshot.data![0] as List<EventosRecord>;
                          final userBusinesses =
                              snapshot.data![1] as List<ProfissionaisRecord>;
                          final hasPaymentAttention =
                              (snapshot.data![2] as List<ProfissionaisRecord>)
                                  .isNotEmpty;
                          final actionableRejections =
                              _actionableRequestCountByContext(
                            snapshot.data![3]
                                as QuerySnapshot<Map<String, dynamic>>,
                          );
                          final hasNewRequestsToCheck =
                              actionableRejections > 0;

                          if (!hasEvents && !hasBusinesses) {
                            return SizedBox.shrink();
                          }

                          return Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                8.0, 12.0, 8.0, 0.0),
                            child: StreamBuilder<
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
                                    final computedHighlightCount =
                                        listingUpdatesSnapshot.hasData &&
                                                listingRequestsSnapshot.hasData
                                            ? _listingAttentionCount(
                                                events: userEvents,
                                                businesses: userBusinesses,
                                                updatesSnapshot:
                                                    listingUpdatesSnapshot
                                                        .data!,
                                                requestsSnapshot:
                                                    listingRequestsSnapshot
                                                        .data!,
                                              )
                                            : (hasPaymentAttention ||
                                                    hasNewRequestsToCheck)
                                                ? 1
                                                : 0;
                                    final highlightCount = FFAppState()
                                                .myListingsAttentionCount >=
                                            0
                                        ? FFAppState().myListingsAttentionCount
                                        : computedHighlightCount;
                                    return InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        await context.pushNamed(
                                          MeusservicosWidget.routeName,
                                        );
                                        if (!mounted) return;
                                        safeSetState(() {});
                                      },
                                      child: Container(
                                        width: double.infinity,
                                        height: 60.0,
                                        decoration:
                                            _profileActionCardDecoration(
                                          context,
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Icon(
                                                Icons.business,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primary,
                                                size: 24.0,
                                              ),
                                              Expanded(
                                                child: Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .fromSTEB(
                                                          12.0, 0.0, 0.0, 0.0),
                                                  child: Text(
                                                    FFLocalizations.of(context)
                                                        .getVariableText(
                                                      ptText: 'Meus anúncios ',
                                                      enText: 'My listings ',
                                                    ),
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodyLarge
                                                        .override(
                                                          fontFamily:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyLargeFamily,
                                                          letterSpacing: 0.0,
                                                          useGoogleFonts:
                                                              !FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyLargeIsCustom,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              if (highlightCount > 0) ...[
                                                Container(
                                                  margin: EdgeInsetsDirectional
                                                      .only(end: 10.0),
                                                  width: 24.0,
                                                  height: 24.0,
                                                  decoration: BoxDecoration(
                                                    color: Color(0xFFE53935),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                    highlightCount > 99
                                                        ? '99+'
                                                        : '$highlightCount',
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodySmall
                                                        .override(
                                                          fontFamily:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodySmallFamily,
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          fontSize: 11.0,
                                                          letterSpacing: 0.0,
                                                          useGoogleFonts:
                                                              !FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodySmallIsCustom,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                              Card(
                                                clipBehavior:
                                                    Clip.antiAliasWithSaveLayer,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                                elevation: 3.0,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          40.0),
                                                ),
                                                child: Padding(
                                                  padding: EdgeInsets.all(4.0),
                                                  child: Icon(
                                                    Icons
                                                        .keyboard_arrow_right_rounded,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .secondaryText,
                                                    size: 24.0,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          );
                        },
                      ),
                      AuthUserStreamWidget(
                        builder: (context) {
                          final isAdmin = currentUserIsAdmin;
                          if (!isAdmin) {
                            return const SizedBox.shrink();
                          }
                          return StreamBuilder<
                              QuerySnapshot<Map<String, dynamic>>>(
                            stream: FirebaseFirestore.instance
                                .collection('admin_requests')
                                .where('status',
                                    whereIn: _adminPendingStatuses.toList())
                                .snapshots(),
                            builder: (context, snapshot) {
                              final unseenCount = snapshot.hasData
                                  ? snapshot.data!.docs
                                      .where((doc) =>
                                          (doc.data()['seenByAdmin']
                                              as bool?) !=
                                          true)
                                      .length
                                  : 0;
                              _maybeShowAdminRequestsAlert(unseenCount);

                              return Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    8.0, 12.0, 8.0, 0.0),
                                child: InkWell(
                                  splashColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () async {
                                    await _openAdminDashboard();
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    height: 64.0,
                                    decoration:
                                        _profileActionCardDecoration(context),
                                    child: Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Icon(
                                            Icons.admin_panel_settings_outlined,
                                            color: FlutterFlowTheme.of(context)
                                                .primary,
                                            size: 24.0,
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(
                                                      12.0, 0.0, 0.0, 0.0),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      FFLocalizations.of(
                                                              context)
                                                          .getVariableText(
                                                        ptText:
                                                            'Painel administrativo',
                                                        enText:
                                                            'Admin dashboard',
                                                      ),
                                                      style: FlutterFlowTheme
                                                              .of(context)
                                                          .bodyLarge
                                                          .override(
                                                            fontFamily:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyLargeFamily,
                                                            letterSpacing: 0.0,
                                                            useGoogleFonts:
                                                                !FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodyLargeIsCustom,
                                                          ),
                                                    ),
                                                  ),
                                                  if (unseenCount > 0)
                                                    Container(
                                                      padding:
                                                          EdgeInsetsDirectional
                                                              .fromSTEB(
                                                                  8.0,
                                                                  3.0,
                                                                  8.0,
                                                                  3.0),
                                                      decoration: BoxDecoration(
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .error,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                    999.0),
                                                      ),
                                                      child: Text(
                                                        unseenCount > 99
                                                            ? '99+'
                                                            : '$unseenCount',
                                                        style:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodySmall
                                                                .override(
                                                                  fontFamily: FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodySmallFamily,
                                                                  color: Colors
                                                                      .white,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  useGoogleFonts:
                                                                      !FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodySmallIsCustom,
                                                                ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Card(
                                            clipBehavior:
                                                Clip.antiAliasWithSaveLayer,
                                            color: FlutterFlowTheme.of(context)
                                                .primaryBackground,
                                            elevation: 3.0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(40.0),
                                            ),
                                            child: Padding(
                                              padding: EdgeInsets.all(4.0),
                                              child: Icon(
                                                Icons
                                                    .keyboard_arrow_right_rounded,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryText,
                                                size: 24.0,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                      Padding(
                        padding:
                            EdgeInsetsDirectional.fromSTEB(8.0, 12.0, 8.0, 0.0),
                        child:
                            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                          stream: currentUserReference == null
                              ? null
                              : currentUserReference!
                                  .collection('favorites')
                                  .snapshots(),
                          builder: (context, favoritesSnapshot) {
                            return StreamBuilder<
                                QuerySnapshot<Map<String, dynamic>>>(
                              stream: currentUserReference == null
                                  ? null
                                  : currentUserReference!
                                      .collection('update_notifications')
                                      .snapshots(),
                              builder: (context, notificationsSnapshot) {
                                if (notificationsSnapshot.hasData) {
                                  _maybeCleanupStaleUpdateNotifications(
                                    notificationsSnapshot.data!.docs,
                                  );
                                }
                                return StreamBuilder<
                                    QuerySnapshot<Map<String, dynamic>>>(
                                  stream: FirebaseFirestore.instance
                                      .collection('updates')
                                      .where('isActive', isEqualTo: true)
                                      .snapshots(),
                                  builder: (context, activeUpdatesSnapshot) {
                                    final favorites =
                                        favoritesSnapshot.data?.docs ??
                                            const [];
                                    final hiddenUpdatePaths = <String>{
                                      ..._persistedHiddenFavoriteUpdatePaths,
                                      if (notificationsSnapshot.hasData)
                                        ..._hiddenUpdatePathsFromNotifications(
                                          notificationsSnapshot.data!,
                                        ),
                                    };
                                    final publishedCount =
                                        favoritesSnapshot.hasData &&
                                                notificationsSnapshot.hasData &&
                                                activeUpdatesSnapshot.hasData
                                            ? _favoriteVisibleUpdatesCount(
                                                favorites,
                                                activeUpdatesSnapshot.data!,
                                                hiddenUpdatePaths,
                                              )
                                            : null;
                                    if (publishedCount != null &&
                                        FFAppState().favoritesAttentionCount !=
                                            publishedCount) {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                        FFAppState().update(() {
                                          FFAppState().favoritesAttentionCount =
                                              publishedCount;
                                        });
                                      });
                                    }

                                    return InkWell(
                                      splashColor: Colors.transparent,
                                      focusColor: Colors.transparent,
                                      hoverColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: () async {
                                        await context.pushNamed(
                                            FavoritosWidget.routeName);
                                        await _loadPersistedDismissedUpdates();
                                      },
                                      child: Container(
                                        width: double.infinity,
                                        height: 60.0,
                                        decoration:
                                            _profileActionCardDecoration(
                                                context),
                                        child: Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Icon(
                                                Icons.favorite_border_rounded,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primary,
                                                size: 24.0,
                                              ),
                                              Expanded(
                                                child: Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .fromSTEB(
                                                          12.0, 0.0, 0.0, 0.0),
                                                  child: Text(
                                                    FFLocalizations.of(context)
                                                        .getVariableText(
                                                      ptText: 'Meus Favoritos',
                                                      enText: 'My Favorites',
                                                    ),
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodyLarge
                                                        .override(
                                                          fontFamily:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyLargeFamily,
                                                          letterSpacing: 0.0,
                                                          useGoogleFonts:
                                                              !FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyLargeIsCustom,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              if ((publishedCount ?? 0) > 0) ...[
                                                Container(
                                                  margin: EdgeInsetsDirectional
                                                      .only(end: 10.0),
                                                  width: 24.0,
                                                  height: 24.0,
                                                  decoration: BoxDecoration(
                                                    color: Color(0xFFE53935),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                    (publishedCount ?? 0) > 99
                                                        ? '99+'
                                                        : '$publishedCount',
                                                    style: FlutterFlowTheme.of(
                                                            context)
                                                        .bodySmall
                                                        .override(
                                                          fontFamily:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodySmallFamily,
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          fontSize: 11.0,
                                                          letterSpacing: 0.0,
                                                          useGoogleFonts:
                                                              !FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodySmallIsCustom,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                              Card(
                                                clipBehavior:
                                                    Clip.antiAliasWithSaveLayer,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryBackground,
                                                elevation: 3.0,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          40.0),
                                                ),
                                                child: Padding(
                                                  padding: EdgeInsets.all(4.0),
                                                  child: Icon(
                                                    Icons
                                                        .keyboard_arrow_right_rounded,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .secondaryText,
                                                    size: 24.0,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            16.0, 16.0, 0.0, 0.0),
                        child: Text(
                          FFLocalizations.of(context).getVariableText(
                            ptText: 'Conta',
                            enText: 'Account',
                          ),
                          style: FlutterFlowTheme.of(context)
                              .labelLarge
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .labelLargeFamily,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .labelLargeIsCustom,
                              ),
                        ),
                      ),
                      Padding(
                        padding:
                            EdgeInsetsDirectional.fromSTEB(8.0, 12.0, 8.0, 0.0),
                        child: InkWell(
                          splashColor: Colors.transparent,
                          focusColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          onTap: () async {
                            context.pushNamed(EditarPerfilWidget.routeName);
                          },
                          child: Container(
                            width: double.infinity,
                            height: 60.0,
                            decoration: _profileActionCardDecoration(context),
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Icon(
                                    Icons.account_circle_outlined,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24.0,
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          12.0, 0.0, 0.0, 0.0),
                                      child: Text(
                                        FFLocalizations.of(context)
                                            .getVariableText(
                                          ptText: 'Editar Perfil',
                                          enText: 'Edit Profile',
                                        ),
                                        style: FlutterFlowTheme.of(context)
                                            .bodyLarge
                                            .override(
                                              fontFamily:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyLargeFamily,
                                              letterSpacing: 0.0,
                                              useGoogleFonts:
                                                  !FlutterFlowTheme.of(context)
                                                      .bodyLargeIsCustom,
                                            ),
                                      ),
                                    ),
                                  ),
                                  Card(
                                    clipBehavior: Clip.antiAliasWithSaveLayer,
                                    color: FlutterFlowTheme.of(context)
                                        .primaryBackground,
                                    elevation: 3.0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(40.0),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(4.0),
                                      child: Icon(
                                        Icons.keyboard_arrow_right_rounded,
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        size: 24.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding:
                            EdgeInsetsDirectional.fromSTEB(8.0, 12.0, 8.0, 0.0),
                        child: InkWell(
                          splashColor: Colors.transparent,
                          focusColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          onTap: () async {
                            await context
                                .pushNamed(NotificacoesWidget.routeName);
                            await _refreshNotificationStatus();
                          },
                          child: Container(
                            width: double.infinity,
                            height: 60.0,
                            decoration: _profileActionCardDecoration(context),
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Icon(
                                    Icons.notifications_none_rounded,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24.0,
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          12.0, 0.0, 0.0, 0.0),
                                      child: Text(
                                        FFLocalizations.of(context)
                                            .getVariableText(
                                          ptText: 'Notificações',
                                          enText: 'Notifications',
                                        ),
                                        style: FlutterFlowTheme.of(context)
                                            .bodyLarge
                                            .override(
                                              fontFamily:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyLargeFamily,
                                              letterSpacing: 0.0,
                                              useGoogleFonts:
                                                  !FlutterFlowTheme.of(context)
                                                      .bodyLargeIsCustom,
                                            ),
                                      ),
                                    ),
                                  ),
                                  if (!_isLoadingNotificationStatus &&
                                      (!_appNotificationsEnabled ||
                                          !_systemNotificationsEnabled))
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          6.0, 0.0, 6.0, 0.0),
                                      child: Text(
                                        !_appNotificationsEnabled
                                            ? FFLocalizations.of(context)
                                                .getVariableText(
                                                ptText: 'Desativadas',
                                                enText: 'Disabled',
                                              )
                                            : FFLocalizations.of(context)
                                                .getVariableText(
                                                ptText: 'Sistema off',
                                                enText: 'System off',
                                              ),
                                        style: FlutterFlowTheme.of(context)
                                            .labelSmall
                                            .override(
                                              fontFamily:
                                                  FlutterFlowTheme.of(context)
                                                      .labelSmallFamily,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .warning,
                                              letterSpacing: 0.0,
                                              useGoogleFonts:
                                                  !FlutterFlowTheme.of(context)
                                                      .labelSmallIsCustom,
                                            ),
                                      ),
                                    ),
                                  Card(
                                    clipBehavior: Clip.antiAliasWithSaveLayer,
                                    color: FlutterFlowTheme.of(context)
                                        .primaryBackground,
                                    elevation: 3.0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(40.0),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(4.0),
                                      child: Icon(
                                        Icons.keyboard_arrow_right_rounded,
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        size: 24.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(8.0, 12.0, 8.0, 0.0),
                    child: InkWell(
                      splashColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: () async {
                        context.pushNamed(DuvidasSugestoesWidget.routeName);
                      },
                      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: currentUserReference == null
                            ? const Stream.empty()
                            : FirebaseFirestore.instance
                                .collection('support_requests')
                                .where('userRef',
                                    isEqualTo: currentUserReference)
                                .snapshots(),
                        builder: (context, snapshot) {
                          final unreadCount = snapshot.hasData
                              ? snapshot.data!.docs.where((doc) {
                                  final data = doc.data();
                                  return data['hasUnreadReply'] == true ||
                                      data['hasNewAdminReply'] == true;
                                }).length
                              : 0;

                          return Container(
                            width: double.infinity,
                            height: 60.0,
                            decoration: _profileActionCardDecoration(context),
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Icon(
                                    Icons.email,
                                    color: FlutterFlowTheme.of(context).primary,
                                    size: 24.0,
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          12.0, 0.0, 0.0, 0.0),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              FFLocalizations.of(context)
                                                  .getVariableText(
                                                ptText: 'Dúvidas ou Sugestões',
                                                enText:
                                                    'Questions or Suggestions',
                                              ),
                                              style:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyLarge
                                                      .override(
                                                        fontFamily:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyLargeFamily,
                                                        letterSpacing: 0.0,
                                                        useGoogleFonts:
                                                            !FlutterFlowTheme
                                                                    .of(context)
                                                                .bodyLargeIsCustom,
                                                      ),
                                            ),
                                          ),
                                          if (unreadCount > 0)
                                            Container(
                                              margin: const EdgeInsets.only(
                                                  left: 6.0),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7.0,
                                                vertical: 2.0,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .error,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        999.0),
                                              ),
                                              child: Text(
                                                unreadCount.toString(),
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .labelSmall
                                                        .override(
                                                          fontFamily:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmallFamily,
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          letterSpacing: 0.0,
                                                          useGoogleFonts:
                                                              !FlutterFlowTheme
                                                                      .of(context)
                                                                  .labelSmallIsCustom,
                                                        ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Card(
                                    clipBehavior: Clip.antiAliasWithSaveLayer,
                                    color: FlutterFlowTheme.of(context)
                                        .primaryBackground,
                                    elevation: 3.0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(40.0),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(4.0),
                                      child: Icon(
                                        Icons.keyboard_arrow_right_rounded,
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        size: 24.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(8.0, 12.0, 8.0, 0.0),
                    child: InkWell(
                      splashColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: () async {
                        context
                            .pushNamed(PoliticadeprivacidadeWidget.routeName);
                      },
                      child: Container(
                        width: double.infinity,
                        height: 60.0,
                        decoration: _profileActionCardDecoration(context),
                        child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Icon(
                                Icons.privacy_tip,
                                color: FlutterFlowTheme.of(context).primary,
                                size: 24.0,
                              ),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      12.0, 0.0, 0.0, 0.0),
                                  child: Text(
                                    FFLocalizations.of(context).getVariableText(
                                      ptText: 'Política de Privacidade',
                                      enText: 'Privacy Policy',
                                    ),
                                    style: FlutterFlowTheme.of(context)
                                        .bodyLarge
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .bodyLargeFamily,
                                          letterSpacing: 0.0,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .bodyLargeIsCustom,
                                        ),
                                  ),
                                ),
                              ),
                              Card(
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                color: FlutterFlowTheme.of(context)
                                    .primaryBackground,
                                elevation: 3.0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(40.0),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(4.0),
                                  child: Icon(
                                    Icons.keyboard_arrow_right_rounded,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                    size: 24.0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(8.0, 12.0, 8.0, 0.0),
                    child: InkWell(
                      splashColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TermosdeServicosWidget(),
                          ),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        height: 60.0,
                        decoration: _profileActionCardDecoration(context),
                        child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Icon(
                                Icons.description_outlined,
                                color: FlutterFlowTheme.of(context).primary,
                                size: 24.0,
                              ),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      12.0, 0.0, 0.0, 0.0),
                                  child: Text(
                                    FFLocalizations.of(context).getVariableText(
                                      ptText: 'Termos de Serviço',
                                      enText: 'Terms of Service',
                                    ),
                                    style: FlutterFlowTheme.of(context)
                                        .bodyLarge
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .bodyLargeFamily,
                                          letterSpacing: 0.0,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .bodyLargeIsCustom,
                                        ),
                                  ),
                                ),
                              ),
                              Card(
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                color: FlutterFlowTheme.of(context)
                                    .primaryBackground,
                                elevation: 3.0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(40.0),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(4.0),
                                  child: Icon(
                                    Icons.keyboard_arrow_right_rounded,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                    size: 24.0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(0.0, 30.0, 0.0, 20.0),
                    child: FFButtonWidget(
                      onPressed: () async {
                        GoRouter.of(context).prepareAuthEvent();
                        await authManager.signOut();
                        GoRouter.of(context).clearRedirectLocation();

                        context.goNamedAuth(
                          EscolherRegiaoWidget.routeName,
                          context.mounted,
                          ignoreRedirect: true,
                        );
                      },
                      text: FFLocalizations.of(context).getVariableText(
                        ptText: 'Fazer Log out',
                        enText: 'Log out',
                      ),
                      options: FFButtonOptions(
                        width: 300.0,
                        height: 50.0,
                        padding: EdgeInsets.all(0.0),
                        iconPadding:
                            EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
                        color: FlutterFlowTheme.of(context).error,
                        textStyle: FlutterFlowTheme.of(context)
                            .titleSmall
                            .override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).titleSmallFamily,
                              color: Colors.white,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .titleSmallIsCustom,
                            ),
                        elevation: 5.0,
                        borderSide: BorderSide(
                          color: Colors.transparent,
                          width: 1.0,
                        ),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 60.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
