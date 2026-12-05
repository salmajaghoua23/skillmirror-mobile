package com.skillmirror.history;

import com.skillmirror.history.ProgressDtos.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/history")
@RequiredArgsConstructor
public class ProgressHistoryController {

    private final ProgressQueryService service;

    /** Résumé : score, objectif et statistiques. */
    @GetMapping("/overview")
    public Overview overview(Authentication auth) {
        return service.overview(auth.getName());
    }

    /** Historique des scores. */
    @GetMapping("/scores")
    public ScoreHistory scores(Authentication auth) {
        return service.scores(auth.getName());
    }

    /** Évolution du niveau de chaque compétence. */
    @GetMapping("/skills")
    public List<SkillEvolution> skills(Authentication auth) {
        return service.skills(auth.getName());
    }

    /** Historique des évaluations et des niveaux validés. */
    @GetMapping("/assessments")
    public AssessmentHistory assessments(Authentication auth) {
        return service.assessments(auth.getName());
    }

    /** Historique des formations. */
    @GetMapping("/training")
    public TrainingHistory training(Authentication auth) {
        return service.training(auth.getName());
    }

    /** Suivi de l'objectif professionnel. */
    @GetMapping("/goal")
    public GoalProgress goal(Authentication auth) {
        return service.goal(auth.getName());
    }

    /** Enregistre un événement de formation (appelé quand une étape de roadmap change d'état). */
    @PostMapping("/training")
    @ResponseStatus(HttpStatus.CREATED)
    public TrainingItem addTraining(Authentication auth, @Valid @RequestBody TrainingRequest req) {
        return service.addTraining(auth.getName(), req);
    }
}