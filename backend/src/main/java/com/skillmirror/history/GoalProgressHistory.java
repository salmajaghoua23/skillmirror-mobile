package com.skillmirror.history;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "goal_progress_history")
@Getter
@Setter
@NoArgsConstructor
public class GoalProgressHistory {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(name = "profile_id", nullable = false)
    private UUID profileId;

    @Column(name = "job_title")
    private String jobTitle;

    @Column(name = "match_percent", nullable = false)
    private Double matchPercent;

    @Column(name = "skills_total", nullable = false)
    private Integer skillsTotal;

    @Column(name = "skills_reached", nullable = false)
    private Integer skillsReached;

    @Column(name = "created_at", updatable = false)
    private Instant createdAt;

    @PrePersist
    void onCreate() {
        if (createdAt == null) createdAt = Instant.now();
    }
}