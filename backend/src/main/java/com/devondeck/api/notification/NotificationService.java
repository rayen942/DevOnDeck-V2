package com.devondeck.api.notification;

import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class NotificationService {
    private static final Logger log = LoggerFactory.getLogger(NotificationService.class);

    private final NotificationRepository notifications;
    private final FcmPushService fcmPushService;

    public NotificationService(
            NotificationRepository notifications,
            FcmPushService fcmPushService
    ) {
        this.notifications = notifications;
        this.fcmPushService = fcmPushService;
    }

    @Transactional
    public NotificationResponse createForMessage(Long userId, String organisationName) {
        String message = "Nouveau message de " + organisationName;
        Notification notification = notifications.save(new Notification(
                userId,
                NotificationType.MESSAGE,
                message
        ));
        try {
            fcmPushService.sendToUser(userId, "DEVELOPPEUR", "Nouveau message", message);
        } catch (Exception exception) {
            log.warn("Échec non bloquant du push pour l'utilisateur {}.", userId, exception);
        }
        return NotificationResponse.from(notification);
    }

    @Transactional(readOnly = true)
    public List<NotificationResponse> listForUser(Long userId) {
        return notifications.findByUserIdOrderByCreatedAtDescIdDesc(userId).stream()
                .map(NotificationResponse::from)
                .toList();
    }

    @Transactional
    public NotificationResponse markAsRead(Long userId, Long notificationId) {
        Notification notification = notifications.findByIdAndUserId(notificationId, userId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Notification introuvable."
                ));
        notification.markAsRead();
        return NotificationResponse.from(notification);
    }
}
