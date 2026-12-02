package com.skillmirror.matching;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface JobMatchRepository extends JpaRepository<JobMatch, UUID> {
    List<JobMatch> findByProfileId(UUID profileId);
    List<JobMatch> findByProfileIdOrderByMatchScoreDesc(UUID profileId);
    Optional<JobMatch> findByProfileIdAndOfferId(UUID profileId, UUID offerId);
}