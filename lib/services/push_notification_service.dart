import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../firebase_options.dart';
import '../screens/chat_screen.dart';
import '../screens/notifications_screen.dart';
import 'notification_api.dart';

/// Handler des messages reçus quand l'app est fermée (doit être top-level).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class PushNotificationService {
  PushNotificationService._();

  static final _fcm = FirebaseMessaging.instance;
  static final _local = FlutterLocalNotificationsPlugin();
  static Map<String, dynamic>? _pendingNavigation;
  /// À mettre dans MaterialApp(navigatorKey: ...)
  static final navigatorKey = GlobalKey<NavigatorState>();

  /// Compteur de notifications non lues (pour le badge).
  static final unreadCount = ValueNotifier<int>(0);
  /// Nombre de notifications de type message non lues (point vert).
  static final unreadMessages = ValueNotifier<int>(0);

  static const _channel = AndroidNotificationChannel(
    'skillmirror_channel',
    'SkillMirror',
    description: 'Notifications SkillMirror',
    importance: Importance.high,
  );

  static Future<void> init() async {
    await _fcm.requestPermission(alert: true, badge: true, sound: true);
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (r) {
        if (r.payload != null) {
          _navigate(Map<String, dynamic>.from(jsonDecode(r.payload!)));
        }
      },
    );
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    await _fcm.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);

    FirebaseMessaging.onMessage.listen(_onForeground);
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _navigate(m.data));

    final initial = await _fcm.getInitialMessage(); // app ouverte depuis une notif (app fermée)
    if (initial != null) _navigate(initial.data);

    _fcm.onTokenRefresh.listen(_sendToken);
  }

  /// À appeler APRÈS le login (le backend a besoin de savoir qui est l'utilisateur).
  static Future<void> registerToken() async {
    final token = await _fcm.getToken();
    if (token != null) await _sendToken(token);
    await refreshUnread();
  }

  /// À appeler AVANT le logout.
  static Future<void> unregisterToken() async {
    final token = await _fcm.getToken();
    if (token != null) {
      try {
        await NotificationApi.unregisterToken(token);
      } catch (_) {}
    }
    unreadCount.value = 0;
    unreadMessages.value = 0;
  }

  static Future<void> refreshUnread() async {
    try {
      final c = await NotificationApi.unreadCounts();
      debugPrint('UNREAD => $c');
      unreadCount.value = c['total']!;
      unreadMessages.value = c['messages']!;
    } catch (e) {
      debugPrint('UNREAD ERROR => $e');
    }
  }

  static Future<void> _sendToken(String token) async {
    try {
      await NotificationApi.registerToken(token, Platform.isIOS ? 'ios' : 'android');
    } catch (_) {}
  }

  static void _onForeground(RemoteMessage m) {
    refreshUnread();
    final n = m.notification;
    if (n != null && Platform.isAndroid) {
      _local.show(
        id: m.hashCode,
        title: n.title,
        body: n.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: jsonEncode(m.data),
      );
    }
  }

  static void _navigate(Map<String, dynamic> data) {
    final nav = navigatorKey.currentState;

    // Si le navigateur n'est pas encore prêt,
    // on conserve les données pour plus tard.
    if (nav == null) {
      _pendingNavigation = Map<String, dynamic>.from(data);
      return;
    }

    if (data['type'] == 'NEW_MESSAGE' &&
        data['conversationId'] != null) {
      nav.push(
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            conversationId: data['conversationId'].toString(),
            title: data['senderName'] ?? 'Message',
          ),
        ),
      );
    } else {
      nav.push(
        MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
        ),
      );
    }
  }
  static void handlePendingNavigation() {
    final data = _pendingNavigation;

    if (data == null) return;

    _pendingNavigation = null;
    _navigate(data);
  }
}