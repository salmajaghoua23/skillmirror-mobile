package com.skillmirror.matching;

import com.skillmirror.matching.MatchingDtos.JobMatchDto;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/matching")
@RequiredArgsConstructor
public class MatchingController {

    private final JobMatchingService service;

    @GetMapping("/offers")
    public List<JobMatchDto> offers(Authentication auth,
                                    @RequestParam(defaultValue = "0") int minScore,
                                    @RequestParam(defaultValue = "50") int limit) {
        return service.list(auth.getName(), minScore, limit);
    }

    @GetMapping("/offers/{offerId}")
    public JobMatchDto detail(Authentication auth, @PathVariable UUID offerId) {
        return service.detail(auth.getName(), offerId);
    }

    @PostMapping("/refresh")
    public List<JobMatchDto> refresh(Authentication auth) {
        return service.forceRefresh(auth.getName());
    }
}