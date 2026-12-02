package com.skillmirror.matching;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Entity
@Table(name = "job_matches")
@Getter
@Setter
@NoArgsConstructor
public class JobMatch {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(name = "profile_id", nullable = false)
    private UUID profileId;

    @Column(name = "offer_id", nullable = false)
    private UUID offerId;

    @Column(name = "match_score", nullable = false)
    private Integer matchScore;

    @Column(name = "skills_score")
    private Integer skillsScore;

    @Column(name = "profile_score")
    private Integer profileScore;

    @JdbcTypeCode(SqlTypes.ARRAY)
    @Column(name = "matched_skills", columnDefinition = "text[]")
    private List<String> matchedSkills = new ArrayList<>();

    @JdbcTypeCode(SqlTypes.ARRAY)
    @Column(name = "missing_skills", columnDefinition = "text[]")
    private List<String> missingSkills = new ArrayList<>();

    @Column(name = "updated_at")
    private Instant updatedAt = Instant.now();
}