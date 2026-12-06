package com.devondeck.api.joboffer;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.organisation.Organisation;
import com.devondeck.api.organisation.OrganisationRepository;
import com.devondeck.api.security.JwtTokenService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Assertions;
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
class JobOfferApiTest {
    private static final String OFFER_JSON = """
            {
              "title": "  Développeur Java  ",
              "description": "Rejoignez notre équipe backend.",
              "secteur": "Développement logiciel",
              "ville": "Tunis",
              "skills": ["Java", " Spring   Boot ", "java"]
            }
            """;

    @Autowired private MockMvc mockMvc;
    @Autowired private ObjectMapper objectMapper;
    @Autowired private OrganisationRepository organisations;
    @Autowired private JobOfferRepository offers;
    @Autowired private JwtTokenService jwtTokenService;

    private Organisation acme;
    private Organisation globex;

    @BeforeEach
    void setUp() {
        offers.deleteAll();
        organisations.deleteAll();
        acme = organisations.save(new Organisation("Acme", "Tech", "Paris", null, "offers-a@acme.example", "x"));
        globex = organisations.save(new Organisation("Globex", "Tech", "Lyon", null, "offers-g@globex.example", "x"));
    }

    private String bearer(Organisation organisation) {
        return "Bearer " + jwtTokenService.createToken(
                organisation.getId(), organisation.getEmail(), "ORGANISATION");
    }

    private long createOffer(Organisation organisation) throws Exception {
        String body = mockMvc.perform(post("/api/organisation/offres")
                        .header(HttpHeaders.AUTHORIZATION, bearer(organisation))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(OFFER_JSON))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        return objectMapper.readTree(body).get("id").asLong();
    }

    // US-12
    @Test
    void publishesOfferWithTitleDescriptionAndDeduplicatedSkills() throws Exception {
        mockMvc.perform(post("/api/organisation/offres")
                        .header(HttpHeaders.AUTHORIZATION, bearer(acme))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(OFFER_JSON))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").isNumber())
                .andExpect(jsonPath("$.title").value("Développeur Java"))
                .andExpect(jsonPath("$.description").value("Rejoignez notre équipe backend."))
                .andExpect(jsonPath("$.secteur").value("Développement logiciel"))
                .andExpect(jsonPath("$.ville").value("Tunis"))
                .andExpect(jsonPath("$.skills.length()").value(2))
                .andExpect(jsonPath("$.skills[0]").value("Java"))
                .andExpect(jsonPath("$.skills[1]").value("Spring Boot"));
    }

    @Test
    void publishesOfferWithoutSector() throws Exception {
        mockMvc.perform(post("/api/organisation/offres")
                        .header(HttpHeaders.AUTHORIZATION, bearer(acme))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "title": "Développeur Java",
                                  "description": "Rejoignez notre équipe backend.",
                                  "ville": "Tunis",
                                  "skills": ["Java"]
                                }
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.secteur").value(org.hamcrest.Matchers.nullValue()));
    }

    @Test
    void publishesOfferWithoutCity() throws Exception {
        mockMvc.perform(post("/api/organisation/offres")
                        .header(HttpHeaders.AUTHORIZATION, bearer(acme))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "title": "Développeur Java",
                                  "description": "Rejoignez notre équipe backend.",
                                  "skills": ["Java"]
                                }
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.ville").value(org.hamcrest.Matchers.nullValue()));
    }

    @Test
    void rejectsInvalidOffers() throws Exception {
        String[] invalidBodies = {
                """
                {"title":"","description":"d","skills":["Java"]}""",
                """
                {"title":"t","description":"  ","skills":["Java"]}""",
                """
                {"title":"t","description":"d","skills":[]}""",
                """
                {"title":"t","description":"d","skills":["  "]}""",
        };
        for (String body : invalidBodies) {
            mockMvc.perform(post("/api/organisation/offres")
                            .header(HttpHeaders.AUTHORIZATION, bearer(acme))
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(body))
                    .andExpect(status().isBadRequest());
        }
    }

    // US-13
    @Test
    void listsOnlyOffersOfTheAuthenticatedOrganisationNewestFirst() throws Exception {
        long first = createOffer(acme);
        long second = createOffer(acme);
        createOffer(globex);

        mockMvc.perform(get("/api/organisation/offres").header(HttpHeaders.AUTHORIZATION, bearer(acme)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2))
                .andExpect(jsonPath("$[0].id").value(second))
                .andExpect(jsonPath("$[1].id").value(first));
    }

    @Test
    void listIsEmptyWhenOrganisationHasNoOffer() throws Exception {
        mockMvc.perform(get("/api/organisation/offres").header(HttpHeaders.AUTHORIZATION, bearer(acme)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    void updatesOwnOfferAndNormalizesItsSkills() throws Exception {
        long id = createOffer(acme);
        String updatedOffer = """
                {
                  "title": "  Développeur React  ",
                  "description": "  Construisez notre interface web.  ",
                  "secteur": "Informatique et technologies",
                  "ville": "Sfax",
                  "skills": ["React", " TypeScript ", "react"]
                }
                """;

        mockMvc.perform(put("/api/organisation/offres/" + id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(acme))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(updatedOffer))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(id))
                .andExpect(jsonPath("$.title").value("Développeur React"))
                .andExpect(jsonPath("$.description").value("Construisez notre interface web."))
                .andExpect(jsonPath("$.secteur").value("Informatique et technologies"))
                .andExpect(jsonPath("$.ville").value("Sfax"))
                .andExpect(jsonPath("$.skills.length()").value(2))
                .andExpect(jsonPath("$.skills[0]").value("React"))
                .andExpect(jsonPath("$.skills[1]").value("TypeScript"));

        mockMvc.perform(get("/api/organisation/offres")
                        .header(HttpHeaders.AUTHORIZATION, bearer(acme)))
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].id").value(id))
                .andExpect(jsonPath("$[0].title").value("Développeur React"));
    }

    @Test
    void cannotUpdateAnotherOrganisationsOffer() throws Exception {
        long id = createOffer(acme);

        mockMvc.perform(put("/api/organisation/offres/" + id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(globex))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(OFFER_JSON))
                .andExpect(status().isNotFound());

        Assertions.assertEquals("Développeur Java", offers.findById(id).orElseThrow().getTitle());
    }

    @Test
    void rejectsInvalidOfferUpdates() throws Exception {
        long id = createOffer(acme);

        mockMvc.perform(put("/api/organisation/offres/" + id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(acme))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"title":"","description":"description","skills":["Java"]}
                                """))
                .andExpect(status().isBadRequest());
    }

    // US-14
    @Test
    void deletesOwnOffer() throws Exception {
        long id = createOffer(acme);

        mockMvc.perform(delete("/api/organisation/offres/" + id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(acme)))
                .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/organisation/offres").header(HttpHeaders.AUTHORIZATION, bearer(acme)))
                .andExpect(jsonPath("$.length()").value(0));
        mockMvc.perform(delete("/api/organisation/offres/" + id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(acme)))
                .andExpect(status().isNotFound());
    }

    @Test
    void cannotDeleteAnotherOrganisationsOffer() throws Exception {
        long id = createOffer(acme);

        mockMvc.perform(delete("/api/organisation/offres/" + id)
                        .header(HttpHeaders.AUTHORIZATION, bearer(globex)))
                .andExpect(status().isNotFound());

        Assertions.assertTrue(offers.findById(id).isPresent());
    }

    // Sécurité
    @Test
    void requiresOrganisationRole() throws Exception {
        mockMvc.perform(get("/api/organisation/offres")).andExpect(status().isUnauthorized());
        mockMvc.perform(post("/api/organisation/offres")
                        .contentType(MediaType.APPLICATION_JSON).content(OFFER_JSON))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(delete("/api/organisation/offres/1")).andExpect(status().isUnauthorized());
        mockMvc.perform(put("/api/organisation/offres/1")
                        .contentType(MediaType.APPLICATION_JSON).content(OFFER_JSON))
                .andExpect(status().isUnauthorized());

        String developerToken = "Bearer " + jwtTokenService.createToken(1L, "dev@example.com", "DEVELOPPEUR");
        mockMvc.perform(get("/api/organisation/offres").header(HttpHeaders.AUTHORIZATION, developerToken))
                .andExpect(status().isForbidden());
        mockMvc.perform(put("/api/organisation/offres/1")
                        .header(HttpHeaders.AUTHORIZATION, developerToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(OFFER_JSON))
                .andExpect(status().isForbidden());
    }
}
