import '../models/roadmap.dart';
import 'api_service.dart';

class RoadmapService {
  final _api = ApiService();

  Future<Roadmap> get() async => Roadmap.fromJson(await _api.get('/roadmap'));

  Future<Roadmap> tick(String resourceId, bool done) async => Roadmap.fromJson(
    await _api.post('/roadmap/resources/$resourceId', {'done': done}),
  );

  /// Renvoie {skillId, level} : le test à lancer.
  Future<Map<String, dynamic>> ready(String stepId) async {
    final r = await _api.post('/roadmap/steps/$stepId/ready', {});
    return Map<String, dynamic>.from(r as Map);
  }
}