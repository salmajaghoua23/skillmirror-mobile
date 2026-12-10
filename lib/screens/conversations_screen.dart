import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/conversation.dart';
import '../services/messaging_api.dart';
import 'chat_screen.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  late Future<List<Conversation>> _future;

  @override
  void initState() {
    super.initState();
    _future = MessagingApi.conversations();
  }

  Future<void> _refresh() async {
    final future = MessagingApi.conversations();

    setState(() {
      _future = future;
    });

    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Conversation>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ListView(children: [Padding(padding: const EdgeInsets.all(24), child: Text('Erreur : ${snap.error}'))]);
            }
            final items = snap.data!;
            if (items.isEmpty) {
              return ListView(children: const [SizedBox(height: 200), Center(child: Text('Aucune conversation'))]);
            }
            return ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final c = items[i];
                return ListTile(
                  leading: CircleAvatar(child: Text(c.otherName.isEmpty ? '?' : c.otherName[0].toUpperCase())),
                  title: Text(c.otherName, style: TextStyle(fontWeight: c.unread > 0 ? FontWeight.bold : FontWeight.normal)),
                  subtitle: Text(c.lastMessage ?? 'Nouvelle conversation', maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (c.lastMessageAt != null)
                        Text(DateFormat('dd/MM HH:mm').format(c.lastMessageAt!), style: Theme.of(context).textTheme.bodySmall),
                      if (c.unread > 0) Badge(label: Text('${c.unread}')),
                    ],
                  ),
                  onTap: () async {
                    await Navigator.push(context,
                        MaterialPageRoute(builder: (_) => ChatScreen(conversationId: c.id, title: c.otherName)));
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