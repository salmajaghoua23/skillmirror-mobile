package com.skillmirror.notification;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class NotificationService {
    private static final Logger log = LoggerFactory.getLogger(NotificationService.class);

    private final NotificationRepository repo;
    private final DeviceTokenRepository tokenRepo;
    private final PushService pushService;

    public NotificationService(NotificationRepository repo, DeviceTokenRepository tokenRepo, PushService pushService) {
        this.repo = repo;
        this.tokenRepo = tokenRepo;
        this.pushService = pushService;
    }

    /** Enregistre en base ET envoie un push. Ne lève jamais d'exception. */
    public void notify(String userUid, NotificationType type, String title, String body, Map<String, Object> data) {
        try {
            repo.insert(userUid, type.name(), title, body, data);
            push(userUid, type, title, body, data);
        } catch (Exception e) {
            log.warn("Notification non envoyée: {}", e.getMessage());
        }
    }

    /** Push seulement (messages : pas dans la liste des notifications). */
    public void pushOnly(String userUid, NotificationType type, String title, String body, Map<String, Object> data) {
        try {
            push(userUid, type, title, body, data);
        } catch (Exception e) {
            log.warn("Push non envoyé: {}", e.getMessage());
        }
    }

    private void push(String userUid, NotificationType type, String title, String body, Map<String, Object> data) {
        List<String> tokens = tokenRepo.findTokens(userUid);
        if (tokens.isEmpty()) return;
        Map<String, String> payload = new HashMap<>();
        payload.put("type", type.name());
        if (data != null) data.forEach((k, v) -> payload.put(k, String.valueOf(v)));
        pushService.send(tokens, title, body, payload);
    }

    // ---------- Méthodes prêtes à l'emploi (userUid = UID Firebase) ----------

    public void notifyNewApplication(String recruiterUid, String candidateName, String jobTitle, Object applicationId) {
        notify(recruiterUid, NotificationType.APPLICATION_RECEIVED,
                "Nouvelle candidature",
                candidateName + " a postulé à « " + jobTitle + " »",
                Map.of("applicationId", String.valueOf(applicationId)));
    }

    public void notifyApplicationStatus(String candidateUid, String jobTitle, String status, Object applicationId) {
        notify(candidateUid, NotificationType.APPLICATION_STATUS,
                "Mise à jour de votre candidature",
                "Votre candidature pour « " + jobTitle + " » est maintenant : " + status,
                Map.of("applicationId", String.valueOf(applicationId), "status", status));
    }

    public void notifyAssessmentCompleted(String candidateUid, String skillName, Number score, Object assessmentId) {
        notify(candidateUid, NotificationType.ASSESSMENT_COMPLETED,
                "Évaluation terminée",
                "Votre évaluation « " + skillName + " » est terminée. Score : " + score,
                Map.of("assessmentId", String.valueOf(assessmentId)));
    }

    public void notifyJobMatch(String candidateUid, String jobTitle, int matchPercent, Object jobOfferId) {
        notify(candidateUid, NotificationType.JOB_MATCH,
                "Nouvelle offre pour vous",
                "« " + jobTitle + " » correspond à " + matchPercent + "% à votre profil",
                Map.of("jobOfferId", String.valueOf(jobOfferId)));
    }
    public void notifyNewMessage(String recipientUid, String senderName, String preview, String conversationId) {
        try {
            Map<String, Object> data = Map.of("conversationId", conversationId, "senderName", senderName);
            repo.upsertUnreadMessage(recipientUid, conversationId, senderName, preview, data);
            push(recipientUid, NotificationType.NEW_MESSAGE, senderName, preview, data);
        } catch (Exception e) {
            log.warn("Notification message non envoyée: {}", e.getMessage());
        }
    }

    public void markConversationNotificationsRead(String userUid, String conversationId) {
        repo.markConversationRead(userUid, conversationId);
    }
}