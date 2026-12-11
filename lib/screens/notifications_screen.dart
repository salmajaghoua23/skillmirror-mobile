import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/app_notification.dart';
import '../services/notification_api.dart';
import '../services/push_notification_service.dart';
import 'chat_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<AppNotification>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<AppNotification>> _load() async {
    final list = await NotificationApi.list();
    PushNotificationService.refreshUnread();
    return list;
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  IconData _icon(String type) {
    switch (type) {
      case 'APPLICATION_RECEIVED':
      case 'APPLICATION_STATUS':
        return Icons.work_outline;
      case 'ASSESSMENT_COMPLETED':
        return Icons.quiz_outlined;
      case 'TRAINING_REMINDER':
        return Icons.school_outlined;
      case 'JOB_MATCH':
        return Icons.auto_awesome;
      case 'NEW_MESSAGE':
        return Icons.chat_bubble_outline;
      default:
        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Tout marquer comme lu',
            icon: const Icon(Icons.done_all),
            onPressed: () async {
              await NotificationApi.markAllRead();
              _refresh();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<AppNotification>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ListView(children: [
                Padding(padding: const EdgeInsets.all(24), child: Text('Erreur : ${snap.error}')),
              ]);
            }
            final items = snap.data!;
            if (items.isEmpty) {
              return ListView(children: const [
                SizedBox(height: 200),
                Center(child: Text('Aucune notification')),
              ]);
            }
            return ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final n = items[i];
                final isMessage = n.type == 'NEW_MESSAGE';
                return ListTile(
                  tileColor: n.isRead
                      ? null
                      : (isMessage ? Colors.green : Theme.of(context).colorScheme.primary).withOpacity(0.08),
                  leading: CircleAvatar(
                    backgroundColor: isMessage ? Colors.green.shade100 : null,
                    child: Icon(_icon(n.type), color: isMessage ? Colors.green.shade800 : null),
                  ),
                  title: Text(
                    isMessage ? 'Nouveau message de ${n.title}' : n.title,
                    style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold),
                  ),
                  subtitle: Text(n.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: Text(DateFormat('dd/MM HH:mm').format(n.createdAt),
                      style: Theme.of(context).textTheme.bodySmall),
                  onTap: () async {
                    if (!n.isRead) await NotificationApi.markRead(n.id);

                    // Message → ouvrir la conversation pour répondre
                    final convId = n.data['conversationId']?.toString();
                    if (isMessage && convId != null) {
                      if (!context.mounted) return;
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            conversationId: convId,
                            title: n.data['senderName']?.toString() ?? n.title,
                          ),
                        ),
                      );
                    }
                    _refresh();
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}