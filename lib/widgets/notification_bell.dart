import 'package:flutter/material.dart';
import '../screens/conversations_screen.dart';
import '../screens/notifications_screen.dart';
import '../services/messaging_api.dart';
import '../services/push_notification_service.dart';
import 'dart:async';

/// Cloche de notifications avec badge. À mettre dans AppBar(actions: [...]).
class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    PushNotificationService.refreshUnread();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => PushNotificationService.refreshUnread());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) PushNotificationService.refreshUnread();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // total = toutes les notifications non lues (messages, candidatures, évaluations...)
    return ValueListenableBuilder<int>(
      valueListenable: PushNotificationService.unreadCount,
      builder: (_, total, __) => IconButton(
        tooltip: 'Notifications',
        icon: Badge(
          isLabelVisible: total > 0,
          label: Text(total > 99 ? '99+' : '$total'),
          child: const Icon(Icons.notifications_outlined),
        ),
        onPressed: () async {
          await Navigator.push(
              context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
          PushNotificationService.refreshUnread();
        },
      ),
    );
  }
}

/// Icône de messagerie avec badge des messages non lus.
class MessageBell extends StatefulWidget {
  const MessageBell({super.key});

  @override
  State<MessageBell> createState() => _MessageBellState();
}

class _MessageBellState extends State<MessageBell> {
  int _unread = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final n = await MessagingApi.unreadCount();
      if (mounted) setState(() => _unread = n);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Badge(
        isLabelVisible: _unread > 0,
        label: Text('$_unread'),
        child: const Icon(Icons.chat_bubble_outline),
      ),
      onPressed: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const ConversationsScreen()));
        _load();
      },
    );
  }
}