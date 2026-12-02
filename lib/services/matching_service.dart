import '../models/job_match.dart';
import 'api_service.dart';

class MatchingService {
  final ApiService _api = ApiService();

  Future<List<JobMatch>> offers({int minScore = 0}) async {
    final r = await _api.get('/matching/offers?minScore=$minScore');
    return (r as List)
        .map((e) => JobMatch.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<JobMatch> detail(String offerId) async {
    final r = await _api.get('/matching/offers/$offerId');
    return JobMatch.fromJson(r as Map<String, dynamic>);
  }

  Future<List<JobMatch>> refresh() async {
    final r = await _api.post('/matching/refresh', {},
        timeout: const Duration(seconds: 60));
    return (r as List)
        .map((e) => JobMatch.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> apply(String offerId, {String? message}) async {
    await _api.post('/offers/$offerId/apply',
        {if (message != null && message.trim().isNotEmpty) 'message': message.trim()});
  }
}