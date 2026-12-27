package com.devondeck.api.application;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.developer.Developer;
import com.devondeck.api.developer.DeveloperRepository;
import com.devondeck.api.joboffer.JobOffer;
import com.devondeck.api.joboffer.JobOfferRepository;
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
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class JobApplicationApiTest {
    @Autowired private MockMvc mockMvc;
    @Autowired private DeveloperRepository developers;
    @Autowired private OrganisationRepository organisations;
    @Autowired private JobOfferRepository offers;
    @Autowired private JobApplicationRepository applications;
    @Autowired private JwtTokenService jwtTokenService;

    private Developer developer;
    private Developer otherDeveloper;
    private Organisation organisation;
    private Organisation otherOrganisation;
    private JobOffer offer;

    @BeforeEach
    void setUp() {
        applications.deleteAll();
        offers.deleteAll();
        developers.deleteAll();
        organisations.deleteAll();

        String suffix = UUID.randomUUID().toString();
        organisation = organisations.save(new Organisation(
                "Acme " + suffix, "Tech", "Tunis", null, "acme-" + suffix + "@example.test", "hash"));
        otherOrganisation = organisations.save(new Organisation(
                "Globex " + suffix, "Tech", "Sfax", null, "globex-" + suffix + "@example.test", "hash"));
        developer = developers.save(new Developer(
                "Camille", "Martin", "developer-" + suffix + "@example.test", "hash"));
        otherDeveloper = developers.save(new Developer(
                "Alex", "Durand", "other-" + suffix + "@example.test", "hash"));
        offer = offers.save(new JobOffer(
                organisation.getId(),
                "Développeur Java",
                "Développez des services backend.",
                "Tech",
                "Tunis",
                List.of("Java")
        ));
    }

    private String bearer(Long userId, String email, String role) {
        return "Bearer " + jwtTokenService.createToken(userId, email, role);
    }

    private String developerBearer(Developer account) {
        return bearer(account.getId(), account.getEmail(), "DEVELOPPEUR");
    }

    private String organisationBearer(Organisation account) {
        return bearer(account.getId(), account.getEmail(), "ORGANISATION");
    }

    private long apply(Developer account) throws Exception {
        String response = mockMvc.perform(post("/api/developer/applications")
                        .header(HttpHeaders.AUTHORIZATION, developerBearer(account))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"jobOfferId\":" + offer.getId() + "}"))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString();
        return new com.fasterxml.jackson.databind.ObjectMapper()
                .readTree(response)
                .get("id")
                .asLong();
    }

    @Test
    void listsEmptyApplicationsForAuthenticatedDeveloper() throws Exception {
        mockMvc.perform(get("/api/developer/applications")
                        .header(HttpHeaders.AUTHORIZATION, developerBearer(developer)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    void appliesAndListsOfferWithOrganisationDateAndStatus() throws Exception {
        apply(developer);

        mockMvc.perform(get("/api/developer/applications")
                        .header(HttpHeaders.AUTHORIZATION, developerBearer(developer)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].jobOfferId").value(offer.getId()))
                .andExpect(jsonPath("$[0].organisation").value(organisation.getRaisonSociale()))
                .andExpect(jsonPath("$[0].offer").value(offer.getTitle()))
                .andExpect(jsonPath("$[0].appliedAt").isNotEmpty())
                .andExpect(jsonPath("$[0].status").value("PENDING"));

        mockMvc.perform(get("/api/developer/applications")
                        .header(HttpHeaders.AUTHORIZATION, developerBearer(otherDeveloper)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    void organisationListsApplicationsForItsOwnOffersWithApplicantDetails() throws Exception {
        apply(developer);

        mockMvc.perform(get("/api/organisation/applications")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer(organisation)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].jobOfferId").value(offer.getId()))
                .andExpect(jsonPath("$[0].developerId").value(developer.getId()))
                .andExpect(jsonPath("$[0].developerFirstName").value(developer.getPrenom()))
                .andExpect(jsonPath("$[0].developerLastName").value(developer.getNom()))
                .andExpect(jsonPath("$[0].developerEmail").value(developer.getEmail()))
                .andExpect(jsonPath("$[0].offer").value(offer.getTitle()))
                .andExpect(jsonPath("$[0].status").value("PENDING"));

        mockMvc.perform(get("/api/organisation/applications")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer(otherOrganisation)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    void pendingCountTracksOnlyApplicationsAwaitingOrganisationReview() throws Exception {
        mockMvc.perform(get("/api/organisation/applications/pending-count")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer(organisation)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$").value(0));

        long applicationId = apply(developer);

        mockMvc.perform(get("/api/organisation/applications/pending-count")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer(organisation)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$").value(1));

        mockMvc.perform(get("/api/organisation/applications/pending-count")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer(otherOrganisation)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$").value(0));

        mockMvc.perform(put("/api/organisation/applications/" + applicationId + "/status")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer(organisation))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"status\":\"ACCEPTED\"}"))
                .andExpect(status().isOk());

        mockMvc.perform(get("/api/organisation/applications/pending-count")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer(organisation)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$").value(0));
    }

    @Test
    void preventsDuplicateApplicationsAndRejectsUnknownOffers() throws Exception {
        apply(developer);

        mockMvc.perform(post("/api/developer/applications")
                        .header(HttpHeaders.AUTHORIZATION, developerBearer(developer))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"jobOfferId\":" + offer.getId() + "}"))
                .andExpect(status().isConflict());

        mockMvc.perform(post("/api/developer/applications")
                        .header(HttpHeaders.AUTHORIZATION, developerBearer(developer))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"jobOfferId\":999999}"))
                .andExpect(status().isNotFound());
    }

    @Test
    void organisationCanUpdateStatusOnlyForItsOwnOffer() throws Exception {
        long applicationId = apply(developer);

        mockMvc.perform(put("/api/organisation/applications/" + applicationId + "/status")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer(organisation))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"status\":\"ACCEPTED\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("ACCEPTED"));

        mockMvc.perform(get("/api/developer/applications")
                        .header(HttpHeaders.AUTHORIZATION, developerBearer(developer)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].status").value("ACCEPTED"));

        mockMvc.perform(put("/api/organisation/applications/" + applicationId + "/status")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer(otherOrganisation))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"status\":\"REJECTED\"}"))
                .andExpect(status().isNotFound());
    }

    @Test
    void applicationEndpointsRequireTheCorrectRoles() throws Exception {
        mockMvc.perform(get("/api/developer/applications")).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/organisation/applications")).andExpect(status().isUnauthorized());
        mockMvc.perform(post("/api/developer/applications")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"jobOfferId\":" + offer.getId() + "}"))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/developer/applications")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer(organisation)))
                .andExpect(status().isForbidden());
        mockMvc.perform(get("/api/organisation/applications")
                        .header(HttpHeaders.AUTHORIZATION, developerBearer(developer)))
                .andExpect(status().isForbidden());

        mockMvc.perform(put("/api/organisation/applications/1/status")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"status\":\"ACCEPTED\"}"))
                .andExpect(status().isUnauthorized());
    }
}
