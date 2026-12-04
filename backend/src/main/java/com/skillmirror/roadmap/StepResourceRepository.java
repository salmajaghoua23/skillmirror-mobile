package com.skillmirror.roadmap;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Collection;
import java.util.List;
import java.util.UUID;

public interface StepResourceRepository extends JpaRepository<StepResource, UUID> {
    List<StepResource> findByStepIdIn(Collection<UUID> stepIds);
    List<StepResource> findByStepId(UUID stepId);
}