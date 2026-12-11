package com.skillmirror.notification;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.skillmirror.notification.NotificationDtos.NotificationDto;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Repository
public class NotificationRepository {
    private final JdbcTemplate jdbc;
    private final ObjectMapper mapper;

    public NotificationRepository(JdbcTemplate jdbc, ObjectMapper mapper) {
        this.jdbc = jdbc;
        this.mapper = mapper;
    }
    private final RowMapper<NotificationDto> rowMapper = (rs, i) -> new NotificationDto(
            rs.getObject("id", UUID.class),
            rs.getString("type"),
            rs.getString("title"),
            rs.getString("body"),
            readJson(rs.getString("data")),
            rs.getBoolean("is_read"),
            rs.getTimestamp("created_at").toInstant());
    public NotificationDto insert(String userUid, String type, String title, String body, Map<String, Object> data) {
        UUID id = UUID.randomUUID();
        Instant now = Instant.now();
        Map<String, Object> safe = data == null ? Map.of() : data;
        jdbc.update("""
            insert into notifications (id, user_uid, type, title, body, data, created_at)
            values (?, ?, ?, ?, ?, ?::jsonb, ?)
            """, id, userUid, type, title, body, toJson(safe), Timestamp.from(now));
        return new NotificationDto(id, type, title, body, mapper.valueToTree(safe), false, now);
    }public List<NotificationDto> findByUser(String userUid, int limit, int offset) {
        return jdbc.query("""
            select id, type, title, body, data::text as data, is_read, created_at
            from notifications where user_uid = ?
            order by created_at desc limit ? offset ?
            """, rowMapper, userUid, limit, offset);
    }
    public int countUnread(String userUid) {
        Integer n = jdbc.queryForObject(
                "select count(*) from notifications where user_uid = ? and is_read = false", Integer.class, userUid);
        return n == null ? 0 : n;
    }
    public void markRead(UUID id, String userUid) {
        jdbc.update("update notifications set is_read = true where id = ? and user_uid = ?", id, userUid);
    }
    public void markAllRead(String userUid) {
        jdbc.update("update notifications set is_read = true where user_uid = ? and is_read = false", userUid);
    }
    private String toJson(Map<String, Object> m) {
        try {
            return mapper.writeValueAsString(m);
        } catch (JsonProcessingException e) {
            return "{}";
        }
    }
    private JsonNode readJson(String s) {
        try {
            return mapper.readTree(s == null ? "{}" : s);
        } catch (JsonProcessingException e) {
            return mapper.createObjectNode();
        }
    }
    /** Une seule notification NEW_MESSAGE non lue par conversation : on la met à jour, sinon on la crée. */
    public void upsertUnreadMessage(String userUid, String conversationId, String title, String body,
                                    Map<String, Object> data) {
        int updated = jdbc.update("""
            update notifications set title = ?, body = ?, created_at = now()
            where user_uid = ? and type = 'NEW_MESSAGE' and is_read = false
              and data->>'conversationId' = ?
            """, title, body, userUid, conversationId);
        if (updated == 0) {
            insert(userUid, "NEW_MESSAGE", title, body, data);
        }
    }

    public int countUnreadMessages(String userUid) {
        Integer n = jdbc.queryForObject("""
            select count(*) from notifications
            where user_uid = ? and type = 'NEW_MESSAGE' and is_read = false
            """, Integer.class, userUid);
        return n == null ? 0 : n;
    }

    public void markConversationRead(String userUid, String conversationId) {
        jdbc.update("""
            update notifications set is_read = true
            where user_uid = ? and type = 'NEW_MESSAGE' and is_read = false
              and data->>'conversationId' = ?
            """, userUid, conversationId);
    }
}