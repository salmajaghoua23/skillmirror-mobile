package com.skillmirror.roadmap;

import java.util.List;
import java.util.UUID;

public final class RoadmapDtos {
    private RoadmapDtos() {}

    public record TickRequest(boolean done) {}

    /** id = identifiant de la ligne étape/ressource (c'est lui qu'on coche). */
    public record ResourceOut(UUID id, String title, String url, String type,
                              Integer durationMin, boolean done) {}

    public record StepOut(UUID id, UUID skillId, String skill, String level, int position,
                          String status, int progress, int doneCount, int totalCount,
                          boolean ready, String levelStatus, int listsDone, int nbLists,
                          List<ResourceOut> resources) {}

    public record RoadmapOut(int progress, int doneSteps, int totalSteps, List<StepOut> steps) {}

    public record ReadyOut(UUID skillId, String level) {}
}