package com.skillmirror.roadmap;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.UUID;

public interface RoadmapStepRepository extends JpaRepository<RoadmapStep, UUID> {
    List<RoadmapStep> findByRoadmapIdOrderBySortOrderAsc(UUID roadmapId);
}