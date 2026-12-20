package com.devondeck.api.developer;

import com.devondeck.api.developer.entity.Skill;
import com.devondeck.api.developer.entity.SkillType;
import com.devondeck.api.developer.repository.LanguageRepository;
import com.devondeck.api.developer.repository.SkillRepository;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.joboffer.JobOffer;
import com.devondeck.api.joboffer.JobOfferRepository;
import com.devondeck.api.organisation.Organisation;
import com.devondeck.api.organisation.OrganisationRepository;
import com.devondeck.api.security.JwtTokenService;
import java.util.List;
import org.junit.jupiter.api.AfterEach;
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
class DeveloperMatchingApiTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private JobOfferRepository jobOfferRepository;
    @Autowired private OrganisationRepository organisationRepository;
    @Autowired private DeveloperRepository developerRepository;
    @Autowired private DeveloperProfileRepository profileRepository;
    @Autowired private LanguageRepository languageRepository;
    @Autowired private SkillRepository skillRepository;
    @Autowired private JwtTokenService jwtTokenService;

    private Organisation ownerOrg;
    private Organisation otherOrg;
    private Developer devUser;
    private JobOffer offer;

    @BeforeEach
    void setUp() {
        skillRepository.deleteAll();
        languageRepository.deleteAll();
        profileRepository.deleteAll();
        developerRepository.deleteAll();
        jobOfferRepository.deleteAll();
        organisationRepository.deleteAll();

        ownerOrg = organisationRepository.save(
                new Organisation("Acme", "Tech", "Tunis", null, "owner@acme.example", "secret")
        );
        otherOrg = organisationRepository.save(
                new Organisation("Globex", "Tech", "Sfax", null, "other@globex.example", "secret")
        );
        devUser = developerRepository.save(
                new Developer("Ada", "Lovelace", "ada@dev.example", "secret")
        );

        offer = jobOfferRepository.save(new JobOffer(
                ownerOrg.getId(),
                "Développeur Fullstack",
                "Description poste",
                "Tech",
                "Tunis",
                List.of("React", "Node", "MongoDB", "Docker")
        ));
    }

    @AfterEach
    void tearDown() {
        skillRepository.deleteAll();
        languageRepository.deleteAll();
        profileRepository.deleteAll();
        developerRepository.deleteAll();
        jobOfferRepository.deleteAll();
        organisationRepository.deleteAll();
    }

    private String bearer(Long id, String email, String role) {
        return "Bearer " + jwtTokenService.createToken(id, email, role);
    }

    @Test
    void enforcesSecurityAndOwnershipOnMatchingEndpoint() throws Exception {
        mockMvc.perform(get("/api/organisation/offres/" + offer.getId() + "/matching"))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(get("/api/organisation/offres/" + offer.getId() + "/matching")
                        .header(HttpHeaders.AUTHORIZATION, bearer(devUser.getId(), devUser.getEmail(), "DEVELOPPEUR")))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/organisation/offres/" + offer.getId() + "/matching")
                        .header(HttpHeaders.AUTHORIZATION, bearer(otherOrg.getId(), otherOrg.getEmail(), "ORGANISATION")))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/organisation/offres/999999/matching")
                        .header(HttpHeaders.AUTHORIZATION, bearer(ownerOrg.getId(), ownerOrg.getEmail(), "ORGANISATION")))
                .andExpect(status().isNotFound());

        mockMvc.perform(get("/api/organisation/offres/" + offer.getId() + "/matching?size=51")
                        .header(HttpHeaders.AUTHORIZATION, bearer(ownerOrg.getId(), ownerOrg.getEmail(), "ORGANISATION")))
                .andExpect(status().isBadRequest());
    }

    @Test
    void returnsPaginatedMatchesSortedByPercentDescThenDeveloperIdAsc() throws Exception {
        // devUser (lowest id): 2/4 = 50%
        DeveloperProfile adaProfile = profileRepository.save(
                new DeveloperProfile(devUser.getId(), "Dev Frontend", "Tunis")
        );
        skillRepository.saveAll(List.of(
                new Skill(adaProfile, "React", SkillType.BIBLIOTHEQUE),
                new Skill(adaProfile, "Node", SkillType.FRAMEWORK)
        ));

        // dev2 (middle id): 4/4 = 100%
        Developer dev2 = developerRepository.save(
                new Developer("Grace", "Hopper", "grace@dev.example", "secret")
        );
        DeveloperProfile graceProfile = profileRepository.save(
                new DeveloperProfile(dev2.getId(), "Dev Fullstack", "Ariana")
        );
        skillRepository.saveAll(List.of(
                new Skill(graceProfile, "React", SkillType.BIBLIOTHEQUE),
                new Skill(graceProfile, "Node", SkillType.FRAMEWORK),
                new Skill(graceProfile, "MongoDB", SkillType.COMPETENCE),
                new Skill(graceProfile, "Docker", SkillType.COMPETENCE)
        ));

        // dev3 (highest id): also 2/4 = 50% -> tie-broken after devUser by developerId ASC
        Developer dev3 = developerRepository.save(
                new Developer("Linus", "Torvalds", "linus@dev.example", "secret")
        );
        DeveloperProfile linusProfile = profileRepository.save(
                new DeveloperProfile(dev3.getId(), "Dev Backend", "Sfax")
        );
        skillRepository.saveAll(List.of(
                new Skill(linusProfile, "Node", SkillType.FRAMEWORK),
                new Skill(linusProfile, "Docker", SkillType.COMPETENCE)
        ));

        String orgToken = bearer(ownerOrg.getId(), ownerOrg.getEmail(), "ORGANISATION");

        // Page 0, size 2 -> Grace (100%), Ada (50%)
        mockMvc.perform(get("/api/organisation/offres/" + offer.getId() + "/matching?page=0&size=2")
                        .header(HttpHeaders.AUTHORIZATION, orgToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(3))
                .andExpect(jsonPath("$.totalPages").value(2))
                .andExpect(jsonPath("$.first").value(true))
                .andExpect(jsonPath("$.last").value(false))
                .andExpect(jsonPath("$.content[0].prenom").value("Grace"))
                .andExpect(jsonPath("$.content[0].matchPercent").value(100))
                .andExpect(jsonPath("$.content[0].matchedSkills.length()").value(4))
                .andExpect(jsonPath("$.content[0].missingSkills.length()").value(0))
                .andExpect(jsonPath("$.content[1].prenom").value("Ada"))
                .andExpect(jsonPath("$.content[1].matchPercent").value(50))
                .andExpect(jsonPath("$.content[1].matchedSkills[0]").value("React"))
                .andExpect(jsonPath("$.content[1].matchedSkills[1]").value("Node"))
                .andExpect(jsonPath("$.content[1].missingSkills[0]").value("MongoDB"))
                .andExpect(jsonPath("$.content[1].missingSkills[1]").value("Docker"));

        // Page 1, size 2 -> Linus (50%)
        mockMvc.perform(get("/api/organisation/offres/" + offer.getId() + "/matching?page=1&size=2")
                        .header(HttpHeaders.AUTHORIZATION, orgToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.first").value(false))
                .andExpect(jsonPath("$.last").value(true))
                .andExpect(jsonPath("$.content.length()").value(1))
                .andExpect(jsonPath("$.content[0].prenom").value("Linus"))
                .andExpect(jsonPath("$.content[0].matchPercent").value(50));
    }
}
