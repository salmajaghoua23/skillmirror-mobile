package com.skillmirror.messaging;

import com.skillmirror.messaging.MessagingDtos.*;
import com.skillmirror.notification.NotificationService;
import com.skillmirror.notification.NotificationType;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class MessagingService {
    private final JdbcTemplate jdbc;
    private final NotificationService notifications;

    public MessagingService(JdbcTemplate jdbc, NotificationService notifications) {
        this.jdbc = jdbc;
        this.notifications = notifications;
    }

    public UUID getOrCreateConversation(String me, String myName, String other, String otherName) {
        if (other == null || other.isBlank())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Destinataire manquant");
        if (me.equals(other))
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Conversation avec soi-même impossible");

        List<UUID> found = jdbc.query("""
            select id from conversations
            where (initiator_uid = ? and recipient_uid = ?) or (initiator_uid = ? and recipient_uid = ?)
            """, (rs, i) -> rs.getObject("id", UUID.class), me, other, other, me);
        if (!found.isEmpty()) return found.get(0);

        UUID id = UUID.randomUUID();
        jdbc.update("""
            insert into conversations (id, initiator_uid, initiator_name, recipient_uid, recipient_name)
            values (?,?,?,?,?)
            """, id, me, myName, other, otherName);
        return id;
    }

    public List<ConversationDto> listConversations(String me) {
        return jdbc.query("""
            select c.id,
                   case when c.initiator_uid = ? then c.recipient_uid else c.initiator_uid end as other_id,
                   case when c.initiator_uid = ? then c.recipient_name else c.initiator_name end as other_name,
                   c.last_message, c.last_message_at,
                   (select count(*) from messages m
                     where m.conversation_id = c.id and m.sender_uid <> ? and m.is_read = false) as unread
            from conversations c
            where c.initiator_uid = ? or c.recipient_uid = ?
            order by c.last_message_at desc nulls last
            """, (rs, i) -> {
            Timestamp ts = rs.getTimestamp("last_message_at");
            String name = rs.getString("other_name");
            return new ConversationDto(
                    rs.getObject("id", UUID.class),
                    rs.getString("other_id"),
                    name == null || name.isBlank() ? "Utilisateur" : name,
                    rs.getString("last_message"),
                    ts == null ? null : ts.toInstant(),
                    rs.getInt("unread"));
        }, me, me, me, me, me);
    }

    public List<MessageDto> listMessages(String me, UUID conversationId) {
        otherParticipant(me, conversationId);
        return jdbc.query("""
            select id, conversation_id, sender_uid, content, is_read, created_at
            from messages where conversation_id = ? order by created_at asc limit 500
            """, (rs, i) -> {
            String sender = rs.getString("sender_uid");
            return new MessageDto(rs.getObject("id", UUID.class),
                    rs.getObject("conversation_id", UUID.class), sender,
                    rs.getString("content"), rs.getBoolean("is_read"),
                    sender.equals(me), rs.getTimestamp("created_at").toInstant());
        }, conversationId);
    }

    public MessageDto send(String me, String myName, UUID conversationId, String content) {
        if (content == null || content.isBlank())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Message vide");
        String other = otherParticipant(me, conversationId);
        String text = content.trim();
        UUID id = UUID.randomUUID();
        Instant now = Instant.now();

        jdbc.update("insert into messages (id, conversation_id, sender_uid, content, created_at) values (?,?,?,?,?)",
                id, conversationId, me, text, Timestamp.from(now));
        jdbc.update("update conversations set last_message = ?, last_message_at = ? where id = ?",
                text, Timestamp.from(now), conversationId);

        String senderName = (myName == null || myName.isBlank()) ? "Nouveau message" : myName;
        String preview = text.length() > 100 ? text.substring(0, 100) + "…" : text;
        notifications.pushOnly(other, NotificationType.NEW_MESSAGE, senderName, preview,
                Map.of("conversationId", conversationId.toString(), "senderName", senderName));

        return new MessageDto(id, conversationId, me, text, false, true, now);
    }

    public void markRead(String me, UUID conversationId) {
        otherParticipant(me, conversationId);
        jdbc.update("update messages set is_read = true where conversation_id = ? and sender_uid <> ? and is_read = false",
                conversationId, me);
    }

    public int unreadCount(String me) {
        Integer n = jdbc.queryForObject("""
            select count(*) from messages m join conversations c on c.id = m.conversation_id
            where (c.initiator_uid = ? or c.recipient_uid = ?) and m.sender_uid <> ? and m.is_read = false
            """, Integer.class, me, me, me);
        return n == null ? 0 : n;
    }

    /** Vérifie que l'utilisateur fait partie de la conversation et retourne l'autre participant. */
    private String otherParticipant(String me, UUID conversationId) {
        List<String> r = jdbc.query("""
            select case when initiator_uid = ? then recipient_uid else initiator_uid end as other
            from conversations where id = ? and (initiator_uid = ? or recipient_uid = ?)
            """, (rs, i) -> rs.getString("other"), me, conversationId, me, me);
        if (r.isEmpty()) throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Accès interdit");
        return r.get(0);
    }
}