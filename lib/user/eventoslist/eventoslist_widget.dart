import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/utils/region_utils.dart';
import '/widgets/app_network_image.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'eventoslist_model.dart';
export 'eventoslist_model.dart';

class EventoslistWidget extends StatefulWidget {
  const EventoslistWidget({super.key});

  static String routeName = 'eventoslist';
  static String routePath = '/eventoslist';

  @override
  State<EventoslistWidget> createState() => _EventoslistWidgetState();
}

class _EventoslistWidgetState extends State<EventoslistWidget> {
  late EventoslistModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EventoslistModel());

    _searchController.addListener(() {
      safeSetState(() {
        _searchText = _searchController.text.trim().toLowerCase();
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _model.dispose();
    super.dispose();
  }

  bool _matchesSearch(EventosRecord event) {
    if (_searchText.isEmpty) return true;

    final nome = event.nome.toLowerCase();
    final descricao = event.descricao.toLowerCase();
    final palavras = event.palavraschave.toLowerCase();
    final local = event.local.toLowerCase();
    final data = event.data.toLowerCase();

    return nome.contains(_searchText) ||
        descricao.contains(_searchText) ||
        palavras.contains(_searchText) ||
        local.contains(_searchText) ||
        data.contains(_searchText);
  }

  DateTime? _tryParseEventDate(String raw) {
    final text = raw.trim();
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

  DateTime _toLocalDateTime(DateTime value) =>
      value.isUtc ? value.toLocal() : value;

  DateTime? _resolveEventStartDateTime(EventosRecord event) {
    final start = event.startDateTime;
    if (start != null) return _toLocalDateTime(start);

    final date = _tryParseEventDate(event.data);
    if (date == null) return null;

    final startTime = _parseTimeOfDay(event.horario);
    if (startTime == null) return DateTime(date.year, date.month, date.day);

    return DateTime(
      date.year,
      date.month,
      date.day,
      startTime.hour,
      startTime.minute,
    );
  }

  DateTime? _resolveEventEndDateTime(EventosRecord event) {
    final end = event.endDateTime;
    if (end != null) return _toLocalDateTime(end);

    final start = _resolveEventStartDateTime(event);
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

      // Event that crosses midnight without explicit end date.
      return candidate.add(const Duration(days: 1));
    }

    // Fallback for legacy records: treat as one-hour event.
    return start.add(const Duration(hours: 1));
  }

  bool _isEventActive(EventosRecord event, DateTime now) {
    final endDateTime = _resolveEventEndDateTime(event);
    if (endDateTime == null) return false;
    return endDateTime.isAfter(now);
  }

  DateTime? _resolveEventDate(EventosRecord event) {
    return _resolveEventStartDateTime(event);
  }

  bool _isWithinCurrentWeekWindow(EventosRecord event, DateTime now) {
    if (!_isEventActive(event, now)) return false;

    final start = _resolveEventStartDateTime(event);
    final end = _resolveEventEndDateTime(event);
    if (start == null || end == null) return false;

    final today = DateTime(now.year, now.month, now.day);
    final startDay = DateTime(start.year, start.month, start.day);
    if (startDay.isBefore(today)) return false;

    final weekEndDay = today.add(const Duration(days: 6));
    final weekEnd = DateTime(
      weekEndDay.year,
      weekEndDay.month,
      weekEndDay.day,
      23,
      59,
      59,
      999,
    );

    // Any overlap between event range and this week window.
    return end.isAfter(now) && !start.isAfter(weekEnd);
  }

  bool _isAfterCurrentWeekWindow(EventosRecord event, DateTime now) {
    if (!_isEventActive(event, now)) return false;

    final start = _resolveEventStartDateTime(event);
    if (start == null) return false;
    final today = DateTime(now.year, now.month, now.day);
    final weekEnd = today.add(const Duration(days: 6));
    return DateTime(start.year, start.month, start.day).isAfter(weekEnd);
  }

  String _weekdayPt(DateTime date) {
    final isEn = FFAppState().selectedLanguage == 'en';
    if (isEn) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[date.weekday - 1];
    }
    const days = [
      'Seg',
      'Ter',
      'Qua',
      'Qui',
      'Sex',
      'Sáb',
      'Dom',
    ];
    return days[date.weekday - 1];
  }

  String _monthPt(DateTime date) {
    final isEn = FFAppState().selectedLanguage == 'en';
    if (isEn) {
      const months = [
        'JAN',
        'FEB',
        'MAR',
        'APR',
        'MAY',
        'JUN',
        'JUL',
        'AUG',
        'SEP',
        'OCT',
        'NOV',
        'DEC',
      ];
      return months[date.month - 1];
    }
    const months = [
      'JAN',
      'FEV',
      'MAR',
      'ABR',
      'MAI',
      'JUN',
      'JUL',
      'AGO',
      'SET',
      'OUT',
      'NOV',
      'DEZ',
    ];
    return months[date.month - 1];
  }

  String _timeBadgeText(EventosRecord event) {
    final date = _resolveEventDate(event);
    final horario = event.horario.trim();

    if (date == null) {
      return horario.isNotEmpty
          ? horario
          : FFLocalizations.of(context).getVariableText(
              ptText: 'Data a confirmar',
              enText: 'Date to be confirmed',
            );
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDay = DateTime(date.year, date.month, date.day);
    final diff = eventDay.difference(today).inDays;

    String label;
    if (diff == 0) {
      label = FFLocalizations.of(context).getVariableText(
        ptText: 'Hoje',
        enText: 'Today',
      );
    } else if (diff == 1) {
      label = FFLocalizations.of(context).getVariableText(
        ptText: 'Amanhã',
        enText: 'Tomorrow',
      );
    } else if (diff >= 0 && diff <= 6) {
      label = _weekdayPt(date);
    } else {
      label = '${date.day} ${_monthPt(date)}';
    }

    return horario.isNotEmpty ? '$label · $horario' : label;
  }

  Future<void> _shareEvent(EventosRecord event) async {
    final t = FFLocalizations.of(context);
    final parts = <String>[
      t.getVariableText(
        ptText: 'Confira este evento no meuBR:',
        enText: 'Check out this event on meuBR:',
      ),
      event.nome,
      if (event.horario.trim().isNotEmpty)
        '${t.getVariableText(ptText: 'Horário', enText: 'Time')}: ${event.horario}',
      if (event.local.trim().isNotEmpty)
        '${t.getVariableText(ptText: 'Local', enText: 'Location')}: ${event.local}',
      if (event.descricao.trim().isNotEmpty) event.descricao,
      if (event.site.trim().isNotEmpty) event.site,
    ];

    await SharePlus.instance.share(
      ShareParams(text: parts.join('\n')),
    );
  }

  Widget _buildSearchBar() {
    final t = FFLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 8.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: const [
            BoxShadow(
              blurRadius: 8.0,
              color: Color(0x12000000),
              offset: Offset(0.0, 3.0),
            ),
          ],
        ),
        child: TextFormField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: t.getVariableText(
              ptText: 'Buscar eventos',
              enText: 'Search events',
            ),
            prefixIcon: Icon(
              Icons.search,
              color: FlutterFlowTheme.of(context).secondaryText,
            ),
            suffixIcon: _searchText.isNotEmpty
                ? InkWell(
                    onTap: () {
                      _searchController.clear();
                      safeSetState(() => _searchText = '');
                    },
                    child: Icon(
                      Icons.close,
                      color: FlutterFlowTheme.of(context).secondaryText,
                    ),
                  )
                : null,
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(16.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(16.0),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(16.0),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(16.0),
            ),
            filled: true,
            fillColor: FlutterFlowTheme.of(context).secondaryBackground,
          ),
          style: FlutterFlowTheme.of(context).bodyMedium,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 14.0, 16.0, 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                  color: FlutterFlowTheme.of(context).primaryText,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleLargeIsCustom,
                ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4.0),
            Text(
              subtitle,
              style: FlutterFlowTheme.of(context).bodySmall.override(
                    fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                    color: FlutterFlowTheme.of(context).secondaryText,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).bodySmallIsCustom,
                  ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEventCard(EventosRecord event, {bool highlightWeek = false}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 14.0),
      child: InkWell(
        splashColor: Colors.transparent,
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onTap: () async {
          context.pushNamed(
            EventosDetalhesWidget.routeName,
            queryParameters: {
              'eventDetailsRef': serializeParam(
                event.reference,
                ParamType.DocumentReference,
              ),
            }.withoutNulls,
          );
        },
        child: Container(
          height: 132.0,
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).secondaryBackground,
            borderRadius: BorderRadius.circular(10.0),
            boxShadow: const [
              BoxShadow(
                blurRadius: 8.0,
                color: Color(0x567A7A7A),
                offset: Offset(0.0, 2.0),
              ),
            ],
            border: Border.all(
              color: const Color(0xFFDFB23C),
              width: 0.07,
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 120.0,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10.0),
                      bottomLeft: Radius.circular(10.0),
                    ),
                    color: FlutterFlowTheme.of(context).primaryBackground,
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10.0),
                      bottomLeft: Radius.circular(10.0),
                    ),
                    child: event.imagem.isNotEmpty
                        ? AppNetworkImage(
                            imageUrl: event.imagem,
                            width: 120.0,
                            fit: BoxFit.cover,
                          )
                        : Icon(
                            Icons.image_outlined,
                            color: FlutterFlowTheme.of(context).secondaryText,
                            size: 32.0,
                          ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14.0, 1.0, 14.0, 8.0),
                    child: StreamBuilder(
                      stream: currentUserReference == null
                          ? const Stream.empty()
                          : currentUserReference!
                              .collection('event_reminders')
                              .doc(event.reference.id)
                              .snapshots(),
                      builder: (context, reminderSnapshot) {
                        final reminderData = reminderSnapshot.data?.data()
                            as Map<String, dynamic>?;
                        final hasActiveReminder =
                            (reminderData?['isActive'] as bool?) ?? false;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () async {
                                        context.pushNamed(
                                          EventosDetalhesWidget.routeName,
                                          queryParameters: {
                                            'eventDetailsRef': serializeParam(
                                              event.reference,
                                              ParamType.DocumentReference,
                                            ),
                                          }.withoutNulls,
                                        );
                                      },
                                      borderRadius:
                                          BorderRadius.circular(999.0),
                                      child: Padding(
                                        padding: const EdgeInsets.all(2.0),
                                        child: Icon(
                                          hasActiveReminder
                                              ? Icons.notifications_active
                                              : Icons
                                                  .notifications_none_outlined,
                                          size: 22.0,
                                          color: hasActiveReminder
                                              ? FlutterFlowTheme.of(context)
                                                  .success
                                              : FlutterFlowTheme.of(context)
                                                  .primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8.0),
                                    InkWell(
                                      onTap: () async {
                                        await _shareEvent(event);
                                      },
                                      borderRadius:
                                          BorderRadius.circular(999.0),
                                      child: Padding(
                                        padding: const EdgeInsets.all(2.0),
                                        child: Icon(
                                          Icons.share_outlined,
                                          size: 22.0,
                                          color: FlutterFlowTheme.of(context)
                                              .primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Text(
                              event.nome,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FlutterFlowTheme.of(context)
                                  .titleMedium
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .titleMediumFamily,
                                    color: FlutterFlowTheme.of(context).primary,
                                    fontSize: 17.0,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .titleMediumIsCustom,
                                  ),
                            ),
                            const SizedBox(height: 8.0),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10.0,
                                vertical: 4.0,
                              ),
                              decoration: BoxDecoration(
                                color: highlightWeek
                                    ? FlutterFlowTheme.of(context)
                                        .primary
                                        .withValues(alpha: 0.10)
                                    : const Color(0x14D9A441),
                                borderRadius: BorderRadius.circular(999.0),
                              ),
                              child: Text(
                                _timeBadgeText(event),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: FlutterFlowTheme.of(context)
                                    .bodySmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodySmallFamily,
                                      color:
                                          FlutterFlowTheme.of(context).primary,
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.w600,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodySmallIsCustom,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            if (event.local.isNotEmpty)
                              Row(
                                children: [
                                  Icon(
                                    Icons.place_outlined,
                                    size: 16.0,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                  ),
                                  const SizedBox(width: 4.0),
                                  Expanded(
                                    child: Text(
                                      event.local,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: FlutterFlowTheme.of(context)
                                          .bodySmall,
                                    ),
                                  ),
                                ],
                              ),
                          ],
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
    );
  }

  Widget _buildEmptyState(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24.0, 40.0, 24.0, 0.0),
      child: Column(
        children: [
          Icon(
            Icons.event_busy_outlined,
            size: 44.0,
            color: FlutterFlowTheme.of(context).secondaryText,
          ),
          const SizedBox(height: 12.0),
          Text(
            text,
            textAlign: TextAlign.center,
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildEventsContent(List<EventosRecord> allEvents) {
    final t = FFLocalizations.of(context);
    final now = DateTime.now();
    final filtered = allEvents
        .where(_matchesSearch)
        .where((e) => _isEventActive(e, now))
        .toList();

    final thisWeek =
        filtered.where((e) => _isWithinCurrentWeekWindow(e, now)).toList()
          ..sort((a, b) {
            final aDate = _resolveEventStartDateTime(a) ?? DateTime(2100);
            final bDate = _resolveEventStartDateTime(b) ?? DateTime(2100);
            return aDate.compareTo(bDate);
          });

    final upcoming =
        filtered.where((e) => _isAfterCurrentWeekWindow(e, now)).toList()
          ..sort((a, b) {
            final aDate = _resolveEventStartDateTime(a) ?? DateTime(2100);
            final bDate = _resolveEventStartDateTime(b) ?? DateTime(2100);
            return aDate.compareTo(bDate);
          });

    if (filtered.isEmpty) {
      return _buildEmptyState(
        _searchText.isEmpty
            ? t.getVariableText(
                ptText: 'Nenhum evento disponível no momento.',
                enText: 'No events available right now.',
              )
            : t.getVariableText(
                ptText: 'Nenhum evento encontrado para sua busca.',
                enText: 'No events found for your search.',
              ),
      );
    }

    return ListView(
      padding: EdgeInsets.only(
        bottom: 140.0 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      children: [
        if (thisWeek.isNotEmpty) ...[
          _buildSectionTitle(
            t.getVariableText(
              ptText: 'Acontecendo esta semana',
              enText: 'Happening this week',
            ),
            subtitle: t.getVariableText(
              ptText: 'Veja primeiro os eventos mais próximos.',
              enText: 'See the nearest events first.',
            ),
          ),
          ...thisWeek
              .map((event) => _buildEventCard(event, highlightWeek: true)),
        ],
        if (upcoming.isNotEmpty) ...[
          _buildSectionTitle(
            thisWeek.isNotEmpty
                ? t.getVariableText(
                    ptText: 'Próximos eventos',
                    enText: 'Upcoming events',
                  )
                : t.getVariableText(
                    ptText: 'Todos os eventos',
                    enText: 'All events',
                  ),
            subtitle: thisWeek.isNotEmpty
                ? t.getVariableText(
                    ptText: 'Outras opções para se programar.',
                    enText: 'More options to plan ahead.',
                  )
                : t.getVariableText(
                    ptText: 'Explore os eventos publicados.',
                    enText: 'Explore published events.',
                  ),
          ),
          ...upcoming.map((event) => _buildEventCard(event)),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = FFLocalizations.of(context);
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
            t.getVariableText(
              ptText: 'Eventos',
              enText: 'Events',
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
          child: Column(
            children: [
              _buildSearchBar(),
              Expanded(
                child: StreamBuilder<List<EventosRecord>>(
                  stream: queryEventosRecord(
                    queryBuilder: (eventosRecord) => eventosRecord
                        .where(
                          'publico',
                          isEqualTo: true,
                        )
                        .where(
                          'status',
                          isEqualTo: 'active',
                        ),
                  ),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return Center(
                        child: SizedBox(
                          width: 50.0,
                          height: 50.0,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              FlutterFlowTheme.of(context).primary,
                            ),
                          ),
                        ),
                      );
                    }

                    final selectedRegion =
                        normalizeRegionSlug(FFAppState().selectedRegion);
                    final filtered = snapshot.data!
                        .where((e) =>
                            regionMatches(e.snapshotData, selectedRegion))
                        .toList();
                    return _buildEventsContent(filtered);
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
