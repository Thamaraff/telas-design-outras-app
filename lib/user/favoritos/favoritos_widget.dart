import 'dart:async';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/app_card_styles.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/location_display_utils.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import '/user/atualizacao_detalhes/atualizacao_detalhes_widget.dart';
import '/utils/region_utils.dart';
import '/utils/update_notification_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'favoritos_model.dart';
export 'favoritos_model.dart';

class _UnreadFavoriteUpdate {
  const _UnreadFavoriteUpdate({
    required this.doc,
    required this.updateRef,
    required this.title,
    required this.message,
    required this.updateType,
    required this.createdAt,
    required this.businessRef,
    required this.eventRef,
    required this.targetName,
    required this.imageUrl,
  });

  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final DocumentReference updateRef;
  final String title;
  final String message;
  final String updateType;
  final DateTime? createdAt;
  final DocumentReference? businessRef;
  final DocumentReference? eventRef;
  final String targetName;
  final String imageUrl;
}

class _FavoriteActiveUpdate {
  const _FavoriteActiveUpdate({
    required this.updateRef,
    required this.targetRef,
    required this.isEvent,
    required this.title,
    required this.message,
    required this.updateType,
    required this.createdAt,
    required this.expiresAt,
    required this.targetName,
    required this.imageUrl,
  });

  final DocumentReference updateRef;
  final DocumentReference targetRef;
  final bool isEvent;
  final String title;
  final String message;
  final String updateType;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final String targetName;
  final String imageUrl;
}

class _FavoriteTargetUpdates {
  const _FavoriteTargetUpdates({
    required this.updatesByTarget,
    required this.recentUpdates,
  });

  final Map<String, List<_FavoriteActiveUpdate>> updatesByTarget;
  final List<_FavoriteActiveUpdate> recentUpdates;
}

class _ActiveEventFavorite {
  const _ActiveEventFavorite({
    required this.favoriteDoc,
    required this.evento,
  });

  final QueryDocumentSnapshot<Map<String, dynamic>> favoriteDoc;
  final EventosRecord evento;
}

class _ActiveBusinessFavorite {
  const _ActiveBusinessFavorite({
    required this.favoriteDoc,
    required this.business,
  });

  final QueryDocumentSnapshot<Map<String, dynamic>> favoriteDoc;
  final ProfissionaisRecord business;
}

class _ActiveFavoritesResult {
  const _ActiveFavoritesResult({
    required this.events,
    required this.businesses,
    required this.invalidFavorites,
  });

  final List<_ActiveEventFavorite> events;
  final List<_ActiveBusinessFavorite> businesses;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> invalidFavorites;
}

class FavoritosWidget extends StatefulWidget {
  const FavoritosWidget({super.key});

  static String routeName = 'Favoritos';
  static String routePath = '/favoritos';

  @override
  State<FavoritosWidget> createState() => _FavoritosWidgetState();
}

class _FavoritosWidgetState extends State<FavoritosWidget> {
  late FavoritosModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool showEventos = true;
  bool showBusiness = true;
  final Set<String> _cleanupInProgressPaths = <String>{};
  final Set<String> _locallyHiddenActiveUpdatePaths = <String>{};
  final Set<String> _persistedHiddenActiveUpdatePaths = <String>{};
  final Set<String> _updateNotificationCleanupInProgressPaths = <String>{};
  String _lastUpdateNotificationsCleanupSignature = '';

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => FavoritosModel());
    unawaited(_loadPersistedDismissedUpdates());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  bool _isPt() =>
      FFLocalizations.of(context).languageCode.toLowerCase().startsWith('pt');

  String _t(String pt, String en) => _isPt() ? pt : en;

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
      _persistedHiddenActiveUpdatePaths
        ..clear()
        ..addAll(stored);
    });
  }

  Future<void> _persistDismissedUpdatePath(String path) async {
    _persistedHiddenActiveUpdatePaths.add(path);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _dismissedUpdatesPrefsKey(),
      _persistedHiddenActiveUpdatePaths.toList(),
    );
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

  String _typeLabel(String rawType) {
    switch (rawType.trim().toLowerCase()) {
      case 'promotion':
        return _t('Promoção', 'Promotion');
      case 'announcement':
        return _t('Novidade', 'Update');
      case 'new_batch':
        return _t('Novo lote', 'New ticket release');
      case 'price_change':
        return _t('Mudança de valor', 'Price update');
      case 'last_tickets':
        return _t('Últimos ingressos', 'Last tickets');
      case 'expiring':
        return _t('Expirando', 'Expiring');
      default:
        return _t('Atualização', 'Update');
    }
  }

  Color _updateTypeColor(String rawType) {
    switch (rawType.trim().toLowerCase()) {
      case 'promotion':
        return const Color(0xFF1B8E3E);
      case 'announcement':
        return const Color(0xFF1E88E5);
      case 'last_tickets':
        return const Color(0xFFE53935);
      case 'expiring':
        return const Color(0xFFEF6C00);
      default:
        return FlutterFlowTheme.of(context).primary;
    }
  }

  String _formatUpdateDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd MMM yy, HH:mm', 'en_US').format(date);
  }

  String _formatActiveUpdateLine({
    required bool isEvent,
    required List<_FavoriteActiveUpdate> updates,
  }) {
    if (updates.isEmpty) return '';
    final promotions = updates
        .where((item) => item.updateType.trim().toLowerCase() == 'promotion')
        .length;
    final count = updates.length;

    if (isEvent) {
      return count == 1
          ? _t('1 atualização do evento', '1 event update')
          : _t('$count atualizações do evento', '$count event updates');
    }

    if (promotions == count && count > 0) {
      return count == 1
          ? _t('1 promoção ativa', '1 active promotion')
          : _t('$count promoções ativas', '$count active promotions');
    }

    return count == 1
        ? _t('1 novidade disponível', '1 update available')
        : _t('$count novidades disponíveis', '$count updates available');
  }

  List<_UnreadFavoriteUpdate> _collectUnreadFavoriteUpdates(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final items = <_UnreadFavoriteUpdate>[];
    for (final doc in docs) {
      final data = doc.data();
      if (data['isRead'] == true) continue;
      final updateRef = data['updateRef'] as DocumentReference?;
      if (updateRef == null) continue;
      items.add(
        _UnreadFavoriteUpdate(
          doc: doc,
          updateRef: updateRef,
          title: (data['title'] ?? '').toString().trim(),
          message: (data['message'] ?? '').toString().trim(),
          updateType: (data['updateType'] ?? '').toString().trim(),
          createdAt: _asDate(data['createdAt']),
          businessRef: data['businessRef'] as DocumentReference?,
          eventRef: data['eventRef'] as DocumentReference?,
          targetName: (data['targetName'] ?? '').toString().trim(),
          imageUrl: (data['imageUrl'] ?? '').toString().trim(),
        ),
      );
    }
    items.sort((a, b) {
      final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
    return items;
  }

  Map<String, int> _countUnreadByTarget(List<_UnreadFavoriteUpdate> updates) {
    final counts = <String, int>{};
    for (final item in updates) {
      final ref = item.eventRef ?? item.businessRef;
      final path = ref?.path;
      if (path == null || path.isEmpty) continue;
      counts[path] = (counts[path] ?? 0) + 1;
    }
    return counts;
  }

  Set<String> _seenOrDismissedUpdatePaths(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final paths = <String>{};
    for (final doc in docs) {
      final data = doc.data();
      final updateRef = data['updateRef'] as DocumentReference?;
      if (updateRef == null) continue;
      if (data['isRead'] == true || data['dismissedAt'] != null) {
        paths.add(updateRef.path);
      }
    }
    return paths;
  }

  Widget _favoriteNewChip(int count) {
    if (count <= 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: const Color(0xFFE53935).withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999.0),
      ),
      child: Text(
        count > 1 ? _t('$count novas', '$count new') : _t('Novo', 'New'),
        style: FlutterFlowTheme.of(context).bodySmall.override(
              fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
              color: const Color(0xFFE53935),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.0,
              useGoogleFonts: !FlutterFlowTheme.of(context).bodySmallIsCustom,
            ),
      ),
    );
  }

  bool _matchesSelectedRegion(Map<String, dynamic> data) {
    return regionMatches(data, FFAppState().selectedRegion);
  }

  bool _isVisibleActiveUpdate(Map<String, dynamic> data) {
    if (data['isActive'] != true) return false;
    if (!_matchesSelectedRegion(data)) return false;
    final expiresAt = _asDate(data['expiresAt']);
    if (expiresAt != null && !expiresAt.isAfter(DateTime.now())) {
      return false;
    }
    return true;
  }

  Future<_FavoriteTargetUpdates> _loadActiveUpdatesForFavorites({
    required List<_ActiveEventFavorite> eventFavorites,
    required List<_ActiveBusinessFavorite> businessFavorites,
  }) async {
    final updatesByTarget = <String, List<_FavoriteActiveUpdate>>{};
    final recentUpdates = <_FavoriteActiveUpdate>[];

    Future<void> collectForTarget({
      required DocumentReference targetRef,
      required bool isEvent,
      required String targetName,
    }) async {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection('updates')
          .where(isEvent ? 'eventRef' : 'businessRef', isEqualTo: targetRef);

      final snapshot = await query.get();

      final visibleUpdates = snapshot.docs
          .where((doc) => _isVisibleActiveUpdate(doc.data()))
          .map(
            (doc) => _FavoriteActiveUpdate(
              updateRef: doc.reference,
              targetRef: targetRef,
              isEvent: isEvent,
              title: (doc.data()['title'] ?? '').toString().trim(),
              message:
                  ((doc.data()['description'] ?? doc.data()['message']) ?? '')
                      .toString()
                      .trim(),
              updateType: (doc.data()['updateType'] ?? '').toString().trim(),
              createdAt: _asDate(doc.data()['createdAt']) ??
                  _asDate(doc.data()['createdAtClient']) ??
                  _asDate(doc.data()['updatedAt']),
              expiresAt: _asDate(doc.data()['expiresAt']),
              targetName: targetName,
              imageUrl: (doc.data()['imageUrl'] ?? '').toString().trim(),
            ),
          )
          .toList()
        ..sort((a, b) {
          final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });

      if (visibleUpdates.isEmpty) return;
      updatesByTarget[targetRef.path] = visibleUpdates;
      recentUpdates.addAll(visibleUpdates);
    }

    await Future.wait([
      ...eventFavorites.map(
        (item) => collectForTarget(
          targetRef: item.evento.reference,
          isEvent: true,
          targetName: item.evento.nome.trim().isNotEmpty
              ? item.evento.nome
              : _t('Evento', 'Event'),
        ),
      ),
      ...businessFavorites.map(
        (item) => collectForTarget(
          targetRef: item.business.reference,
          isEvent: false,
          targetName: item.business.nome.trim().isNotEmpty
              ? item.business.nome
              : _t('Business', 'Business'),
        ),
      ),
    ]);

    recentUpdates.sort((a, b) {
      final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    return _FavoriteTargetUpdates(
      updatesByTarget: updatesByTarget,
      recentUpdates: recentUpdates,
    );
  }

  Future<void> _openActiveUpdate(_FavoriteActiveUpdate item) async {
    safeSetState(() {
      _locallyHiddenActiveUpdatePaths.add(item.updateRef.path);
    });
    await _persistDismissedUpdatePath(item.updateRef.path);
    await _markFavoriteUpdateAsSeen(item);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AtualizacaoDetalhesWidget(updateRef: item.updateRef),
      ),
    );
  }

  Future<void> _dismissActiveUpdate(_FavoriteActiveUpdate item) async {
    safeSetState(() {
      _locallyHiddenActiveUpdatePaths.add(item.updateRef.path);
    });
    await _persistDismissedUpdatePath(item.updateRef.path);
    await _markFavoriteUpdateAsSeen(item, dismissed: true);
  }

  Future<void> _markFavoriteUpdateAsSeen(
    _FavoriteActiveUpdate item, {
    bool dismissed = false,
  }) async {
    if (currentUserReference == null) return;
    try {
      await currentUserReference!
          .collection('update_notifications')
          .doc(item.updateRef.id)
          .set({
        'updateRef': item.updateRef,
        'businessRef': item.isEvent ? null : item.targetRef,
        'eventRef': item.isEvent ? item.targetRef : null,
        'title': item.title,
        'message': item.message,
        'updateType': item.updateType,
        'targetName': item.targetName,
        'imageUrl': item.imageUrl,
        'region': normalizeRegionSlug(FFAppState().selectedRegion),
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
        if (dismissed) 'dismissedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      appLog(
        '[Favoritos] Falha ao marcar/dismiss update ${item.updateRef.path}: $e',
      );
    }
  }

  Future<void> _openTargetUpdates(
    List<_FavoriteActiveUpdate> updates, {
    required String title,
  }) async {
    if (updates.isEmpty || !mounted) return;
    if (updates.length == 1) {
      await _openActiveUpdate(updates.first);
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (context) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18.0, 18.0, 18.0, 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: FlutterFlowTheme.of(context).titleMedium.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).titleMediumFamily,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).titleMediumIsCustom,
                      ),
                ),
                const SizedBox(height: 6.0),
                Text(
                  _t(
                    'Selecione uma novidade para ver os detalhes.',
                    'Choose an update to view details.',
                  ),
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodyMediumFamily,
                        color: FlutterFlowTheme.of(context).secondaryText,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                      ),
                ),
                const SizedBox(height: 12.0),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: updates.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8.0),
                    itemBuilder: (context, index) {
                      final item = updates[index];
                      return InkWell(
                        borderRadius: BorderRadius.circular(12.0),
                        onTap: () async {
                          Navigator.of(context).pop();
                          await _openActiveUpdate(item);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12.0),
                          decoration: BoxDecoration(
                            color:
                                FlutterFlowTheme.of(context).primaryBackground,
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _typeLabel(item.updateType),
                                      style: FlutterFlowTheme.of(context)
                                          .bodySmall
                                          .override(
                                            fontFamily:
                                                FlutterFlowTheme.of(context)
                                                    .bodySmallFamily,
                                            color: _updateTypeColor(
                                                item.updateType),
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.0,
                                            useGoogleFonts:
                                                !FlutterFlowTheme.of(context)
                                                    .bodySmallIsCustom,
                                          ),
                                    ),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      item.title.isNotEmpty
                                          ? item.title
                                          : _t('Atualização recente',
                                              'Recent update'),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            fontFamily:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMediumFamily,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.0,
                                            useGoogleFonts:
                                                !FlutterFlowTheme.of(context)
                                                    .bodyMediumIsCustom,
                                          ),
                                    ),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      _formatUpdateDate(item.createdAt),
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
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8.0),
                              Icon(
                                Icons.chevron_right_rounded,
                                color:
                                    FlutterFlowTheme.of(context).secondaryText,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _favoriteUpdatesSection(List<_FavoriteActiveUpdate> updates) {
    if (updates.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18.0),
      padding: const EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 4.0),
      decoration: AppCardStyles.highlightedCard(
        context,
        color: FlutterFlowTheme.of(context).secondaryBackground,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('Novidades dos seus favoritos', 'Updates from your favorites'),
            style: FlutterFlowTheme.of(context).titleMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                  color: FlutterFlowTheme.of(context).primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleMediumIsCustom,
                ),
          ),
          const SizedBox(height: 4.0),
          Text(
            _t(
              'Confira as atualizações recentes dos seus negócios e eventos favoritos.',
              'Check the latest updates from your favorite businesses and events.',
            ),
            style: FlutterFlowTheme.of(context).bodyMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                  color: FlutterFlowTheme.of(context).secondaryText,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                ),
          ),
          const SizedBox(height: 10.0),
          ...updates.map((item) {
            final typeColor = _updateTypeColor(item.updateType);
            final targetLabel = item.targetName.isNotEmpty
                ? item.targetName
                : item.isEvent
                    ? _t('Evento', 'Event')
                    : _t('Business', 'Business');
            return InkWell(
              onTap: () async => _openActiveUpdate(item),
              borderRadius: BorderRadius.circular(10.0),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8.0),
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).primaryBackground,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(
                    color: const Color(0xFFDFB23C),
                    width: 0.07,
                  ),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 14.0,
                      color: const Color(0x1F000000),
                      offset: const Offset(0.0, 6.0),
                    ),
                    BoxShadow(
                      blurRadius: 4.0,
                      color: const Color(0x12000000),
                      offset: const Offset(0.0, 1.5),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.imageUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10.0),
                        child: Image.network(
                          item.imageUrl,
                          width: 72.0,
                          height: 72.0,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 72.0,
                            height: 72.0,
                            color:
                                FlutterFlowTheme.of(context).primaryBackground,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: FlutterFlowTheme.of(context).secondaryText,
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        width: 72.0,
                        height: 72.0,
                        decoration: BoxDecoration(
                          color: FlutterFlowTheme.of(context).primaryBackground,
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.campaign_outlined,
                          color: FlutterFlowTheme.of(context).primary,
                        ),
                      ),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  targetLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodyMediumFamily,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodyMediumIsCustom,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 8.0),
                              Text(
                                _formatUpdateDate(item.createdAt),
                                style: FlutterFlowTheme.of(context)
                                    .bodySmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodySmallFamily,
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryText,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodySmallIsCustom,
                                    ),
                              ),
                              const SizedBox(width: 4.0),
                              InkWell(
                                onTap: () async => _dismissActiveUpdate(item),
                                borderRadius: BorderRadius.circular(999.0),
                                child: Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 18.0,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6.0),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                              vertical: 4.0,
                            ),
                            decoration: BoxDecoration(
                              color: typeColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999.0),
                            ),
                            child: Text(
                              _typeLabel(item.updateType),
                              style: FlutterFlowTheme.of(context)
                                  .bodySmall
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodySmallFamily,
                                    color: typeColor,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .bodySmallIsCustom,
                                  ),
                            ),
                          ),
                          if (item.title.isNotEmpty) ...[
                            const SizedBox(height: 8.0),
                            Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: FlutterFlowTheme.of(context)
                                  .bodyLarge
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodyLargeFamily,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .bodyLargeIsCustom,
                                  ),
                            ),
                          ],
                          const SizedBox(height: 10.0),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton.icon(
                              onPressed: () async => _openActiveUpdate(item),
                              style: TextButton.styleFrom(
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: EdgeInsets.zero,
                              ),
                              icon: Icon(
                                Icons.open_in_new_rounded,
                                size: 16.0,
                                color:
                                    FlutterFlowTheme.of(context).secondaryText,
                              ),
                              label: Text(
                                _t('Ver agora', 'View now'),
                                style: FlutterFlowTheme.of(context)
                                    .bodySmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodySmallFamily,
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryText,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodySmallIsCustom,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  DateTime? _asDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    return null;
  }

  DateTime? _readDateFromData(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final date = _asDate(data[key]);
      if (date != null) {
        return date;
      }
    }
    return null;
  }

  bool _isInvalidStatus(String status) {
    const invalidStatuses = <String>{
      'inactive',
      'cancelled',
      'canceled',
      'removed',
      'deleted',
      'expired',
      'cancel_pending',
      'cancel_scheduled',
      'pause_pending',
      'pause_scheduled',
      'rejected',
      'archived',
      'draft',
    };
    return invalidStatuses.contains(status);
  }

  bool _isActiveEvent(EventosRecord evento, DateTime now) {
    final data = evento.snapshotData;
    final status = (data['status'] ?? '').toString().toLowerCase().trim();
    final isActiveFlag = data['isActive'];

    if (isActiveFlag is bool && !isActiveFlag) {
      return false;
    }
    if (!evento.publico) {
      return false;
    }
    if (status.isNotEmpty && _isInvalidStatus(status)) {
      return false;
    }

    final endDate = _readDateFromData(data, const [
      'endDateTime',
      'archiveUntil',
      'expiresAt',
      'expirationDate',
      'expiryDate',
    ]);

    if (endDate != null && !endDate.isAfter(now)) {
      return false;
    }

    return true;
  }

  bool _isActiveBusiness(ProfissionaisRecord business) {
    final data = business.snapshotData;
    final status = (data['status'] ?? '').toString().toLowerCase().trim();
    final isActiveFlag = data['isActive'];

    if (isActiveFlag is bool && !isActiveFlag) {
      return false;
    }
    if (!business.publico) {
      return false;
    }
    if (status.isNotEmpty && _isInvalidStatus(status)) {
      return false;
    }
    return true;
  }

  void _scheduleInvalidFavoritesCleanup(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    for (final doc in docs) {
      if (_cleanupInProgressPaths.contains(doc.reference.path)) {
        continue;
      }
      _cleanupInProgressPaths.add(doc.reference.path);
      unawaited(doc.reference.delete().whenComplete(() {
        _cleanupInProgressPaths.remove(doc.reference.path);
      }));
    }
  }

  Future<_ActiveFavoritesResult> _collectActiveFavorites(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> allFavorites,
  ) async {
    final now = DateTime.now();
    final results = await Future.wait(
      allFavorites.map((favoriteDoc) async {
        try {
          final data = favoriteDoc.data();
          final type = _normalizedType(data);

          if (type == 'evento') {
            final eventRef = data['eventRef'] as DocumentReference?;
            if (eventRef == null) {
              return (
                event: null,
                business: null,
                invalid: favoriteDoc,
              );
            }

            final eventSnapshot = await eventRef.get();
            if (!eventSnapshot.exists) {
              return (
                event: null,
                business: null,
                invalid: favoriteDoc,
              );
            }

            final evento = EventosRecord.fromSnapshot(eventSnapshot);
            if (_isActiveEvent(evento, now)) {
              return (
                event: _ActiveEventFavorite(
                  favoriteDoc: favoriteDoc,
                  evento: evento,
                ),
                business: null,
                invalid: null,
              );
            }

            return (
              event: null,
              business: null,
              invalid: favoriteDoc,
            );
          }

          if (type == 'business') {
            final businessRef =
                (data['businessRef'] ?? data['profRef']) as DocumentReference?;
            if (businessRef == null) {
              return (
                event: null,
                business: null,
                invalid: favoriteDoc,
              );
            }

            final businessSnapshot = await businessRef.get();
            if (!businessSnapshot.exists) {
              return (
                event: null,
                business: null,
                invalid: favoriteDoc,
              );
            }

            final business = ProfissionaisRecord.fromSnapshot(businessSnapshot);
            if (_isActiveBusiness(business)) {
              return (
                event: null,
                business: _ActiveBusinessFavorite(
                  favoriteDoc: favoriteDoc,
                  business: business,
                ),
                invalid: null,
              );
            }

            return (
              event: null,
              business: null,
              invalid: favoriteDoc,
            );
          }

          return (
            event: null,
            business: null,
            invalid: favoriteDoc,
          );
        } catch (e) {
          appLog(
            '[Favoritos] Falha ao carregar favorito ${favoriteDoc.reference.path}: $e',
          );
          return (
            event: null,
            business: null,
            invalid: favoriteDoc,
          );
        }
      }),
    );

    final activeEvents = <_ActiveEventFavorite>[];
    final activeBusinesses = <_ActiveBusinessFavorite>[];
    final invalidFavorites = <QueryDocumentSnapshot<Map<String, dynamic>>>[];

    for (final result in results) {
      if (result.event != null) {
        activeEvents.add(result.event!);
      }
      if (result.business != null) {
        activeBusinesses.add(result.business!);
      }
      if (result.invalid != null) {
        invalidFavorites.add(result.invalid!);
      }
    }

    return _ActiveFavoritesResult(
      events: activeEvents,
      businesses: activeBusinesses,
      invalidFavorites: invalidFavorites,
    );
  }

  String _normalizedType(Map<String, dynamic> data) {
    final raw = (data['type'] ?? '').toString().toLowerCase().trim();
    if (raw == 'evento' || raw == 'evento' || raw == 'event') {
      return 'evento';
    }
    if (raw == 'business' || raw == 'profissional' || raw == 'servico') {
      return 'business';
    }

    if (data['eventRef'] is DocumentReference) {
      return 'evento';
    }
    if (data['businessRef'] is DocumentReference ||
        data['profRef'] is DocumentReference) {
      return 'business';
    }

    return '';
  }

  Widget _imageOrPlaceholder(String? imageUrl) {
    final hasImage = imageUrl != null && imageUrl.trim().isNotEmpty;

    if (hasImage) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        errorWidget: (context, _, __) => Container(
          color: FlutterFlowTheme.of(context).primaryBackground,
          alignment: Alignment.center,
          child: Icon(
            Icons.image_outlined,
            color: FlutterFlowTheme.of(context).secondaryText,
          ),
        ),
      );
    }

    return Container(
      color: FlutterFlowTheme.of(context).primaryBackground,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        color: FlutterFlowTheme.of(context).secondaryText,
      ),
    );
  }

  Widget _infoLine(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14.0,
          color: FlutterFlowTheme.of(context).secondaryText,
        ),
        const SizedBox(width: 6.0),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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

  Widget _accordionHeader({
    required String title,
    required int count,
    required bool expanded,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 10.0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: FlutterFlowTheme.of(context).titleMedium.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).titleMediumFamily,
                        color: FlutterFlowTheme.of(context).primaryText,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).titleMediumIsCustom,
                      ),
                ),
              ),
              Text(
                '$count',
                style: FlutterFlowTheme.of(context).bodyMedium.override(
                      fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                      color: FlutterFlowTheme.of(context).secondaryText,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                    ),
              ),
              const SizedBox(width: 2.0),
              Icon(
                expanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: FlutterFlowTheme.of(context).secondaryText,
                size: 24.0,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _eventCardWithUpdates(
    _ActiveEventFavorite item, {
    int unreadCount = 0,
    required List<_FavoriteActiveUpdate> activeUpdates,
  }) {
    final favoriteDoc = item.favoriteDoc;
    final evento = item.evento;

    return InkWell(
      onTap: () async {
        context.pushNamed(
          EventosDetalhesWidget.routeName,
          queryParameters: {
            'eventDetailsRef': serializeParam(
              evento.reference,
              ParamType.DocumentReference,
            ),
          }.withoutNulls,
        );
      },
      borderRadius: BorderRadius.circular(AppCardStyles.radius),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 8.0),
        constraints: const BoxConstraints(minHeight: 116.0),
        decoration: AppCardStyles.highlightedCard(
          context,
          color: FlutterFlowTheme.of(context).secondaryBackground,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 104.0,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppCardStyles.radius),
                    bottomLeft: Radius.circular(AppCardStyles.radius),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppCardStyles.radius),
                    bottomLeft: Radius.circular(AppCardStyles.radius),
                  ),
                  child: _imageOrPlaceholder(evento.imagem),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12.0, 10.0, 6.0, 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              evento.nome,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: FlutterFlowTheme.of(context)
                                  .titleMedium
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .titleMediumFamily,
                                    color: FlutterFlowTheme.of(context)
                                        .primaryText,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .titleMediumIsCustom,
                                  ),
                            ),
                          ),
                          if (unreadCount > 0) ...[
                            const SizedBox(width: 8.0),
                            _favoriteNewChip(unreadCount),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6.0),
                      _infoLine(Icons.schedule_rounded, evento.horario),
                      const SizedBox(height: 4.0),
                      _infoLine(
                        Icons.place_outlined,
                        extractNeighborhood(
                          fullAddress: evento.local,
                          extraData: evento.snapshotData,
                        ),
                      ),
                      if (activeUpdates.isNotEmpty) ...[
                        const SizedBox(height: 8.0),
                        InkWell(
                          onTap: () async => _openTargetUpdates(
                            activeUpdates,
                            title: evento.nome,
                          ),
                          borderRadius: BorderRadius.circular(999.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                              vertical: 6.0,
                            ),
                            decoration: BoxDecoration(
                              color: unreadCount > 0
                                  ? const Color(0xFFE53935)
                                      .withValues(alpha: 0.08)
                                  : FlutterFlowTheme.of(context)
                                      .primary
                                      .withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(999.0),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  unreadCount > 0
                                      ? Icons.notifications_active_rounded
                                      : Icons.campaign_outlined,
                                  size: 15.0,
                                  color: unreadCount > 0
                                      ? const Color(0xFFE53935)
                                      : FlutterFlowTheme.of(context).primary,
                                ),
                                const SizedBox(width: 6.0),
                                Flexible(
                                  child: Text(
                                    _formatActiveUpdateLine(
                                      isEvent: true,
                                      updates: activeUpdates,
                                    ),
                                    style: FlutterFlowTheme.of(context)
                                        .bodySmall
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .bodySmallFamily,
                                          color: unreadCount > 0
                                              ? const Color(0xFFE53935)
                                              : FlutterFlowTheme.of(context)
                                                  .primary,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.0,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .bodySmallIsCustom,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Container(
                width: 44.0,
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 4.0, right: 2.0),
                  child: IconButton(
                    onPressed: () async {
                      await favoriteDoc.reference.delete();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Removido dos favoritos')),
                      );
                    },
                    icon: Icon(
                      Icons.favorite,
                      color: FlutterFlowTheme.of(context).error,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _businessCardWithUpdates(
    _ActiveBusinessFavorite item, {
    int unreadCount = 0,
    required List<_FavoriteActiveUpdate> activeUpdates,
  }) {
    final favoriteDoc = item.favoriteDoc;
    final business = item.business;

    return InkWell(
      onTap: () async {
        context.pushNamed(
          SobreWidget.routeName,
          queryParameters: {
            'profRef': serializeParam(
              business.reference,
              ParamType.DocumentReference,
            ),
          }.withoutNulls,
        );
      },
      borderRadius: BorderRadius.circular(AppCardStyles.radius),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 8.0),
        constraints: const BoxConstraints(minHeight: 116.0),
        decoration: AppCardStyles.highlightedCard(
          context,
          color: FlutterFlowTheme.of(context).secondaryBackground,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 118.0,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppCardStyles.radius),
                    bottomLeft: Radius.circular(AppCardStyles.radius),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppCardStyles.radius),
                    bottomLeft: Radius.circular(AppCardStyles.radius),
                  ),
                  child: _imageOrPlaceholder(business.imagem),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12.0, 10.0, 6.0, 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              business.nome,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: FlutterFlowTheme.of(context)
                                  .titleMedium
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .titleMediumFamily,
                                    color: FlutterFlowTheme.of(context)
                                        .primaryText,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .titleMediumIsCustom,
                                  ),
                            ),
                          ),
                          if (unreadCount > 0) ...[
                            const SizedBox(width: 8.0),
                            _favoriteNewChip(unreadCount),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6.0),
                      _infoLine(
                        Icons.place_outlined,
                        extractNeighborhood(
                          fullAddress: business.local,
                          extraData: business.snapshotData,
                        ),
                      ),
                      if (activeUpdates.isNotEmpty) ...[
                        const SizedBox(height: 10.0),
                        InkWell(
                          onTap: () async => _openTargetUpdates(
                            activeUpdates,
                            title: business.nome,
                          ),
                          borderRadius: BorderRadius.circular(999.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                              vertical: 6.0,
                            ),
                            decoration: BoxDecoration(
                              color: unreadCount > 0
                                  ? const Color(0xFFE53935)
                                      .withValues(alpha: 0.08)
                                  : const Color(0xFF1B8E3E)
                                      .withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(999.0),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  unreadCount > 0
                                      ? Icons.notifications_active_rounded
                                      : Icons.campaign_outlined,
                                  size: 15.0,
                                  color: unreadCount > 0
                                      ? const Color(0xFFE53935)
                                      : const Color(0xFF1B8E3E),
                                ),
                                const SizedBox(width: 6.0),
                                Flexible(
                                  child: Text(
                                    _formatActiveUpdateLine(
                                      isEvent: false,
                                      updates: activeUpdates,
                                    ),
                                    style: FlutterFlowTheme.of(context)
                                        .bodySmall
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .bodySmallFamily,
                                          color: unreadCount > 0
                                              ? const Color(0xFFE53935)
                                              : const Color(0xFF1B8E3E),
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.0,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .bodySmallIsCustom,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Container(
                width: 44.0,
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6.0, right: 2.0),
                  child: IconButton(
                    onPressed: () async {
                      await favoriteDoc.reference.delete();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Removido dos favoritos')),
                      );
                    },
                    icon: Icon(
                      Icons.favorite,
                      color: FlutterFlowTheme.of(context).error,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptySectionMessage(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10.0, 12.0, 10.0, 6.0),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: FlutterFlowTheme.of(context).bodyMedium.override(
              fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
              color: FlutterFlowTheme.of(context).secondaryText,
              letterSpacing: 0.0,
              useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
            ),
      ),
    );
  }

  Widget _buildAccordionSection({
    required String title,
    required int count,
    required bool expanded,
    required VoidCallback onTap,
    required Widget content,
  }) {
    return Column(
      children: [
        _accordionHeader(
          title: title,
          count: count,
          expanded: expanded,
          onTap: onTap,
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(0.0, 6.0, 0.0, 0.0),
            child: content,
          ),
      ],
    );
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
          elevation: 2.0,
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
          title: Text(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Meus Favoritos',
              enText: 'My Favorites',
            ),
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).headlineMediumFamily,
                  fontSize: 22.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).headlineMediumIsCustom,
                ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          top: true,
          child: currentUserReference == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      FFLocalizations.of(context).getVariableText(
                        ptText: 'Faça login para ver seus favoritos',
                        enText: 'Log in to see your favorites',
                      ),
                      textAlign: TextAlign.center,
                      style: FlutterFlowTheme.of(context).bodyMedium,
                    ),
                  ),
                )
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: currentUserReference!
                      .collection('favorites')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      appLog(
                        '[Favoritos] favorites stream error: ${snapshot.error}',
                      );
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28.0),
                          child: Text(
                            _t(
                              'Não foi possível carregar seus favoritos agora. Tente novamente em instantes.',
                              'We could not load your favorites right now. Please try again shortly.',
                            ),
                            textAlign: TextAlign.center,
                            style: FlutterFlowTheme.of(context).bodyMedium,
                          ),
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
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

                    final allFavorites = snapshot.data!.docs;

                    return FutureBuilder<_ActiveFavoritesResult>(
                      future: _collectActiveFavorites(allFavorites).timeout(
                        const Duration(seconds: 12),
                        onTimeout: () {
                          appLog(
                            '[Favoritos] timeout while collecting active favorites.',
                          );
                          return const _ActiveFavoritesResult(
                            events: [],
                            businesses: [],
                            invalidFavorites: <QueryDocumentSnapshot<
                                Map<String, dynamic>>>[],
                          );
                        },
                      ),
                      builder: (context, filteredSnapshot) {
                        if (filteredSnapshot.hasError) {
                          return Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 28.0),
                              child: Text(
                                _t(
                                  'Não foi possível carregar seus favoritos agora. Tente novamente em instantes.',
                                  'We could not load your favorites right now. Please try again shortly.',
                                ),
                                textAlign: TextAlign.center,
                                style: FlutterFlowTheme.of(context).bodyMedium,
                              ),
                            ),
                          );
                        }
                        if (!filteredSnapshot.hasData) {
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

                        final result = filteredSnapshot.data!;
                        _scheduleInvalidFavoritesCleanup(
                            result.invalidFavorites);

                        final eventoFavorites = result.events;
                        final businessFavorites = result.businesses;

                        if (eventoFavorites.isEmpty &&
                            businessFavorites.isEmpty) {
                          return Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 28.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.favorite_border_rounded,
                                    size: 48.0,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                  ),
                                  const SizedBox(height: 12.0),
                                  Text(
                                    FFLocalizations.of(context).getVariableText(
                                      ptText: 'Você ainda não tem favoritos',
                                      enText: "You don't have favorites yet",
                                    ),
                                    textAlign: TextAlign.center,
                                    style: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .titleMediumFamily,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.0,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .titleMediumIsCustom,
                                        ),
                                  ),
                                  const SizedBox(height: 6.0),
                                  Text(
                                    FFLocalizations.of(context).getVariableText(
                                      ptText:
                                          'Salve eventos e business para encontrá-los facilmente depois.',
                                      enText:
                                          'Save events and businesses to find them easily later.',
                                    ),
                                    textAlign: TextAlign.center,
                                    style:
                                        FlutterFlowTheme.of(context).bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return FutureBuilder<_FavoriteTargetUpdates>(
                          future: _loadActiveUpdatesForFavorites(
                            eventFavorites: eventoFavorites,
                            businessFavorites: businessFavorites,
                          ),
                          builder: (context, activeUpdatesSnapshot) {
                            final activeUpdatesData =
                                activeUpdatesSnapshot.data ??
                                    const _FavoriteTargetUpdates(
                                      updatesByTarget: <String,
                                          List<_FavoriteActiveUpdate>>{},
                                      recentUpdates: <_FavoriteActiveUpdate>[],
                                    );

                            return StreamBuilder<
                                QuerySnapshot<Map<String, dynamic>>>(
                              stream: currentUserReference!
                                  .collection('update_notifications')
                                  .snapshots(),
                              builder: (context, updatesSnapshot) {
                                if (updatesSnapshot.hasError) {
                                  appLog(
                                    '[Favoritos] update_notifications stream error: ${updatesSnapshot.error}',
                                  );
                                }
                                final allUpdateNotifications =
                                    updatesSnapshot.hasData
                                        ? updatesSnapshot.data!.docs
                                        : const <QueryDocumentSnapshot<
                                            Map<String, dynamic>>>[];
                                final visibleActiveUpdatePaths =
                                    activeUpdatesData.recentUpdates
                                        .map((item) => item.updateRef.path)
                                        .toSet();
                                if (updatesSnapshot.hasData) {
                                  _maybeCleanupStaleUpdateNotifications(
                                    allUpdateNotifications,
                                  );
                                }
                                final unreadUpdates = updatesSnapshot.hasData
                                    ? _collectUnreadFavoriteUpdates(
                                        allUpdateNotifications,
                                      )
                                        .where(
                                          (item) => visibleActiveUpdatePaths
                                              .contains(item.updateRef.path),
                                        )
                                        .toList()
                                    : const <_UnreadFavoriteUpdate>[];
                                final hiddenActiveUpdatePaths =
                                    _seenOrDismissedUpdatePaths(
                                  allUpdateNotifications,
                                );
                                final unreadByTarget =
                                    _countUnreadByTarget(unreadUpdates);
                                final visibleRecentUpdates = activeUpdatesData
                                    .recentUpdates
                                    .where(
                                      (item) =>
                                          !hiddenActiveUpdatePaths
                                              .contains(item.updateRef.path) &&
                                          !_persistedHiddenActiveUpdatePaths
                                              .contains(item.updateRef.path) &&
                                          !_locallyHiddenActiveUpdatePaths
                                              .contains(item.updateRef.path),
                                    )
                                    .toList();
                                final nextAttentionCount =
                                    activeUpdatesSnapshot.hasData &&
                                            updatesSnapshot.hasData
                                        ? visibleRecentUpdates.length
                                        : null;
                                if (nextAttentionCount != null &&
                                    FFAppState().favoritesAttentionCount !=
                                        nextAttentionCount) {
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    FFAppState().update(() {
                                      FFAppState().favoritesAttentionCount =
                                          nextAttentionCount;
                                    });
                                  });
                                }

                                return ListView(
                                  padding: EdgeInsets.fromLTRB(
                                    16.0,
                                    14.0,
                                    16.0,
                                    120.0 +
                                        MediaQuery.viewPaddingOf(context)
                                            .bottom,
                                  ),
                                  children: [
                                    _favoriteUpdatesSection(
                                      visibleRecentUpdates,
                                    ),
                                    _buildAccordionSection(
                                      title: FFLocalizations.of(context)
                                          .getVariableText(
                                        ptText: 'Eventos favoritos',
                                        enText: 'Favorite events',
                                      ),
                                      count: eventoFavorites.length,
                                      expanded: showEventos,
                                      onTap: () => safeSetState(() {
                                        showEventos = !showEventos;
                                      }),
                                      content: eventoFavorites.isEmpty
                                          ? _emptySectionMessage(
                                              FFLocalizations.of(context)
                                                  .getVariableText(
                                                ptText:
                                                    'Você ainda não tem eventos favoritos',
                                                enText:
                                                    "You don't have favorite events yet",
                                              ),
                                            )
                                          : Column(
                                              children: eventoFavorites
                                                  .map(
                                                    (item) =>
                                                        _eventCardWithUpdates(
                                                      item,
                                                      unreadCount:
                                                          unreadByTarget[item
                                                                  .evento
                                                                  .reference
                                                                  .path] ??
                                                              0,
                                                      activeUpdates: activeUpdatesData
                                                                  .updatesByTarget[
                                                              item
                                                                  .evento
                                                                  .reference
                                                                  .path] ??
                                                          const <_FavoriteActiveUpdate>[],
                                                    ),
                                                  )
                                                  .toList(),
                                            ),
                                    ),
                                    const SizedBox(height: 14.0),
                                    _buildAccordionSection(
                                      title: FFLocalizations.of(context)
                                          .getVariableText(
                                        ptText: 'Serviços favoritos',
                                        enText: 'Favorite services',
                                      ),
                                      count: businessFavorites.length,
                                      expanded: showBusiness,
                                      onTap: () => safeSetState(() {
                                        showBusiness = !showBusiness;
                                      }),
                                      content: businessFavorites.isEmpty
                                          ? _emptySectionMessage(
                                              FFLocalizations.of(context)
                                                  .getVariableText(
                                                ptText:
                                                    'Você ainda não tem serviços favoritos',
                                                enText:
                                                    "You don't have favorite services yet",
                                              ),
                                            )
                                          : Column(
                                              children: businessFavorites
                                                  .map(
                                                    (item) =>
                                                        _businessCardWithUpdates(
                                                      item,
                                                      unreadCount:
                                                          unreadByTarget[item
                                                                  .business
                                                                  .reference
                                                                  .path] ??
                                                              0,
                                                      activeUpdates: activeUpdatesData
                                                                  .updatesByTarget[
                                                              item
                                                                  .business
                                                                  .reference
                                                                  .path] ??
                                                          const <_FavoriteActiveUpdate>[],
                                                    ),
                                                  )
                                                  .toList(),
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
      ),
    );
  }
}
