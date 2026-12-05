package com.skillmirror.history;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "skill_level_history")
@Getter
@Setter
@NoArgsConstructor
public class SkillLevelHistory {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(name = "profile_id", nullable = false)
    private UUID profileId;

    @Column(name = "skill_id", nullable = false)
    private UUID skillId;

    @Column(name = "level_score", nullable = false)
    private Integer levelScore;

    /** DEBUTANT | INTERMEDIAIRE | AVANCE */
    @Column(name = "level_label")
    private String levelLabel;

    /** CV | ASSESSMENT | TRAINING */
    private String source;

    @Column(name = "created_at", updatable = false)
    private Instant createdAt;

    @PrePersist
    void onCreate() {
        if (createdAt == null) createdAt = Instant.now();
    }
}