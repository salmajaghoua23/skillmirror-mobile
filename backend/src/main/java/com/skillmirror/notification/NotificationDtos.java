package com.skillmirror.notification;

import com.fasterxml.jackson.databind.JsonNode;

import java.time.Instant;
import java.util.UUID;

public final class NotificationDtos {
    private NotificationDtos() {}

    public record NotificationDto(UUID id, String type, String title, String body,
                                  JsonNode data, boolean read, Instant createdAt) {}

    public record RegisterTokenRequest(String token, String platform) {}

    public record ReminderRequest(String title, String message, Instant remindAt) {}
}