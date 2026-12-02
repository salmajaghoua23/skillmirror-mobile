List<String> _list(dynamic v) =>
    (v as List? ?? const []).map((e) => e.toString()).toList();

class JobMatch {
  final String offerId, title, description;
  final String? companyName, location, contractType, experienceLevel, salaryRange;
  final String? externalUrl, linkedinUrl, indeedUrl, createdAt;
  final bool remote, applied;
  final int matchScore, skillsScore, profileScore;
  final List<String> matchedSkills, missingSkills;

  JobMatch({
    required this.offerId,
    required this.title,
    required this.description,
    required this.matchScore,
    this.skillsScore = 0,
    this.profileScore = 0,
    this.companyName,
    this.location,
    this.contractType,
    this.experienceLevel,
    this.salaryRange,
    this.externalUrl,
    this.linkedinUrl,
    this.indeedUrl,
    this.createdAt,
    this.remote = false,
    this.applied = false,
    this.matchedSkills = const [],
    this.missingSkills = const [],
  });

  factory JobMatch.fromJson(Map<String, dynamic> j) => JobMatch(
    offerId: j['offerId'] as String,
    title: j['title'] ?? '',
    description: j['description'] ?? '',
    matchScore: (j['matchScore'] as num? ?? 0).toInt(),
    skillsScore: (j['skillsScore'] as num? ?? 0).toInt(),
    profileScore: (j['profileScore'] as num? ?? 0).toInt(),
    companyName: j['companyName'],
    location: j['location'],
    contractType: j['contractType'],
    experienceLevel: j['experienceLevel'],
    salaryRange: j['salaryRange'],
    externalUrl: j['externalUrl'],
    linkedinUrl: j['linkedinUrl'],
    indeedUrl: j['indeedUrl'],
    createdAt: j['createdAt'],
    remote: j['remote'] == true,
    applied: j['applied'] == true,
    matchedSkills: _list(j['matchedSkills']),
    missingSkills: _list(j['missingSkills']),
  );
}