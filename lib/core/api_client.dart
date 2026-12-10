import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:skill_mirror/config/api_config.dart';
import 'package:firebase_auth/firebase_auth.dart';
class ApiClient {
  ApiClient._();

  /// 10.0.2.2 = localhost depuis l'émulateur Android. Mettez l'IP de votre PC pour un vrai téléphone.
  static const String baseUrl = ApiConfig.baseUrl;

  /// À définir après le login, ex. :
  /// ApiClient.tokenProvider = () async => Supabase.instance.client.auth.currentSession?.accessToken;
  static Future<String?> Function() tokenProvider = () async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return null;

    return await user.getIdToken();
  };

  static Future<Map<String, String>> _headers() async {
    final token = await tokenProvider();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static dynamic _decode(http.Response r) {
    if (r.statusCode >= 400) throw Exception('HTTP ${r.statusCode}: ${r.body}');
    if (r.body.isEmpty) return null;
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  static Future<dynamic> get(String path) async =>
      _decode(await http.get(Uri.parse('$baseUrl$path'), headers: await _headers()));

  static Future<dynamic> post(String path, [Object? body]) async => _decode(await http.post(
      Uri.parse('$baseUrl$path'), headers: await _headers(), body: body == null ? null : jsonEncode(body)));

  static Future<dynamic> patch(String path) async =>
      _decode(await http.patch(Uri.parse('$baseUrl$path'), headers: await _headers()));

  static Future<dynamic> delete(String path) async =>
      _decode(await http.delete(Uri.parse('$baseUrl$path'), headers: await _headers()));
}