class ChatMessage {
  final String id;
  final String content;
  final bool mine;
  final bool read;
  final DateTime createdAt;

  ChatMessage({
    required this.id,
    required this.content,
    required this.mine,
    required this.read,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    id: j['id'],
    content: j['content'],
    mine: j['mine'] ?? false,
    read: j['read'] ?? false,
    createdAt: DateTime.parse(j['createdAt']).toLocal(),
  );
}