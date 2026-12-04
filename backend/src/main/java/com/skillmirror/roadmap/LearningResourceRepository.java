package com.skillmirror.roadmap;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import java.util.List;
import java.util.UUID;

public interface LearningResourceRepository extends JpaRepository<LearningResource, UUID> {
    List<LearningResource> findBySkillIdAndLevelOrderBySortOrderAsc(UUID skillId, String level);

    @Query("select distinct r.skillId from LearningResource r")
    List<UUID> skillIdsWithResources();
}