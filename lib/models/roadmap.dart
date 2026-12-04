class RoadmapResource {
  final String id, title, url, type;
  final int? durationMin;
  final bool done;

  RoadmapResource({
    required this.id,
    required this.title,
    required this.url,
    required this.type,
    this.durationMin,
    required this.done,
  });

  factory RoadmapResource.fromJson(Map<String, dynamic> j) => RoadmapResource(
    id: j['id'] as String,
    title: j['title'] ?? '',
    url: j['url'] ?? '',
    type: j['type'] ?? 'ARTICLE',
    durationMin: (j['durationMin'] as num?)?.toInt(),
    done: j['done'] == true,
  );
}

class RoadmapStep {
  final String id, skillId, skill, level, status, levelStatus;
  final int position, progress, doneCount, totalCount, listsDone, nbLists;
  final bool ready;
  final List<RoadmapResource> resources;

  RoadmapStep({
    required this.id,
    required this.skillId,
    required this.skill,
    required this.level,
    required this.status,
    required this.levelStatus,
    required this.position,
    required this.progress,
    required this.doneCount,
    required this.totalCount,
    required this.listsDone,
    required this.nbLists,
    required this.ready,
    required this.resources,
  });

  factory RoadmapStep.fromJson(Map<String, dynamic> j) => RoadmapStep(
    id: j['id'] as String,
    skillId: j['skillId'] as String,
    skill: j['skill'] ?? '',
    level: j['level'] ?? '',
    status: j['status'] ?? 'LOCKED',
    levelStatus: j['levelStatus'] ?? 'NOT_STARTED',
    position: (j['position'] as num? ?? 0).toInt(),
    progress: (j['progress'] as num? ?? 0).toInt(),
    doneCount: (j['doneCount'] as num? ?? 0).toInt(),
    totalCount: (j['totalCount'] as num? ?? 0).toInt(),
    listsDone: (j['listsDone'] as num? ?? 0).toInt(),
    nbLists: (j['nbLists'] as num? ?? 5).toInt(),
    ready: j['ready'] == true,
    resources: (j['resources'] as List? ?? const [])
        .map((e) => RoadmapResource.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class Roadmap {
  final int progress, doneSteps, totalSteps;
  final List<RoadmapStep> steps;

  Roadmap({
    required this.progress,
    required this.doneSteps,
    required this.totalSteps,
    required this.steps,
  });

  factory Roadmap.fromJson(Map<String, dynamic> j) => Roadmap(
    progress: (j['progress'] as num? ?? 0).toInt(),
    doneSteps: (j['doneSteps'] as num? ?? 0).toInt(),
    totalSteps: (j['totalSteps'] as num? ?? 0).toInt(),
    steps: (j['steps'] as List? ?? const [])
        .map((e) => RoadmapStep.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}