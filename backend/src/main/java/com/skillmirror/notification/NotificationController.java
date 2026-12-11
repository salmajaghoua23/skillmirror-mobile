package com.skillmirror.notification;

import com.skillmirror.account.CurrentUser;
import com.skillmirror.notification.NotificationDtos.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api")
public class NotificationController {
    private final NotificationRepository repo;
    private final DeviceTokenRepository tokens;
    private final TrainingReminderService reminders;
    public NotificationController(NotificationRepository repo, DeviceTokenRepository tokens,
                                  TrainingReminderService reminders) {
        this.repo = repo;
        this.tokens = tokens;
        this.reminders = reminders;
    }
    @PostMapping("/notifications/device-token")
    public void registerToken(@RequestBody RegisterTokenRequest req) {
        if (req.token() == null || req.token().isBlank())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "token manquant");
        tokens.upsert(CurrentUser.uid(), req.token(), req.platform());
    }
    @DeleteMapping("/notifications/device-token")
    public void unregisterToken(@RequestParam String token) {
        tokens.delete(token);
    }

    @GetMapping("/notifications")
    public List<NotificationDto> list(@RequestParam(defaultValue = "0") int page,
                                      @RequestParam(defaultValue = "30") int size) {
        return repo.findByUser(CurrentUser.uid(), Math.min(size, 100), page * size);
    }

    @GetMapping("/notifications/unread-count")
    public Map<String, Integer> unread() {
        String uid = CurrentUser.uid();
        return Map.of("count", repo.countUnread(uid), "messages", repo.countUnreadMessages(uid));
    }

    @PatchMapping("/notifications/{id}/read")
    public void markRead(@PathVariable UUID id) {
        repo.markRead(id, CurrentUser.uid());
    }

    @PatchMapping("/notifications/read-all")
    public void markAllRead() {
        repo.markAllRead(CurrentUser.uid());
    }

    @PostMapping("/reminders")
    public Map<String, UUID> createReminder(@RequestBody ReminderRequest req) {
        return Map.of("id", reminders.create(CurrentUser.uid(), req.title(), req.message(), req.remindAt()));
    }

    @GetMapping("/reminders")
    public List<Map<String, Object>> myReminders() {
        return reminders.list(CurrentUser.uid());
    }
}