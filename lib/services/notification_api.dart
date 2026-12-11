import '../core/api_client.dart';
import '../models/app_notification.dart';

class NotificationApi {
  static Future<List<AppNotification>> list({int page = 0}) async {
    final res = await ApiClient.get('/notifications?page=$page') as List;
    return res.map((e) => AppNotification.fromJson(e)).toList();
  }
  /// total = toutes les notifs non lues, messages = celles de type message
  static Future<Map<String, int>> unreadCounts() async {
    final res = await ApiClient.get('/notifications/unread-count');
    return {
      'total': (res['count'] ?? 0) as int,
      'messages': (res['messages'] ?? 0) as int,
    };
  }

  static Future<void> markRead(String id) => ApiClient.patch('/notifications/$id/read');
  static Future<void> markAllRead() => ApiClient.patch('/notifications/read-all');

  static Future<void> registerToken(String token, String platform) =>
      ApiClient.post('/notifications/device-token', {'token': token, 'platform': platform});

  static Future<void> unregisterToken(String token) =>
      ApiClient.delete('/notifications/device-token?token=$token');

  /// Rappel de formation
  static Future<void> createReminder(String title, String? message, DateTime when) =>
      ApiClient.post('/reminders', {
        'title': title,
        'message': message,
        'remindAt': when.toUtc().toIso8601String(),
      });
}