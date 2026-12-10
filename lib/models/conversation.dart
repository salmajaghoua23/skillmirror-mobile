class Conversation {
  final String id;
  final String otherId;
  final String otherName;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unread;

  Conversation({
    required this.id,
    required this.otherId,
    required this.otherName,
    this.lastMessage,
    this.lastMessageAt,
    required this.unread,
  });

  factory Conversation.fromJson(Map<String, dynamic> j) => Conversation(
    id: j['id'],
    otherId: j['otherId'],
    otherName: j['otherName'] ?? 'Utilisateur',
    lastMessage: j['lastMessage'],
    lastMessageAt: j['lastMessageAt'] == null ? null : DateTime.parse(j['lastMessageAt']).toLocal(),
    unread: j['unread'] ?? 0,
  );
}