package com.skillmirror.roadmap;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "roadmap_steps")
@Getter @Setter
public class RoadmapStep {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    @Column(name = "roadmap_id") private UUID roadmapId;
    @Column(name = "skill_id") private UUID skillId;
    @Column(name = "level") private String level;
    @Column(name = "sort_order") private int sortOrder;
    @Column(name = "status") private String status = "LOCKED";
    @Column(name = "updated_at") private Instant updatedAt = Instant.now();
}