package com.devondeck.api.joboffer;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.application.JobApplicationRepository;
import com.devondeck.api.developer.Developer;
import com.devondeck.api.developer.DeveloperRepository;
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

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class DeveloperJobOfferApiTest {
    @Autowired private MockMvc mockMvc;
    @Autowired private DeveloperRepository developers;
    @Autowired private OrganisationRepository organisations;
    @Autowired private JobOfferRepository offers;
    @Autowired private JobApplicationRepository applications;
    @Autowired private JwtTokenService jwtTokenService;

    private Developer developer;
    private Organisation firstOrganisation;
    private Organisation secondOrganisation;

    @BeforeEach
    void setUp() {
        applications.deleteAll();
        offers.deleteAll();
        String suffix = UUID.randomUUID().toString();
        developer = developers.save(new Developer(
                "Camille", "Martin", "developer-" + suffix + "@example.test", "hash"));
        firstOrganisation = organisations.save(new Organisation(
                "Acme " + suffix, "Tech", "Tunis", null, "acme-" + suffix + "@example.test", "hash"));
        secondOrganisation = organisations.save(new Organisation(
                "Globex " + suffix, "Tech", "Sfax", null, "globex-" + suffix + "@example.test", "hash"));
    }

    private String bearer(Long userId, String email, String role) {
        return "Bearer " + jwtTokenService.createToken(userId, email, role);
    }

    private void createOffer(Organisation organisation, String title) {
        offers.save(new JobOffer(
                organisation.getId(),
                title,
                "Description de l'offre",
                "Tech",
                organisation.getVille(),
                List.of("Java")
        ));
    }

    @Test
    void listsOffersFromEveryOrganisationNewestFirstForDeveloper() throws Exception {
        createOffer(firstOrganisation, "Première offre");
        createOffer(secondOrganisation, "Dernière offre");

        mockMvc.perform(get("/api/developer/offers")
                        .header(HttpHeaders.AUTHORIZATION, bearer(
                                developer.getId(), developer.getEmail(), "DEVELOPPEUR")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2))
                .andExpect(jsonPath("$[0].title").value("Dernière offre"))
                .andExpect(jsonPath("$[0].organisation").value(secondOrganisation.getRaisonSociale()))
                .andExpect(jsonPath("$[1].title").value("Première offre"))
                .andExpect(jsonPath("$[1].organisation").value(firstOrganisation.getRaisonSociale()));
    }

    @Test
    void returnsAnEmptyListWhenNoOffersExist() throws Exception {
        mockMvc.perform(get("/api/developer/offers")
                        .header(HttpHeaders.AUTHORIZATION, bearer(
                                developer.getId(), developer.getEmail(), "DEVELOPPEUR")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    void requiresDeveloperRoleToBrowseOffers() throws Exception {
        mockMvc.perform(get("/api/developer/offers"))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(get("/api/developer/offers")
                        .header(HttpHeaders.AUTHORIZATION, bearer(
                                firstOrganisation.getId(), firstOrganisation.getEmail(), "ORGANISATION")))
                .andExpect(status().isForbidden());
    }
}
