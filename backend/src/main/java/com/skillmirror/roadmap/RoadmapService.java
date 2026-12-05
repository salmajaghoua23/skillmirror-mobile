package com.skillmirror.roadmap;

import com.skillmirror.assessment.AssessmentService;
import com.skillmirror.assessment.LevelProgress;
import com.skillmirror.assessment.LevelProgressRepository;
import com.skillmirror.assessment.QuestionGenerator;
import com.skillmirror.candidate.service.CandidateAccess;
import com.skillmirror.common.Profile;
import com.skillmirror.recruiter.offer.SkillMatcher;
import com.skillmirror.roadmap.RoadmapDtos.*;
import com.skillmirror.skills.Skill;
import com.skillmirror.skills.SkillRepository;
import com.skillmirror.common.AfterCommitRunner;
import com.skillmirror.history.ProgressHistoryService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.Instant;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Roadmap personnalisée :
 *  - une roadmap par candidat, 5 étapes actives maximum ;
 *  - une étape = une compétence + un niveau (Débutant puis Intermédiaire) + ses ressources ;
 *  - une seule étape ouverte à la fois, les suivantes sont verrouillées ;
 *  - « Ready » (toutes les ressources cochées) lance le test du niveau complet (5 listes) ;
 *  - l'étape est terminée quand le niveau est réussi (PASSED) dans level_progress.
 */
@Service
@RequiredArgsConstructor
public class RoadmapService {

    private static final int MAX_ACTIVE = 5;
    private static final List<String> ROAD_LEVELS = List.of("BEGINNER", "INTERMEDIATE");
    private static final int NB_LISTS = QuestionGenerator.LISTS_PER_LEVEL;

    private final CandidateAccess access;
    private final SkillRepository skills;
    private final LearningResourceRepository resources;
    private final RoadmapRepository roadmaps;
    private final RoadmapStepRepository steps;
    private final StepResourceRepository stepResources;
    private final LevelProgressRepository progresses;
    private final AssessmentService assessmentService;
    private final ProgressHistoryService progressHistory;
    private final AfterCommitRunner afterCommit;

    private record Cand(Skill skill, String level, int prio) {}

    // ------------------------------------------------------------------
    // Lire (et mettre à jour) la roadmap
    // ------------------------------------------------------------------

    @Transactional
    public RoadmapOut get(String uid) {
        Profile me = access.candidate(uid);
        Roadmap rm = roadmaps.findByProfileId(me.getId()).orElseGet(() -> {
            Roadmap r = new Roadmap();
            r.setProfileId(me.getId());
            return roadmaps.save(r);
        });
        Map<String, LevelProgress> prog = progressMap(me.getId());
        syncWithTests(rm, prog);
        fill(me.getId(), rm, prog);
        normalizeStatuses(rm);
        return build(rm, prog);
    }

    /** Une étape passe à TERMINÉ quand le niveau correspondant est réussi dans les tests. */
    private void syncWithTests(Roadmap rm, Map<String, LevelProgress> prog) {
        for (RoadmapStep s : steps.findByRoadmapIdOrderBySortOrderAsc(rm.getId())) {
            if ("DONE".equals(s.getStatus())) continue;
            LevelProgress p = prog.get(key(s.getSkillId(), s.getLevel()));
            if (p != null && "PASSED".equals(p.getStatus())) {
                s.setStatus("DONE");
                s.setUpdatedAt(Instant.now());
                steps.save(s);
                afterCommit.run("Historique formation", () -> progressHistory.recordTraining(
                        rm.getProfileId(), s.getSkillId(), s.getId(), "COMPLETED", null));
            }
        }
    }

    /** Ajoute des étapes (jusqu'à 5 actives) pour les compétences à travailler. */
    private void fill(UUID profileId, Roadmap rm, Map<String, LevelProgress> prog) {
        List<RoadmapStep> existing = steps.findByRoadmapIdOrderBySortOrderAsc(rm.getId());
        Set<String> have = existing.stream()
                .map(s -> key(s.getSkillId(), s.getLevel())).collect(Collectors.toSet());
        long active = existing.stream().filter(s -> !"DONE".equals(s.getStatus())).count();
        if (active >= MAX_ACTIVE) return;

        Set<String> mine = assessmentService.profileSkills(profileId);
        List<Cand> cands = new ArrayList<>();
        for (Skill s : skills.findAllById(resources.skillIdsWithResources())) {
            String target = null;
            for (String lv : ROAD_LEVELS) {
                LevelProgress p = prog.get(key(s.getId(), lv));
                if (p == null || !"PASSED".equals(p.getStatus())) { target = lv; break; }
            }
            if (target == null) continue;                                   // tout est validé
            if (have.contains(key(s.getId(), target))) continue;            // déjà dans la roadmap
            if (resources.findBySkillIdAndLevelOrderBySortOrderAsc(s.getId(), target).isEmpty()) continue;

            LevelProgress p = prog.get(key(s.getId(), target));
            int prio = (p != null && "FAILED".equals(p.getStatus())) ? 0
                    : mine.contains(SkillMatcher.normalize(s.getName())) ? 1 : 2;
            cands.add(new Cand(s, target, prio));
        }
        cands.sort(Comparator.comparingInt(Cand::prio)
                .thenComparing(c -> c.skill().getName(), String.CASE_INSENSITIVE_ORDER));

        int pos = existing.stream().mapToInt(RoadmapStep::getSortOrder).max().orElse(0) + 1;
        for (Cand c : cands) {
            if (active >= MAX_ACTIVE) break;
            RoadmapStep st = new RoadmapStep();
            st.setRoadmapId(rm.getId());
            st.setSkillId(c.skill().getId());
            st.setLevel(c.level());
            st.setSortOrder(pos++);
            st.setStatus("LOCKED");
            st = steps.save(st);
            for (LearningResource r : resources
                    .findBySkillIdAndLevelOrderBySortOrderAsc(c.skill().getId(), c.level())) {
                StepResource sr = new StepResource();
                sr.setStepId(st.getId());
                sr.setResourceId(r.getId());
                stepResources.save(sr);
            }
            active++;
        }
    }

    /** La première étape non terminée est ouverte, les suivantes sont verrouillées. */
    private void normalizeStatuses(Roadmap rm) {
        boolean opened = false;
        for (RoadmapStep s : steps.findByRoadmapIdOrderBySortOrderAsc(rm.getId())) {
            if ("DONE".equals(s.getStatus())) continue;
            String wanted = opened ? "LOCKED" : "IN_PROGRESS";
            opened = true;
            if (!wanted.equals(s.getStatus())) {
                s.setStatus(wanted);
                s.setUpdatedAt(Instant.now());
                steps.save(s);
                if ("IN_PROGRESS".equals(wanted)) {
                    afterCommit.run("Historique formation", () -> progressHistory.recordTraining(
                            rm.getProfileId(), s.getSkillId(), s.getId(), "STARTED", null));
                }
            }
        }
    }

    // ------------------------------------------------------------------
    // Cocher / décocher une ressource
    // ------------------------------------------------------------------

    @Transactional
    public RoadmapOut tick(String uid, UUID stepResourceId, boolean done) {
        Profile me = access.candidate(uid);
        Roadmap rm = roadmapOf(me);
        StepResource sr = stepResources.findById(stepResourceId).orElseThrow(() ->
                new ResponseStatusException(HttpStatus.NOT_FOUND, "Ressource introuvable"));
        RoadmapStep st = steps.findById(sr.getStepId())
                .filter(s -> rm.getId().equals(s.getRoadmapId()))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Étape introuvable"));
        if (!"IN_PROGRESS".equals(st.getStatus())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Cette étape est verrouillée ou déjà terminée");
        }
        sr.setDone(done);
        sr.setDoneAt(done ? Instant.now() : null);
        stepResources.save(sr);
        return get(uid);
    }

    // ------------------------------------------------------------------
    // Bouton « Ready » : prépare la réévaluation du niveau complet
    // ------------------------------------------------------------------

    @Transactional
    public ReadyOut ready(String uid, UUID stepId) {
        Profile me = access.candidate(uid);
        Roadmap rm = roadmapOf(me);
        RoadmapStep st = steps.findById(stepId)
                .filter(s -> rm.getId().equals(s.getRoadmapId()))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Étape introuvable"));
        if (!"IN_PROGRESS".equals(st.getStatus())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Cette étape est verrouillée ou déjà terminée");
        }
        List<StepResource> list = stepResources.findByStepId(st.getId());
        if (list.isEmpty() || !list.stream().allMatch(StepResource::isDone)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Terminez toutes les ressources avant de passer le test");
        }
        // Niveau échoué : on le remet à zéro pour permettre un nouvel essai complet
        progresses.findByProfileIdAndSkillIdAndLevel(me.getId(), st.getSkillId(), st.getLevel())
                .filter(p -> "FAILED".equals(p.getStatus()))
                .ifPresent(p -> assessmentService.restart(uid, st.getSkillId(), st.getLevel()));
        afterCommit.run("Historique formation", () -> progressHistory.recordTraining(
                me.getId(), st.getSkillId(), st.getId(), "READY", null));
        return new ReadyOut(st.getSkillId(), st.getLevel());
    }

    // ------------------------------------------------------------------
    // Construction de la réponse
    // ------------------------------------------------------------------

    private RoadmapOut build(Roadmap rm, Map<String, LevelProgress> prog) {
        List<RoadmapStep> list = steps.findByRoadmapIdOrderBySortOrderAsc(rm.getId());
        if (list.isEmpty()) return new RoadmapOut(0, 0, 0, List.of());

        Set<UUID> stepIds = list.stream().map(RoadmapStep::getId).collect(Collectors.toSet());
        Map<UUID, List<StepResource>> byStep = stepResources.findByStepIdIn(stepIds).stream()
                .collect(Collectors.groupingBy(StepResource::getStepId));
        Set<UUID> resIds = byStep.values().stream().flatMap(List::stream)
                .map(StepResource::getResourceId).collect(Collectors.toSet());
        Map<UUID, LearningResource> resById = new HashMap<>();
        resources.findAllById(resIds).forEach(r -> resById.put(r.getId(), r));
        Map<UUID, String> names = new HashMap<>();
        skills.findAllById(list.stream().map(RoadmapStep::getSkillId).collect(Collectors.toSet()))
                .forEach(s -> names.put(s.getId(), s.getName()));

        List<StepOut> out = new ArrayList<>();
        int doneSteps = 0;
        int sumPct = 0;
        for (RoadmapStep st : list) {
            List<StepResource> srs = new ArrayList<>(byStep.getOrDefault(st.getId(), List.of()));
            srs.sort(Comparator.comparingInt(sr -> {
                LearningResource r = resById.get(sr.getResourceId());
                return r == null ? 0 : r.getSortOrder();
            }));
            List<ResourceOut> ros = new ArrayList<>();
            for (StepResource sr : srs) {
                LearningResource r = resById.get(sr.getResourceId());
                if (r == null) continue;
                ros.add(new ResourceOut(sr.getId(), r.getTitle(), r.getUrl(), r.getType(),
                        r.getDurationMin(), sr.isDone()));
            }
            int total = ros.size();
            int done = (int) ros.stream().filter(ResourceOut::done).count();
            boolean stepDone = "DONE".equals(st.getStatus());
            int pct = stepDone ? 100 : (total == 0 ? 0 : (int) Math.round(100.0 * done / total));
            if (stepDone) doneSteps++;
            sumPct += pct;

            LevelProgress p = prog.get(key(st.getSkillId(), st.getLevel()));
            String levelStatus = p == null ? "NOT_STARTED" : p.getStatus();
            int listsDone = p == null ? 0
                    : ("PASSED".equals(p.getStatus()) || "FAILED".equals(p.getStatus())
                    ? NB_LISTS : p.getNextList() - 1);
            boolean ready = "IN_PROGRESS".equals(st.getStatus()) && total > 0 && done == total;

            out.add(new StepOut(st.getId(), st.getSkillId(), names.getOrDefault(st.getSkillId(), "—"),
                    st.getLevel(), st.getSortOrder(), st.getStatus(), pct, done, total, ready,
                    levelStatus, listsDone, NB_LISTS, ros));
        }
        return new RoadmapOut(sumPct / list.size(), doneSteps, list.size(), out);
    }

    // ------------------------------------------------------------------
    // Outils
    // ------------------------------------------------------------------

    private Roadmap roadmapOf(Profile me) {
        return roadmaps.findByProfileId(me.getId()).orElseThrow(() ->
                new ResponseStatusException(HttpStatus.NOT_FOUND, "Roadmap introuvable"));
    }

    private static String key(UUID skillId, String level) { return skillId + ":" + level; }

    private Map<String, LevelProgress> progressMap(UUID profileId) {
        return progresses.findByProfileId(profileId).stream()
                .collect(Collectors.toMap(
                        p -> key(p.getSkillId(), p.getLevel()), p -> p, (x, y) -> x));
    }
}