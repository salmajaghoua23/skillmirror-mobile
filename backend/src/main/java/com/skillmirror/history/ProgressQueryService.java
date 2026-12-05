package com.skillmirror.history;

import com.skillmirror.assessment.Assessment;
import com.skillmirror.assessment.AssessmentRepository;
import com.skillmirror.assessment.LevelProgress;
import com.skillmirror.assessment.LevelProgressRepository;
import com.skillmirror.candidate.service.CandidateAccess;
import com.skillmirror.history.ProgressDtos.*;
import com.skillmirror.history.ProgressMath.Need;
import com.skillmirror.scoring.CandidateScore;
import com.skillmirror.scoring.CandidateScoreRepository;
import com.skillmirror.scoring.CandidateSkillLevel;
import com.skillmirror.scoring.CandidateSkillLevelRepository;
import com.skillmirror.scoring.GoalSkillRequirement;
import com.skillmirror.scoring.GoalSkillRequirementRepository;
import com.skillmirror.skills.SkillRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

/**
 * Côté LECTURE de la Phase 8 : assemble les historiques et les statistiques de progression.
 * Chaque lecture appelle d'abord snapshot() : l'historique est donc toujours à jour,
 * même pour un candidat dont les niveaux existaient avant la Phase 8.
 */
@Service
@RequiredArgsConstructor
@Transactional
public class ProgressQueryService {

    /** Un niveau = 5 listes (voir AssessmentService). */
    private static final int LISTS_PER_LEVEL = 5;
    private static final int MAX_ASSESSMENT_ITEMS = 50;

    private final CandidateAccess access;
    private final CandidateScoreRepository scores;
    private final SkillLevelHistoryRepository skillHistory;
    private final GoalProgressHistoryRepository goalHistory;
    private final TrainingEventRepository trainingRepo;
    private final AssessmentRepository assessments;
    private final LevelProgressRepository levelProgress;
    private final GoalSkillRequirementRepository requirements;
    private final CandidateSkillLevelRepository levels;
    private final SkillRepository skills;
    private final ProgressHistoryService history;

    // ------------------------------------------------------------------
    // API publique (une méthode par endpoint)
    // ------------------------------------------------------------------

    public Overview overview(String uid) {
        UUID pid = access.candidate(uid).getId();
        history.snapshot(pid);

        ScoreHistory score = buildScores(pid);
        GoalProgress goal = buildGoal(pid);
        List<SkillEvolution> evolution = buildSkills(pid);
        AssessmentHistory assessmentHistory = buildAssessments(pid);
        TrainingHistory training = buildTraining(pid);

        Summary summary = new Summary(
                assessmentHistory.completed(),
                assessmentHistory.levelsPassed(),
                assessmentHistory.averageScore(),
                (int) evolution.stream().filter(e -> e.delta() > 0).count(),
                training.completed());
        return new Overview(score, goal, summary);
    }

    public ScoreHistory scores(String uid) {
        return buildScores(access.candidate(uid).getId());
    }

    public List<SkillEvolution> skills(String uid) {
        UUID pid = access.candidate(uid).getId();
        history.snapshot(pid);
        return buildSkills(pid);
    }

    public AssessmentHistory assessments(String uid) {
        return buildAssessments(access.candidate(uid).getId());
    }

    public TrainingHistory training(String uid) {
        return buildTraining(access.candidate(uid).getId());
    }

    public GoalProgress goal(String uid) {
        UUID pid = access.candidate(uid).getId();
        history.snapshot(pid);
        return buildGoal(pid);
    }

    public TrainingItem addTraining(String uid, TrainingRequest req) {
        UUID pid = access.candidate(uid).getId();
        TrainingEvent e = history.recordTraining(pid, req.skillId(), req.stepId(),
                req.eventType(), req.title());
        Set<UUID> ids = new HashSet<>();
        if (e.getSkillId() != null) ids.add(e.getSkillId());
        return toItem(e, skillNames(ids));
    }

    // ------------------------------------------------------------------
    // Scores (candidate_scores est déjà un historique : une ligne par recalcul)
    // ------------------------------------------------------------------

    private ScoreHistory buildScores(UUID pid) {
        List<ScorePoint> all = new ArrayList<>();
        for (CandidateScore s : scores.findByProfileIdOrderByCreatedAtAsc(pid)) {
            all.add(new ScorePoint(
                    ProgressMath.round1(s.getGlobalScore()), ProgressMath.round1(s.getCvScore()),
                    ProgressMath.round1(s.getFormScore()), ProgressMath.round1(s.getAssessmentScore()),
                    s.getSource(), s.getCreatedAt()));
        }
        List<ScorePoint> points = ProgressMath.dedupeConsecutive(all, (a, b) ->
                a.global() == b.global() && a.cv() == b.cv()
                        && a.form() == b.form() && a.assessment() == b.assessment());

        if (points.isEmpty()) return new ScoreHistory(0, 0, 0, 0, "STABLE", List.of());

        double first = points.get(0).global();
        double current = points.get(points.size() - 1).global();
        double best = points.stream().mapToDouble(ScorePoint::global).max().orElse(current);
        double recent = points.size() >= 2 ? current - points.get(points.size() - 2).global() : 0;
        return new ScoreHistory(current, first, ProgressMath.round1(current - first), best,
                ProgressMath.trend(recent), points);
    }

    // ------------------------------------------------------------------
    // Évolution des compétences
    // ------------------------------------------------------------------

    private List<SkillEvolution> buildSkills(UUID pid) {
        Map<UUID, List<SkillLevelHistory>> bySkill = new LinkedHashMap<>();
        for (SkillLevelHistory h : skillHistory.findByProfileIdOrderByCreatedAtAsc(pid)) {
            bySkill.computeIfAbsent(h.getSkillId(), k -> new ArrayList<>()).add(h);
        }
        Map<UUID, String> names = skillNames(bySkill.keySet());
        Map<UUID, Integer> required = new HashMap<>();
        for (GoalSkillRequirement r : requirements.findByProfileId(pid)) {
            required.put(r.getSkillId(), r.getRequiredLevel());
        }

        List<SkillEvolution> out = new ArrayList<>();
        for (Map.Entry<UUID, List<SkillLevelHistory>> e : bySkill.entrySet()) {
            List<SkillPoint> pts = e.getValue().stream()
                    .map(h -> new SkillPoint(h.getLevelScore(), h.getLevelLabel(),
                            h.getSource(), h.getCreatedAt()))
                    .toList();
            SkillPoint first = pts.get(0);
            SkillPoint last = pts.get(pts.size() - 1);
            out.add(new SkillEvolution(e.getKey(), names.getOrDefault(e.getKey(), "—"),
                    first.level(), last.level(), last.level() - first.level(), last.label(),
                    required.get(e.getKey()), pts));
        }
        out.sort(Comparator.comparingInt(SkillEvolution::delta).reversed()
                .thenComparing(SkillEvolution::skillName, String.CASE_INSENSITIVE_ORDER));
        return out;
    }

    // ------------------------------------------------------------------
    // Évaluations (assessments + level_progress)
    // ------------------------------------------------------------------

    private AssessmentHistory buildAssessments(UUID pid) {
        List<Assessment> all = assessments.findByProfileIdOrderByCreatedAtDesc(pid);
        List<LevelProgress> progress = levelProgress.findByProfileId(pid);

        Set<UUID> ids = new HashSet<>();
        all.forEach(a -> ids.add(a.getSkillId()));
        progress.forEach(p -> ids.add(p.getSkillId()));
        Map<UUID, String> names = skillNames(ids);

        List<AssessmentItem> items = all.stream()
                .limit(MAX_ASSESSMENT_ITEMS)
                .map(a -> new AssessmentItem(a.getId(), a.getSkillId(),
                        names.getOrDefault(a.getSkillId(), "—"), a.getLevel(), a.getListNo(),
                        a.getStatus(), a.getScore(), a.getTotalQuestions(),
                        a.getCreatedAt(), a.getFinishedAt()))
                .toList();

        List<Double> done = all.stream()
                .filter(a -> "COMPLETED".equals(a.getStatus()) && a.getScore() != null)
                .map(Assessment::getScore)
                .toList();
        double average = done.stream().mapToDouble(Double::doubleValue).average().orElse(0);
        double best = done.stream().mapToDouble(Double::doubleValue).max().orElse(0);

        List<LevelStatusItem> levelItems = progress.stream()
                .map(p -> {
                    boolean finished = "PASSED".equals(p.getStatus()) || "FAILED".equals(p.getStatus());
                    int listsDone = finished ? LISTS_PER_LEVEL
                            : Math.max(0, Math.min(LISTS_PER_LEVEL, p.getNextList() - 1));
                    return new LevelStatusItem(p.getSkillId(), names.getOrDefault(p.getSkillId(), "—"),
                            p.getLevel(), p.getStatus(), p.getAttempt(), listsDone, LISTS_PER_LEVEL,
                            p.score(), p.getUpdatedAt());
                })
                .sorted(Comparator.comparing(LevelStatusItem::updatedAt,
                        Comparator.nullsLast(Comparator.reverseOrder())))
                .toList();

        int passed = (int) progress.stream().filter(p -> "PASSED".equals(p.getStatus())).count();
        return new AssessmentHistory(all.size(), done.size(), passed,
                ProgressMath.round1(average), ProgressMath.round1(best), levelItems, items);
    }

    // ------------------------------------------------------------------
    // Formations
    // ------------------------------------------------------------------

    private TrainingHistory buildTraining(UUID pid) {
        List<TrainingEvent> events = trainingRepo.findByProfileIdOrderByCreatedAtDesc(pid);
        Set<UUID> ids = new HashSet<>();
        events.forEach(e -> {
            if (e.getSkillId() != null) ids.add(e.getSkillId());
        });
        Map<UUID, String> names = skillNames(ids);

        return new TrainingHistory(
                count(events, "STARTED"), count(events, "COMPLETED"),
                count(events, "READY"), count(events, "REASSESSED"),
                events.stream().map(e -> toItem(e, names)).toList());
    }

    private static int count(List<TrainingEvent> events, String type) {
        return (int) events.stream().filter(e -> type.equals(e.getEventType())).count();
    }

    private TrainingItem toItem(TrainingEvent e, Map<UUID, String> names) {
        return new TrainingItem(e.getId(), e.getSkillId(),
                e.getSkillId() == null ? null : names.get(e.getSkillId()),
                e.getRoadmapStepId(), e.getEventType(), e.getTitle(), e.getCreatedAt());
    }

    // ------------------------------------------------------------------
    // Objectif professionnel
    // ------------------------------------------------------------------

    private GoalProgress buildGoal(UUID pid) {
        List<GoalSkillRequirement> reqs = requirements.findByProfileId(pid);
        if (reqs.isEmpty()) {
            return new GoalProgress("Objectif non défini", 0, 0, 0, 0, 0, List.of(), List.of());
        }

        Map<UUID, Integer> mine = new HashMap<>();
        for (CandidateSkillLevel l : levels.findByProfileId(pid)) {
            if (l.getLevelScore() != null) mine.merge(l.getSkillId(), l.getLevelScore(), Math::max);
        }
        List<Need> needs = reqs.stream()
                .map(r -> new Need(mine.getOrDefault(r.getSkillId(), 0), r.getRequiredLevel()))
                .toList();
        double current = ProgressMath.goalPercent(needs);

        Map<UUID, String> names = skillNames(new HashSet<>(reqs.stream()
                .map(GoalSkillRequirement::getSkillId).toList()));
        List<GoalGap> remaining = reqs.stream()
                .filter(r -> mine.getOrDefault(r.getSkillId(), 0) < r.getRequiredLevel())
                .map(r -> new GoalGap(r.getSkillId(), names.getOrDefault(r.getSkillId(), "—"),
                        mine.getOrDefault(r.getSkillId(), 0), r.getRequiredLevel()))
                .sorted(Comparator.comparingInt((GoalGap g) -> g.requiredLevel() - g.currentLevel()).reversed())
                .limit(8)
                .toList();

        List<GoalPoint> points = goalHistory.findByProfileIdOrderByCreatedAtAsc(pid).stream()
                .map(g -> new GoalPoint(g.getMatchPercent(), g.getSkillsReached(),
                        g.getSkillsTotal(), g.getCreatedAt()))
                .toList();
        double first = points.isEmpty() ? current : points.get(0).percent();

        return new GoalProgress(reqs.get(0).getJobTitle(), current, first,
                ProgressMath.round1(current - first), ProgressMath.reached(needs), needs.size(),
                remaining, points);
    }

    // ------------------------------------------------------------------

    private Map<UUID, String> skillNames(Collection<UUID> ids) {
        Set<UUID> wanted = new HashSet<>();
        for (UUID id : ids) if (id != null) wanted.add(id);
        Map<UUID, String> names = new HashMap<>();
        if (wanted.isEmpty()) return names;
        skills.findAllById(wanted).forEach(s -> names.put(s.getId(), s.getName()));
        return names;
    }
}