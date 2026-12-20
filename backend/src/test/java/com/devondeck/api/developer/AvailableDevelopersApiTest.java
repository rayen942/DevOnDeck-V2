package com.devondeck.api.developer;

import com.devondeck.api.developer.entity.Language;
import com.devondeck.api.developer.entity.LanguageLevel;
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
class AvailableDevelopersApiTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private DeveloperRepository developerRepository;
    @Autowired private DeveloperProfileRepository profileRepository;
    @Autowired private LanguageRepository languageRepository;
    @Autowired private SkillRepository skillRepository;
    @Autowired private JobOfferRepository jobOfferRepository;
    @Autowired private OrganisationRepository organisationRepository;
    @Autowired private JwtTokenService jwtTokenService;

    private Organisation organisation;
    private Developer developerUser;

    @BeforeEach
    void setUp() {
        skillRepository.deleteAll();
        languageRepository.deleteAll();
        profileRepository.deleteAll();
        developerRepository.deleteAll();
        jobOfferRepository.deleteAll();
        organisationRepository.deleteAll();

        organisation = organisationRepository.save(
                new Organisation("Acme", "Tech", "Tunis", null, "org@acme.example", "hashed-secret")
        );
        developerUser = developerRepository.save(
                new Developer("Ada", "Lovelace", "ada@dev.example", "hashed-secret")
        );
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

    private String organisationBearer() {
        return "Bearer " + jwtTokenService.createToken(
                organisation.getId(), organisation.getEmail(), "ORGANISATION"
        );
    }

    private String developerBearer() {
        return "Bearer " + jwtTokenService.createToken(
                developerUser.getId(), developerUser.getEmail(), "DEVELOPPEUR"
        );
    }

    @Test
    void returnsUnauthorizedWhenTokenIsMissingOrInvalid() throws Exception {
        mockMvc.perform(get("/api/developers"))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(get("/api/developers")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer invalid-token"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void returnsForbiddenForAuthenticatedDeveloperRole() throws Exception {
        mockMvc.perform(get("/api/developers")
                        .header(HttpHeaders.AUTHORIZATION, developerBearer()))
                .andExpect(status().isForbidden());
    }

    @Test
    void returnsEmptyPageWhenNoDeveloperProfilesExist() throws Exception {
        mockMvc.perform(get("/api/developers")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content").isArray())
                .andExpect(jsonPath("$.content.length()").value(0))
                .andExpect(jsonPath("$.totalElements").value(0))
                .andExpect(jsonPath("$.page").value(0))
                .andExpect(jsonPath("$.first").value(true))
                .andExpect(jsonPath("$.last").value(true));
    }

    @Test
    void returnsPaginatedDevelopersWithLanguagesAndNoConfidentialData() throws Exception {
        Developer dev1 = developerUser;
        DeveloperProfile profile1 = profileRepository.save(
                new DeveloperProfile(dev1.getId(), "Développeuse Backend Java", "Tunis")
        );
        profile1.setExperienceYears(4);
        profile1 = profileRepository.save(profile1);
        languageRepository.saveAll(List.of(
                new Language(profile1, "Java", LanguageLevel.INTERMEDIAIRE),
                new Language(profile1, "SQL", LanguageLevel.INTERMEDIAIRE)
        ));

        Developer dev2 = developerRepository.save(
                new Developer("Linus", "Torvalds", "linus@dev.example", "super-secret-hash")
        );
        DeveloperProfile profile2 = profileRepository.save(
                new DeveloperProfile(dev2.getId(), "Architecte Systèmes", "Sfax")
        );
        languageRepository.save(new Language(profile2, "C", LanguageLevel.INTERMEDIAIRE));

        Developer dev3 = developerRepository.save(
                new Developer("Grace", "Hopper", "grace@dev.example", "another-secret-hash")
        );
        DeveloperProfile profile3 = profileRepository.save(
                new DeveloperProfile(dev3.getId(), "Ingénieure Compilateurs", "Ariana")
        );
        languageRepository.saveAll(List.of(
                new Language(profile3, "COBOL", LanguageLevel.INTERMEDIAIRE),
                new Language(profile3, "Python", LanguageLevel.INTERMEDIAIRE)
        ));

        // Page 0, size 2 -> newest first (profile3, profile2)
        mockMvc.perform(get("/api/developers?page=0&size=2")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.page").value(0))
                .andExpect(jsonPath("$.size").value(2))
                .andExpect(jsonPath("$.totalElements").value(3))
                .andExpect(jsonPath("$.totalPages").value(2))
                .andExpect(jsonPath("$.first").value(true))
                .andExpect(jsonPath("$.last").value(false))
                .andExpect(jsonPath("$.content.length()").value(2))
                .andExpect(jsonPath("$.content[0].prenom").value("Grace"))
                .andExpect(jsonPath("$.content[0].nom").value("Hopper"))
                .andExpect(jsonPath("$.content[0].title").value("Ingénieure Compilateurs"))
                .andExpect(jsonPath("$.content[0].languages[0]").value("COBOL"))
                .andExpect(jsonPath("$.content[0].languages[1]").value("Python"))
                .andExpect(jsonPath("$.content[0].passwordHash").doesNotExist())
                .andExpect(jsonPath("$.content[0].password").doesNotExist())
                .andExpect(jsonPath("$.content[0].email").doesNotExist())
                .andExpect(jsonPath("$.content[1].prenom").value("Linus"))
                .andExpect(jsonPath("$.content[1].languages[0]").value("C"));

        // Page 1, size 2 -> remaining developer (profile1)
        mockMvc.perform(get("/api/developers?page=1&size=2")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.page").value(1))
                .andExpect(jsonPath("$.totalElements").value(3))
                .andExpect(jsonPath("$.first").value(false))
                .andExpect(jsonPath("$.last").value(true))
                .andExpect(jsonPath("$.content.length()").value(1))
                .andExpect(jsonPath("$.content[0].prenom").value("Ada"))
                .andExpect(jsonPath("$.content[0].nom").value("Lovelace"))
                .andExpect(jsonPath("$.content[0].experienceYears").value(4))
                .andExpect(jsonPath("$.content[0].languages[0]").value("Java"))
                .andExpect(jsonPath("$.content[0].languages[1]").value("SQL"))
                .andExpect(jsonPath("$.content[0].passwordHash").doesNotExist())
                .andExpect(jsonPath("$.content[0].email").doesNotExist());
    }

    @Test
    void searchesDevelopersByKeywordCaseInsensitiveMultipleWordsAndSpecialChars() throws Exception {
        DeveloperProfile adaProfile = profileRepository.save(
                new DeveloperProfile(developerUser.getId(), "Développeuse Fullstack", "Tunis")
        );
        languageRepository.saveAll(List.of(
                new Language(adaProfile, "Java", LanguageLevel.INTERMEDIAIRE),
                new Language(adaProfile, "TypeScript", LanguageLevel.INTERMEDIAIRE)
        ));
        skillRepository.saveAll(List.of(
                new Skill(adaProfile, "Spring Boot", SkillType.FRAMEWORK),
                new Skill(adaProfile, "React", SkillType.BIBLIOTHEQUE)
        ));

        Developer linus = developerRepository.save(
                new Developer("Linus", "Torvalds", "linus@dev.example", "secret")
        );
        DeveloperProfile linusProfile = profileRepository.save(
                new DeveloperProfile(linus.getId(), "Ingénieur C", "Sfax")
        );
        languageRepository.save(new Language(linusProfile, "C", LanguageLevel.INTERMEDIAIRE));
        skillRepository.save(new Skill(linusProfile, "C_100%", SkillType.COMPETENCE));

        // 1. Keyword found (lowercase) + no duplicates
        mockMvc.perform(get("/api/developers?q=spring")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content.length()").value(1))
                .andExpect(jsonPath("$.content[0].prenom").value("Ada"));

        // 2. Same keyword in UPPERCASE
        mockMvc.perform(get("/api/developers?q=SPRING")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].prenom").value("Ada"));

        // 3. Two words (AND): must match both Java and React
        mockMvc.perform(get("/api/developers?q=  java   react  ")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].prenom").value("Ada"));

        // 4. Developer name is NOT searched
        mockMvc.perform(get("/api/developers?q=Lovelace")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(0))
                .andExpect(jsonPath("$.content.length()").value(0));

        // 5. Special characters % and _ treated as literal text
        mockMvc.perform(get("/api/developers?q=100%")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].prenom").value("Linus"));

        mockMvc.perform(get("/api/developers?q=%")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].prenom").value("Linus"));

        // 6. Query > 100 chars -> 400
        String tooLongQuery = "a".repeat(101);
        mockMvc.perform(get("/api/developers?q=" + tooLongQuery)
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isBadRequest());
    }

    @Test
    void filtersDevelopersByLanguagesFrameworksAndQueryWithExactTotal() throws Exception {
        DeveloperProfile adaProfile = profileRepository.save(
                new DeveloperProfile(developerUser.getId(), "Développeuse Java/React", "Tunis")
        );
        languageRepository.saveAll(List.of(
                new Language(adaProfile, "Java", LanguageLevel.INTERMEDIAIRE),
                new Language(adaProfile, "Python", LanguageLevel.INTERMEDIAIRE)
        ));
        skillRepository.saveAll(List.of(
                new Skill(adaProfile, "Spring Boot", SkillType.FRAMEWORK),
                new Skill(adaProfile, "React", SkillType.BIBLIOTHEQUE)
        ));

        Developer grace = developerRepository.save(
                new Developer("Grace", "Hopper", "grace@dev.example", "secret")
        );
        DeveloperProfile graceProfile = profileRepository.save(
                new DeveloperProfile(grace.getId(), "Développeuse Java", "Ariana")
        );
        languageRepository.save(new Language(graceProfile, "Java", LanguageLevel.INTERMEDIAIRE));
        skillRepository.save(new Skill(graceProfile, "Docker", SkillType.COMPETENCE));

        // 1. Single language filter
        mockMvc.perform(get("/api/developers?languages=java")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(2))
                .andExpect(jsonPath("$.content.length()").value(2));

        // 2. Single framework/library filter (ignores COMPETENCE type)
        mockMvc.perform(get("/api/developers?frameworks=React")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].prenom").value("Ada"));

        mockMvc.perform(get("/api/developers?frameworks=Docker")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(0));

        // 3. Multiple languages & frameworks (AND) + q
        mockMvc.perform(get("/api/developers?languages=Java,Python&frameworks=Spring Boot,React&q=python")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].prenom").value("Ada"));

        // 4. Unmatched combination -> empty 200
        mockMvc.perform(get("/api/developers?languages=Java,Go")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(0))
                .andExpect(jsonPath("$.content.length()").value(0));
    }

    @Test
    void computesMatchPercentAndSortsByMatchAcrossPagesWhenOfferIdIsProvided() throws Exception {
        DeveloperProfile adaProfile = profileRepository.save(
                new DeveloperProfile(developerUser.getId(), "Dev Java", "Tunis")
        );
        languageRepository.save(new Language(adaProfile, "Java", LanguageLevel.INTERMEDIAIRE));

        Developer grace = developerRepository.save(
                new Developer("Grace", "Hopper", "grace@dev.example", "secret")
        );
        DeveloperProfile graceProfile = profileRepository.save(
                new DeveloperProfile(grace.getId(), "Dev Fullstack", "Ariana")
        );
        languageRepository.save(new Language(graceProfile, "Java", LanguageLevel.INTERMEDIAIRE));
        skillRepository.saveAll(List.of(
                new Skill(graceProfile, "Spring Boot", SkillType.FRAMEWORK),
                new Skill(graceProfile, "React", SkillType.BIBLIOTHEQUE)
        ));

        Developer linus = developerRepository.save(
                new Developer("Linus", "Torvalds", "linus@dev.example", "secret")
        );
        DeveloperProfile linusProfile = profileRepository.save(
                new DeveloperProfile(linus.getId(), "Dev Backend", "Sfax")
        );
        languageRepository.save(new Language(linusProfile, "Java", LanguageLevel.INTERMEDIAIRE));
        skillRepository.save(new Skill(linusProfile, "Spring Boot", SkillType.FRAMEWORK));

        JobOffer offer = jobOfferRepository.save(new JobOffer(
                organisation.getId(),
                "Fullstack Java/React",
                "Description",
                "Tech",
                "Tunis",
                List.of("Java", "Spring Boot", "React", "Docker")
        ));

        Organisation otherOrg = organisationRepository.save(
                new Organisation("Other", "Tech", "Sfax", null, "other@org.example", "secret")
        );

        // Without offerId -> matchPercent is null
        mockMvc.perform(get("/api/developers")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content[0].matchPercent").doesNotExist());

        // With offerId -> sorted by match descending across pages (Grace 75%, Linus 50%, Ada 25%)
        mockMvc.perform(get("/api/developers?offerId=" + offer.getId() + "&languages=Java&page=0&size=2")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(3))
                .andExpect(jsonPath("$.content[0].prenom").value("Grace"))
                .andExpect(jsonPath("$.content[0].matchPercent").value(75))
                .andExpect(jsonPath("$.content[1].prenom").value("Linus"))
                .andExpect(jsonPath("$.content[1].matchPercent").value(50));

        mockMvc.perform(get("/api/developers?offerId=" + offer.getId() + "&languages=Java&page=1&size=2")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content.length()").value(1))
                .andExpect(jsonPath("$.content[0].prenom").value("Ada"))
                .andExpect(jsonPath("$.content[0].matchPercent").value(25));

        // 403 for another organisation's offer, 404 for unknown offer
        String otherToken = "Bearer " + jwtTokenService.createToken(
                otherOrg.getId(), otherOrg.getEmail(), "ORGANISATION"
        );
        mockMvc.perform(get("/api/developers?offerId=" + offer.getId())
                        .header(HttpHeaders.AUTHORIZATION, otherToken))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/developers?offerId=999999")
                        .header(HttpHeaders.AUTHORIZATION, organisationBearer()))
                .andExpect(status().isNotFound());
    }
}
