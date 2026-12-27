package com.devondeck.api.notification;

import com.devondeck.api.device.DeviceService;
import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.MulticastMessage;
import com.google.firebase.messaging.Notification;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

/** Envoi de notifications push FCM. Toute erreur est journalisée sans bloquer l'appelant. */
@Service
public class FcmPushService {
    private static final Logger log = LoggerFactory.getLogger(FcmPushService.class);

    private final DeviceService deviceService;
    private final String credentialsPath;
    private volatile boolean initialized;
    private volatile boolean unavailable;

    public FcmPushService(
            DeviceService deviceService,
            @Value("${app.firebase.credentials-path:}") String credentialsPath
    ) {
        this.deviceService = deviceService;
        this.credentialsPath = credentialsPath == null ? "" : credentialsPath.trim();
    }

    public void sendToUser(Long userId, String role, String title, String body) {
        if (!ensureInitialized()) {
            return;
        }
        try {
            List<String> tokens = deviceService.listTokensForUser(userId, role);
            if (tokens.isEmpty()) {
                return;
            }
            MulticastMessage message = MulticastMessage.builder()
                    .setNotification(Notification.builder()
                            .setTitle(title)
                            .setBody(body)
                            .build())
                    .addAllTokens(tokens)
                    .build();
            FirebaseMessaging.getInstance().sendEachForMulticast(message);
        } catch (Exception exception) {
            log.warn("Échec de l'envoi de la notification push (userId={}, role={}).", userId, role, exception);
        }
    }

    private synchronized boolean ensureInitialized() {
        if (initialized) {
            return true;
        }
        if (unavailable || credentialsPath.isEmpty()) {
            return false;
        }
        if (!FirebaseApp.getApps().isEmpty()) {
            initialized = true;
            return true;
        }
        try (InputStream stream = new FileInputStream(credentialsPath)) {
            FirebaseOptions options = FirebaseOptions.builder()
                    .setCredentials(GoogleCredentials.fromStream(stream))
                    .build();
            FirebaseApp.initializeApp(options);
            initialized = true;
            return true;
        } catch (IOException | RuntimeException exception) {
            unavailable = true;
            log.warn("Firebase Admin non initialisé ({}) : push désactivé.", credentialsPath, exception);
            return false;
        }
    }
}
