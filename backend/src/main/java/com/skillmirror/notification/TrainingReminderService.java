package com.skillmirror.notification;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class TrainingReminderService {
    private final JdbcTemplate jdbc;
    private final NotificationService notifications;

    public TrainingReminderService(JdbcTemplate jdbc, NotificationService notifications) {
        this.jdbc = jdbc;
        this.notifications = notifications;
    }

    public UUID create(String userUid, String title, String message, Instant remindAt) {
        UUID id = UUID.randomUUID();
        jdbc.update("insert into training_reminders (id, user_uid, title, message, remind_at) values (?,?,?,?,?)",
                id, userUid, title, message, Timestamp.from(remindAt));
        return id;
    }

    public List<Map<String, Object>> list(String userUid) {
        return jdbc.queryForList("""
            select id, title, message, remind_at, sent from training_reminders
            where user_uid = ? order by remind_at desc
            """, userUid);
    }

    /** Toutes les minutes : envoie les rappels arrivés à échéance. */
    @Scheduled(fixedDelay = 60_000)
    public void sendDueReminders() {
        List<Map<String, Object>> due = jdbc.queryForList("""
            select id, user_uid, title, message from training_reminders
            where sent = false and remind_at <= now() order by remind_at limit 100
            """);
        for (Map<String, Object> r : due) {
            UUID id = (UUID) r.get("id");
            String userUid = (String) r.get("user_uid");
            String msg = r.get("message") == null ? "C'est l'heure de votre formation !" : (String) r.get("message");
            notifications.notify(userUid, NotificationType.TRAINING_REMINDER,
                    "Rappel : " + r.get("title"), msg, Map.of("reminderId", id.toString()));
            jdbc.update("update training_reminders set sent = true where id = ?", id);
        }
    }
}