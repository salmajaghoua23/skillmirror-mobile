package com.skillmirror.matching;

import com.skillmirror.matching.MatchingAlgorithm.SkillReq;
import com.skillmirror.recruiter.offer.JobOffer;
import org.springframework.stereotype.Service;

import java.text.Normalizer;
import java.util.*;
import java.util.regex.Pattern;

@Service
public class OfferAnalysisService {

    private static final int MAX_DETECTED = 8;

    public List<SkillReq> analyze(JobOffer offer, Collection<String> knownSkillNames) {
        List<SkillReq> result = new ArrayList<>();
        Set<String> seen = new HashSet<>();

        offer.getSkills().forEach(s -> {
            if (seen.add(SkillAliasNormalizer.canonical(s.getSkillName()))) {
                result.add(new SkillReq(s.getSkillName(), !Boolean.FALSE.equals(s.getRequired())));
            }
        });

        String text = plain(offer.getTitle() + " " + offer.getDescription());
        int detected = 0;
        for (String name : knownSkillNames) {
            if (detected >= MAX_DETECTED) break;
            if (name == null || name.trim().length() < 2) continue;
            String key = SkillAliasNormalizer.canonical(name);
            if (seen.contains(key)) continue;
            Pattern p = Pattern.compile("(?<![a-z0-9+#])" + Pattern.quote(plain(name)) + "(?![a-z0-9+#])");
            if (p.matcher(text).find()) {
                seen.add(key);
                result.add(new SkillReq(name, false));
                detected++;
            }
        }
        return result;
    }

    private static String plain(String s) {
        return Normalizer.normalize(s == null ? "" : s, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "").toLowerCase(Locale.ROOT);
    }
}