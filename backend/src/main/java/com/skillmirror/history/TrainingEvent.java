package com.skillmirror.history;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "training_history")
@Getter
@Setter
@NoArgsConstructor
public class TrainingEvent {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(name = "profile_id", nullable = false)
    private UUID profileId;

    @Column(name = "skill_id")
    private UUID skillId;

    @Column(name = "roadmap_step_id")
    private UUID roadmapStepId;

    /** STARTED | COMPLETED | READY | REASSESSED */
    @Column(name = "event_type", nullable = false)
    private String eventType;

    private String title;

    @Column(name = "created_at", updatable = false)
    private Instant createdAt;

    @PrePersist
    void onCreate() {
        if (createdAt == null) createdAt = Instant.now();
    }
}