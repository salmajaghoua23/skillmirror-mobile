package com.skillmirror.history;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.UUID;

public interface SkillLevelHistoryRepository extends JpaRepository<SkillLevelHistory, UUID> {

    List<SkillLevelHistory> findByProfileIdOrderByCreatedAtAsc(UUID profileId);

    /** Dernière valeur enregistrée pour chaque compétence du candidat. */
    @Query(value = "select distinct on (skill_id) * from skill_level_history "
            + "where profile_id = :profileId order by skill_id, created_at desc",
            nativeQuery = true)
    List<SkillLevelHistory> latestPerSkill(@Param("profileId") UUID profileId);
}