import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/firebase_storage/storage.dart';
import '/flutter_flow/permissions_util.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:permission_handler/permission_handler.dart';
import 'duvidas_sugestoes_model.dart';
export 'duvidas_sugestoes_model.dart';

class DuvidasSugestoesWidget extends StatefulWidget {
  const DuvidasSugestoesWidget({super.key});

  static String routeName = 'duvidasSugestoes';
  static String routePath = '/duvidasSugestoes';

  @override
  State<DuvidasSugestoesWidget> createState() => _DuvidasSugestoesWidgetState();
}

class _DuvidasSugestoesWidgetState extends State<DuvidasSugestoesWidget> {
  late DuvidasSugestoesModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  PlatformFile? _pickedFile;
  bool _isSending = false;
  bool _showAllMessages = false;
  bool _notificationsWarningVisible = false;
  bool _notificationsWarningLoading = true;
  static const int _initialMessagesCount = 3;
  static const Color _cardBorderColor = Color(0xFFDFB23C);
  static const double _cardBorderWidth = 0.075;
  static const Color _cardShadowColor = Color(0x567A7A7A);
  static const String _statusPending = 'pending';
  static const String _statusAnswered = 'answered';
  static const String _statusClosed = 'closed';

  BoxDecoration _cardDecoration({
    Color? backgroundColor,
    double radius = 10.0,
  }) {
    return BoxDecoration(
      color:
          backgroundColor ?? FlutterFlowTheme.of(context).secondaryBackground,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: _cardBorderColor,
        width: _cardBorderWidth,
      ),
      boxShadow: const [
        BoxShadow(
          blurRadius: 5.0,
          color: _cardShadowColor,
          offset: Offset(0.0, 2.0),
        ),
      ],
    );
  }

  String _normalizedStatus(String rawStatus) {
    final normalized = rawStatus.toLowerCase().trim();
    switch (normalized) {
      case 'open':
      case 'in_progress':
        return _statusPending;
      case 'responded':
      case 'awaiting_user':
        return _statusAnswered;
      case 'resolved':
        return _statusClosed;
      default:
        return normalized;
    }
  }

  DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  Future<void> _updateConversationStatus(
    DocumentReference<Map<String, dynamic>> requestRef,
    String status, {
    bool? resolvedByUser,
  }) async {
    final update = <String, dynamic>{
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (resolvedByUser != null) {
      update['resolvedByUser'] = resolvedByUser;
      update['resolvedAt'] =
          resolvedByUser ? FieldValue.serverTimestamp() : FieldValue.delete();
    }
    if (status == _statusClosed) {
      update['hasNewAdminReply'] = false;
      update['hasUnreadReply'] = false;
    }
    await requestRef.update(update);
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DuvidasSugestoesModel());

    _model.assuntoTextController ??= TextEditingController();
    _model.assuntoFocusNode ??= FocusNode();

    _model.mensagemTextController ??= TextEditingController();
    _model.mensagemFocusNode ??= FocusNode();

    _refreshNotificationWarning();
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Future<void> _refreshNotificationWarning() async {
    bool systemEnabled = true;
    bool appEnabled = true;

    try {
      systemEnabled = await getPermissionStatus(notificationsPermission);
    } catch (_) {
      systemEnabled = true;
    }

    if (!kIsWeb) {
      try {
        final settings =
            await FirebaseMessaging.instance.getNotificationSettings();
        final auth = settings.authorizationStatus;
        final firebaseGranted = auth == AuthorizationStatus.authorized ||
            auth == AuthorizationStatus.provisional;
        systemEnabled = systemEnabled && firebaseGranted;
      } catch (_) {}
    }

    if (currentUserReference != null) {
      try {
        final userSnap = await currentUserReference!.get();
        final userData = userSnap.data() as Map<String, dynamic>? ?? {};
        appEnabled = userData['notificationsEnabled'] != false;
      } catch (_) {
        appEnabled = true;
      }
    }

    if (!mounted) return;
    safeSetState(() {
      _notificationsWarningVisible = !(systemEnabled && appEnabled);
      _notificationsWarningLoading = false;
    });
  }

  Future<void> _openNotificationSettings() async {
    await openAppSettings();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await _refreshNotificationWarning();
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      withData: true,
      type: FileType.any,
    );

    if (result == null || result.files.isEmpty) {
      return;
    }

    safeSetState(() {
      _pickedFile = result.files.first;
    });
  }

  Future<void> _sendFeedback() async {
    if (_isSending) return;
    final subject = (_model.assuntoTextController?.text ?? '').trim();
    final message = (_model.mensagemTextController?.text ?? '').trim();

    if (subject.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Preencha o assunto.',
              enText: 'Please enter a subject.',
            ),
          ),
        ),
      );
      return;
    }

    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Preencha a mensagem.',
              enText: 'Please enter a message.',
            ),
          ),
        ),
      );
      return;
    }

    safeSetState(() => _isSending = true);
    try {
      String attachmentUrl = '';
      if (_pickedFile != null) {
        final selected = _pickedFile!;
        if (selected.bytes == null || selected.bytes!.isEmpty) {
          throw Exception(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Não foi possível anexar esse arquivo.',
              enText: 'Could not attach this file.',
            ),
          );
        }
        final safeName =
            selected.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
        final uploadPath =
            'support_requests/${currentUserUid.isNotEmpty ? currentUserUid : 'guest'}/${DateTime.now().millisecondsSinceEpoch}_$safeName';
        attachmentUrl = (await uploadData(uploadPath, selected.bytes!)) ?? '';
        if (attachmentUrl.isEmpty) {
          throw Exception(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Não foi possível enviar o anexo.',
              enText: 'Could not upload the attachment.',
            ),
          );
        }
      }

      final requestRef =
          FirebaseFirestore.instance.collection('support_requests').doc();
      final requestData = <String, dynamic>{
        'conversationId': requestRef.id,
        'userRef': currentUserReference,
        'userName': valueOrDefault<String>(
          currentUserDisplayName,
          '',
        ),
        'userEmail': valueOrDefault<String>(
          currentUserEmail,
          '',
        ),
        'subject': subject,
        'message': message,
        'attachmentUrl': attachmentUrl,
        'status': _statusPending,
        'readByAdmin': false,
        'lastMessageText': message,
        'lastMessageBy': 'user',
        'lastMessageAt': FieldValue.serverTimestamp(),
        'resolvedByUser': false,
        'hasNewAdminReply': false,
        'hasUnreadReply': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final firstMessageRef = requestRef.collection('messages').doc();
      final firstMessageData = <String, dynamic>{
        'text': message,
        'sender': 'user',
        'createdAt': FieldValue.serverTimestamp(),
        'displayName': valueOrDefault<String>(
          currentUserDisplayName,
          '',
        ),
      };

      final batch = FirebaseFirestore.instance.batch();
      batch.set(requestRef, requestData);
      batch.set(firstMessageRef, firstMessageData);
      await batch.commit();

      _model.assuntoTextController?.clear();
      _model.mensagemTextController?.clear();
      safeSetState(() {
        _pickedFile = null;
        _showAllMessages = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            FFLocalizations.of(context).getVariableText(
              ptText:
                  'Sua mensagem foi enviada com sucesso. Nossa equipe retornará em breve.',
              enText:
                  'Your message was sent successfully. Our team will get back to you soon.',
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${FFLocalizations.of(context).getVariableText(
              ptText: 'Erro ao enviar mensagem',
              enText: 'Error sending message',
            )}: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        safeSetState(() => _isSending = false);
      }
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(10.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(10.0),
      ),
      contentPadding:
          const EdgeInsetsDirectional.fromSTEB(18.0, 18.0, 18.0, 18.0),
    );
  }

  String _statusLabel(
    String rawStatus, {
    bool hasUnreadReply = false,
  }) {
    switch (_normalizedStatus(rawStatus)) {
      case _statusPending:
        return FFLocalizations.of(context).getVariableText(
          ptText: 'Em andamento',
          enText: 'In progress',
        );
      case _statusAnswered:
        return FFLocalizations.of(context).getVariableText(
          ptText: hasUnreadReply ? 'Respondida' : 'Aguardando sua resposta',
          enText: hasUnreadReply ? 'Answered' : 'Awaiting your response',
        );
      case _statusClosed:
        return FFLocalizations.of(context).getVariableText(
          ptText: 'Resolvida',
          enText: 'Resolved',
        );
      default:
        return FFLocalizations.of(context).getVariableText(
          ptText: 'Em andamento',
          enText: 'In progress',
        );
    }
  }

  Color _statusColor(String rawStatus) {
    switch (_normalizedStatus(rawStatus)) {
      case _statusPending:
        return const Color(0xFFE6A700);
      case _statusAnswered:
        return FlutterFlowTheme.of(context).primary;
      case _statusClosed:
        return FlutterFlowTheme.of(context).success;
      default:
        return FlutterFlowTheme.of(context).secondaryText;
    }
  }

  String _formatMessageDate(DateTime? dateTime) {
    if (dateTime == null) {
      return FFLocalizations.of(context).getVariableText(
        ptText: 'Data indisponível',
        enText: 'Date unavailable',
      );
    }
    final isPt =
        FFLocalizations.of(context).languageCode.toLowerCase().startsWith('pt');
    final format = DateFormat(
      isPt ? 'dd/MM/yyyy HH:mm' : 'MM/dd/yyyy hh:mm a',
    );
    return format.format(dateTime.toLocal());
  }

  Widget _buildEmptySentMessagesState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        FFLocalizations.of(context).getVariableText(
          ptText:
              'Você ainda não enviou nenhuma mensagem. Quando enviar, elas aparecerão aqui.',
          enText:
              'You have not sent any messages yet. Once you do, they will appear here.',
        ),
        style: FlutterFlowTheme.of(context).bodyMedium.override(
              fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
              color: FlutterFlowTheme.of(context).secondaryText,
              letterSpacing: 0.0,
              useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
            ),
      ),
    );
  }

  Widget _buildSentMessageItem(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final subject = (data['subject'] ?? '').toString().trim();
    final message =
        (data['lastMessageText'] ?? data['message'] ?? '').toString().trim();
    final status = _normalizedStatus((data['status'] ?? '').toString());
    final createdAt =
        _toDate(data['lastMessageAt']) ?? _toDate(data['createdAt']);
    final hasNewReply = data['hasUnreadReply'] == true ||
        data['hasNewAdminReply'] == true;
    final statusColor = _statusColor(status);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.all(12.0),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  subject.isNotEmpty
                      ? subject
                      : FFLocalizations.of(context).getVariableText(
                          ptText: 'Sem assunto',
                          enText: 'No subject',
                        ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FlutterFlowTheme.of(context).bodyLarge.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodyLargeFamily,
                        color: FlutterFlowTheme.of(context).primaryText,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodyLargeIsCustom,
                      ),
                ),
              ),
              const SizedBox(width: 8.0),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 4.0,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999.0),
                ),
                child: Text(
                  _statusLabel(status, hasUnreadReply: hasNewReply),
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodySmallFamily,
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Text(
            message.isNotEmpty
                ? message
                : FFLocalizations.of(context).getVariableText(
                    ptText: 'Sem mensagem',
                    enText: 'No message',
                  ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: FlutterFlowTheme.of(context).bodyMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                  color: FlutterFlowTheme.of(context).secondaryText,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                ),
          ),
          const SizedBox(height: 8.0),
          Text(
            _formatMessageDate(createdAt),
            style: FlutterFlowTheme.of(context).bodySmall.override(
                  fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                  color: FlutterFlowTheme.of(context).secondaryText,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodySmallIsCustom,
                ),
          ),
          if (hasNewReply && status != _statusClosed) ...[
            const SizedBox(height: 6.0),
            Text(
              FFLocalizations.of(context).getVariableText(
                ptText: 'Nova resposta',
                enText: 'New reply',
              ),
              style: FlutterFlowTheme.of(context).bodySmall.override(
                    fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                    color: FlutterFlowTheme.of(context).primary,
                    fontWeight: FontWeight.w600,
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

  Widget _conversationBubble({
    required String text,
    required bool isAdmin,
    String? footer,
  }) {
    final bubbleColor = isAdmin
        ? const Color(0xFFF9F4E8)
        : FlutterFlowTheme.of(context).primaryBackground;
    return Align(
      alignment: isAdmin ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8.0),
        constraints: const BoxConstraints(maxWidth: 420.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: FlutterFlowTheme.of(context).alternate),
        ),
        child: Column(
          crossAxisAlignment:
              isAdmin ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            if (isAdmin)
              Text(
                FFLocalizations.of(context).getVariableText(
                  ptText: 'Resposta do meuBR',
                  enText: 'Reply from meuBR',
                ),
                style: FlutterFlowTheme.of(context).bodySmall.override(
                      fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                      color: FlutterFlowTheme.of(context).primaryText,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodySmallIsCustom,
                    ),
              ),
            if (isAdmin) const SizedBox(height: 6.0),
            Text(
              text,
              style: FlutterFlowTheme.of(context).bodyMedium.override(
                    fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                    color: FlutterFlowTheme.of(context).primaryText,
                    letterSpacing: 0.0,
                    lineHeight: 1.4,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                  ),
            ),
            if ((footer ?? '').isNotEmpty) ...[
              const SizedBox(height: 6.0),
              Text(
                footer!,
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
      ),
    );
  }

  Future<void> _openMessageDetailsSheet(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final requestRef = doc.reference;
    final initialData = doc.data();
    final initialStatus =
        _normalizedStatus((initialData['status'] ?? '').toString());
    if (initialStatus == _statusAnswered &&
        ((initialData['hasUnreadReply'] == true) ||
            (initialData['hasNewAdminReply'] == true))) {
      // Do not block opening the details sheet if this update fails.
      requestRef
          .update({
            'status': _statusAnswered,
            'hasNewAdminReply': false,
            'hasUnreadReply': false,
            'updatedAt': FieldValue.serverTimestamp(),
          })
          .catchError((_) {});
    }

    final replyController = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        bool isReplying = false;
        bool isSendingReply = false;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return FractionallySizedBox(
              heightFactor: 0.86,
              child: Container(
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20.0),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10.0),
                    Container(
                      width: 44.0,
                      height: 4.0,
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).alternate,
                        borderRadius: BorderRadius.circular(999.0),
                      ),
                    ),
                    Expanded(
                      child:
                          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                        stream: requestRef.snapshots(),
                        builder: (context, requestSnapshot) {
                          final data =
                              requestSnapshot.data?.data() ?? initialData;
                          final subject =
                              (data['subject'] ?? '').toString().trim();
                          final status = _normalizedStatus(
                              (data['status'] ?? '').toString());
                          final statusColor = _statusColor(status);
                          final createdAt = _toDate(data['createdAt']);
                          final attachmentUrl =
                              (data['attachmentUrl'] ?? '').toString().trim();
                          final legacyMessage =
                              (data['message'] ?? '').toString().trim();
                          final legacyAdminReply =
                              (data['adminReply'] ?? '').toString().trim();
                          final legacyAdminReplyBy =
                              (data['adminReplyBy'] ?? '').toString().trim();
                          final legacyAdminReplyAt =
                              _toDate(data['adminReplyAt']);

                          return StreamBuilder<
                              QuerySnapshot<Map<String, dynamic>>>(
                            stream: requestRef
                                .collection('messages')
                                .orderBy('createdAt', descending: false)
                                .snapshots(),
                            builder: (context, messagesSnapshot) {
                              final messageDocs =
                                  messagesSnapshot.data?.docs ?? const [];

                              final conversationWidgets = <Widget>[];
                              if (messageDocs.isNotEmpty) {
                                for (final messageDoc in messageDocs) {
                                  final messageData = messageDoc.data();
                                  final text = (messageData['text'] ?? '')
                                      .toString()
                                      .trim();
                                  if (text.isEmpty) continue;
                                  final sender =
                                      (messageData['sender'] ?? 'user')
                                          .toString()
                                          .toLowerCase()
                                          .trim();
                                  final footerParts = <String>[];
                                  final displayName =
                                      (messageData['displayName'] ?? '')
                                          .toString()
                                          .trim();
                                  if (sender == 'admin' &&
                                      displayName.isNotEmpty) {
                                    footerParts.add(displayName);
                                  }
                                  final sentAt =
                                      _toDate(messageData['createdAt']);
                                  if (sentAt != null) {
                                    footerParts.add(_formatMessageDate(sentAt));
                                  }
                                  conversationWidgets.add(
                                    _conversationBubble(
                                      text: text,
                                      isAdmin: sender == 'admin',
                                      footer: footerParts.join(' • '),
                                    ),
                                  );
                                }
                              } else {
                                if (legacyMessage.isNotEmpty) {
                                  conversationWidgets.add(
                                    _conversationBubble(
                                      text: legacyMessage,
                                      isAdmin: false,
                                      footer: _formatMessageDate(createdAt),
                                    ),
                                  );
                                }
                                if (legacyAdminReply.isNotEmpty) {
                                  conversationWidgets.add(
                                    _conversationBubble(
                                      text: legacyAdminReply,
                                      isAdmin: true,
                                      footer: [
                                        if (legacyAdminReplyBy.isNotEmpty)
                                          legacyAdminReplyBy,
                                        if (legacyAdminReplyAt != null)
                                          _formatMessageDate(
                                              legacyAdminReplyAt),
                                      ].join(' • '),
                                    ),
                                  );
                                }
                              }

                              return SingleChildScrollView(
                                padding: EdgeInsets.fromLTRB(
                                  18.0,
                                  16.0,
                                  18.0,
                                  20.0 +
                                      MediaQuery.viewInsetsOf(context).bottom,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            subject.isNotEmpty
                                                ? subject
                                                : FFLocalizations.of(context)
                                                    .getVariableText(
                                                    ptText: 'Sem assunto',
                                                    enText: 'No subject',
                                                  ),
                                            style: FlutterFlowTheme.of(context)
                                                .titleMedium
                                                .override(
                                                  fontFamily:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .titleMediumFamily,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .primaryText,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.0,
                                                  useGoogleFonts:
                                                      !FlutterFlowTheme.of(
                                                              context)
                                                          .titleMediumIsCustom,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 12.0),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10.0,
                                            vertical: 6.0,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusColor.withValues(
                                                alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(999.0),
                                          ),
                                          child: Text(
                                            _statusLabel(
                                              status,
                                              hasUnreadReply:
                                                  data['hasUnreadReply'] ==
                                                          true ||
                                                      data['hasNewAdminReply'] ==
                                                          true,
                                            ),
                                            style: FlutterFlowTheme.of(context)
                                                .bodySmall
                                                .override(
                                                  fontFamily:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .bodySmallFamily,
                                                  color: statusColor,
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: 0.0,
                                                  useGoogleFonts:
                                                      !FlutterFlowTheme.of(
                                                              context)
                                                          .bodySmallIsCustom,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16.0),
                                    ...conversationWidgets,
                                    if (attachmentUrl.isNotEmpty) ...[
                                      const SizedBox(height: 6.0),
                                      FFButtonWidget(
                                        onPressed: () async {
                                          await launchURL(attachmentUrl);
                                        },
                                        text: FFLocalizations.of(context)
                                            .getVariableText(
                                          ptText: 'Abrir anexo',
                                          enText: 'Open attachment',
                                        ),
                                        icon: Icon(
                                          Icons.attach_file,
                                          color: FlutterFlowTheme.of(context)
                                              .primary,
                                          size: 18.0,
                                        ),
                                        options: FFButtonOptions(
                                          width: double.infinity,
                                          height: 44.0,
                                          color: FlutterFlowTheme.of(context)
                                              .primaryBackground,
                                          textStyle:
                                              FlutterFlowTheme.of(context)
                                                  .bodyMedium,
                                          elevation: 0.0,
                                          borderSide: BorderSide(
                                            color: FlutterFlowTheme.of(context)
                                                .alternate,
                                            width: 1.0,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                        ),
                                      ),
                                    ],
                                    if (status != _statusClosed &&
                                        (status == _statusAnswered ||
                                            (data['hasUnreadReply'] == true) ||
                                            (data['hasNewAdminReply'] ==
                                                true))) ...[
                                      const SizedBox(height: 14.0),
                                      Text(
                                        FFLocalizations.of(context)
                                            .getVariableText(
                                          ptText:
                                              'Essa resposta resolveu sua dúvida?',
                                          enText:
                                              'Did this reply solve your question?',
                                        ),
                                        style: FlutterFlowTheme.of(context)
                                            .bodyMedium
                                            .override(
                                              fontFamily:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMediumFamily,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .primaryText,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 0.0,
                                              useGoogleFonts:
                                                  !FlutterFlowTheme.of(context)
                                                      .bodyMediumIsCustom,
                                            ),
                                      ),
                                      const SizedBox(height: 10.0),
                                      Wrap(
                                        spacing: 10.0,
                                        runSpacing: 10.0,
                                        children: [
                                          FFButtonWidget(
                                            onPressed: () async {
                                              await _updateConversationStatus(
                                                requestRef,
                                                _statusClosed,
                                                resolvedByUser: true,
                                              );
                                              if (!mounted) return;
                                              Navigator.pop(context);
                                            },
                                            text: FFLocalizations.of(context)
                                                .getVariableText(
                                              ptText: 'Sim, resolvido',
                                              enText: 'Yes, resolved',
                                            ),
                                            options: FFButtonOptions(
                                              height: 44.0,
                                              color: const Color(0xFF1B8E3E),
                                              textStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .override(
                                                        fontFamily:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMediumFamily,
                                                        color: Colors.white,
                                                        letterSpacing: 0.0,
                                                        useGoogleFonts:
                                                            !FlutterFlowTheme
                                                                    .of(context)
                                                                .bodyMediumIsCustom,
                                                      ),
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                          ),
                                          FFButtonWidget(
                                            onPressed: () {
                                              setSheetState(() {
                                                isReplying = true;
                                              });
                                            },
                                            text: FFLocalizations.of(context)
                                                .getVariableText(
                                              ptText: 'Responder novamente',
                                              enText: 'Reply again',
                                            ),
                                            options: FFButtonOptions(
                                              height: 44.0,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .primaryBackground,
                                              textStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium,
                                              borderSide: BorderSide(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .alternate,
                                                width: 1.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                    if (isReplying) ...[
                                      const SizedBox(height: 14.0),
                                      Container(
                                        decoration: _cardDecoration(
                                            backgroundColor: Colors.white),
                                        child: TextFormField(
                                          controller: replyController,
                                          minLines: 3,
                                          maxLines: 5,
                                          decoration: _inputDecoration(
                                            FFLocalizations.of(context)
                                                .getVariableText(
                                              ptText: 'Digite sua resposta',
                                              enText: 'Type your reply',
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 10.0),
                                      FFButtonWidget(
                                        onPressed: isSendingReply
                                            ? null
                                            : () async {
                                                final replyText =
                                                    replyController.text.trim();
                                                if (replyText.isEmpty) return;
                                                setSheetState(() {
                                                  isSendingReply = true;
                                                });
                                                try {
                                                  await requestRef
                                                      .collection('messages')
                                                      .add({
                                                    'text': replyText,
                                                    'sender': 'user',
                                                    'createdAt': FieldValue
                                                        .serverTimestamp(),
                                                    'displayName':
                                                        currentUserDisplayName,
                                                  });
                                                  await requestRef.update({
                                                    'message': replyText,
                                                    'status': _statusPending,
                                                    'resolvedByUser': false,
                                                    'resolvedAt':
                                                        FieldValue.delete(),
                                                    'hasNewAdminReply': false,
                                                    'hasUnreadReply': false,
                                                    'lastMessageText':
                                                        replyText,
                                                    'lastMessageBy': 'user',
                                                    'lastMessageAt': FieldValue
                                                        .serverTimestamp(),
                                                    'updatedAt': FieldValue
                                                        .serverTimestamp(),
                                                  });
                                                  replyController.clear();
                                                  setSheetState(() {
                                                    isReplying = false;
                                                  });
                                                } finally {
                                                  if (mounted) {
                                                    setSheetState(() {
                                                      isSendingReply = false;
                                                    });
                                                  }
                                                }
                                              },
                                        text: FFLocalizations.of(context)
                                            .getVariableText(
                                          ptText: isSendingReply
                                              ? 'Enviando...'
                                              : 'Enviar resposta',
                                          enText: isSendingReply
                                              ? 'Sending...'
                                              : 'Send reply',
                                        ),
                                        options: FFButtonOptions(
                                          width: double.infinity,
                                          height: 44.0,
                                          color: FlutterFlowTheme.of(context)
                                              .primary,
                                          textStyle: FlutterFlowTheme.of(
                                                  context)
                                              .bodyMedium
                                              .override(
                                                fontFamily:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMediumFamily,
                                                color: Colors.white,
                                                letterSpacing: 0.0,
                                                useGoogleFonts:
                                                    !FlutterFlowTheme.of(
                                                            context)
                                                        .bodyMediumIsCustom,
                                              ),
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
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
      },
    );
    replyController.dispose();
  }

  Widget _buildSentMessagesSection() {
    if (currentUserReference == null) {
      return _buildEmptySentMessagesState();
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('support_requests')
          .where('userRef', isEqualTo: currentUserReference)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 18.0),
            child: Center(
              child: SizedBox(
                width: 24.0,
                height: 24.0,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              FFLocalizations.of(context).getVariableText(
                ptText: 'Não foi possível carregar suas mensagens no momento.',
                enText: 'Could not load your messages right now.',
              ),
              style: FlutterFlowTheme.of(context).bodyMedium.override(
                    fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                    color: FlutterFlowTheme.of(context).error,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                  ),
            ),
          );
        }

        final docs = [...(snapshot.data?.docs ?? [])]..sort((a, b) {
            final aData = a.data();
            final bData = b.data();
            final aAt = _toDate(aData['lastMessageAt']) ??
                _toDate(aData['updatedAt']) ??
                _toDate(aData['createdAt']);
            final bAt = _toDate(bData['lastMessageAt']) ??
                _toDate(bData['updatedAt']) ??
                _toDate(bData['createdAt']);
            return (bAt?.millisecondsSinceEpoch ?? 0)
                .compareTo(aAt?.millisecondsSinceEpoch ?? 0);
          });
        if (docs.isEmpty) {
          return _buildEmptySentMessagesState();
        }

        final visibleDocs =
            _showAllMessages ? docs : docs.take(_initialMessagesCount).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...visibleDocs.map(
              (doc) => InkWell(
                onTap: () async {
                  await _openMessageDetailsSheet(doc);
                },
                borderRadius: BorderRadius.circular(12.0),
                child: _buildSentMessageItem(doc),
              ),
            ),
            if (docs.length > _initialMessagesCount)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () {
                    safeSetState(() {
                      _showAllMessages = !_showAllMessages;
                    });
                  },
                  child: Text(
                    _showAllMessages
                        ? FFLocalizations.of(context).getVariableText(
                            ptText: 'Ver menos',
                            enText: 'See less',
                          )
                        : FFLocalizations.of(context).getVariableText(
                            ptText: 'Ver mais',
                            enText: 'See more',
                          ),
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).bodyMediumFamily,
                          color: FlutterFlowTheme.of(context).primary,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                        ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildNotificationDisabledWarning() {
    if (_notificationsWarningLoading || !_notificationsWarningVisible) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14.0, bottom: 4.0),
      padding: const EdgeInsets.all(12.0),
      decoration: _cardDecoration(backgroundColor: const Color(0xFFFFF7E8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1.0),
                child: Icon(
                  Icons.notifications_off_outlined,
                  size: 18.0,
                  color: Color(0xFF9F6A00),
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: Text(
                  FFLocalizations.of(context).getVariableText(
                    ptText:
                        "Ative as notificações para ser avisado quando sua mensagem for respondida. Você também pode acompanhar as respostas em 'Mensagens enviadas'.",
                    enText:
                        "Enable notifications to be alerted when your message is answered. You can also track replies in 'Sent messages'.",
                  ),
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodySmallFamily,
                        color: const Color(0xFF7A5A15),
                        letterSpacing: 0.0,
                        lineHeight: 1.35,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          TextButton.icon(
            onPressed: _openNotificationSettings,
            icon: const Icon(Icons.settings_outlined, size: 16.0),
            label: Text(
              FFLocalizations.of(context).getVariableText(
                ptText: 'Abrir ajustes',
                enText: 'Open settings',
              ),
            ),
            style: TextButton.styleFrom(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              foregroundColor: FlutterFlowTheme.of(context).primary,
            ),
          ),
        ],
      ),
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
            FFLocalizations.of(context).getVariableText(
              ptText: 'Dúvidas ou Sugestões',
              enText: 'Questions or Suggestions',
            ),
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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 28.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18.0),
                    decoration: _cardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          FFLocalizations.of(context).getVariableText(
                            ptText: 'Envie sua mensagem',
                            enText: 'Send your message',
                          ),
                          style: FlutterFlowTheme.of(context)
                              .titleMedium
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleMediumFamily,
                                color: FlutterFlowTheme.of(context).primaryText,
                                letterSpacing: 0.0,
                                fontWeight: FontWeight.w700,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleMediumIsCustom,
                              ),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          FFLocalizations.of(context).getVariableText(
                            ptText: 'Nos conte sua dúvida ou sugestão.',
                            enText: 'Tell us your question or suggestion.',
                          ),
                          style: FlutterFlowTheme.of(context)
                              .bodyMedium
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodyMediumFamily,
                                color:
                                    FlutterFlowTheme.of(context).secondaryText,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodyMediumIsCustom,
                              ),
                        ),
                        const SizedBox(height: 16.0),
                        Container(
                          decoration:
                              _cardDecoration(backgroundColor: Colors.white),
                          child: TextFormField(
                            controller: _model.assuntoTextController,
                            focusNode: _model.assuntoFocusNode,
                            decoration: _inputDecoration(
                              FFLocalizations.of(context).getVariableText(
                                ptText: 'Assunto',
                                enText: 'Subject',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        Container(
                          decoration:
                              _cardDecoration(backgroundColor: Colors.white),
                          child: TextFormField(
                            controller: _model.mensagemTextController,
                            focusNode: _model.mensagemFocusNode,
                            maxLines: 6,
                            decoration: _inputDecoration(
                              FFLocalizations.of(context).getVariableText(
                                ptText: 'Mensagem',
                                enText: 'Message',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14.0),
                        FFButtonWidget(
                          onPressed: _pickAttachment,
                          text: _pickedFile == null
                              ? FFLocalizations.of(context).getVariableText(
                                  ptText: 'Anexar arquivo',
                                  enText: 'Attach file',
                                )
                              : '${FFLocalizations.of(context).getVariableText(
                                  ptText: 'File',
                                  enText: 'File',
                                )}: ${_pickedFile!.name}',
                          icon: Icon(
                            Icons.attach_file,
                            color: FlutterFlowTheme.of(context).primary,
                            size: 18.0,
                          ),
                          options: FFButtonOptions(
                            width: double.infinity,
                            height: 46.0,
                            color:
                                FlutterFlowTheme.of(context).primaryBackground,
                            textStyle: FlutterFlowTheme.of(context).bodyMedium,
                            elevation: 2.0,
                            borderSide: const BorderSide(
                              color: _cardBorderColor,
                              width: _cardBorderWidth,
                            ),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        if (_pickedFile != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: InkWell(
                                onTap: () {
                                  safeSetState(() {
                                    _pickedFile = null;
                                  });
                                },
                                child: Text(
                                  FFLocalizations.of(context).getVariableText(
                                    ptText: 'Remover anexo',
                                    enText: 'Remove attachment',
                                  ),
                                  style: FlutterFlowTheme.of(context)
                                      .bodySmall
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodySmallFamily,
                                        color:
                                            FlutterFlowTheme.of(context).error,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodySmallIsCustom,
                                      ),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 16.0),
                        FFButtonWidget(
                          onPressed: _isSending ? null : _sendFeedback,
                          text: FFLocalizations.of(context).getVariableText(
                            ptText: _isSending ? 'Enviando...' : 'Enviar',
                            enText: _isSending ? 'Sending...' : 'Send',
                          ),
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
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .titleSmallIsCustom,
                                ),
                            borderRadius: BorderRadius.circular(14.0),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildNotificationDisabledWarning(),
                  const SizedBox(height: 18.0),
                  Text(
                    FFLocalizations.of(context).getVariableText(
                      ptText: 'Mensagens enviadas',
                      enText: 'Sent messages',
                    ),
                    style: FlutterFlowTheme.of(context).titleMedium.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).titleMediumFamily,
                          color: FlutterFlowTheme.of(context).primaryText,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w700,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).titleMediumIsCustom,
                        ),
                  ),
                  const SizedBox(height: 10.0),
                  _buildSentMessagesSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
