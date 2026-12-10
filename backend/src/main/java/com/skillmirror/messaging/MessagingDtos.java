package com.skillmirror.messaging;

import java.time.Instant;
import java.util.UUID;

public final class MessagingDtos {
    private MessagingDtos() {}

    public record ConversationDto(UUID id, String otherId, String otherName,
                                  String lastMessage, Instant lastMessageAt, int unread) {}

    public record MessageDto(UUID id, UUID conversationId, String senderId, String content,
                             boolean read, boolean mine, Instant createdAt) {}

    /** recipientId = UID Firebase du destinataire ; recipientName = son nom affiché. */
    public record StartConversationRequest(String recipientId, String recipientName) {}

    public record SendMessageRequest(String content) {}
}