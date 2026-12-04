package com.skillmirror.roadmap;

import com.skillmirror.roadmap.RoadmapDtos.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/api/roadmap")
@RequiredArgsConstructor
public class RoadmapController {

    private final RoadmapService service;

    /** Roadmap du candidat (créée, complétée et synchronisée avec les tests à chaque appel). */
    @GetMapping
    public RoadmapOut get(Authentication auth) {
        return service.get(auth.getName());
    }

    /** Coche ou décoche une ressource. */
    @PostMapping("/resources/{id}")
    public RoadmapOut tick(Authentication auth, @PathVariable UUID id,
                           @Valid @RequestBody TickRequest req) {
        return service.tick(auth.getName(), id, req.done());
    }

    /** Bouton « Ready » : renvoie la compétence et le niveau à tester. */
    @PostMapping("/steps/{id}/ready")
    public ReadyOut ready(Authentication auth, @PathVariable UUID id) {
        return service.ready(auth.getName(), id);
    }
}