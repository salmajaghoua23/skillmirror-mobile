package com.skillmirror.matching;

import com.skillmirror.matching.MatchingAlgorithm.*;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

class MatchingAlgorithmTest {

    private static Candidate candidate(Map<String, Integer> levels, double years) {
        return new Candidate(levels, years, "Maroc", "Tanger", false, "informatique developpement web");
    }

    private static Offer offer(String exp, boolean remote, SkillReq... skills) {
        return new Offer("Développeur web", "Développement web avec Spring et React", "Tanger",
                remote, exp, List.of(skills));
    }

    @Test
    void aliasesAreComparedAsTheSameSkill() {
        assertEquals(SkillAliasNormalizer.canonical("Spring Boot"), SkillAliasNormalizer.canonical("springboot"));
        assertEquals(SkillAliasNormalizer.canonical("PostgreSQL"), SkillAliasNormalizer.canonical("Postgres"));
        assertEquals("c++", SkillAliasNormalizer.canonical("C++"));
    }

    @Test
    void perfectCandidateGetsHighScore() {
        Candidate c = candidate(Map.of("java", 80, "spring", 75), 4);
        Result r = MatchingAlgorithm.match(c, offer("INTERMEDIATE", false,
                new SkillReq("Java", true), new SkillReq("Spring Boot", true)));
        assertTrue(r.score() >= 90, "score = " + r.score());
        assertEquals(2, r.matched().size());
        assertTrue(r.missing().isEmpty());
    }

    @Test
    void missingRequiredSkillLowersScore() {
        Candidate c = candidate(Map.of("java", 80), 4);
        Result r = MatchingAlgorithm.match(c, offer("INTERMEDIATE", false,
                new SkillReq("Java", true), new SkillReq("Docker", true)));
        assertTrue(r.score() < 75);
        assertEquals(List.of("Docker"), r.missing());
    }

    @Test
    void weakLevelCountsAsMissing() {
        Candidate c = candidate(Map.of("java", 20), 4);
        Result r = MatchingAlgorithm.match(c, offer("SENIOR", false, new SkillReq("Java", true)));
        assertEquals(List.of("Java"), r.missing());
        assertTrue(r.skillsScore() < 40);
    }

    @Test
    void optionalSkillWeighsLessThanRequired() {
        Candidate c = candidate(Map.of("java", 80), 4);
        Result missOptional = MatchingAlgorithm.match(c, offer("INTERMEDIATE", false,
                new SkillReq("Java", true), new SkillReq("Docker", false)));
        Result missRequired = MatchingAlgorithm.match(c, offer("INTERMEDIATE", false,
                new SkillReq("Java", true), new SkillReq("Docker", true)));
        assertTrue(missOptional.score() > missRequired.score());
    }

    @Test
    void remoteOfferIgnoresDistance() {
        Candidate far = new Candidate(Map.of("java", 80), 4, "France", "Paris", false, "informatique");
        Offer remote = new Offer("Dev", "java", "Tanger", true, null, List.of(new SkillReq("Java", true)));
        Offer onsite = new Offer("Dev", "java", "Tanger", false, null, List.of(new SkillReq("Java", true)));
        assertTrue(MatchingAlgorithm.match(far, remote).profileScore()
                > MatchingAlgorithm.match(far, onsite).profileScore());
    }

    @Test
    void offerWithoutSkillsFallsBackToDomain() {
        Candidate c = candidate(Map.of(), 0);
        Result r = MatchingAlgorithm.match(c, new Offer("Développeur web", "web informatique", "Tanger",
                false, null, List.of()));
        assertTrue(r.score() > 50);
    }
}