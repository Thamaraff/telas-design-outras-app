import 'dart:io' show Platform;

import '/auth/firebase_auth/auth_util.dart';
import '/flutter_flow/permissions_util.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PushDebugSnapshot {
  const PushDebugSnapshot({
    required this.authorizationStatus,
    required this.alertSetting,
    required this.soundSetting,
    required this.badgeSetting,
    required this.fcmToken,
    required this.apnsToken,
    required this.lastForegroundPayload,
    required this.lastOpenedAppPayload,
    required this.lastUpdatedAt,
  });

  factory PushDebugSnapshot.initial() => const PushDebugSnapshot(
        authorizationStatus: 'unknown',
        alertSetting: 'unknown',
        soundSetting: 'unknown',
        badgeSetting: 'unknown',
        fcmToken: null,
        apnsToken: null,
        lastForegroundPayload: null,
        lastOpenedAppPayload: null,
        lastUpdatedAt: null,
      );

  final String authorizationStatus;
  final String alertSetting;
  final String soundSetting;
  final String badgeSetting;
  final String? fcmToken;
  final String? apnsToken;
  final Map<String, dynamic>? lastForegroundPayload;
  final Map<String, dynamic>? lastOpenedAppPayload;
  final DateTime? lastUpdatedAt;

  PushDebugSnapshot copyWith({
    String? authorizationStatus,
    String? alertSetting,
    String? soundSetting,
    String? badgeSetting,
    String? fcmToken,
    String? apnsToken,
    Map<String, dynamic>? lastForegroundPayload,
    Map<String, dynamic>? lastOpenedAppPayload,
    DateTime? lastUpdatedAt,
  }) {
    return PushDebugSnapshot(
      authorizationStatus: authorizationStatus ?? this.authorizationStatus,
      alertSetting: alertSetting ?? this.alertSetting,
      soundSetting: soundSetting ?? this.soundSetting,
      badgeSetting: badgeSetting ?? this.badgeSetting,
      fcmToken: fcmToken ?? this.fcmToken,
      apnsToken: apnsToken ?? this.apnsToken,
      lastForegroundPayload:
          lastForegroundPayload ?? this.lastForegroundPayload,
      lastOpenedAppPayload: lastOpenedAppPayload ?? this.lastOpenedAppPayload,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }
}

class PushNotificationsManager {
  PushNotificationsManager._();

  static final PushNotificationsManager instance = PushNotificationsManager._();

  Stream<String>? _tokenRefreshStream;
  bool _initializedGlobalListeners = false;
  bool _initializedRefreshListener = false;
  static const _lastRegisteredUserPathPrefsKey =
      'push_last_registered_user_path';
  static const _lastRegisteredTokenPrefsKey = 'push_last_registered_token';
  final ValueNotifier<PushDebugSnapshot> debugSnapshotNotifier =
      ValueNotifier<PushDebugSnapshot>(PushDebugSnapshot.initial());

  PushDebugSnapshot get debugSnapshot => debugSnapshotNotifier.value;

  void _pushLog(Object? message) {
    if (!kDebugMode) return;
    debugPrint(message?.toString());
  }

  Future<void> initializeGlobalHandlers() async {
    if (kIsWeb) return;
    if (_initializedGlobalListeners) return;
    _initializedGlobalListeners = true;

    await _ensureMessagingAutoInit();
    await _configureForegroundPresentation();
    _attachMessageListeners();
    await _logPermissionAndTokens(context: 'startup');
  }

  Future<void> refreshDebugSnapshot() async {
    await _configureForegroundPresentation();
    await _logPermissionAndTokens(context: 'manual_refresh');
  }

  Future<void> handleAuthStateChanged(bool isLoggedIn) async {
    if (kIsWeb) return;
    await initializeGlobalHandlers();
    if (!isLoggedIn || currentUserReference == null) {
      await _unregisterStoredTokenFromPreviousUser();
      return;
    }

    await _configureForegroundPresentation();

    await _ensureUserNotificationDefaults();
    final granted = await _requestNotificationPermissionIfNeeded();
    if (granted) {
      await _registerCurrentToken();
    }
    _startTokenRefreshListener();
  }

  Future<void> refreshAfterPermissionGranted() async {
    if (kIsWeb) return;
    await initializeGlobalHandlers();
    if (currentUserReference == null) return;
    await _ensureUserNotificationDefaults();
    await _registerCurrentToken();
    _startTokenRefreshListener();
  }

  Future<void> _configureForegroundPresentation() async {
    try {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      _pushLog(
        '[Push] Foreground presentation configured (alert/badge/sound=true).',
      );
    } catch (e) {
      _pushLog('[Push] Failed to set foreground presentation options: $e');
    }
  }

  Future<void> _ensureMessagingAutoInit() async {
    try {
      await FirebaseMessaging.instance.setAutoInitEnabled(true);
      _pushLog('[Push] Firebase Messaging auto-init enabled.');
    } catch (e) {
      _pushLog('[Push] Failed to enable Firebase Messaging auto-init: $e');
    }
  }

  void _attachMessageListeners() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _updateDebugSnapshot(
        lastForegroundPayload: _messageToPayload(message),
        lastUpdatedAt: DateTime.now(),
      );
      _pushLog(
        '[Push] onMessage received | id=${message.messageId} '
        'title=${message.notification?.title} '
        'body=${message.notification?.body} '
        'data=${message.data}',
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _updateDebugSnapshot(
        lastOpenedAppPayload: _messageToPayload(message),
        lastUpdatedAt: DateTime.now(),
      );
      _pushLog(
        '[Push] onMessageOpenedApp | id=${message.messageId} '
        'title=${message.notification?.title} '
        'data=${message.data}',
      );
    });

    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? msg) {
      if (msg != null) {
        _updateDebugSnapshot(
          lastOpenedAppPayload: _messageToPayload(msg),
          lastUpdatedAt: DateTime.now(),
        );
        _pushLog(
          '[Push] getInitialMessage | id=${msg.messageId} '
          'title=${msg.notification?.title} '
          'data=${msg.data}',
        );
      } else {
        _pushLog('[Push] getInitialMessage | none');
      }
    });
  }

  Future<void> _ensureUserNotificationDefaults() async {
    if (currentUserReference == null) return;
    final snapshot = await currentUserReference!.get();
    final rawData = snapshot.data();
    final data =
        rawData is Map<String, dynamic> ? rawData : <String, dynamic>{};

    final defaults = <String, dynamic>{};
    if (!data.containsKey('notificationsEnabled')) {
      defaults['notificationsEnabled'] = true;
    }
    if (!data.containsKey('eventRemindersEnabled')) {
      defaults['eventRemindersEnabled'] = true;
    }
    if (!data.containsKey('paymentAlertsEnabled')) {
      defaults['paymentAlertsEnabled'] = true;
    }
    if (!data.containsKey('requestUpdatesEnabled')) {
      defaults['requestUpdatesEnabled'] = true;
    }
    if (!data.containsKey('appNewsEnabled')) {
      defaults['appNewsEnabled'] = true;
    }

    if (defaults.isEmpty) return;

    defaults['notificationsUpdatedAt'] = FieldValue.serverTimestamp();
    await currentUserReference!.set(
      defaults,
      SetOptions(merge: true),
    );
  }

  Future<bool> _requestNotificationPermissionIfNeeded() async {
    bool isGranted = true;
    NotificationSettings? settings;
    try {
      settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      _logAuthorizationStatus(settings, context: 'requestPermission');
      isGranted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (e) {
      _pushLog('[Push] Firebase requestPermission failed: $e');
    }

    if (isGranted) {
      await _logPermissionAndTokens(context: 'permission_granted');
      return true;
    }

    try {
      isGranted = await getPermissionStatus(notificationsPermission);
    } catch (_) {
      isGranted = true;
    }
    if (isGranted) return true;

    try {
      await requestPermission(notificationsPermission);
    } catch (_) {}

    try {
      isGranted = await getPermissionStatus(notificationsPermission);
    } catch (_) {
      isGranted = false;
    }
    await _logPermissionAndTokens(context: 'permission_fallback');
    return isGranted;
  }

  Future<void> _registerCurrentToken() async {
    if (currentUserReference == null) return;

    String? token;
    try {
      token = await FirebaseMessaging.instance.getToken();
    } catch (_) {
      token = null;
    }

    _pushLog('[Push] FCM token (register): ${token ?? 'null'}');
    if (!kIsWeb && Platform.isIOS) {
      try {
        final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        _pushLog('[Push] APNs token (register): ${apnsToken ?? 'null'}');
      } catch (e) {
        _pushLog('[Push] Failed to fetch APNs token (register): $e');
      }
    }

    _updateDebugSnapshot(
      fcmToken: token,
      lastUpdatedAt: DateTime.now(),
    );

    if (token == null || token.trim().isEmpty) return;
    final normalizedToken = token.trim();

    await _syncTokenOwnership(normalizedToken);

    await currentUserReference!.set(
      {
        'fcmTokens': FieldValue.arrayUnion([normalizedToken]),
        'lastFcmToken': normalizedToken,
        'lastFcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    await _storeRegisteredTokenState(
      userPath: currentUserReference!.path,
      token: normalizedToken,
    );
  }

  void _startTokenRefreshListener() {
    if (_initializedRefreshListener) return;
    _initializedRefreshListener = true;

    _tokenRefreshStream = FirebaseMessaging.instance.onTokenRefresh;
    _tokenRefreshStream!.listen((newToken) async {
      _pushLog('[Push] onTokenRefresh: $newToken');
      _updateDebugSnapshot(
        fcmToken: newToken,
        lastUpdatedAt: DateTime.now(),
      );
      if (currentUserReference == null) return;
      if (newToken.trim().isEmpty) return;
      final normalizedToken = newToken.trim();

      await _syncTokenOwnership(normalizedToken);

      await currentUserReference!.set(
        {
          'fcmTokens': FieldValue.arrayUnion([normalizedToken]),
          'lastFcmToken': normalizedToken,
          'lastFcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      await _storeRegisteredTokenState(
        userPath: currentUserReference!.path,
        token: normalizedToken,
      );
    });
  }

  Future<void> _syncTokenOwnership(String token) async {
    final currentRef = currentUserReference;
    if (currentRef == null || token.trim().isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final previousUserPath =
        prefs.getString(_lastRegisteredUserPathPrefsKey)?.trim() ?? '';
    final previousToken =
        prefs.getString(_lastRegisteredTokenPrefsKey)?.trim() ?? '';

    if (previousUserPath.isNotEmpty && previousToken.isNotEmpty) {
      if (previousUserPath != currentRef.path || previousToken != token) {
        await FirebaseFirestore.instance.doc(previousUserPath).set(
          {
            'fcmTokens': FieldValue.arrayRemove([previousToken]),
            'lastFcmTokenUpdatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }
    }
  }

  Future<void> _unregisterStoredTokenFromPreviousUser() async {
    final prefs = await SharedPreferences.getInstance();
    final previousUserPath =
        prefs.getString(_lastRegisteredUserPathPrefsKey)?.trim() ?? '';
    final previousToken =
        prefs.getString(_lastRegisteredTokenPrefsKey)?.trim() ?? '';

    if (previousUserPath.isEmpty || previousToken.isEmpty) {
      return;
    }

    try {
      await FirebaseFirestore.instance.doc(previousUserPath).set(
        {
          'fcmTokens': FieldValue.arrayRemove([previousToken]),
          'lastFcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      _pushLog(
        '[Push] Failed to unregister token from previous user $previousUserPath: $e',
      );
    }

    await prefs.remove(_lastRegisteredUserPathPrefsKey);
    await prefs.remove(_lastRegisteredTokenPrefsKey);
  }

  Future<void> _storeRegisteredTokenState({
    required String userPath,
    required String token,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastRegisteredUserPathPrefsKey, userPath);
    await prefs.setString(_lastRegisteredTokenPrefsKey, token);
  }

  Future<void> _logPermissionAndTokens({required String context}) async {
    NotificationSettings? settings;
    String? fcmToken;
    String? apnsToken;
    try {
      settings = await FirebaseMessaging.instance.getNotificationSettings();
      _logAuthorizationStatus(settings, context: context);
    } catch (e) {
      _pushLog('[Push] Failed to get notification settings ($context): $e');
    }

    try {
      fcmToken = await FirebaseMessaging.instance.getToken();
      _pushLog('[Push] FCM token ($context): ${fcmToken ?? 'null'}');
    } catch (e) {
      _pushLog('[Push] Failed to fetch FCM token ($context): $e');
    }

    if (!kIsWeb && Platform.isIOS) {
      try {
        apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        _pushLog('[Push] APNs token ($context): ${apnsToken ?? 'null'}');
      } catch (e) {
        _pushLog('[Push] Failed to fetch APNs token ($context): $e');
      }
    }

    _updateDebugSnapshot(
      authorizationStatus: settings?.authorizationStatus.name,
      alertSetting: settings?.alert.name,
      soundSetting: settings?.sound.name,
      badgeSetting: settings?.badge.name,
      fcmToken: fcmToken,
      apnsToken: apnsToken,
      lastUpdatedAt: DateTime.now(),
    );
  }

  void _logAuthorizationStatus(
    NotificationSettings settings, {
    required String context,
  }) {
    _pushLog(
      '[Push] Authorization ($context): '
      'status=${settings.authorizationStatus.name} '
      'alert=${settings.alert.name} '
      'sound=${settings.sound.name} '
      'badge=${settings.badge.name}',
    );
  }

  Map<String, dynamic> _messageToPayload(RemoteMessage message) {
    return {
      'messageId': message.messageId,
      'from': message.from,
      'sentTime': message.sentTime?.toIso8601String(),
      'category': message.category,
      'threadId': message.threadId,
      'notification': {
        'title': message.notification?.title,
        'body': message.notification?.body,
      },
      'data': message.data,
    };
  }

  void _updateDebugSnapshot({
    String? authorizationStatus,
    String? alertSetting,
    String? soundSetting,
    String? badgeSetting,
    String? fcmToken,
    String? apnsToken,
    Map<String, dynamic>? lastForegroundPayload,
    Map<String, dynamic>? lastOpenedAppPayload,
    DateTime? lastUpdatedAt,
  }) {
    debugSnapshotNotifier.value = debugSnapshot.copyWith(
      authorizationStatus: authorizationStatus,
      alertSetting: alertSetting,
      soundSetting: soundSetting,
      badgeSetting: badgeSetting,
      fcmToken: fcmToken,
      apnsToken: apnsToken,
      lastForegroundPayload: lastForegroundPayload,
      lastOpenedAppPayload: lastOpenedAppPayload,
      lastUpdatedAt: lastUpdatedAt,
    );
  }
}
