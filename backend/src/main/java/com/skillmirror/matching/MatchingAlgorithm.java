package com.skillmirror.matching;

import java.text.Normalizer;
import java.util.*;

/**
 * score final = 70 % compétences + 30 % profil
 *  - compétences : ratio = min(niveau candidat / niveau requis, 1), poids 2 si obligatoire, 1 sinon
 *  - profil : domaine 45 %, expérience 30 %, lieu 25 %
 */
public final class MatchingAlgorithm {

    private MatchingAlgorithm() {}

    public record SkillReq(String name, boolean required) {}

    public record Candidate(Map<String, Integer> levels, double years, String country,
                            String region, boolean mobility, String text) {}

    public record Offer(String title, String description, String location, boolean remote,
                        String experienceLevel, List<SkillReq> skills) {}

    public record Result(int score, int skillsScore, int profileScore,
                         List<String> matched, List<String> missing) {}

    static final double MATCHED_RATIO = 0.7;

    public static Result match(Candidate c, Offer o) {
        double domain = domainScore(c, o);
        double profile = 0.45 * domain + 0.30 * experienceScore(c, o) + 0.25 * locationScore(c, o);

        List<String> matched = new ArrayList<>();
        List<String> missing = new ArrayList<>();
        double skills;

        if (o.skills() == null || o.skills().isEmpty()) {
            skills = domain;
        } else {
            int required = requiredLevel(o.experienceLevel());
            double total = 0, got = 0;
            for (SkillReq s : o.skills()) {
                double w = s.required() ? 2 : 1;
                int level = c.levels().getOrDefault(SkillAliasNormalizer.canonical(s.name()), 0);
                double ratio = Math.min(level / (double) required, 1.0);
                total += w;
                got += w * ratio;
                (ratio >= MATCHED_RATIO ? matched : missing).add(s.name());
            }
            skills = total == 0 ? 0 : 100.0 * got / total;
        }

        int finalScore = (int) Math.round(0.7 * skills + 0.3 * profile);
        return new Result(clamp(finalScore), clamp((int) Math.round(skills)),
                clamp((int) Math.round(profile)), matched, missing);
    }

    static int requiredLevel(String experienceLevel) {
        if (experienceLevel == null) return 50;
        return switch (experienceLevel) {
            case "JUNIOR" -> 40;
            case "INTERMEDIATE" -> 60;
            case "SENIOR" -> 75;
            default -> 50;
        };
    }

    static double experienceScore(Candidate c, Offer o) {
        if (o.experienceLevel() == null || o.experienceLevel().isBlank()) return 70;
        double need = switch (o.experienceLevel()) {
            case "INTERMEDIATE" -> 2;
            case "SENIOR" -> 5;
            default -> 0;
        };
        if (need == 0 || c.years() >= need) return 100;
        return 100.0 * c.years() / need;
    }

    static double locationScore(Candidate c, Offer o) {
        if (o.remote()) return 100;
        String loc = plain(o.location());
        if (loc.isBlank()) return 70;
        for (String place : new String[]{c.region(), c.country()}) {
            String p = plain(place);
            if (!p.isBlank() && loc.contains(p)) return 100;
        }
        return c.mobility() ? 70 : 30;
    }

    static double domainScore(Candidate c, Offer o) {
        Set<String> wanted = new LinkedHashSet<>();
        for (String w : words(c.text())) if (w.length() >= 4) wanted.add(w);
        if (wanted.isEmpty()) return 50;
        Set<String> offerWords = words(o.title() + " " + o.description());
        int hits = 0;
        for (String w : wanted) if (offerWords.contains(w)) hits++;
        return hits >= 2 ? 100 : hits == 1 ? 75 : 30;
    }

    static String plain(String s) {
        if (s == null) return "";
        return Normalizer.normalize(s, Normalizer.Form.NFD).replaceAll("\\p{M}", "")
                .toLowerCase(Locale.ROOT).trim();
    }

    static Set<String> words(String s) {
        Set<String> out = new HashSet<>();
        for (String w : plain(s).split("[^a-z0-9]+")) if (!w.isBlank()) out.add(w);
        return out;
    }

    private static int clamp(int v) { return Math.max(0, Math.min(100, v)); }
}