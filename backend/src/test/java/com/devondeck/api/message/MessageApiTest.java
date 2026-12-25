package com.devondeck.api.message;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.developer.Developer;
import com.devondeck.api.developer.DeveloperRepository;
import com.devondeck.api.organisation.Organisation;
import com.devondeck.api.organisation.OrganisationRepository;
import com.devondeck.api.notification.NotificationRepository;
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
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class MessageApiTest {
    @Autowired private MockMvc mockMvc;
    @Autowired private OrganisationRepository organisations;
    @Autowired private DeveloperRepository developers;
    @Autowired private MessageRepository messages;
    @Autowired private NotificationRepository notifications;
    @Autowired private JwtTokenService jwtTokenService;

    private Organisation organisation;
    private Developer developer;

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
    }

    private String bearer(Long userId, String email, String role) {
        return "Bearer " + jwtTokenService.createToken(userId, email, role);
    }

    @Test
    void sendsAndPersistsMessageForAuthenticatedOrganisation() throws Exception {
        mockMvc.perform(post("/api/messages")
                        .header(
                                HttpHeaders.AUTHORIZATION,
                                bearer(organisation.getId(), organisation.getEmail(), "ORGANISATION")
                        )
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "recipientDeveloperId": %d,
                                  "content": "  Bonjour, votre profil nous intéresse.  "
                                }
                                """.formatted(developer.getId())))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.senderOrganisationId").value(organisation.getId()))
                .andExpect(jsonPath("$.recipientDeveloperId").value(developer.getId()))
                .andExpect(jsonPath("$.content").value("Bonjour, votre profil nous intéresse."))
                .andExpect(jsonPath("$.sentAt").isNotEmpty())
                .andExpect(jsonPath("$.read").value(false));

        org.junit.jupiter.api.Assertions.assertEquals(
                1,
                messages.countBySenderOrganisationId(organisation.getId())
        );
        var recipientNotifications =
                notifications.findByUserIdOrderByCreatedAtDescIdDesc(developer.getId());
        org.junit.jupiter.api.Assertions.assertEquals(1, recipientNotifications.size());
        org.junit.jupiter.api.Assertions.assertEquals(
                "Nouveau message de " + organisation.getRaisonSociale(),
                recipientNotifications.get(0).getMessage()
        );

        mockMvc.perform(get("/api/notifications")
                        .header(
                                HttpHeaders.AUTHORIZATION,
                                bearer(developer.getId(), developer.getEmail(), "DEVELOPPEUR")
                        ))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].type").value("MESSAGE"));

        mockMvc.perform(get("/api/messages/received")
                        .header(
                                HttpHeaders.AUTHORIZATION,
                                bearer(developer.getId(), developer.getEmail(), "DEVELOPPEUR")
                        ))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].read").value(false))
                .andExpect(jsonPath("$[0].senderOrganisationName")
                        .value(organisation.getRaisonSociale()))
                .andExpect(jsonPath("$[0].content")
                        .value("Bonjour, votre profil nous intéresse."))
                .andExpect(jsonPath("$[0].sentAt").isNotEmpty());

        Long messageId = messages
                .findByRecipientDeveloperIdOrderBySentAtDescIdDesc(developer.getId())
                .get(0)
                .getId();
        mockMvc.perform(put("/api/messages/{id}/read", messageId)
                        .header(
                                HttpHeaders.AUTHORIZATION,
                                bearer(developer.getId(), developer.getEmail(), "DEVELOPPEUR")
                        ))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.read").value(true));
    }

    @Test
    void rejectsUnauthenticatedAndDeveloperSenders() throws Exception {
        String body = """
                {"recipientDeveloperId": %d, "content": "Bonjour"}
                """.formatted(developer.getId());

        mockMvc.perform(post("/api/messages")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(post("/api/messages")
                        .header(
                                HttpHeaders.AUTHORIZATION,
                                bearer(developer.getId(), developer.getEmail(), "DEVELOPPEUR")
                        )
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/messages/received")
                        .header(
                                HttpHeaders.AUTHORIZATION,
                                bearer(organisation.getId(), organisation.getEmail(), "ORGANISATION")
                        ))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/notifications")
                        .header(
                                HttpHeaders.AUTHORIZATION,
                                bearer(organisation.getId(), organisation.getEmail(), "ORGANISATION")
                        ))
                .andExpect(status().isForbidden());
    }

    @Test
    void onlyTheRecipientCanMarkAMessageAsRead() throws Exception {
        var message = messages.save(new Message(
                organisation.getId(),
                developer.getId(),
                "Bonjour"
        ));
        Developer otherDeveloper = developers.save(new Developer(
                "Alex",
                "Durand",
                "other-" + UUID.randomUUID() + "@example.test",
                "hash"
        ));

        mockMvc.perform(put("/api/messages/{id}/read", message.getId())
                        .header(
                                HttpHeaders.AUTHORIZATION,
                                bearer(otherDeveloper.getId(), otherDeveloper.getEmail(), "DEVELOPPEUR")
                        ))
                .andExpect(status().isNotFound());
    }

    @Test
    void rejectsBlankContentAndUnknownRecipient() throws Exception {
        String token = bearer(organisation.getId(), organisation.getEmail(), "ORGANISATION");

        mockMvc.perform(post("/api/messages")
                        .header(HttpHeaders.AUTHORIZATION, token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"recipientDeveloperId": %d, "content": "   "}
                                """.formatted(developer.getId())))
                .andExpect(status().isBadRequest());

        mockMvc.perform(post("/api/messages")
                        .header(HttpHeaders.AUTHORIZATION, token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"recipientDeveloperId": 999999999, "content": "Bonjour"}
                                """))
                .andExpect(status().isNotFound());
    }
}
