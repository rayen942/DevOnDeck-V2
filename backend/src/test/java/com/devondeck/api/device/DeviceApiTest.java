package com.devondeck.api.device;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.verify;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.developer.Developer;
import com.devondeck.api.developer.DeveloperRepository;
import com.devondeck.api.notification.FcmPushService;
import com.devondeck.api.notification.NotificationService;
import com.devondeck.api.security.JwtTokenService;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class DeviceApiTest {
    @Autowired private MockMvc mockMvc;
    @Autowired private DeveloperRepository developers;
    @Autowired private DeviceRepository devices;
    @Autowired private JwtTokenService jwtTokenService;
    @Autowired private NotificationService notificationService;
    @MockitoBean private FcmPushService fcmPushService;

    private Developer developer;
    private Developer otherDeveloper;

    @BeforeEach
    void setUp() {
        String suffix = UUID.randomUUID().toString();
        developer = developers.save(new Developer(
                "Ada",
                "Lovelace",
                "ada-" + suffix + "@example.test",
                "hash"
        ));
        otherDeveloper = developers.save(new Developer(
                "Grace",
                "Hopper",
                "grace-" + suffix + "@example.test",
                "hash"
        ));
    }

    private String bearer(Developer user) {
        return "Bearer " + jwtTokenService.createToken(user.getId(), user.getEmail(), "DEVELOPPEUR");
    }

    @Test
    void requiresAuthentication() throws Exception {
        mockMvc.perform(post("/api/devices")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"token\":\"fcm-token-123\"}"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void registersTokenFromJwtAndDeduplicates() throws Exception {
        String token = "fcm-token-" + UUID.randomUUID();

        // Même jeton envoyé deux fois (avec un userId ignoré s'il était présent) -> 1 seule ligne
        mockMvc.perform(post("/api/devices")
                        .header(HttpHeaders.AUTHORIZATION, bearer(developer))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"token\":\"" + token + "\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").value(token));

        mockMvc.perform(post("/api/devices")
                        .header(HttpHeaders.AUTHORIZATION, bearer(developer))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"token\":\"" + token + "\"}"))
                .andExpect(status().isOk());

        Device saved = devices.findByToken(token).orElseThrow();
        assertEquals(developer.getId(), saved.getUserId());
        assertEquals("DEVELOPPEUR", saved.getRole());

        // Réassigné proprement si un autre utilisateur se connecte sur le même appareil
        mockMvc.perform(post("/api/devices")
                        .header(HttpHeaders.AUTHORIZATION, bearer(otherDeveloper))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"token\":\"" + token + "\"}"))
                .andExpect(status().isOk());

        Device updated = devices.findByToken(token).orElseThrow();
        assertEquals(otherDeveloper.getId(), updated.getUserId());
        assertEquals(saved.getId(), updated.getId());
    }

    @Test
    void rejectsBlankToken() throws Exception {
        mockMvc.perform(post("/api/devices")
                        .header(HttpHeaders.AUTHORIZATION, bearer(developer))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"token\":\"   \"}"))
                .andExpect(status().isBadRequest());
    }

    @Test
    void firebaseFailureDoesNotBreakNotificationCreation() {
        doThrow(new RuntimeException("Firebase indisponible"))
                .when(fcmPushService)
                .sendToUser(org.mockito.ArgumentMatchers.eq(developer.getId()), anyString(), anyString(), anyString());

        var response = notificationService.createForMessage(developer.getId(), "Acme Corp");

        assertEquals("Nouveau message de Acme Corp", response.message());
        verify(fcmPushService).sendToUser(
                developer.getId(),
                "DEVELOPPEUR",
                "Nouveau message",
                "Nouveau message de Acme Corp"
        );
    }
}
