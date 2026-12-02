package com.skillmirror.matching;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public final class MatchingDtos {

    private MatchingDtos() {}

    public record JobMatchDto(
            UUID offerId, String title, String description, String companyName,
            String location, String contractType, String experienceLevel,
            boolean remote, String salaryRange,
            int matchScore, int skillsScore, int profileScore,
            List<String> matchedSkills, List<String> missingSkills,
            boolean applied,
            String externalUrl, String linkedinUrl, String indeedUrl,
            Instant createdAt) {}
}