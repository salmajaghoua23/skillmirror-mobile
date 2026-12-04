package com.skillmirror.roadmap;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "roadmaps")
@Getter @Setter
public class Roadmap {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    @Column(name = "profile_id") private UUID profileId;
    @Column(name = "created_at") private Instant createdAt = Instant.now();
}