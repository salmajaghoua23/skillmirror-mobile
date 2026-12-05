package com.skillmirror.history;

import com.skillmirror.common.AfterCommitRunner;
import com.skillmirror.history.ProgressMath.Need;
import com.skillmirror.scoring.CandidateSkillLevel;
import com.skillmirror.scoring.CandidateSkillLevelRepository;
import com.skillmirror.scoring.GoalSkillRequirement;
import com.skillmirror.scoring.GoalSkillRequirementRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

/**
 * Côté ÉCRITURE de l'historique (Phase 8).
 *  - snapshot() : compare l'état actuel (niveaux, objectif) au dernier état enregistré
 *    et n'ajoute une ligne que s'il y a eu un changement ;
 *  - recordTraining() : ajoute un événement de formation (appelé par la roadmap, Phase 5).
 */
@Service
@RequiredArgsConstructor
public class ProgressHistoryService {

    private final SkillLevelHistoryRepository skillHistory;
    private final GoalProgressHistoryRepository goalHistory;
    private final TrainingEventRepository trainingRepo;
    private final CandidateSkillLevelRepository levels;
    private final GoalSkillRequirementRepository requirements;
    private final AfterCommitRunner afterCommit;

    /** Appelé par ScoreService.recompute() : l'historique est écrit après le commit du score. */
    public void snapshotAfterCommit(UUID profileId) {
        afterCommit.run("Historique de progression", () -> snapshot(profileId));
    }

    @Transactional
    public void snapshot(UUID profileId) {
        snapshotSkills(profileId);
        snapshotGoal(profileId);
    }

    @Transactional
    public TrainingEvent recordTraining(UUID profileId, UUID skillId, UUID stepId,
                                        String eventType, String title) {
        TrainingEvent e = new TrainingEvent();
        e.setProfileId(profileId);
        e.setSkillId(skillId);
        e.setRoadmapStepId(stepId);
        e.setEventType(eventType);
        e.setTitle(title == null || title.isBlank() ? null : title.trim());
        return trainingRepo.save(e);
    }
    private void snapshotSkills(UUID profileId) {
        Map<UUID, SkillLevelHistory> last = skillHistory.latestPerSkill(profileId).stream()
                .collect(Collectors.toMap(SkillLevelHistory::getSkillId, h -> h, (a, b) -> a));

        List<SkillLevelHistory> toSave = new ArrayList<>();
        Set<UUID> done = new HashSet<>();
        for (CandidateSkillLevel row : levels.findByProfileId(profileId)) {
            if (row.getLevelScore() == null || !done.add(row.getSkillId())) continue;
            SkillLevelHistory previous = last.get(row.getSkillId());
            Integer previousLevel = previous == null ? null : previous.getLevelScore();
            if (!ProgressMath.levelChanged(previousLevel, row.getLevelScore())) continue;

            SkillLevelHistory h = new SkillLevelHistory();
            h.setProfileId(profileId);
            h.setSkillId(row.getSkillId());
            h.setLevelScore(row.getLevelScore());
            h.setLevelLabel(row.getLevelLabel());
            h.setSource(row.getSource());
            toSave.add(h);
        }
        if (!toSave.isEmpty()) skillHistory.saveAll(toSave);
    }

    private void snapshotGoal(UUID profileId) {
        List<GoalSkillRequirement> reqs = requirements.findByProfileId(profileId);
        if (reqs.isEmpty()) return;

        Map<UUID, Integer> mine = new HashMap<>();
        for (CandidateSkillLevel l : levels.findByProfileId(profileId)) {
            if (l.getLevelScore() != null) mine.merge(l.getSkillId(), l.getLevelScore(), Math::max);
        }
        List<Need> needs = reqs.stream()
                .map(r -> new Need(mine.getOrDefault(r.getSkillId(), 0), r.getRequiredLevel()))
                .toList();

        double percent = ProgressMath.goalPercent(needs);
        String title = reqs.get(0).getJobTitle();

        GoalProgressHistory last = goalHistory.findTopByProfileIdOrderByCreatedAtDesc(profileId).orElse(null);
        if (!ProgressMath.goalChanged(last == null ? null : last.getMatchPercent(),
                last == null ? null : last.getJobTitle(), percent, title)) {
            return;
        }

        GoalProgressHistory g = new GoalProgressHistory();
        g.setProfileId(profileId);
        g.setJobTitle(title);
        g.setMatchPercent(percent);
        g.setSkillsTotal(needs.size());
        g.setSkillsReached(ProgressMath.reached(needs));
        goalHistory.save(g);
    }
}