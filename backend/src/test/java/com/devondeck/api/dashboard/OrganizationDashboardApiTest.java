package com.devondeck.api.dashboard;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.developer.Developer;
import com.devondeck.api.developer.DeveloperRepository;
import com.devondeck.api.application.JobApplication;
import com.devondeck.api.application.JobApplicationRepository;
import com.devondeck.api.joboffer.JobOffer;
import com.devondeck.api.joboffer.JobOfferRepository;
import com.devondeck.api.message.Message;
import com.devondeck.api.message.MessageRepository;
import com.devondeck.api.organisation.Organisation;
import com.devondeck.api.organisation.OrganisationRepository;
import com.devondeck.api.security.JwtTokenService;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class OrganizationDashboardApiTest {
    @Autowired private MockMvc mockMvc;
    @Autowired private OrganisationRepository organisations;
    @Autowired private DeveloperRepository developers;
    @Autowired private JobOfferRepository offers;
    @Autowired private JobApplicationRepository applications;
    @Autowired private MessageRepository messages;
    @Autowired private JwtTokenService jwtTokenService;

    private Organisation organisation;
    private Organisation otherOrganisation;
    private Developer firstDeveloper;
    private Developer secondDeveloper;

    @BeforeEach
    void setUp() {
        String suffix = UUID.randomUUID().toString();
        organisation = organisations.save(new Organisation(
                "Acme " + suffix, "Tech", "Tunis", null, "acme-" + suffix + "@example.test", "hash"));
        otherOrganisation = organisations.save(new Organisation(
                "Globex " + suffix, "Tech", "Sfax", null, "globex-" + suffix + "@example.test", "hash"));
        firstDeveloper = developers.save(new Developer(
                "Camille", "Martin", "developer-a-" + suffix + "@example.test", "hash"));
        secondDeveloper = developers.save(new Developer(
                "Alex", "Durand", "developer-b-" + suffix + "@example.test", "hash"));
    }

    private String bearer(Long id, String email, String role) {
        return "Bearer " + jwtTokenService.createToken(id, email, role);
    }

    private void createOffer(Organisation owner, String title) {
        offers.save(new JobOffer(owner.getId(), title, "Description de test", "Tech", "Tunis", List.of("Java")));
    }

    @Test
    void returnsStatisticsForOnlyTheAuthenticatedOrganisation() throws Exception {
        JobOffer firstOffer = offers.save(new JobOffer(
                organisation.getId(), "Offre 1", "Description de test", "Tech", "Tunis", List.of("Java")));
        createOffer(organisation, "Offre 2");
        JobOffer externalOffer = offers.save(new JobOffer(
                otherOrganisation.getId(), "Offre externe", "Description de test", "Tech", "Tunis", List.of("Java")));
        applications.save(new JobApplication(firstDeveloper.getId(), firstOffer.getId()));
        applications.save(new JobApplication(secondDeveloper.getId(), externalOffer.getId()));

        messages.save(new Message(organisation.getId(), firstDeveloper.getId(), "Premier message"));
        messages.save(new Message(organisation.getId(), firstDeveloper.getId(), "Relance"));
        messages.save(new Message(organisation.getId(), secondDeveloper.getId(), "Prise de contact"));
        messages.save(new Message(otherOrganisation.getId(), secondDeveloper.getId(), "Autre organisation"));

        mockMvc.perform(get("/api/organization/dashboard")
                        .header(HttpHeaders.AUTHORIZATION, bearer(
                                organisation.getId(), organisation.getEmail(), "ORGANISATION")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.publishedOffers").value(2))
                .andExpect(jsonPath("$.applicationsReceived").value(1))
                .andExpect(jsonPath("$.messagesSent").value(3))
                .andExpect(jsonPath("$.candidatesContacted").value(2));
    }

    @Test
    void returnsZeroStatisticsAndRequiresOrganisationRole() throws Exception {
        Organisation emptyOrganisation = organisations.save(new Organisation(
                "Empty", "Tech", "Tunis", null, "empty-" + UUID.randomUUID() + "@example.test", "hash"));

        mockMvc.perform(get("/api/organization/dashboard")
                        .header(HttpHeaders.AUTHORIZATION, bearer(
                                emptyOrganisation.getId(), emptyOrganisation.getEmail(), "ORGANISATION")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.publishedOffers").value(0))
                .andExpect(jsonPath("$.applicationsReceived").value(0))
                .andExpect(jsonPath("$.messagesSent").value(0))
                .andExpect(jsonPath("$.candidatesContacted").value(0));

        mockMvc.perform(get("/api/organization/dashboard"))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/organization/dashboard")
                        .header(HttpHeaders.AUTHORIZATION, bearer(
                                firstDeveloper.getId(), firstDeveloper.getEmail(), "DEVELOPPEUR")))
                .andExpect(status().isForbidden());
    }
}
