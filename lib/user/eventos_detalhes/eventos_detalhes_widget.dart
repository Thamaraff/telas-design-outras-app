import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/permissions_util.dart';
import '/widgets/expandable_description_text.dart';
import '/widgets/updates_section_widget.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'eventos_detalhes_model.dart';
export 'eventos_detalhes_model.dart';

class EventosDetalhesWidget extends StatefulWidget {
  const EventosDetalhesWidget({
    super.key,
    required this.eventDetailsRef,
  });

  final DocumentReference? eventDetailsRef;

  static String routeName = 'EventosDetalhes';
  static String routePath = '/eventosDetalhes';

  @override
  State<EventosDetalhesWidget> createState() => _EventosDetalhesWidgetState();
}

class _EventosDetalhesWidgetState extends State<EventosDetalhesWidget> {
  late EventosDetalhesModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  static const Map<String, Duration> _reminderDurations = {
    '1_day_before': Duration(days: 1),
    '3_hours_before': Duration(hours: 3),
    '1_hour_before': Duration(hours: 1),
  };

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  String _reminderLabel(String key) {
    switch (key) {
      case '1_day_before':
        return _t('1 dia antes', '1 day before');
      case '3_hours_before':
        return _t('3 horas antes', '3 hours before');
      case '1_hour_before':
      default:
        return _t('1 hora antes', '1 hour before');
    }
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EventosDetalhesModel());
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Future<void> _toggleFavoriteEvent(bool isFavorited) async {
    if (currentUserReference == null || widget.eventDetailsRef == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t('Faça login para salvar favoritos.',
              'Please log in to save favorites.')),
        ),
      );
      return;
    }

    final favRef = currentUserReference!
        .collection('favorites')
        .doc(widget.eventDetailsRef!.id);

    try {
      if (isFavorited) {
        await favRef.delete();
      } else {
        await favRef.set({
          'type': 'evento',
          'eventRef': widget.eventDetailsRef,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_t('Erro ao favoritar: $e', 'Favorite error: $e'))),
      );
      return;
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFavorited
              ? _t('Removido dos favoritos', 'Removed from favorites')
              : _t('Adicionado aos favoritos', 'Added to favorites'),
        ),
      ),
    );
  }

  Future<void> _shareEvent(EventosRecord evento) async {
    final parts = <String>[
      _t('Confira este evento no meuBR:', 'Check out this event on meuBR:'),
      evento.nome,
      if (evento.horario.trim().isNotEmpty)
        '${_t('Horário', 'Time')}: ${evento.horario}',
      if (evento.local.trim().isNotEmpty)
        '${_t('Local', 'Location')}: ${evento.local}',
      if (evento.descricao.trim().isNotEmpty) evento.descricao,
      if (evento.site.trim().isNotEmpty) evento.site,
    ];

    await SharePlus.instance.share(
      ShareParams(
        text: parts.join('\n'),
      ),
    );
  }

  String _normalizeInstagramUrl(String rawValue) {
    final raw = rawValue.trim();
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    final handle = raw.replaceFirst('@', '');
    return 'https://instagram.com/$handle';
  }

  Future<void> _openOrganizerInstagram(String rawValue) async {
    final url = _normalizeInstagramUrl(rawValue);
    if (url.isEmpty) return;
    await launchURL(url);
  }

  DateTime? _parseDateOnly(String rawDate) {
    final trimmed = rawDate.trim();
    if (trimmed.isEmpty) return null;

    final direct = DateTime.tryParse(trimmed);
    if (direct != null) {
      return DateTime(direct.year, direct.month, direct.day);
    }

    final formats = [
      DateFormat('dd-MM-yyyy'),
      DateFormat('dd/MM/yyyy'),
      DateFormat('d/M/yyyy'),
      DateFormat('yyyy-MM-dd'),
    ];

    for (final format in formats) {
      try {
        final parsed = format.parseStrict(trimmed);
        return DateTime(parsed.year, parsed.month, parsed.day);
      } catch (_) {}
    }
    return null;
  }

  TimeOfDay? _parseTimeOnly(String rawTime) {
    final trimmed = rawTime.trim();
    if (trimmed.isEmpty) return null;

    final formats = [
      DateFormat('h:mm a'),
      DateFormat('hh:mm a'),
      DateFormat('H:mm'),
      DateFormat('HH:mm'),
    ];

    for (final format in formats) {
      try {
        final parsed = format.parseStrict(trimmed.toUpperCase());
        return TimeOfDay(hour: parsed.hour, minute: parsed.minute);
      } catch (_) {}
    }
    return null;
  }

  DateTime? _resolveEventDateTime(EventosRecord evento) {
    final startDateTime = evento.startDateTime;
    if (startDateTime != null) {
      return startDateTime;
    }

    final date = _parseDateOnly(evento.data);
    if (date == null) return null;

    final time = _parseTimeOnly(evento.horario);
    if (time == null) return date;

    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  String _formatTimeLabel(TimeOfDay time) {
    final hour12 = ((time.hour + 11) % 12) + 1;
    final minute = time.minute.toString().padLeft(2, '0');
    final suffix = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $suffix';
  }

  TimeOfDay? _resolveStartTime(EventosRecord evento) {
    final parsedFromHorario = _parseTimeOnly(evento.horario);
    if (parsedFromHorario != null) return parsedFromHorario;

    final startDateTime = evento.startDateTime;
    if (startDateTime != null) {
      return TimeOfDay(hour: startDateTime.hour, minute: startDateTime.minute);
    }
    return null;
  }

  TimeOfDay? _resolveEndTime(EventosRecord evento) {
    final endDateTime = evento.endDateTime;
    if (endDateTime != null) {
      return TimeOfDay(hour: endDateTime.hour, minute: endDateTime.minute);
    }

    final endHorario =
        (evento.snapshotData['endHorario'] ?? '').toString().trim();
    if (endHorario.isNotEmpty) {
      return _parseTimeOnly(endHorario);
    }
    return null;
  }

  bool _isOnlineEvent(EventosRecord evento) {
    if (evento.online) return true;
    final local = evento.local.trim().toLowerCase();
    return local == 'online';
  }

  String _eventTimeRangeText(EventosRecord evento) {
    final start = _resolveStartTime(evento);
    final end = _resolveEndTime(evento);
    final eventDate = _resolveEventDateTime(evento);
    final dateLabel = eventDate != null
        ? DateFormat('dd MMM', 'en_US').format(eventDate)
        : '';

    if (start != null && end != null) {
      final timeRange = _t(
        '${_formatTimeLabel(start)} até ${_formatTimeLabel(end)}',
        '${_formatTimeLabel(start)} to ${_formatTimeLabel(end)}',
      );
      return dateLabel.isNotEmpty ? '$dateLabel • $timeRange' : timeRange;
    }
    if (start != null) {
      final startLabel = _formatTimeLabel(start);
      return dateLabel.isNotEmpty ? '$dateLabel • $startLabel' : startLabel;
    }
    return evento.horario.trim();
  }

  String _ticketPriceText(EventosRecord evento) {
    if (evento.preco <= 0) {
      return _t('Ingressos a partir de: Gratuito', 'Tickets from: Free');
    }
    return _t(
      'Ingressos a partir de: \$${evento.preco.toStringAsFixed(2)}',
      'Tickets from: \$${evento.preco.toStringAsFixed(2)}',
    );
  }

  Future<void> _showSystemPermissionDialog() async {
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_t('Ative as notificações', 'Enable notifications')),
        content: Text(
          _t(
            'Para usar lembretes de eventos, permita notificações nas configurações do seu dispositivo.',
            'To use event reminders, allow notifications in your device settings.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await requestPermission(notificationsPermission);
            },
            child: Text(_t('Permitir agora', 'Allow now')),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await openAppSettings();
            },
            child: Text(_t('Abrir configurações', 'Open settings')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(_t('Fechar', 'Close')),
          ),
        ],
      ),
    );
  }

  Future<void> _showAppNotificationsDisabledDialog() async {
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_t(
            'Notificações do app desativadas', 'App notifications disabled')),
        content: Text(
          _t(
            'Ative as notificações do app e a categoria de lembretes para receber alertas deste evento.',
            'Enable app notifications and event reminders to receive alerts for this event.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.pushNamed(NotificacoesWidget.routeName);
            },
            child: Text(_t('Ir para Notificações', 'Go to Notifications')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(_t('Fechar', 'Close')),
          ),
        ],
      ),
    );
  }

  Future<void> _saveEventReminder({
    required EventosRecord evento,
    required String reminderType,
  }) async {
    if (currentUserReference == null || widget.eventDetailsRef == null) return;

    final eventDateTime = _resolveEventDateTime(evento);
    if (eventDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Não foi possível ler data/horário do evento.',
              'Could not read event date/time.',
            ),
          ),
        ),
      );
      return;
    }

    final duration = _reminderDurations[reminderType];
    if (duration == null) return;

    final scheduledFor = eventDateTime.subtract(duration);
    if (scheduledFor.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Esse lembrete já passou para esse evento.',
              'This reminder time has already passed for this event.',
            ),
          ),
        ),
      );
      return;
    }

    final reminderRef = currentUserReference!
        .collection('event_reminders')
        .doc(widget.eventDetailsRef!.id);

    final snapshot = await reminderRef.get();

    await reminderRef.set({
      'eventRef': widget.eventDetailsRef,
      'eventName': evento.nome,
      'eventDateTime': Timestamp.fromDate(eventDateTime),
      'reminderType': reminderType,
      'scheduledFor': Timestamp.fromDate(scheduledFor),
      'isActive': true,
      'userRef': currentUserReference,
      'createdAt': snapshot.exists
          ? (snapshot.data()?['createdAt'] ?? FieldValue.serverTimestamp())
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'notifiedAt': FieldValue.delete(),
      'lastDeliveryStatus': FieldValue.delete(),
    }, SetOptions(merge: true));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _t(
            'Lembrete ativado: ${_reminderLabel(reminderType)}.',
            'Reminder enabled: ${_reminderLabel(reminderType)}.',
          ),
        ),
      ),
    );
  }

  Future<void> _removeEventReminder() async {
    if (currentUserReference == null || widget.eventDetailsRef == null) return;

    final reminderRef = currentUserReference!
        .collection('event_reminders')
        .doc(widget.eventDetailsRef!.id);

    await reminderRef.set({
      'isActive': false,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_t('Lembrete removido.', 'Reminder removed.'))),
    );
  }

  Future<void> _openReminderOptions({
    required EventosRecord evento,
    required bool hasActiveReminder,
  }) async {
    if (currentUserReference == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t('Faça login para criar lembretes.',
              'Please log in to create reminders.')),
        ),
      );
      return;
    }

    final systemEnabled = await getPermissionStatus(notificationsPermission);
    if (!systemEnabled) {
      await _showSystemPermissionDialog();
      return;
    }

    final userDoc = await currentUserReference!.get();
    final userData = userDoc.data() as Map<String, dynamic>? ?? {};
    final notificationsEnabled = userData['notificationsEnabled'] != false;
    final eventRemindersEnabled = userData['eventRemindersEnabled'] != false;

    if (!notificationsEnabled || !eventRemindersEnabled) {
      await _showAppNotificationsDisabledDialog();
      return;
    }

    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      useSafeArea: true,
      backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18.0)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('Lembrete do evento', 'Event reminder'),
                  style: FlutterFlowTheme.of(context).titleMedium.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).titleMediumFamily,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).titleMediumIsCustom,
                      ),
                ),
                const SizedBox(height: 10.0),
                ..._reminderDurations.keys.map(
                  (entry) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.alarm_outlined,
                      color: FlutterFlowTheme.of(context).primary,
                    ),
                    title: Text(_reminderLabel(entry)),
                    onTap: () async {
                      Navigator.of(sheetContext).pop();
                      await _saveEventReminder(
                        evento: evento,
                        reminderType: entry,
                      );
                    },
                  ),
                ),
                if (hasActiveReminder)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.notifications_off_outlined,
                      color: FlutterFlowTheme.of(context).secondaryText,
                    ),
                    title: Text(_t('Remover lembrete', 'Remove reminder')),
                    onTap: () async {
                      Navigator.of(sheetContext).pop();
                      await _removeEventReminder();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(10.0),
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: FlutterFlowTheme.of(context).titleMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                  color: FlutterFlowTheme.of(context).primaryText,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleMediumIsCustom,
                ),
          ),
          const SizedBox(height: 10.0),
          child,
        ],
      ),
    );
  }

  Widget _infoPill({
    required IconData icon,
    required String text,
    bool boldText = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14.0,
        vertical: 6.0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16.0,
            color: FlutterFlowTheme.of(context).secondaryText,
          ),
          const SizedBox(width: 6.0),
          Text(
            text,
            style: FlutterFlowTheme.of(context).bodyMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                  color: FlutterFlowTheme.of(context).secondaryText,
                  fontWeight: boldText ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<EventosRecord>(
      stream: EventosRecord.getDocument(widget.eventDetailsRef!),
      builder: (context, eventSnapshot) {
        if (!eventSnapshot.hasData) {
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

        final evento = eventSnapshot.data!;

        return StreamBuilder<DocumentSnapshot>(
          stream: currentUserReference == null || widget.eventDetailsRef == null
              ? const Stream.empty()
              : currentUserReference!
                  .collection('favorites')
                  .doc(widget.eventDetailsRef!.id)
                  .snapshots(),
          builder: (context, favoriteSnapshot) {
            final isFavorited = favoriteSnapshot.data?.exists ?? false;

            return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream:
                  currentUserReference == null || widget.eventDetailsRef == null
                      ? null
                      : currentUserReference!
                          .collection('event_reminders')
                          .doc(widget.eventDetailsRef!.id)
                          .snapshots(),
              builder: (context, reminderSnapshot) {
                final reminderData = reminderSnapshot.data?.data();
                final hasActiveReminder = reminderData?['isActive'] == true;

                return GestureDetector(
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    FocusManager.instance.primaryFocus?.unfocus();
                  },
                  child: Scaffold(
                    key: scaffoldKey,
                    backgroundColor:
                        FlutterFlowTheme.of(context).primaryBackground,
                    appBar: AppBar(
                      backgroundColor:
                          FlutterFlowTheme.of(context).secondaryBackground,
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
                        _t('Detalhes', 'Details'),
                        style: FlutterFlowTheme.of(context).titleLarge.override(
                              fontFamily: FlutterFlowTheme.of(context)
                                  .headlineMediumFamily,
                              fontSize: 22.0,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .headlineMediumIsCustom,
                            ),
                      ),
                      actions: [],
                      centerTitle: true,
                    ),
                    body: SafeArea(
                      top: true,
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          0.0,
                          0.0,
                          0.0,
                          140.0 + MediaQuery.of(context).padding.bottom,
                        ),
                        children: [
                          Container(
                            width: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Image.network(
                                  evento.imagem,
                                  width: double.infinity,
                                  height: 280.0,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 280.0,
                                      color: FlutterFlowTheme.of(context)
                                          .primaryBackground,
                                      child: Center(
                                        child: Icon(
                                          Icons.image_outlined,
                                          size: 40.0,
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryText,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      18.0, 8.0, 18.0, 18.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Wrap(
                                          alignment: WrapAlignment.end,
                                          spacing: 10.0,
                                          runSpacing: 4.0,
                                          children: [
                                            InkWell(
                                              onTap: () async {
                                                await _toggleFavoriteEvent(
                                                    isFavorited);
                                              },
                                              child: Icon(
                                                isFavorited
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                size: 18.0,
                                                color: isFavorited
                                                    ? Colors.red
                                                    : FlutterFlowTheme.of(
                                                            context)
                                                        .primary,
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () async {
                                                await _shareEvent(evento);
                                              },
                                              child: Icon(
                                                Icons.share_outlined,
                                                size: 18.0,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primary,
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () async {
                                                await _openReminderOptions(
                                                  evento: evento,
                                                  hasActiveReminder:
                                                      hasActiveReminder,
                                                );
                                              },
                                              child: Icon(
                                                hasActiveReminder
                                                    ? Icons.notifications_active
                                                    : Icons
                                                        .notifications_none_outlined,
                                                size: 18.0,
                                                color: hasActiveReminder
                                                    ? FlutterFlowTheme.of(
                                                            context)
                                                        .success
                                                    : FlutterFlowTheme.of(
                                                            context)
                                                        .primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 6.0),
                                      Align(
                                        alignment: Alignment.center,
                                        child: Text(
                                          evento.nome,
                                          textAlign: TextAlign.center,
                                          style: FlutterFlowTheme.of(context)
                                              .headlineSmall
                                              .override(
                                                fontFamily:
                                                    FlutterFlowTheme.of(context)
                                                        .headlineSmallFamily,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryText,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.0,
                                                useGoogleFonts:
                                                    !FlutterFlowTheme.of(
                                                            context)
                                                        .headlineSmallIsCustom,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 8.0),
                                      Wrap(
                                        alignment: WrapAlignment.center,
                                        spacing: 10.0,
                                        runSpacing: 0.0,
                                        children: [
                                          if (evento.horario.trim().isNotEmpty)
                                            _infoPill(
                                              icon: Icons.schedule_outlined,
                                              text: _eventTimeRangeText(evento),
                                            ),
                                          _infoPill(
                                            icon:
                                                Icons.confirmation_num_outlined,
                                            text: _ticketPriceText(evento),
                                            boldText: true,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10.0),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: _sectionCard(
                              title: _t('Sobre o evento', 'About this event'),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ExpandableDescriptionText(
                                    text: evento.descricao,
                                    seeMoreText: _t('Ler mais', 'See more'),
                                    seeLessText: _t('Ler menos', 'See less'),
                                    style: FlutterFlowTheme.of(context)
                                        .bodyMedium
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .bodyMediumFamily,
                                          color: FlutterFlowTheme.of(context)
                                              .primaryText,
                                          letterSpacing: 0.0,
                                          lineHeight: 1.5,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .bodyMediumIsCustom,
                                        ),
                                  ),
                                  if (evento.local.trim().isNotEmpty) ...[
                                    const SizedBox(height: 14.0),
                                    Text(
                                      _isOnlineEvent(evento)
                                          ? _t('Evento Online', 'Online event')
                                          : _t('Endereço', 'Address'),
                                      style: FlutterFlowTheme.of(context)
                                          .titleSmall
                                          .override(
                                            fontFamily:
                                                FlutterFlowTheme.of(context)
                                                    .titleSmallFamily,
                                            color: FlutterFlowTheme.of(context)
                                                .primaryText,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.0,
                                            useGoogleFonts:
                                                !FlutterFlowTheme.of(context)
                                                    .titleSmallIsCustom,
                                          ),
                                    ),
                                    const SizedBox(height: 6.0),
                                    SelectableText(
                                      evento.local,
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            fontFamily:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMediumFamily,
                                            fontWeight: FontWeight.normal,
                                            letterSpacing: 0.0,
                                            useGoogleFonts:
                                                !FlutterFlowTheme.of(context)
                                                    .bodyMediumIsCustom,
                                          ),
                                    ),
                                    if (!_isOnlineEvent(evento)) ...[
                                      const SizedBox(height: 8.0),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: InkWell(
                                          onTap: () async {
                                            await launchMap(
                                              location: evento.locLatLong,
                                              address: evento.local,
                                              title: evento.nome,
                                            );
                                          },
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.location_on_outlined,
                                                size: 18.0,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryText,
                                              ),
                                              const SizedBox(width: 6.0),
                                              Text(
                                                _t('Ver no mapa',
                                                    'View on map'),
                                                style: FlutterFlowTheme.of(
                                                        context)
                                                    .bodyMedium
                                                    .override(
                                                      fontFamily:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .bodyMediumFamily,
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryText,
                                                      fontWeight:
                                                          FontWeight.normal,
                                                      decoration: TextDecoration
                                                          .underline,
                                                      letterSpacing: 0.0,
                                                      useGoogleFonts:
                                                          !FlutterFlowTheme.of(
                                                                  context)
                                                              .bodyMediumIsCustom,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ],
                              ),
                            ),
                          ),
                          if (evento.organizerName.trim().isNotEmpty ||
                              evento.organizerInstagram.trim().isNotEmpty ||
                              evento.organizerImage.trim().isNotEmpty) ...[
                            const SizedBox(height: 12.0),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _t('Organizado por', 'Organized by'),
                                    style: FlutterFlowTheme.of(context)
                                        .titleSmall
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .titleSmallFamily,
                                          color: FlutterFlowTheme.of(context)
                                              .primaryText,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.0,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .titleSmallIsCustom,
                                        ),
                                  ),
                                  const SizedBox(height: 8.0),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 80.0,
                                        height: 80.0,
                                        decoration: BoxDecoration(
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                          borderRadius:
                                              BorderRadius.circular(10.0),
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
                                        child: evento.organizerImage
                                                .trim()
                                                .isNotEmpty
                                            ? Image.network(
                                                evento.organizerImage,
                                                fit: BoxFit.cover,
                                              )
                                            : Icon(
                                                Icons.person_outline_rounded,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryText,
                                                size: 34.0,
                                              ),
                                      ),
                                      const SizedBox(width: 10.0),
                                      Expanded(
                                        child: SizedBox(
                                          height: 80.0,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                evento.organizerName
                                                        .trim()
                                                        .isNotEmpty
                                                    ? evento.organizerName
                                                    : _t(
                                                        'Organizador do evento',
                                                        'Event organizer',
                                                      ),
                                                style: FlutterFlowTheme.of(
                                                        context)
                                                    .titleMedium
                                                    .override(
                                                      fontFamily:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleMediumFamily,
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .primaryText,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      letterSpacing: 0.0,
                                                      useGoogleFonts:
                                                          !FlutterFlowTheme.of(
                                                                  context)
                                                              .titleMediumIsCustom,
                                                    ),
                                              ),
                                              if (evento.organizerInstagram
                                                  .trim()
                                                  .isNotEmpty) ...[
                                                const SizedBox(height: 6.0),
                                                InkWell(
                                                  onTap: () async {
                                                    await _openOrganizerInstagram(
                                                      evento.organizerInstagram,
                                                    );
                                                  },
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        Icons
                                                            .camera_alt_rounded,
                                                        size: 18.0,
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .primaryText,
                                                      ),
                                                      const SizedBox(
                                                          width: 6.0),
                                                      Text(
                                                        evento.organizerInstagram
                                                                .startsWith('@')
                                                            ? evento
                                                                .organizerInstagram
                                                            : '@${evento.organizerInstagram}',
                                                        style:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMedium
                                                                .override(
                                                                  fontFamily: FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodyMediumFamily,
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .primaryText,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  useGoogleFonts:
                                                                      !FlutterFlowTheme.of(
                                                                              context)
                                                                          .bodyMediumIsCustom,
                                                                ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (evento.site.trim().isNotEmpty) ...[
                            const SizedBox(height: 18.0),
                            FFButtonWidget(
                              onPressed: () async {
                                await launchURL(evento.site);
                              },
                              text: _t('Ir para website', 'Go to website'),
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
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .titleSmallIsCustom,
                                    ),
                                elevation: 3.0,
                                borderSide: const BorderSide(
                                  color: Colors.transparent,
                                  width: 1.0,
                                ),
                                borderRadius: BorderRadius.circular(14.0),
                              ),
                            ),
                          ],
                          const SizedBox(height: 18.0),
                          UpdatesSectionWidget(
                            sectionTitle:
                                _t('Atualizações do evento', 'Event updates'),
                            eventRef: evento.reference,
                          ),
                          if (!_isOnlineEvent(evento) &&
                              evento.locLatLong != null) ...[
                            const SizedBox(height: 18.0),
                            FFButtonWidget(
                              onPressed: () async {
                                await launchMap(
                                  location: evento.locLatLong,
                                  title: evento.nome,
                                );
                              },
                              text: _t('Ver no mapa', 'View on map'),
                              icon: const Icon(
                                Icons.location_pin,
                                size: 18.0,
                              ),
                              options: FFButtonOptions(
                                width: double.infinity,
                                height: 48.0,
                                color: FlutterFlowTheme.of(context).secondary,
                                textStyle: FlutterFlowTheme.of(context)
                                    .titleSmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .titleSmallFamily,
                                      color: Colors.white,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .titleSmallIsCustom,
                                    ),
                                elevation: 2.0,
                                borderSide: const BorderSide(
                                  color: Colors.transparent,
                                  width: 1.0,
                                ),
                                borderRadius: BorderRadius.circular(14.0),
                              ),
                            ),
                          ],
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
    );
  }
}
