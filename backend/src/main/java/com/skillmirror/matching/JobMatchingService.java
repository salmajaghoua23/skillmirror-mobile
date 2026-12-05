package com.skillmirror.matching;

import com.skillmirror.candidate.entity.CandidateProfile;
import com.skillmirror.candidate.repository.CandidateProfileRepository;
import com.skillmirror.candidate.service.CandidateAccess;
import com.skillmirror.common.Profile;
import com.skillmirror.matching.MatchingAlgorithm.Candidate;
import com.skillmirror.matching.MatchingAlgorithm.Offer;
import com.skillmirror.matching.MatchingDtos.JobMatchDto;
import com.skillmirror.recruiter.RecruiterProfileRepository;
import com.skillmirror.recruiter.offer.ApplicationRepository;
import com.skillmirror.recruiter.offer.JobOffer;
import com.skillmirror.recruiter.offer.JobOfferRepository;
import com.skillmirror.scoring.CandidateSkillLevel;
import com.skillmirror.scoring.CandidateSkillLevelRepository;
import com.skillmirror.scoring.CvSnapshotLoader;
import com.skillmirror.skills.Skill;
import com.skillmirror.skills.SkillRepository;
import com.skillmirror.common.AfterCommitRunner;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.*;

@Service
@RequiredArgsConstructor
public class JobMatchingService {

    private static final Logger log = LoggerFactory.getLogger(JobMatchingService.class);

    /** Niveau supposé d'une compétence du CV qui n'a pas encore été évaluée. */
    private static final int DEFAULT_CV_LEVEL = 30;

    private final CandidateAccess access;
    private final JobMatchRepository matches;
    private final JobOfferRepository offers;
    private final CandidateSkillLevelRepository levels;
    private final SkillRepository skills;
    private final CandidateProfileRepository candidateProfiles;
    private final CvSnapshotLoader cvLoader;
    private final OfferAnalysisService analysis;
    private final RecruiterProfileRepository recruiters;
    private final ApplicationRepository applications;
    private final ExternalLinkService links;
    private final AfterCommitRunner afterCommit;

    @Transactional
    public List<JobMatchDto> list(String uid, int minScore, int limit) {
        Profile me = access.candidate(uid);
        ensureFresh(me.getId());
        return matches.findByProfileIdOrderByMatchScoreDesc(me.getId()).stream()
                .filter(m -> m.getMatchScore() >= minScore)
                .limit(Math.max(1, limit))
                .map(m -> toDto(m, me.getId()))
                .filter(Objects::nonNull)
                .toList();
    }

    @Transactional
    public JobMatchDto detail(String uid, UUID offerId) {
        Profile me = access.candidate(uid);
        ensureFresh(me.getId());
        JobMatch m = matches.findByProfileIdAndOfferId(me.getId(), offerId).orElseThrow(() ->
                new ResponseStatusException(HttpStatus.NOT_FOUND, "Offre introuvable ou non publiée"));
        return toDto(m, me.getId());
    }

    @Transactional
    public List<JobMatchDto> forceRefresh(String uid) {
        Profile me = access.candidate(uid);
        doRefresh(me.getId());
        return list(uid, 0, 100);
    }

    /** Appelé par ScoreService. Ne lève jamais d'exception. */
    @Transactional
    public void refresh(UUID profileId) {
        try {
            doRefresh(profileId);
        } catch (RuntimeException e) {
            log.warn("Matching impossible pour {} : {}", profileId, e.getMessage());
        }
    }
    /** Appelé par ScoreService : le matching est calculé après le commit du score. */
    public void refreshAfterCommit(UUID profileId) {
        afterCommit.run("Matching des offres", () -> refresh(profileId));
    }

    private void doRefresh(UUID profileId) {
        Candidate candidate = loadCandidate(profileId);
        List<String> known = skills.findAll().stream().map(Skill::getName).filter(Objects::nonNull).toList();

        List<JobOffer> published = offers.findByStatusOrderByCreatedAtDesc("PUBLISHED");
        Map<UUID, JobMatch> existing = new HashMap<>();
        matches.findByProfileId(profileId).forEach(m -> existing.put(m.getOfferId(), m));

        for (JobOffer o : published) {
            Offer offer = new Offer(o.getTitle(), o.getDescription(), o.getLocation(),
                    Boolean.TRUE.equals(o.getRemote()), o.getExperienceLevel(), analysis.analyze(o, known));
            MatchingAlgorithm.Result r = MatchingAlgorithm.match(candidate, offer);

            JobMatch m = existing.remove(o.getId());
            if (m == null) {
                m = new JobMatch();
                m.setProfileId(profileId);
                m.setOfferId(o.getId());
            }
            m.setMatchScore(r.score());
            m.setSkillsScore(r.skillsScore());
            m.setProfileScore(r.profileScore());
            m.setMatchedSkills(new ArrayList<>(r.matched()));
            m.setMissingSkills(new ArrayList<>(r.missing()));
            m.setUpdatedAt(java.time.Instant.now());
            matches.save(m);
        }
        matches.deleteAll(existing.values());
    }

    private void ensureFresh(UUID profileId) {
        List<JobOffer> published = offers.findByStatusOrderByCreatedAtDesc("PUBLISHED");
        Map<UUID, JobMatch> existing = new HashMap<>();
        matches.findByProfileId(profileId).forEach(m -> existing.put(m.getOfferId(), m));

        boolean stale = existing.size() != published.size();
        for (JobOffer o : published) {
            JobMatch m = existing.get(o.getId());
            if (m == null || (o.getUpdatedAt() != null && o.getUpdatedAt().isAfter(m.getUpdatedAt()))) {
                stale = true;
                break;
            }
        }
        if (stale) doRefresh(profileId);
    }

    private Candidate loadCandidate(UUID profileId) {
        Map<UUID, String> names = new HashMap<>();
        skills.findAll().forEach(s -> names.put(s.getId(), s.getName()));

        Map<String, Integer> lv = new HashMap<>();
        for (CandidateSkillLevel row : levels.findByProfileId(profileId)) {
            String name = names.get(row.getSkillId());
            if (name != null && row.getLevelScore() != null) {
                lv.merge(SkillAliasNormalizer.canonical(name), row.getLevelScore(), Math::max);
            }
        }
        CvSnapshotLoader.CvSnapshot cv = cvLoader.load(profileId);
        for (String s : cv.skills()) {
            lv.putIfAbsent(SkillAliasNormalizer.canonical(s), DEFAULT_CV_LEVEL);
        }

        CandidateProfile p = candidateProfiles.findByProfileId(profileId).orElse(null);
        if (p == null) {
            return new Candidate(lv, cv.experienceYears(), null, null, false, "");
        }
        StringBuilder text = new StringBuilder();
        for (String part : new String[]{p.getSector(), p.getStudyField(), p.getTargetOfferDescription(),
                p.getTrainingObjective()}) {
            if (part != null) text.append(part).append(' ');
        }
        if (p.getInterests() != null) p.getInterests().forEach(i -> text.append(i).append(' '));

        return new Candidate(lv, cv.experienceYears(), p.getCountry(), p.getRegion(),
                Boolean.TRUE.equals(p.getMobility()), text.toString());
    }

    private JobMatchDto toDto(JobMatch m, UUID profileId) {
        JobOffer o = offers.findById(m.getOfferId()).orElse(null);
        if (o == null || !"PUBLISHED".equals(o.getStatus())) return null;
        String company = recruiters.findById(o.getRecruiterId()).map(r -> r.getCompanyName()).orElse(null);
        return new JobMatchDto(
                o.getId(), o.getTitle(), o.getDescription(), company,
                o.getLocation(), o.getContractType(), o.getExperienceLevel(),
                Boolean.TRUE.equals(o.getRemote()), o.getSalaryRange(),
                m.getMatchScore(), nz(m.getSkillsScore()), nz(m.getProfileScore()),
                m.getMatchedSkills(), m.getMissingSkills(),
                applications.existsByOfferIdAndCandidateProfileId(o.getId(), profileId),
                o.getExternalUrl(),
                links.linkedin(o.getTitle(), o.getLocation()),
                links.indeed(o.getTitle(), o.getLocation()),
                o.getCreatedAt());
    }

    private static int nz(Integer v) { return v == null ? 0 : v; }
}