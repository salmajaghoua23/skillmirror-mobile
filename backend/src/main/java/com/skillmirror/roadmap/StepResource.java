package com.skillmirror.roadmap;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "step_resources")
@Getter @Setter
public class StepResource {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    @Column(name = "step_id") private UUID stepId;
    @Column(name = "resource_id") private UUID resourceId;
    @Column(name = "done") private boolean done;
    @Column(name = "done_at") private Instant doneAt;
}