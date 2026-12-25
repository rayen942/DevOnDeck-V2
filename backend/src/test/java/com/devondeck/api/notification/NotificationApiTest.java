package com.devondeck.api.notification;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.developer.Developer;
import com.devondeck.api.developer.DeveloperRepository;
import com.devondeck.api.organisation.Organisation;
import com.devondeck.api.organisation.OrganisationRepository;
import com.devondeck.api.security.JwtTokenService;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class NotificationApiTest {
    @Autowired private MockMvc mockMvc;
    @Autowired private OrganisationRepository organisations;
    @Autowired private DeveloperRepository developers;
    @Autowired private NotificationRepository notifications;
    @Autowired private JwtTokenService jwtTokenService;

    private Organisation organisation;
    private Developer developer;
    private Developer otherDeveloper;
    private Notification notification;
    private Notification otherNotification;

    @BeforeEach
    void setUp() {
        String suffix = UUID.randomUUID().toString();
        organisation = organisations.save(new Organisation(
                "Organisation " + suffix,
                "Tech",
                "Paris",
                null,
                "organisation-" + suffix + "@example.test",
                "hash"
        ));
        developer = developers.save(new Developer(
                "Camille",
                "Martin",
                "developer-" + suffix + "@example.test",
                "hash"
        ));
        otherDeveloper = developers.save(new Developer(
                "Alex",
                "Durand",
                "other-developer-" + suffix + "@example.test",
                "hash"
        ));
        notification = notifications.save(new Notification(
                developer.getId(),
                NotificationType.MESSAGE,
                "Nouveau message de " + organisation.getRaisonSociale()
        ));
        otherNotification = notifications.save(new Notification(
                otherDeveloper.getId(),
                NotificationType.MESSAGE,
                "Notification privée"
        ));
    }

    private String bearer(Long userId, String email, String role) {
        return "Bearer " + jwtTokenService.createToken(userId, email, role);
    }

    @Test
    void listsOnlyNotificationsForAuthenticatedDeveloper() throws Exception {
        mockMvc.perform(get("/api/notifications")
                        .header(
                                HttpHeaders.AUTHORIZATION,
                                bearer(developer.getId(), developer.getEmail(), "DEVELOPPEUR")
                        ))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].userId").value(developer.getId()))
                .andExpect(jsonPath("$[0].type").value("MESSAGE"))
                .andExpect(jsonPath("$[0].message").value("Nouveau message de " + organisation.getRaisonSociale()))
                .andExpect(jsonPath("$[0].read").value(false))
                .andExpect(jsonPath("$[0].createdAt").isNotEmpty());
    }

    @Test
    void requiresDeveloperAuthentication() throws Exception {
        mockMvc.perform(get("/api/notifications"))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(get("/api/notifications")
                        .header(
                                HttpHeaders.AUTHORIZATION,
                                bearer(organisation.getId(), organisation.getEmail(), "ORGANISATION")
                        ))
                .andExpect(status().isForbidden());
    }

    @Test
    void marksOnlyOwnNotificationAsRead() throws Exception {
        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                        .put("/api/notifications/" + notification.getId() + "/read")
                        .header(
                                HttpHeaders.AUTHORIZATION,
                                bearer(developer.getId(), developer.getEmail(), "DEVELOPPEUR")
                        ))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(notification.getId()))
                .andExpect(jsonPath("$.read").value(true));

        org.junit.jupiter.api.Assertions.assertTrue(
                notifications.findById(notification.getId()).orElseThrow().isRead()
        );

        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
                        .put("/api/notifications/" + otherNotification.getId() + "/read")
                        .header(
                                HttpHeaders.AUTHORIZATION,
                                bearer(developer.getId(), developer.getEmail(), "DEVELOPPEUR")
                        ))
                .andExpect(status().isNotFound());
    }
}
