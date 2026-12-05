import '../models/progress_models.dart';
import 'api_service.dart';

/// Appels vers /api/history (Phase 8).
class ProgressHistoryService {
  final ApiService _api = ApiService();

  Future<ProgressOverview> overview() async => ProgressOverview.fromJson(
      await _api.get('/history/overview') as Map<String, dynamic>);

  Future<List<SkillEvolution>> skills() async =>
      (await _api.get('/history/skills') as List)
          .map((e) => SkillEvolution.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<AssessmentHistory> assessments() async => AssessmentHistory.fromJson(
      await _api.get('/history/assessments') as Map<String, dynamic>);

  Future<TrainingHistory> training() async => TrainingHistory.fromJson(
      await _api.get('/history/training') as Map<String, dynamic>);

  /// Enregistre un événement de formation.
  /// eventType : STARTED | COMPLETED | READY | REASSESSED
  Future<void> recordTraining({
    required String eventType,
    String? skillId,
    String? stepId,
    String? title,
  }) async {
    await _api.post('/history/training', {
      'eventType': eventType,
      if (skillId != null) 'skillId': skillId,
      if (stepId != null) 'stepId': stepId,
      if (title != null) 'title': title,
    });
  }
}