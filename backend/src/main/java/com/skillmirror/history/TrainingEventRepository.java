package com.skillmirror.history;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

public interface TrainingEventRepository extends JpaRepository<TrainingEvent, UUID> {

    List<TrainingEvent> findByProfileIdOrderByCreatedAtDesc(UUID profileId);
}