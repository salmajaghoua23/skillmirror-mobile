package com.skillmirror.notification;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class DeviceTokenRepository {
    private final JdbcTemplate jdbc;

    public DeviceTokenRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public void upsert(String userUid, String token, String platform) {
        jdbc.update("""
            insert into device_tokens (user_uid, token, platform) values (?, ?, ?)
            on conflict (token) do update
              set user_uid = excluded.user_uid, platform = excluded.platform, updated_at = now()
            """, userUid, token, platform);
    }

    public List<String> findTokens(String userUid) {
        return jdbc.queryForList("select token from device_tokens where user_uid = ?", String.class, userUid);
    }

    public void delete(String token) {
        jdbc.update("delete from device_tokens where token = ?", token);
    }
}