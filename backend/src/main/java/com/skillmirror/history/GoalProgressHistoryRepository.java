package com.skillmirror.history;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface GoalProgressHistoryRepository extends JpaRepository<GoalProgressHistory, UUID> {

    List<GoalProgressHistory> findByProfileIdOrderByCreatedAtAsc(UUID profileId);

    Optional<GoalProgressHistory> findTopByProfileIdOrderByCreatedAtDesc(UUID profileId);
}