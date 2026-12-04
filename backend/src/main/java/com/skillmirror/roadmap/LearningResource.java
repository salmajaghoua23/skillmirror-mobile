package com.skillmirror.roadmap;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import java.util.UUID;

@Entity
@Table(name = "learning_resources")
@Getter @Setter
public class LearningResource {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    @Column(name = "skill_id") private UUID skillId;
    @Column(name = "level") private String level;
    @Column(name = "title") private String title;
    @Column(name = "url") private String url;
    @Column(name = "type") private String type;
    @Column(name = "duration_min") private Integer durationMin;
    @Column(name = "language") private String language;
    @Column(name = "sort_order") private int sortOrder;
}