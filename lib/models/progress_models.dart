DateTime _date(dynamic v) =>
    DateTime.tryParse(v?.toString() ?? '')?.toLocal() ?? DateTime.now();
double _num(dynamic v) => (v as num? ?? 0).toDouble();
int _int(dynamic v) => (v as num? ?? 0).toInt();

String fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// +3.5 / -2.0 / 0.0
String fmtDelta(double d) => d > 0 ? '+${d.toStringAsFixed(1)}' : d.toStringAsFixed(1);

String levelLabel(String? l) {
  switch (l) {
    case 'BEGINNER':
    case 'DEBUTANT':
      return 'Débutant';
    case 'INTERMEDIATE':
    case 'INTERMEDIAIRE':
      return 'Intermédiaire';
    case 'ADVANCED':
    case 'AVANCE':
      return 'Avancé';
    default:
      return l ?? '';
  }
}

// ---------------- Scores ----------------

class ScorePoint {
  final double global, cv, form, assessment;
  final String? source;
  final DateTime date;

  ScorePoint.fromJson(Map<String, dynamic> j)
      : global = _num(j['global']),
        cv = _num(j['cv']),
        form = _num(j['form']),
        assessment = _num(j['assessment']),
        source = j['source'],
        date = _date(j['date']);
}

class ScoreHistory {
  final double current, first, delta, best;
  final String trend; // UP | DOWN | STABLE
  final List<ScorePoint> points;

  ScoreHistory.fromJson(Map<String, dynamic> j)
      : current = _num(j['current']),
        first = _num(j['first']),
        delta = _num(j['delta']),
        best = _num(j['best']),
        trend = j['trend'] ?? 'STABLE',
        points = (j['points'] as List? ?? const [])
            .map((e) => ScorePoint.fromJson(e as Map<String, dynamic>))
            .toList();
}

// ---------------- Compétences ----------------

class SkillPoint {
  final int level;
  final String? label, source;
  final DateTime date;

  SkillPoint.fromJson(Map<String, dynamic> j)
      : level = _int(j['level']),
        label = j['label'],
        source = j['source'],
        date = _date(j['date']);
}

class SkillEvolution {
  final String skillId, skillName;
  final int firstLevel, currentLevel, delta;
  final int? requiredLevel;
  final String? currentLabel;
  final List<SkillPoint> points;

  SkillEvolution.fromJson(Map<String, dynamic> j)
      : skillId = j['skillId'],
        skillName = j['skillName'] ?? '—',
        firstLevel = _int(j['firstLevel']),
        currentLevel = _int(j['currentLevel']),
        delta = _int(j['delta']),
        requiredLevel = (j['requiredLevel'] as num?)?.toInt(),
        currentLabel = j['currentLabel'],
        points = (j['points'] as List? ?? const [])
            .map((e) => SkillPoint.fromJson(e as Map<String, dynamic>))
            .toList();
}

// ---------------- Évaluations ----------------

class AssessmentItem {
  final String id, skillName, status;
  final String? level;
  final int? listNo;
  final double? score;
  final DateTime? finishedAt, startedAt;

  AssessmentItem.fromJson(Map<String, dynamic> j)
      : id = j['id'],
        skillName = j['skillName'] ?? '—',
        status = j['status'] ?? '',
        level = j['level'],
        listNo = (j['listNo'] as num?)?.toInt(),
        score = (j['score'] as num?)?.toDouble(),
        finishedAt = j['finishedAt'] == null ? null : _date(j['finishedAt']),
        startedAt = j['startedAt'] == null ? null : _date(j['startedAt']);
}

class LevelStatusItem {
  final String skillName, level, status;
  final int attempt, listsDone, listsTotal;
  final double score;

  LevelStatusItem.fromJson(Map<String, dynamic> j)
      : skillName = j['skillName'] ?? '—',
        level = j['level'] ?? '',
        status = j['status'] ?? '',
        attempt = _int(j['attempt']),
        listsDone = _int(j['listsDone']),
        listsTotal = _int(j['listsTotal']),
        score = _num(j['score']);
}

class AssessmentHistory {
  final int total, completed, levelsPassed;
  final double averageScore, bestScore;
  final List<LevelStatusItem> levels;
  final List<AssessmentItem> items;

  AssessmentHistory.fromJson(Map<String, dynamic> j)
      : total = _int(j['total']),
        completed = _int(j['completed']),
        levelsPassed = _int(j['levelsPassed']),
        averageScore = _num(j['averageScore']),
        bestScore = _num(j['bestScore']),
        levels = (j['levels'] as List? ?? const [])
            .map((e) => LevelStatusItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        items = (j['items'] as List? ?? const [])
            .map((e) => AssessmentItem.fromJson(e as Map<String, dynamic>))
            .toList();
}

// ---------------- Formations ----------------

class TrainingItem {
  final String eventType;
  final String? skillName, title;
  final DateTime date;

  TrainingItem.fromJson(Map<String, dynamic> j)
      : eventType = j['eventType'] ?? '',
        skillName = j['skillName'],
        title = j['title'],
        date = _date(j['date']);
}

class TrainingHistory {
  final int started, completed, ready, reassessed;
  final List<TrainingItem> items;

  TrainingHistory.fromJson(Map<String, dynamic> j)
      : started = _int(j['started']),
        completed = _int(j['completed']),
        ready = _int(j['ready']),
        reassessed = _int(j['reassessed']),
        items = (j['items'] as List? ?? const [])
            .map((e) => TrainingItem.fromJson(e as Map<String, dynamic>))
            .toList();
}

// ---------------- Objectif professionnel ----------------

class GoalGap {
  final String skillName;
  final int currentLevel, requiredLevel;

  GoalGap.fromJson(Map<String, dynamic> j)
      : skillName = j['skillName'] ?? '—',
        currentLevel = _int(j['currentLevel']),
        requiredLevel = _int(j['requiredLevel']);
}

class GoalPoint {
  final double percent;
  final DateTime date;

  GoalPoint.fromJson(Map<String, dynamic> j)
      : percent = _num(j['percent']),
        date = _date(j['date']);
}

class GoalProgress {
  final String targetRole;
  final double currentPercent, firstPercent, delta;
  final int reached, total;
  final List<GoalGap> remaining;
  final List<GoalPoint> points;

  GoalProgress.fromJson(Map<String, dynamic> j)
      : targetRole = j['targetRole'] ?? 'Objectif non défini',
        currentPercent = _num(j['currentPercent']),
        firstPercent = _num(j['firstPercent']),
        delta = _num(j['delta']),
        reached = _int(j['reached']),
        total = _int(j['total']),
        remaining = (j['remaining'] as List? ?? const [])
            .map((e) => GoalGap.fromJson(e as Map<String, dynamic>))
            .toList(),
        points = (j['points'] as List? ?? const [])
            .map((e) => GoalPoint.fromJson(e as Map<String, dynamic>))
            .toList();
}

// ---------------- Résumé ----------------

class ProgressSummary {
  final int assessmentsDone, levelsPassed, skillsImproved, trainingsCompleted;
  final double averageAssessmentScore;

  ProgressSummary.fromJson(Map<String, dynamic> j)
      : assessmentsDone = _int(j['assessmentsDone']),
        levelsPassed = _int(j['levelsPassed']),
        skillsImproved = _int(j['skillsImproved']),
        trainingsCompleted = _int(j['trainingsCompleted']),
        averageAssessmentScore = _num(j['averageAssessmentScore']);
}

class ProgressOverview {
  final ScoreHistory score;
  final GoalProgress goal;
  final ProgressSummary summary;

  ProgressOverview.fromJson(Map<String, dynamic> j)
      : score = ScoreHistory.fromJson(j['score']),
        goal = GoalProgress.fromJson(j['goal']),
        summary = ProgressSummary.fromJson(j['summary']);
}