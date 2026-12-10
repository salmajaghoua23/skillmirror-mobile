package com.skillmirror.notification;

import com.google.firebase.messaging.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.Collection;
import java.util.Map;

@Service
public class PushService {
    private static final Logger log = LoggerFactory.getLogger(PushService.class);
    public static final String CHANNEL_ID = "skillmirror_channel";

    private final DeviceTokenRepository tokens;

    public PushService(DeviceTokenRepository tokens) {
        this.tokens = tokens;
    }

    public void send(Collection<String> deviceTokens, String title, String body, Map<String, String> data) {
        for (String token : deviceTokens) {
            Message message = Message.builder()
                    .setToken(token)
                    .setNotification(com.google.firebase.messaging.Notification.builder()
                            .setTitle(title).setBody(body).build())
                    .putAllData(data)
                    .setAndroidConfig(AndroidConfig.builder()
                            .setPriority(AndroidConfig.Priority.HIGH)
                            .setNotification(AndroidNotification.builder().setChannelId(CHANNEL_ID).build())
                            .build())
                    .build();
            try {
                FirebaseMessaging.getInstance().send(message);
            } catch (FirebaseMessagingException e) {
                MessagingErrorCode code = e.getMessagingErrorCode();
                if (code == MessagingErrorCode.UNREGISTERED || code == MessagingErrorCode.INVALID_ARGUMENT) {
                    tokens.delete(token); // token mort : on le supprime
                } else {
                    log.warn("Echec envoi FCM: {}", e.getMessage());
                }
            }
        }
    }
}