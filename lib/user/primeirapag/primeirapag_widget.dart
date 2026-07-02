import 'dart:async';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/cloud_functions/cloud_functions.dart';
import '/backend/stripe/stripe_mode.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/location_display_utils.dart';
import '/utils/region_utils.dart';
import '/widgets/app_network_image.dart';
import '/widgets/business_banner_frame.dart';
import '/widgets/business_banner_utils.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'primeirapag_model.dart';
export 'primeirapag_model.dart';

class PrimeirapagWidget extends StatefulWidget {
  const PrimeirapagWidget({super.key});

  static String routeName = 'Primeirapag';
  static String routePath = '/primeirapag';

  @override
  State<PrimeirapagWidget> createState() => _PrimeirapagWidgetState();
}

class _PrimeirapagWidgetState extends State<PrimeirapagWidget> {
  static const int _maxHomepageBannersPerRegion = 4;
  static const Duration _bannerAutoSlideInterval = Duration(seconds: 10);

  late PrimeirapagModel _model;
  final PageController _bannerPageController = PageController();

  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _hidePaymentAttentionBanner = false;
  bool _hideRejectedRequestsBanner = false;
  bool _paymentAttentionSyncInFlight = false;
  String? _lastPaymentAttentionSyncBusinessId;
  Timer? _bannerAutoSlideTimer;
  int _bannerCarouselIndex = 0;
  int _bannerCarouselItemCount = 0;
  String _bannerCarouselRegionKey = '';
  String _bannerCarouselSignature = '';

  String get _selectedRegionSlug =>
      normalizeRegionSlug(FFAppState().selectedRegion);

  String get _selectedRegionLabel => regionLabelFromSlug(_selectedRegionSlug);

  String _t(String pt, String en) =>
      FFLocalizations.of(context).getVariableText(ptText: pt, enText: en);

  bool _isPublicEventStatus(String? raw) {
    final status = (raw ?? '').trim().toLowerCase();
    return status == 'active' ||
        status == 'approved' ||
        status == 'approved_pending_activation';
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

  DateTime _toLocalDateTime(DateTime value) =>
      value.isUtc ? value.toLocal() : value;

  DateTime? _eventHomepagePriorityDate(Map<String, dynamic> data) {
    return (data['homepageStartDateTime'] is DateTime)
        ? _toLocalDateTime(data['homepageStartDateTime'] as DateTime)
        : (data['homepageStartDateTime'] is Timestamp)
            ? (data['homepageStartDateTime'] as Timestamp).toDate()
            : (data['homepageStartDate'] is DateTime)
                ? _toLocalDateTime(data['homepageStartDate'] as DateTime)
                : (data['homepageStartDate'] is Timestamp)
                    ? (data['homepageStartDate'] as Timestamp).toDate()
                    : (data['updatedAt'] is DateTime)
                        ? _toLocalDateTime(data['updatedAt'] as DateTime)
                        : (data['updatedAt'] is Timestamp)
                            ? (data['updatedAt'] as Timestamp).toDate()
                            : null;
  }

  DateTime? _eventStartDateTime(EventosRecord event) {
    final start = event.startDateTime;
    if (start != null) return _toLocalDateTime(start);

    final raw = event.data.trim();
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) return _toLocalDateTime(parsed);

    final ddMmYyyy = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$');
    final m1 = ddMmYyyy.firstMatch(raw);
    if (m1 != null) {
      final day = int.tryParse(m1.group(1)!);
      final month = int.tryParse(m1.group(2)!);
      final year = int.tryParse(m1.group(3)!);
      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }

    final yyyyMmDd = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$');
    final m2 = yyyyMmDd.firstMatch(raw);
    if (m2 != null) {
      final year = int.tryParse(m2.group(1)!);
      final month = int.tryParse(m2.group(2)!);
      final day = int.tryParse(m2.group(3)!);
      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }

    return null;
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

  DateTime? _eventEndDateTime(EventosRecord event) {
    final end = event.endDateTime;
    if (end != null) return _toLocalDateTime(end);

    final start = _eventStartDateTime(event);
    if (start == null) return null;

    final endRaw = (event.snapshotData['endHorario'] ?? '').toString();
    final endTime = _parseTimeOfDay(endRaw);
    if (endTime != null) {
      final candidate = DateTime(
        start.year,
        start.month,
        start.day,
        endTime.hour,
        endTime.minute,
      );
      if (candidate.isAfter(start)) return candidate;
      return candidate.add(const Duration(days: 1));
    }

    return start.add(const Duration(hours: 1));
  }

  bool _isEventNotExpired(EventosRecord event) {
    final end = _eventEndDateTime(event);
    if (end == null) return false;
    return end.isAfter(DateTime.now());
  }

  DateTime? _requestDateTime(dynamic value) {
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

  bool _isFeaturedEventRequest(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    if (type == 'highlight_normal') {
      return data['eventRef'] is DocumentReference;
    }
    if (type == 'highlight_request') {
      final highlightType =
          (data['highlightType'] ?? data['homepageType'] ?? '')
              .toString()
              .toLowerCase()
              .trim();
      return highlightType == 'normal' && data['eventRef'] is DocumentReference;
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

  bool _isFeaturedEventRequestLive(Map<String, dynamic> data) {
    final status = (data['status'] ?? '').toString().toLowerCase().trim();
    if (!_isFeaturedRequestStatusVisible(status)) return false;
    final start = _requestDateTime(data['startDateTime']) ??
        _requestDateTime(data['startDate']);
    final end = _requestDateTime(data['effectiveEndDateTime']) ??
        _requestDateTime(data['cancelledAt']) ??
        _requestDateTime(data['completedAt']) ??
        _requestDateTime(data['endDateTime']) ??
        _requestDateTime(data['endDate']);
    final now = DateTime.now();
    if (start != null && start.isAfter(now)) return false;
    if (end != null && !end.isAfter(now)) return false;
    return true;
  }

  int _featuredRequestQueuePosition(Map<String, dynamic> data) {
    final raw = data['queuePosition'];
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw.trim()) ?? 9999999;
    return 9999999;
  }

  Future<List<EventosRecord>> _resolveFeaturedEventsFromRequests(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) async {
    final filtered = docs.where((doc) {
      final data = doc.data();
      return _isFeaturedEventRequest(data) &&
          regionMatches(data, _selectedRegionSlug) &&
          _isFeaturedEventRequestLive(data);
    }).toList()
      ..sort((a, b) {
        final queueCompare = _featuredRequestQueuePosition(a.data())
            .compareTo(_featuredRequestQueuePosition(b.data()));
        if (queueCompare != 0) return queueCompare;
        final aStart = _requestDateTime(a.data()['startDateTime']) ??
            _requestDateTime(a.data()['startDate']);
        final bStart = _requestDateTime(b.data()['startDateTime']) ??
            _requestDateTime(b.data()['startDate']);
        if (aStart == null && bStart == null) return 0;
        if (aStart == null) return 1;
        if (bStart == null) return -1;
        return aStart.compareTo(bStart);
      });

    final seenPaths = <String>{};
    final results = <EventosRecord>[];

    for (final doc in filtered) {
      final eventRef = doc.data()['eventRef'];
      if (eventRef is! DocumentReference || !seenPaths.add(eventRef.path)) {
        continue;
      }
      final snapshot = await eventRef.get();
      if (!snapshot.exists) continue;
      final event = EventosRecord.fromSnapshot(snapshot);
      final status = (event.snapshotData['status'] ?? '').toString();
      if (!_isPublicEventStatus(status)) continue;
      if (!_isEventNotExpired(event)) continue;
      if (!regionMatches(event.snapshotData, _selectedRegionSlug)) continue;
      results.add(event);
      if (results.length >= 5) break;
    }

    return results;
  }

  bool _isFeaturedBusinessRequest(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    if (type == 'highlight_normal') {
      return data['businessRef'] is DocumentReference;
    }
    if (type == 'highlight_request') {
      final highlightType =
          (data['highlightType'] ?? data['homepageType'] ?? '')
              .toString()
              .toLowerCase()
              .trim();
      return highlightType == 'normal' &&
          data['businessRef'] is DocumentReference;
    }
    return false;
  }

  Future<List<ProfissionaisRecord>> _resolveFeaturedBusinessesFromRequests(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) async {
    final filtered = docs.where((doc) {
      final data = doc.data();
      return _isFeaturedBusinessRequest(data) &&
          regionMatches(data, _selectedRegionSlug) &&
          _isFeaturedEventRequestLive(data);
    }).toList()
      ..sort((a, b) {
        final queueCompare = _featuredRequestQueuePosition(a.data())
            .compareTo(_featuredRequestQueuePosition(b.data()));
        if (queueCompare != 0) return queueCompare;
        final aStart = _requestDateTime(a.data()['startDateTime']) ??
            _requestDateTime(a.data()['startDate']);
        final bStart = _requestDateTime(b.data()['startDateTime']) ??
            _requestDateTime(b.data()['startDate']);
        if (aStart == null && bStart == null) return 0;
        if (aStart == null) return 1;
        if (bStart == null) return -1;
        return aStart.compareTo(bStart);
      });

    final seenPaths = <String>{};
    final results = <ProfissionaisRecord>[];

    for (final doc in filtered) {
      final businessRef = doc.data()['businessRef'];
      if (businessRef is! DocumentReference ||
          !seenPaths.add(businessRef.path)) {
        continue;
      }
      final snapshot = await businessRef.get();
      if (!snapshot.exists) continue;
      final business = ProfissionaisRecord.fromSnapshot(snapshot);
      final status = business.snapshotData['status'] as String?;
      if (!(business.publico && isPublicBusinessStatus(status))) continue;
      results.add(business);
      if (results.length >= 5) break;
    }

    return results;
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PrimeirapagModel());
    if (currentUserReference != null &&
        FFAppState().selectedRegion.trim().isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await FFAppState().syncSelectedRegionFromUser();
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _bannerAutoSlideTimer?.cancel();
    _bannerPageController.dispose();
    _model.dispose();
    super.dispose();
  }

  void _syncBannerCarousel({
    required String regionKey,
    required int itemCount,
    required String bannerSignature,
  }) {
    final shouldReset = _bannerCarouselRegionKey != regionKey ||
        _bannerCarouselSignature != bannerSignature ||
        (_bannerCarouselItemCount > 0 && _bannerCarouselIndex >= itemCount);
    _bannerCarouselRegionKey = regionKey;
    _bannerCarouselItemCount = itemCount;
    _bannerCarouselSignature = bannerSignature;

    if (itemCount <= 1) {
      _bannerAutoSlideTimer?.cancel();
      _bannerAutoSlideTimer = null;
      if (_bannerCarouselIndex != 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          safeSetState(() => _bannerCarouselIndex = 0);
        });
      }
      return;
    }

    if (!shouldReset && (_bannerAutoSlideTimer?.isActive ?? false)) {
      return;
    }

    if (shouldReset) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_bannerPageController.hasClients) {
          _bannerPageController.jumpToPage(0);
        }
        safeSetState(() => _bannerCarouselIndex = 0);
      });
    }

    _bannerAutoSlideTimer?.cancel();
    _bannerAutoSlideTimer = Timer.periodic(_bannerAutoSlideInterval, (_) {
      if (!mounted || !_bannerPageController.hasClients || itemCount <= 1) {
        return;
      }
      final nextPage = (_bannerCarouselIndex + 1) % itemCount;
      _bannerPageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _pickRegion() async {
    final options = selectableRegionOptions;
    final previewOptions = previewRegionOptions;
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: FlutterFlowTheme.of(context).alternate,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _t('Escolha sua região', 'Choose your region'),
                style: FlutterFlowTheme.of(context).titleMedium.override(
                      fontFamily:
                          FlutterFlowTheme.of(context).titleMediumFamily,
                      fontWeight: FontWeight.w700,
                      color: FlutterFlowTheme.of(context).primaryText,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).titleMediumIsCustom,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                _t(
                  'Sydney está disponível agora. Outras regiões chegam em breve.',
                  'Sydney is available now. More regions are coming soon.',
                ),
                style: FlutterFlowTheme.of(context).bodySmall,
              ),
              const SizedBox(height: 14),
              ...options.map(
                (option) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () => Navigator.of(sheetContext).pop(option.slug),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: _selectedRegionSlug == option.slug
                            ? FlutterFlowTheme.of(context)
                                .primary
                                .withValues(alpha: 0.10)
                            : FlutterFlowTheme.of(context).primaryBackground,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _selectedRegionSlug == option.slug
                              ? FlutterFlowTheme.of(context).primary
                              : Colors.transparent,
                          width: _selectedRegionSlug == option.slug ? 1.4 : 1.0,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x11000000),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option.label,
                              style: FlutterFlowTheme.of(context)
                                  .bodyLarge
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodyLargeFamily,
                                    fontWeight: FontWeight.w600,
                                    color: _selectedRegionSlug == option.slug
                                        ? FlutterFlowTheme.of(context).primary
                                        : FlutterFlowTheme.of(context)
                                            .primaryText,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .bodyLargeIsCustom,
                                  ),
                            ),
                          ),
                          Icon(
                            _selectedRegionSlug == option.slug
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: _selectedRegionSlug == option.slug
                                ? FlutterFlowTheme.of(context).primary
                                : FlutterFlowTheme.of(context).secondaryText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (previewOptions.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  _t('Próximas regiões', 'Upcoming regions'),
                  style: FlutterFlowTheme.of(context).titleSmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).titleSmallFamily,
                        fontWeight: FontWeight.w700,
                        color: FlutterFlowTheme.of(context).secondaryText,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).titleSmallIsCustom,
                      ),
                ),
                const SizedBox(height: 10),
                ...previewOptions.map(
                  (option) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).primaryBackground,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x11000000),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option.label,
                              style: FlutterFlowTheme.of(context)
                                  .bodyLarge
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodyLargeFamily,
                                    fontWeight: FontWeight.w600,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .bodyLargeIsCustom,
                                  ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: FlutterFlowTheme.of(context)
                                  .primary
                                  .withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _t('Em breve', 'Coming soon'),
                              style: FlutterFlowTheme.of(context)
                                  .bodySmall
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodySmallFamily,
                                    fontWeight: FontWeight.w700,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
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
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (selected == null || selected.trim().isEmpty) return;
    await FFAppState().setSelectedRegion(selected);
  }

  double _businessNameFontSize(String name) {
    final length = name.trim().length;
    if (length >= 28) return 12.0;
    if (length >= 22) return 13.0;
    if (length >= 16) return 14.0;
    return 15.0;
  }

  static const double _listingCardRadius = 10.0;
  static const double _listingImageHeight = 104.0;
  static const double _listingCardWidth = 136.0;
  static const double _listingCardHeight = 150.0;
  static const double _homeBannerHeight = 210.0;

  BoxDecoration _listingCardDecoration(BuildContext context) {
    return BoxDecoration(
      color: FlutterFlowTheme.of(context).secondaryBackground,
      borderRadius: BorderRadius.circular(_listingCardRadius),
      border: Border.all(
        color: const Color(0xFFDFB23C),
        width: 0.07,
      ),
      boxShadow: const [
        BoxShadow(
          blurRadius: 8.0,
          color: Color(0x567A7A7A),
          offset: Offset(0.0, 2.0),
        ),
      ],
    );
  }

  Future<void> _toggleFavoriteBusiness(
      DocumentReference profRef, bool isFavorited) async {
    if (currentUserReference == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Faça login para salvar favoritos.',
              enText: 'Log in to save favorites.',
            ),
          ),
        ),
      );
      return;
    }

    final favRef =
        currentUserReference!.collection('favorites').doc(profRef.id);

    try {
      if (isFavorited) {
        await favRef.delete();
      } else {
        await favRef.set({
          'type': 'business',
          'businessRef': profRef,
          'profRef': profRef,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao favoritar: $e')),
      );
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFavorited ? 'Removido dos favoritos' : 'Adicionado aos favoritos',
        ),
      ),
    );
  }

  Widget _sectionHeader({
    required String title,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 14.0, 16.0, 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: FlutterFlowTheme.of(context).headlineSmall.override(
                  fontFamily: FlutterFlowTheme.of(context).headlineSmallFamily,
                  color: FlutterFlowTheme.of(context).primaryText,
                  fontWeight: FontWeight.w700,
                  fontSize: 16.0,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).headlineSmallIsCustom,
                ),
          ),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8.0),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 4.0,
                vertical: 6.0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _t('Ver mais', 'See more'),
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).bodyMediumFamily,
                          color: const Color(0xFF8F98A3),
                          fontSize: 14.0,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                        ),
                  ),
                  const SizedBox(width: 2.0),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: const Color(0xFF8F98A3),
                    size: 20.0,
                    weight: 700.0,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatEventDateTime(EventosRecord evento) {
    final rawDate = evento.data.trim();
    final rawTime = evento.horario.trim();
    DateTime? parseDate(String value) {
      final text = value.trim();
      if (text.isEmpty) return null;
      final iso = DateTime.tryParse(text);
      if (iso != null) return iso;

      final ddMmYyyy = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$');
      final m1 = ddMmYyyy.firstMatch(text);
      if (m1 != null) {
        final day = int.tryParse(m1.group(1)!);
        final month = int.tryParse(m1.group(2)!);
        final year = int.tryParse(m1.group(3)!);
        if (day != null && month != null && year != null) {
          return DateTime(year, month, day);
        }
      }

      final yyyyMmDd = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$');
      final m2 = yyyyMmDd.firstMatch(text);
      if (m2 != null) {
        final year = int.tryParse(m2.group(1)!);
        final month = int.tryParse(m2.group(2)!);
        final day = int.tryParse(m2.group(3)!);
        if (day != null && month != null && year != null) {
          return DateTime(year, month, day);
        }
      }
      return null;
    }

    TimeOfDay? parseStartTime(String value) {
      final text = value.trim();
      if (text.isEmpty) return null;

      final firstChunk = text.split(RegExp(r'\s*[-–]\s*')).first.trim();
      final twelve = RegExp(
        r'^(\d{1,2}):(\d{2})\s?(AM|PM)$',
        caseSensitive: false,
      ).firstMatch(firstChunk);
      if (twelve != null) {
        final h = int.tryParse(twelve.group(1)!);
        final m = int.tryParse(twelve.group(2)!);
        final suffix = (twelve.group(3) ?? '').toUpperCase();
        if (h == null || m == null || h < 1 || h > 12 || m < 0 || m > 59) {
          return null;
        }
        var hour24 = h % 12;
        if (suffix == 'PM') hour24 += 12;
        return TimeOfDay(hour: hour24, minute: m);
      }

      final twentyFour = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(firstChunk);
      if (twentyFour != null) {
        final h = int.tryParse(twentyFour.group(1)!);
        final m = int.tryParse(twentyFour.group(2)!);
        if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
          return null;
        }
        return TimeOfDay(hour: h, minute: m);
      }

      return null;
    }

    final parsedDate = parseDate(rawDate);
    final parsedStartTime = parseStartTime(rawTime);

    final dateLabel = parsedDate != null
        ? DateFormat('dd MMM', 'en_US').format(parsedDate)
        : rawDate;
    String? timeLabel;
    if (parsedStartTime != null) {
      final hour12 = ((parsedStartTime.hour + 11) % 12) + 1;
      final minute = parsedStartTime.minute.toString().padLeft(2, '0');
      final suffix = parsedStartTime.hour >= 12 ? 'PM' : 'AM';
      timeLabel = '$hour12:$minute $suffix';
    } else if (rawTime.isNotEmpty) {
      timeLabel = rawTime;
    }

    if (dateLabel.trim().isNotEmpty &&
        timeLabel != null &&
        timeLabel.isNotEmpty) {
      return '$dateLabel • $timeLabel';
    }
    if (dateLabel.trim().isNotEmpty) return dateLabel;
    if (timeLabel != null && timeLabel.isNotEmpty) return timeLabel;
    return _t('Em breve', 'Coming soon');
  }

  Widget _bannerSection() {
    DateTime? toDate(dynamic value) {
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

    int queuePosition(Map<String, dynamic> data) {
      final raw = data['queuePosition'];
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      if (raw is String) {
        return int.tryParse(raw.trim()) ?? 9999999;
      }
      return 9999999;
    }

    String imageUrlFromRequest(Map<String, dynamic> data) {
      final creative = (data['creativeImageUrl'] ?? '').toString().trim();
      if (creative.isNotEmpty) return creative;
      final uploaded = (data['uploadedPromoImage'] ?? '').toString().trim();
      if (uploaded.isNotEmpty) return uploaded;
      return '';
    }

    Widget buildBannerImage({
      required String imageUrl,
      required Map<String, dynamic> bannerData,
      VoidCallback? onTap,
    }) {
      final offsetX = ((bannerData['creativeOffsetX'] as num?) ?? 0).toDouble();
      final offsetY = ((bannerData['creativeOffsetY'] as num?) ?? 0).toDouble();
      final scale = clampBusinessBannerScale(
        ((bannerData['creativeScale'] as num?) ?? 1).toDouble(),
      );

      final child = Container(
        width: double.infinity,
        height: _homeBannerHeight,
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              blurRadius: 12.0,
              color: Color(0x16000000),
              offset: Offset(0.0, 4.0),
            ),
          ],
        ),
        child: BusinessBannerFrame(
          imageProvider: NetworkImage(imageUrl),
          offsetX: offsetX,
          offsetY: offsetY,
          scale: scale,
          aspectRatio: MediaQuery.sizeOf(context).width / _homeBannerHeight,
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
        ),
      );

      if (onTap == null) return child;
      return InkWell(onTap: onTap, child: child);
    }

    Future<void> openBannerTarget(Map<String, dynamic> data) async {
      final businessRef = data['businessRef'];
      if (businessRef is DocumentReference) {
        context.pushNamed(
          SobreWidget.routeName,
          queryParameters: {
            'profRef': serializeParam(
              businessRef,
              ParamType.DocumentReference,
            ),
          }.withoutNulls,
          extra: <String, dynamic>{
            kTransitionInfoKey: TransitionInfo(
              hasTransition: true,
              transitionType: PageTransitionType.scale,
              alignment: Alignment.bottomCenter,
              duration: const Duration(milliseconds: 450),
            ),
          },
        );
        return;
      }

      final eventRef = data['eventRef'];
      if (eventRef is DocumentReference) {
        context.pushNamed(
          EventosDetalhesWidget.routeName,
          queryParameters: {
            'eventDetailsRef': serializeParam(
              eventRef,
              ParamType.DocumentReference,
            ),
          }.withoutNulls,
        );
      }
    }

    Widget fallbackLegacyBanner() {
      return StreamBuilder<List<Banner1Record>>(
        stream: queryBanner1Record(singleRecord: true),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const SizedBox.shrink();
          }
          final banner = snapshot.data!.first;
          return buildBannerImage(
            imageUrl: banner.imagem,
            bannerData: const <String, dynamic>{},
          );
        },
      );
    }

    String normalizedBannerStatus(Map<String, dynamic> data) {
      return (data['status'] ?? '').toString().toLowerCase().trim();
    }

    DateTime? bannerStartDate(Map<String, dynamic> data) {
      return toDate(data['startDateTime']) ?? toDate(data['startDate']);
    }

    DateTime? bannerEndDate(Map<String, dynamic> data) {
      return toDate(data['effectiveEndDateTime']) ??
          toDate(data['cancelledAt']) ??
          toDate(data['completedAt']) ??
          toDate(data['endDateTime']) ??
          toDate(data['endDate']);
    }

    bool isBannerLiveNow(Map<String, dynamic> data) {
      final startDate = bannerStartDate(data);
      final endDate = bannerEndDate(data);
      if (startDate == null || endDate == null) return false;
      final now = DateTime.now();
      return !startDate.isAfter(now) && endDate.isAfter(now);
    }

    bool isBannerRequestActive(Map<String, dynamic> data) {
      final status = normalizedBannerStatus(data);
      return {
            'active',
            'approved',
            'approved_pending_activation',
          }.contains(status) ||
          ({
                'scheduled',
                'pause_scheduled',
                'cancel_scheduled',
              }.contains(status) &&
              isBannerLiveNow(data));
    }

    bool isBannerRequestType(Map<String, dynamic> data) {
      final type = (data['type'] ?? '').toString().toLowerCase().trim();
      if (type == 'highlight_banner') return true;
      if (type == 'highlight_request') {
        final highlightType =
            (data['highlightType'] ?? data['homepageType'] ?? '')
                .toString()
                .toLowerCase()
                .trim();
        return highlightType == 'banner';
      }
      return false;
    }

    List<QueryDocumentSnapshot<Map<String, dynamic>>> pickActiveBanners(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    ) {
      final now = DateTime.now();
      final candidates = docs.where((doc) {
        final data = doc.data();
        if (!isBannerRequestActive(data)) return false;
        final startDate = bannerStartDate(data);
        final endDate = bannerEndDate(data);
        if (startDate != null && startDate.isAfter(now)) return false;
        if (endDate != null && !endDate.isAfter(now)) return false;
        return true;
      }).toList();

      candidates.sort((a, b) {
        final queueCompare =
            queuePosition(a.data()).compareTo(queuePosition(b.data()));
        if (queueCompare != 0) return queueCompare;
        final aStart = bannerStartDate(a.data());
        final bStart = bannerStartDate(b.data());
        if (aStart == null && bStart != null) return 1;
        if (aStart != null && bStart == null) return -1;
        if (aStart != null && bStart != null) {
          final startCompare = aStart.compareTo(bStart);
          if (startCompare != 0) return startCompare;
        }
        final aCreated = toDate(a.data()['createdAt']);
        final bCreated = toDate(b.data()['createdAt']);
        if (aCreated == null && bCreated == null) return 0;
        if (aCreated == null) return 1;
        if (bCreated == null) return -1;
        return aCreated.compareTo(bCreated);
      });

      return candidates.take(_maxHomepageBannersPerRegion).toList();
    }

    Map<String, dynamic> resolveBannerDisplayData(Map<String, dynamic> data) {
      final resolved = <String, dynamic>{...data};
      final creativeImage = imageUrlFromRequest(data);
      if (creativeImage.isNotEmpty) {
        resolved['creativeImageUrl'] = creativeImage;
      } else {
        final fallbackImage = (data['homepageCreativeImage'] ??
                data['bannerImageUrl'] ??
                data['imagem'] ??
                data['Imagem'] ??
                '')
            .toString()
            .trim();
        if (fallbackImage.isNotEmpty) {
          resolved['creativeImageUrl'] = fallbackImage;
        }
      }
      return resolved;
    }

    Future<Map<String, dynamic>> enrichBannerDisplayData(
      Map<String, dynamic> data,
    ) async {
      final resolved = resolveBannerDisplayData(data);
      if (imageUrlFromRequest(resolved).isNotEmpty) {
        return resolved;
      }

      final businessRef = resolved['businessRef'];
      if (businessRef is DocumentReference) {
        final snapshot = await businessRef.get();
        final businessData = snapshot.data();
        if (snapshot.exists && businessData is Map<String, dynamic>) {
          final fallbackImage = (businessData['homepageCreativeImage'] ??
                  businessData['uploadedPromoImage'] ??
                  businessData['bannerImageUrl'] ??
                  businessData['imagem'] ??
                  businessData['Imagem'] ??
                  '')
              .toString()
              .trim();
          if (fallbackImage.isNotEmpty) {
            resolved['creativeImageUrl'] = fallbackImage;
          }
          resolved.putIfAbsent(
            'creativeOffsetX',
            () =>
                businessData['creativeOffsetX'] ??
                businessData['bannerOffsetX'],
          );
          resolved.putIfAbsent(
            'creativeOffsetY',
            () =>
                businessData['creativeOffsetY'] ??
                businessData['bannerOffsetY'],
          );
          resolved.putIfAbsent(
            'creativeScale',
            () => businessData['creativeScale'] ?? businessData['bannerScale'],
          );
        }
      }

      final eventRef = resolved['eventRef'];
      if (imageUrlFromRequest(resolved).isEmpty &&
          eventRef is DocumentReference) {
        final snapshot = await eventRef.get();
        final eventData = snapshot.data();
        if (snapshot.exists && eventData is Map<String, dynamic>) {
          final fallbackImage = (eventData['homepageCreativeImage'] ??
                  eventData['uploadedPromoImage'] ??
                  eventData['imagem'] ??
                  eventData['Imagem'] ??
                  '')
              .toString()
              .trim();
          if (fallbackImage.isNotEmpty) {
            resolved['creativeImageUrl'] = fallbackImage;
          }
          resolved.putIfAbsent(
            'creativeOffsetX',
            () => eventData['creativeOffsetX'],
          );
          resolved.putIfAbsent(
            'creativeOffsetY',
            () => eventData['creativeOffsetY'],
          );
          resolved.putIfAbsent(
            'creativeScale',
            () => eventData['creativeScale'],
          );
        }
      }

      return resolved;
    }

    Widget buildBannerTile(Map<String, dynamic> data) {
      final bannerImage = imageUrlFromRequest(data);
      return buildBannerImage(
        imageUrl: bannerImage,
        bannerData: data,
        onTap: () async => openBannerTarget(data),
      );
    }

    Widget buildCarouselFromDocs(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    ) {
      final candidateBanners = pickActiveBanners(
        docs.where((doc) {
          final data = doc.data();
          return isBannerRequestType(data) &&
              regionMatches(data, _selectedRegionSlug);
        }).toList(),
      );
      if (candidateBanners.isEmpty) {
        return fallbackLegacyBanner();
      }

      return FutureBuilder<List<Map<String, dynamic>>>(
        future: Future.wait(
          candidateBanners.map((doc) async {
            final enriched = await enrichBannerDisplayData(doc.data());
            return <String, dynamic>{
              ...enriched,
              '__bannerRequestId': doc.id,
            };
          }),
        ),
        builder: (context, enrichedSnapshot) {
          if (!enrichedSnapshot.hasData) {
            return SizedBox(
              height: _homeBannerHeight,
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          final selectedBanners = enrichedSnapshot.data!
              .where((item) => imageUrlFromRequest(item).isNotEmpty)
              .toList();
          if (selectedBanners.isEmpty) {
            return fallbackLegacyBanner();
          }

          _syncBannerCarousel(
            regionKey: _selectedRegionSlug,
            itemCount: selectedBanners.length,
            bannerSignature: selectedBanners
                .map((item) => (item['__bannerRequestId'] ?? '').toString())
                .join('|'),
          );

          if (selectedBanners.length == 1) {
            return buildBannerTile(selectedBanners.first);
          }

          return Column(
            children: [
              SizedBox(
                height: _homeBannerHeight,
                child: PageView.builder(
                  controller: _bannerPageController,
                  itemCount: selectedBanners.length,
                  onPageChanged: (index) {
                    if (_bannerCarouselIndex == index) return;
                    safeSetState(() => _bannerCarouselIndex = index);
                  },
                  itemBuilder: (context, index) {
                    return buildBannerTile(selectedBanners[index]);
                  },
                ),
              ),
              const SizedBox(height: 10.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(selectedBanners.length, (index) {
                  final isActive = index == _bannerCarouselIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    width: isActive ? 18.0 : 8.0,
                    height: 8.0,
                    decoration: BoxDecoration(
                      color: isActive
                          ? FlutterFlowTheme.of(context).primary
                          : FlutterFlowTheme.of(context)
                              .secondaryText
                              .withValues(alpha: 0.30),
                      borderRadius: BorderRadius.circular(999.0),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('admin_requests')
          .where('type', isEqualTo: 'highlight_banner')
          .snapshots(),
      builder: (context, bannerSnapshot) {
        if (!bannerSnapshot.hasData) {
          return fallbackLegacyBanner();
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('admin_requests')
              .where('type', isEqualTo: 'highlight_request')
              .snapshots(),
          builder: (context, legacySnapshot) {
            final mergedDocs = <QueryDocumentSnapshot<Map<String, dynamic>>>[
              ...bannerSnapshot.data!.docs,
              if (legacySnapshot.hasData) ...legacySnapshot.data!.docs,
            ];
            return buildCarouselFromDocs(mergedDocs);
          },
        );
      },
    );
  }

  Widget _paymentAttentionTopBanner() {
    if (currentUserReference == null || _hidePaymentAttentionBanner) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<List<ProfissionaisRecord>>(
      stream: queryProfissionaisRecord(
        queryBuilder: (profissionaisRecord) => profissionaisRecord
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
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final affectedBusiness = snapshot.data!.first;

        final businessId = affectedBusiness.reference.id;
        if (!_paymentAttentionSyncInFlight &&
            _lastPaymentAttentionSyncBusinessId != businessId) {
          _paymentAttentionSyncInFlight = true;
          _lastPaymentAttentionSyncBusinessId = businessId;
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            try {
              final response = await makeCloudCall(
                'syncBusinessSubscriptionAfterPortal',
                {
                  'businessRefPath': affectedBusiness.reference.path,
                  'isProd': stripeIsProdMode(),
                },
              );
              final stillPending = response['paymentAttention'] == true;
              if (!mounted) return;
              setState(() {
                _paymentAttentionSyncInFlight = false;
                if (!stillPending) {
                  _hidePaymentAttentionBanner = true;
                }
              });
            } catch (_) {
              if (!mounted) return;
              setState(() => _paymentAttentionSyncInFlight = false);
            }
          });
        }

        Future<void> goToAffectedBusiness() async {
          context.pushNamed(
            GerenciarAnuncioBusinessWidget.routeName,
            queryParameters: {
              'businessRef': serializeParam(
                affectedBusiness.reference,
                ParamType.DocumentReference,
              ),
            }.withoutNulls,
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(0.0, 12.0, 0.0, 10.0),
          child: InkWell(
            onTap: goToAffectedBusiness,
            borderRadius: BorderRadius.circular(16.0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16.0, 14.0, 16.0, 14.0),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4F5),
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(
                  color: const Color(0xFFF7CDD2),
                  width: 1.0,
                ),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 10.0,
                    color: Color(0x10000000),
                    offset: Offset(0.0, 4.0),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36.0,
                    height: 36.0,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE6E9),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      size: 22.0,
                      color: Color(0xFFCB2B4A),
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('Atualizar pagamento', 'Update payment'),
                          style: FlutterFlowTheme.of(context)
                              .titleSmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleSmallFamily,
                                color: FlutterFlowTheme.of(context).primaryText,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleSmallIsCustom,
                              ),
                        ),
                        const SizedBox(height: 6.0),
                        Text(
                          _t(
                            'Seu anúncio foi pausado devido a uma falha na cobrança. Atualize o pagamento para reativá-lo.',
                            'Your listing was paused due to a billing failure. Update payment to reactivate it.',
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
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 42.0,
                                child: ElevatedButton(
                                  onPressed: goToAffectedBusiness,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFCB2B4A),
                                    foregroundColor: Colors.white,
                                    elevation: 4.0,
                                    shadowColor: const Color(0x55CB2B4A),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.0),
                                    ),
                                  ),
                                  child: Text(
                                    _t('Atualizar agora', 'Update now'),
                                    style: FlutterFlowTheme.of(context)
                                        .labelMedium
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .labelMediumFamily,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.0,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .labelMediumIsCustom,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10.0),
                            Expanded(
                              child: SizedBox(
                                height: 42.0,
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (!mounted) return;
                                    setState(() =>
                                        _hidePaymentAttentionBanner = true);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFF3F6FB),
                                    foregroundColor: const Color(0xFF334155),
                                    elevation: 2.0,
                                    shadowColor: const Color(0x1A1E293B),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.0),
                                      side: const BorderSide(
                                        color: Color(0xFFCBD5E1),
                                        width: 1.0,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.schedule_rounded,
                                        size: 16.0,
                                        color: Color(0xFF334155),
                                      ),
                                      const SizedBox(width: 6.0),
                                      Text(
                                        _t('Ver Depois', 'See later'),
                                        style: FlutterFlowTheme.of(context)
                                            .labelMedium
                                            .override(
                                              fontFamily:
                                                  FlutterFlowTheme.of(context)
                                                      .labelMediumFamily,
                                              color: const Color(0xFF334155),
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.0,
                                              useGoogleFonts:
                                                  !FlutterFlowTheme.of(context)
                                                      .labelMediumIsCustom,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  DateTime? _requestSortDate(Map<String, dynamic> data) {
    DateTime? toDate(dynamic value) {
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

    return toDate(data['reviewedAt']) ??
        toDate(data['updatedAt']) ??
        toDate(data['createdAt']);
  }

  String _requestContextKey(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    final businessRef = data['businessRef'];
    final eventRef = data['eventRef'];
    final target = businessRef is DocumentReference
        ? businessRef.path
        : eventRef is DocumentReference
            ? eventRef.path
            : 'global';
    return '$target::${type.isEmpty ? 'generic' : type}';
  }

  bool _isActionableRejection(Map<String, dynamic> data) {
    final status = (data['status'] ?? '').toString().toLowerCase().trim();
    final adminMessage = (data['adminMessage'] ?? '').toString().trim();
    final requiresResubmission = data['requiresResubmission'] == true;
    final seenByUser = data['seenByUser'] == true;
    return status == 'rejected' &&
        adminMessage.isNotEmpty &&
        requiresResubmission &&
        !seenByUser;
  }

  Future<void> _markRequestAsSeen(DocumentReference requestRef) async {
    try {
      await requestRef.update({
        'seenByUser': true,
        'userSeenAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Não bloqueia o fluxo se a marcação falhar.
    }
  }

  DocumentReference? _requestTargetRef(Map<String, dynamic> data) {
    final eventRef = data['eventRef'];
    if (eventRef is DocumentReference) return eventRef;
    final businessRef = data['businessRef'];
    if (businessRef is DocumentReference) return businessRef;
    return null;
  }

  bool _isObsoleteRejectedTarget(Map<String, dynamic> targetData) {
    final status = (targetData['status'] ?? '').toString().toLowerCase().trim();
    if (status == 'deleted' || status == 'archived') {
      return true;
    }

    final ownerRef = targetData['userRef'] ?? targetData['userref'];
    if (currentUserReference != null &&
        ownerRef is DocumentReference &&
        ownerRef.path != currentUserReference!.path) {
      return true;
    }

    return false;
  }

  Future<bool> _shouldShowRejectedBannerForRequest(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final data = doc.data();
    if (!_isActionableRejection(data)) return false;

    final targetRef = _requestTargetRef(data);
    if (targetRef == null) {
      await _markRequestAsSeen(doc.reference);
      return false;
    }

    final targetSnapshot = await targetRef.get();
    if (!targetSnapshot.exists) {
      await _markRequestAsSeen(doc.reference);
      return false;
    }

    final targetData = targetSnapshot.data();
    if (targetData is Map<String, dynamic>) {
      if (_isObsoleteRejectedTarget(targetData)) {
        await _markRequestAsSeen(doc.reference);
        return false;
      }
    }

    return true;
  }

  Future<QueryDocumentSnapshot<Map<String, dynamic>>?>
      _resolveVisibleRejectedBannerRequest(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) async {
    for (final doc in docs) {
      if (await _shouldShowRejectedBannerForRequest(doc)) {
        return doc;
      }
    }
    return null;
  }

  Future<void> _openRejectedRequestReview(
    QueryDocumentSnapshot<Map<String, dynamic>> requestDoc,
  ) async {
    final data = requestDoc.data();
    final targetRef = _requestTargetRef(data);

    if (targetRef == null) {
      await _markRequestAsSeen(requestDoc.reference);
      if (!mounted) return;
      setState(() => _hideRejectedRequestsBanner = true);
      return;
    }

    final targetSnapshot = await targetRef.get();
    if (!targetSnapshot.exists) {
      await _markRequestAsSeen(requestDoc.reference);
      if (!mounted) return;
      setState(() => _hideRejectedRequestsBanner = true);
      return;
    }

    final targetData = targetSnapshot.data();
    if (targetData is Map<String, dynamic> &&
        _isObsoleteRejectedTarget(targetData)) {
      await _markRequestAsSeen(requestDoc.reference);
      if (!mounted) return;
      setState(() => _hideRejectedRequestsBanner = true);
      return;
    }

    await _markRequestAsSeen(requestDoc.reference);
    if (!mounted) return;

    context.pushNamed(
      DetalhesSolicitacaoWidget.routeName,
      queryParameters: {
        'requestRef': serializeParam(
          requestDoc.reference,
          ParamType.DocumentReference,
        ),
      }.withoutNulls,
    );
  }

  Widget _rejectedRequestsTopBanner() {
    if (currentUserReference == null || _hideRejectedRequestsBanner) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('admin_requests')
          .where('userRef', isEqualTo: currentUserReference)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final latestByContext =
            <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
        for (final doc in snapshot.data!.docs) {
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

        final docs = latestByContext.values
            .where((doc) => _isActionableRejection(doc.data()))
            .toList();
        if (docs.isEmpty) return const SizedBox.shrink();

        docs.sort((a, b) {
          final ad = _requestSortDate(a.data());
          final bd = _requestSortDate(b.data());
          if (ad == null && bd == null) return 0;
          if (ad == null) return 1;
          if (bd == null) return -1;
          return bd.compareTo(ad);
        });

        return FutureBuilder<QueryDocumentSnapshot<Map<String, dynamic>>?>(
          future: _resolveVisibleRejectedBannerRequest(docs),
          builder: (context, validationSnapshot) {
            if (validationSnapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox.shrink();
            }
            final latest = validationSnapshot.data;
            if (latest == null) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(0.0, 12.0, 0.0, 10.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16.0, 14.0, 16.0, 14.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4F5),
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(
                    color: const Color(0xFFF7CDD2),
                    width: 1.0,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 10.0,
                      color: Color(0x10000000),
                      offset: Offset(0.0, 4.0),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36.0,
                      height: 36.0,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE6E9),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: const Icon(
                        Icons.notification_important_outlined,
                        size: 22.0,
                        color: Color(0xFFCB2B4A),
                      ),
                    ),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _t('Solicitação rejeitada', 'Request rejected'),
                            style: FlutterFlowTheme.of(context)
                                .titleSmall
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .titleSmallFamily,
                                  color:
                                      FlutterFlowTheme.of(context).primaryText,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .titleSmallIsCustom,
                                ),
                          ),
                          const SizedBox(height: 6.0),
                          Text(
                            _t(
                              'Você tem solicitações com retorno do administrador. Revise as correções necessárias para reenviar.',
                              'You have requests with admin feedback. Review the required changes before resubmitting.',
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
                          const SizedBox(height: 10.0),
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 42.0,
                                  child: ElevatedButton(
                                    onPressed: () => _openRejectedRequestReview(
                                      latest,
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFCB2B4A),
                                      foregroundColor: Colors.white,
                                      elevation: 4.0,
                                      shadowColor: const Color(0x55CB2B4A),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                      ),
                                    ),
                                    child: Text(
                                      _t('Checar agora', 'Review now'),
                                      style: FlutterFlowTheme.of(context)
                                          .labelMedium
                                          .override(
                                            fontFamily:
                                                FlutterFlowTheme.of(context)
                                                    .labelMediumFamily,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.0,
                                            useGoogleFonts:
                                                !FlutterFlowTheme.of(context)
                                                    .labelMediumIsCustom,
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10.0),
                              Expanded(
                                child: SizedBox(
                                  height: 42.0,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      if (!mounted) return;
                                      setState(() =>
                                          _hideRejectedRequestsBanner = true);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFF3F6FB),
                                      foregroundColor: const Color(0xFF334155),
                                      elevation: 2.0,
                                      shadowColor: const Color(0x1A1E293B),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        side: const BorderSide(
                                          color: Color(0xFFCBD5E1),
                                          width: 1.0,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.schedule_rounded,
                                          size: 16.0,
                                          color: Color(0xFF334155),
                                        ),
                                        const SizedBox(width: 6.0),
                                        Text(
                                          _t('Ver depois', 'See later'),
                                          style: FlutterFlowTheme.of(context)
                                              .labelMedium
                                              .override(
                                                fontFamily:
                                                    FlutterFlowTheme.of(context)
                                                        .labelMediumFamily,
                                                color: const Color(0xFF334155),
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.0,
                                                useGoogleFonts:
                                                    !FlutterFlowTheme.of(
                                                            context)
                                                        .labelMediumIsCustom,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _serviceCard(ProfissionaisRecord item) {
    return Padding(
      padding: const EdgeInsets.only(left: 6.0, right: 2.0, bottom: 6.0),
      child: InkWell(
        onTap: () async {
          context.pushNamed(
            SobreWidget.routeName,
            queryParameters: {
              'profRef': serializeParam(
                item.reference,
                ParamType.DocumentReference,
              ),
            }.withoutNulls,
            extra: <String, dynamic>{
              kTransitionInfoKey: TransitionInfo(
                hasTransition: true,
                transitionType: PageTransitionType.scale,
                alignment: Alignment.bottomCenter,
                duration: const Duration(milliseconds: 450),
              ),
            },
          );
        },
        borderRadius: BorderRadius.circular(_listingCardRadius),
        child: Container(
          width: _listingCardWidth,
          height: _listingCardHeight,
          decoration: _listingCardDecoration(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 6.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                StreamBuilder(
                  stream: currentUserReference == null
                      ? const Stream.empty()
                      : currentUserReference!
                          .collection('favorites')
                          .doc(item.reference.id)
                          .snapshots(),
                  builder: (context, favoriteSnapshot) {
                    final isFavorited = favoriteSnapshot.data?.exists ?? false;

                    return ClipRRect(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(_listingCardRadius),
                      ),
                      child: Stack(
                        children: [
                          AppNetworkImage(
                            imageUrl: valueOrDefault<String>(
                              item.imagem,
                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/meu-b-r3-gbrhfx/assets/i33t7mwwd2tq/turismo-de-bem-estar_(1).jpeg',
                            ),
                            width: _listingCardWidth,
                            height: _listingImageHeight,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            cacheScale: 4.0,
                            filterQuality: FilterQuality.high,
                          ),
                          Positioned(
                            top: 7.0,
                            right: 7.0,
                            child: InkWell(
                              onTap: () async {
                                await _toggleFavoriteBusiness(
                                    item.reference, isFavorited);
                              },
                              borderRadius: BorderRadius.circular(999.0),
                              child: Container(
                                width: 28.0,
                                height: 28.0,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isFavorited
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: 16.0,
                                  color: isFavorited
                                      ? Colors.red
                                      : FlutterFlowTheme.of(context).primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8.0),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          item.nome,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: FlutterFlowTheme.of(context)
                              .titleMedium
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleMediumFamily,
                                color: FlutterFlowTheme.of(context).primaryText,
                                fontWeight: FontWeight.w600,
                                fontSize: _businessNameFontSize(item.nome),
                                lineHeight: 1.15,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleMediumIsCustom,
                              ),
                        ),
                        const SizedBox(height: 6.0),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10.0,
                            vertical: 5.0,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDEEE8),
                            borderRadius: BorderRadius.circular(999.0),
                          ),
                          child: Text(
                            item.categoria,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FlutterFlowTheme.of(context)
                                .bodySmall
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .bodySmallFamily,
                                  color:
                                      FlutterFlowTheme.of(context).primaryText,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .bodySmallIsCustom,
                                ),
                          ),
                        ),
                        const SizedBox(height: 7.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              item.online
                                  ? Icons.language_rounded
                                  : Icons.place_outlined,
                              size: 15.0,
                              color: FlutterFlowTheme.of(context).secondaryText,
                            ),
                            const SizedBox(width: 4.0),
                            Flexible(
                              child: Text(
                                item.online
                                    ? 'Online'
                                    : extractNeighborhood(
                                        fullAddress: item.local,
                                        extraData: item.snapshotData,
                                      ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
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
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _eventCard(EventosRecord item) {
    return Padding(
      padding: const EdgeInsets.only(left: 6.0, right: 2.0, bottom: 6.0),
      child: InkWell(
        onTap: () async {
          context.pushNamed(
            EventosDetalhesWidget.routeName,
            queryParameters: {
              'eventDetailsRef': serializeParam(
                item.reference,
                ParamType.DocumentReference,
              ),
            }.withoutNulls,
          );
        },
        borderRadius: BorderRadius.circular(_listingCardRadius),
        child: Container(
          width: _listingCardWidth,
          height: _listingCardHeight,
          decoration: _listingCardDecoration(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 6.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                StreamBuilder(
                  stream: currentUserReference == null
                      ? const Stream.empty()
                      : currentUserReference!
                          .collection('event_reminders')
                          .doc(item.reference.id)
                          .snapshots(),
                  builder: (context, reminderSnapshot) {
                    final reminderData =
                        reminderSnapshot.data?.data() as Map<String, dynamic>?;
                    final hasActiveReminder =
                        (reminderData?['isActive'] as bool?) ?? false;

                    return ClipRRect(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(_listingCardRadius),
                      ),
                      child: Stack(
                        children: [
                          AppNetworkImage(
                            imageUrl: valueOrDefault<String>(
                              item.imagem,
                              'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/meu-b-r3-gbrhfx/assets/cpiig9cxxzq1/festa-antes-formatura-scaled-1_(1).jpeg',
                            ),
                            width: _listingCardWidth,
                            height: _listingImageHeight,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            cacheScale: 4.0,
                            filterQuality: FilterQuality.high,
                          ),
                          Positioned(
                            top: 7.0,
                            right: 7.0,
                            child: InkWell(
                              onTap: () async {
                                context.pushNamed(
                                  EventosDetalhesWidget.routeName,
                                  queryParameters: {
                                    'eventDetailsRef': serializeParam(
                                      item.reference,
                                      ParamType.DocumentReference,
                                    ),
                                  }.withoutNulls,
                                );
                              },
                              borderRadius: BorderRadius.circular(999.0),
                              child: Container(
                                width: 28.0,
                                height: 28.0,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  hasActiveReminder
                                      ? Icons.notifications_active
                                      : Icons.notifications_none_outlined,
                                  size: 16.0,
                                  color: hasActiveReminder
                                      ? FlutterFlowTheme.of(context).success
                                      : FlutterFlowTheme.of(context).primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8.0),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          item.nome,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: FlutterFlowTheme.of(context)
                              .titleMedium
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleMediumFamily,
                                color: FlutterFlowTheme.of(context).primaryText,
                                fontWeight: FontWeight.w600,
                                fontSize: _businessNameFontSize(item.nome),
                                lineHeight: 1.15,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleMediumIsCustom,
                              ),
                        ),
                        const SizedBox(height: 6.0),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10.0,
                            vertical: 5.0,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDEEE8),
                            borderRadius: BorderRadius.circular(999.0),
                          ),
                          child: Text(
                            _formatEventDateTime(item),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FlutterFlowTheme.of(context)
                                .bodySmall
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .bodySmallFamily,
                                  color:
                                      FlutterFlowTheme.of(context).primaryText,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .bodySmallIsCustom,
                                ),
                          ),
                        ),
                        const SizedBox(height: 7.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.place_outlined,
                              size: 15.0,
                              color: FlutterFlowTheme.of(context).secondaryText,
                            ),
                            const SizedBox(width: 4.0),
                            Flexible(
                              child: Text(
                                extractNeighborhood(
                                  fullAddress: item.local,
                                  extraData: item.snapshotData,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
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
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: SafeArea(
          top: true,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 60.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: InkWell(
                      onTap: _pickRegion,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 2, vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 18,
                              color: FlutterFlowTheme.of(context).primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _selectedRegionLabel,
                              style: FlutterFlowTheme.of(context).bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _rejectedRequestsTopBanner(),
                  _paymentAttentionTopBanner(),
                  _bannerSection(),
                  _sectionHeader(
                    title: FFLocalizations.of(context).getVariableText(
                      ptText: 'Descubra agora',
                      enText: 'Discover now',
                    ),
                    onTap: () {
                      context.pushNamed(
                        CategoriasWidget.routeName,
                        extra: <String, dynamic>{
                          kTransitionInfoKey: TransitionInfo(
                            hasTransition: true,
                            transitionType: PageTransitionType.rightToLeft,
                          ),
                        },
                      );
                    },
                  ),
                  SizedBox(
                    height: 206.0,
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('admin_requests')
                          .where('type', isEqualTo: 'highlight_normal')
                          .snapshots(),
                      builder: (context, requestSnapshot) {
                        Widget buildLegacyBusinessFallback() {
                          return StreamBuilder<List<ProfissionaisRecord>>(
                            stream: queryProfissionaisRecord(
                              queryBuilder: (profissionaisRecord) =>
                                  profissionaisRecord.where(
                                'publico',
                                isEqualTo: true,
                              ),
                              limit: 100,
                            ),
                            builder: (context, snapshot) {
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

                              final items = List<ProfissionaisRecord>.from(
                                snapshot.data!,
                              ).where((e) {
                                final status =
                                    e.snapshotData['status'] as String?;
                                if (!(e.publico &&
                                    isPublicBusinessStatus(status))) {
                                  return false;
                                }
                                if (!_isHomepageBusinessVisible(
                                    e.snapshotData)) {
                                  return false;
                                }
                                return regionMatches(
                                    e.snapshotData, _selectedRegionSlug);
                              }).toList()
                                ..sort((a, b) {
                                  final aDate = _eventHomepagePriorityDate(
                                      a.snapshotData);
                                  final bDate = _eventHomepagePriorityDate(
                                      b.snapshotData);
                                  if (aDate == null && bDate == null) return 0;
                                  if (aDate == null) return 1;
                                  if (bDate == null) return -1;
                                  return bDate.compareTo(aDate);
                                });
                              final visibleItems = items.take(5).toList();

                              if (visibleItems.isEmpty) {
                                return const SizedBox.shrink();
                              }

                              return ListView.builder(
                                scrollDirection: Axis.horizontal,
                                primary: false,
                                physics: const ClampingScrollPhysics(),
                                padding: const EdgeInsets.only(right: 8.0),
                                itemCount: visibleItems.length,
                                itemBuilder: (context, index) {
                                  return _serviceCard(visibleItems[index]);
                                },
                              );
                            },
                          );
                        }

                        if (!requestSnapshot.hasData) {
                          return buildLegacyBusinessFallback();
                        }

                        return StreamBuilder<
                            QuerySnapshot<Map<String, dynamic>>>(
                          stream: FirebaseFirestore.instance
                              .collection('admin_requests')
                              .where('type', isEqualTo: 'highlight_request')
                              .snapshots(),
                          builder: (context, legacyRequestSnapshot) {
                            final mergedDocs =
                                <QueryDocumentSnapshot<Map<String, dynamic>>>[
                              ...requestSnapshot.data!.docs,
                              if (legacyRequestSnapshot.hasData)
                                ...legacyRequestSnapshot.data!.docs,
                            ];

                            return FutureBuilder<List<ProfissionaisRecord>>(
                              future: _resolveFeaturedBusinessesFromRequests(
                                mergedDocs,
                              ),
                              builder: (context, featuredSnapshot) {
                                if (!featuredSnapshot.hasData) {
                                  return Center(
                                    child: SizedBox(
                                      width: 40.0,
                                      height: 40.0,
                                      child: CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          FlutterFlowTheme.of(context).primary,
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                final requestItems = featuredSnapshot.data!;
                                if (requestItems.isEmpty) {
                                  return buildLegacyBusinessFallback();
                                }

                                return ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  primary: false,
                                  physics: const ClampingScrollPhysics(),
                                  padding: const EdgeInsets.only(right: 8.0),
                                  itemCount: requestItems.length,
                                  itemBuilder: (context, index) {
                                    return _serviceCard(requestItems[index]);
                                  },
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  _sectionHeader(
                    title: FFLocalizations.of(context).getVariableText(
                      ptText: 'Eventos em destaque',
                      enText: 'Featured events',
                    ),
                    onTap: () {
                      context.pushNamed(
                        EventoslistWidget.routeName,
                        extra: <String, dynamic>{
                          kTransitionInfoKey: TransitionInfo(
                            hasTransition: true,
                            transitionType: PageTransitionType.rightToLeft,
                          ),
                        },
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20.0),
                    child: SizedBox(
                      height: 206.0,
                      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: FirebaseFirestore.instance
                            .collection('admin_requests')
                            .where('type', isEqualTo: 'highlight_normal')
                            .snapshots(),
                        builder: (context, requestSnapshot) {
                          Widget buildLegacyFallback() {
                            return StreamBuilder<List<EventosRecord>>(
                              stream: queryEventosRecord(
                                limit: 150,
                              ),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return Center(
                                    child: SizedBox(
                                      width: 40.0,
                                      height: 40.0,
                                      child: CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          FlutterFlowTheme.of(context).primary,
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                final items = List<EventosRecord>.from(
                                  snapshot.data!,
                                ).where((e) {
                                  final status =
                                      (e.snapshotData['status'] ?? '')
                                          .toString()
                                          .toLowerCase()
                                          .trim();
                                  if (!_isPublicEventStatus(status)) {
                                    return false;
                                  }
                                  if (!_isHomepageEventVisible(
                                      e.snapshotData)) {
                                    return false;
                                  }
                                  if (!_isEventNotExpired(e)) {
                                    return false;
                                  }
                                  return regionMatches(
                                      e.snapshotData, _selectedRegionSlug);
                                }).toList()
                                  ..sort((a, b) {
                                    final aDate = _eventHomepagePriorityDate(
                                        a.snapshotData);
                                    final bDate = _eventHomepagePriorityDate(
                                        b.snapshotData);
                                    if (aDate == null && bDate == null)
                                      return 0;
                                    if (aDate == null) return 1;
                                    if (bDate == null) return -1;
                                    return bDate.compareTo(aDate);
                                  });
                                final visibleItems = items.take(5).toList();

                                if (visibleItems.isEmpty) {
                                  return const SizedBox.shrink();
                                }

                                return ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  primary: false,
                                  physics: const ClampingScrollPhysics(),
                                  padding: const EdgeInsets.only(right: 8.0),
                                  itemCount: visibleItems.length,
                                  itemBuilder: (context, index) {
                                    return _eventCard(visibleItems[index]);
                                  },
                                );
                              },
                            );
                          }

                          if (!requestSnapshot.hasData) {
                            return buildLegacyFallback();
                          }

                          return StreamBuilder<
                              QuerySnapshot<Map<String, dynamic>>>(
                            stream: FirebaseFirestore.instance
                                .collection('admin_requests')
                                .where('type', isEqualTo: 'highlight_request')
                                .snapshots(),
                            builder: (context, legacyRequestSnapshot) {
                              final mergedDocs =
                                  <QueryDocumentSnapshot<Map<String, dynamic>>>[
                                ...requestSnapshot.data!.docs,
                                if (legacyRequestSnapshot.hasData)
                                  ...legacyRequestSnapshot.data!.docs,
                              ];

                              return FutureBuilder<List<EventosRecord>>(
                                future: _resolveFeaturedEventsFromRequests(
                                  mergedDocs,
                                ),
                                builder: (context, featuredSnapshot) {
                                  if (!featuredSnapshot.hasData) {
                                    return Center(
                                      child: SizedBox(
                                        width: 40.0,
                                        height: 40.0,
                                        child: CircularProgressIndicator(
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            FlutterFlowTheme.of(context)
                                                .primary,
                                          ),
                                        ),
                                      ),
                                    );
                                  }

                                  final requestItems = featuredSnapshot.data!;
                                  if (requestItems.isEmpty) {
                                    return buildLegacyFallback();
                                  }

                                  return ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    primary: false,
                                    physics: const ClampingScrollPhysics(),
                                    padding: const EdgeInsets.only(right: 8.0),
                                    itemCount: requestItems.length,
                                    itemBuilder: (context, index) {
                                      return _eventCard(requestItems[index]);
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
