class AppNotification {
  final String id;
  final String type;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.data,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id: j['id'],
    type: j['type'],
    title: j['title'],
    body: j['body'],
    data: Map<String, dynamic>.from(j['data'] ?? {}),
    isRead: j['read'] ?? false,
    createdAt: DateTime.parse(j['createdAt']).toLocal(),
  );
}