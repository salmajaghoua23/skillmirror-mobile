package com.skillmirror.messaging;

import com.skillmirror.account.CurrentUser;
import com.skillmirror.messaging.MessagingDtos.*;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/messages")
public class MessagingController {
    private final MessagingService service;

    public MessagingController(MessagingService service) {
        this.service = service;
    }

    @GetMapping("/conversations")
    public List<ConversationDto> conversations() {
        return service.listConversations(CurrentUser.uid());
    }

    @PostMapping("/conversations")
    public Map<String, UUID> start(@RequestBody StartConversationRequest req) {
        return Map.of("id", service.getOrCreateConversation(
                CurrentUser.uid(), CurrentUser.name(), req.recipientId(), req.recipientName()));
    }

    @GetMapping("/conversations/{id}/messages")
    public List<MessageDto> messages(@PathVariable UUID id) {
        return service.listMessages(CurrentUser.uid(), id);
    }

    @PostMapping("/conversations/{id}/messages")
    public MessageDto send(@PathVariable UUID id, @RequestBody SendMessageRequest req) {
        return service.send(CurrentUser.uid(), CurrentUser.name(), id, req.content());
    }

    @PatchMapping("/conversations/{id}/read")
    public void read(@PathVariable UUID id) {
        service.markRead(CurrentUser.uid(), id);
    }

    @GetMapping("/unread-count")
    public Map<String, Integer> unread() {
        return Map.of("count", service.unreadCount(CurrentUser.uid()));
    }
}