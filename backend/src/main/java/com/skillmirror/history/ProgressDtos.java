package com.skillmirror.history;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

/** Tous les objets d'entrée / sortie de la Phase 8 (un seul fichier). */
public final class ProgressDtos {

    private ProgressDtos() {}

    // ---------- Scores ----------
    public record ScorePoint(double global, double cv, double form, double assessment,
                             String source, Instant date) {}

    /** trend : UP | DOWN | STABLE (variation entre les deux derniers points). */
    public record ScoreHistory(double current, double first, double delta, double best,
                               String trend, List<ScorePoint> points) {}

    // ---------- Compétences ----------
    public record SkillPoint(int level, String label, String source, Instant date) {}

    public record SkillEvolution(UUID skillId, String skillName, int firstLevel, int currentLevel,
                                 int delta, String currentLabel, Integer requiredLevel,
                                 List<SkillPoint> points) {}

    // ---------- Évaluations ----------
    public record AssessmentItem(UUID id, UUID skillId, String skillName, String level, Integer listNo,
                                 String status, Double score, Integer totalQuestions,
                                 Instant startedAt, Instant finishedAt) {}

    public record LevelStatusItem(UUID skillId, String skillName, String level, String status,
                                  int attempt, int listsDone, int listsTotal, double score,
                                  Instant updatedAt) {}

    public record AssessmentHistory(int total, int completed, int levelsPassed,
                                    double averageScore, double bestScore,
                                    List<LevelStatusItem> levels, List<AssessmentItem> items) {}

    // ---------- Formations ----------
    public record TrainingItem(UUID id, UUID skillId, String skillName, UUID stepId,
                               String eventType, String title, Instant date) {}

    public record TrainingHistory(int started, int completed, int ready, int reassessed,
                                  List<TrainingItem> items) {}

    public record TrainingRequest(
            UUID skillId,
            UUID stepId,
            @NotBlank @Pattern(regexp = "STARTED|COMPLETED|READY|REASSESSED",
                    message = "Type d'événement invalide") String eventType,
            @Size(max = 200) String title) {}

    // ---------- Objectif professionnel ----------
    public record GoalGap(UUID skillId, String skillName, int currentLevel, int requiredLevel) {}

    public record GoalPoint(double percent, int reached, int total, Instant date) {}

    public record GoalProgress(String targetRole, double currentPercent, double firstPercent,
                               double delta, int reached, int total,
                               List<GoalGap> remaining, List<GoalPoint> points) {}

    // ---------- Résumé ----------
    public record Summary(int assessmentsDone, int levelsPassed, double averageAssessmentScore,
                          int skillsImproved, int trainingsCompleted) {}

    public record Overview(ScoreHistory score, GoalProgress goal, Summary summary) {}
}