package com.devondeck.api.dashboard;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.developer.Developer;
import com.devondeck.api.developer.DeveloperProfile;
import com.devondeck.api.developer.DeveloperProfileCv;
import com.devondeck.api.developer.DeveloperProfileCvRepository;
import com.devondeck.api.developer.DeveloperProfileRepository;
import com.devondeck.api.developer.DeveloperRepository;
import com.devondeck.api.developer.entity.Language;
import com.devondeck.api.developer.entity.LanguageLevel;
import com.devondeck.api.developer.entity.Skill;
import com.devondeck.api.developer.entity.SkillType;
import com.devondeck.api.developer.repository.LanguageRepository;
import com.devondeck.api.developer.repository.SkillRepository;
import com.devondeck.api.message.Message;
import com.devondeck.api.message.MessageRepository;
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
import org.springframework.transaction.annotation.Transactional;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class DeveloperDashboardApiTest {
    @Autowired private MockMvc mockMvc;
    @Autowired private DeveloperRepository developers;
    @Autowired private DeveloperProfileRepository profiles;
    @Autowired private DeveloperProfileCvRepository cvs;
    @Autowired private LanguageRepository languages;
    @Autowired private SkillRepository skills;
    @Autowired private MessageRepository messages;
    @Autowired private OrganisationRepository organisations;
    @Autowired private JwtTokenService jwtTokenService;

    private Developer developer;
    private Organisation organisation;

    @BeforeEach
    void setUp() {
        String suffix = UUID.randomUUID().toString();
        developer = developers.save(new Developer(
                "Camille", "Martin", "developer-" + suffix + "@example.test", "hash"));
        organisation = organisations.save(new Organisation(
                "Acme " + suffix, "Tech", "Tunis", null, "acme-" + suffix + "@example.test", "hash"));
    }

    private String developerBearer() {
        return "Bearer " + jwtTokenService.createToken(
                developer.getId(), developer.getEmail(), "DEVELOPPEUR");
    }

    @Test
    void emptyProfileHasZeroCompletionAndUnreadMessageCountIsScopedToDeveloper() throws Exception {
        messages.save(new Message(organisation.getId(), developer.getId(), "Unread"));

        mockMvc.perform(get("/api/developer/dashboard")
                        .header(HttpHeaders.AUTHORIZATION, developerBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.firstName").value("Camille"))
                .andExpect(jsonPath("$.lastName").value("Martin"))
                .andExpect(jsonPath("$.email").value(developer.getEmail()))
                .andExpect(jsonPath("$.profileCompletionPercentage").value(0))
                .andExpect(jsonPath("$.unreadMessages").value(1));
    }

    @Test
    void calculatesPartialProfileCompletionAndCountsUnreadMessages() throws Exception {
        DeveloperProfile profile = profiles.save(new DeveloperProfile(developer.getId(), "Développeur Java", "Tunis"));
        profile.setBio("Profil partiel");
        profiles.save(profile);
        messages.save(new Message(organisation.getId(), developer.getId(), "Unread one"));
        messages.save(new Message(organisation.getId(), developer.getId(), "Unread two"));

        mockMvc.perform(get("/api/developer/dashboard")
                        .header(HttpHeaders.AUTHORIZATION, developerBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Développeur Java"))
                .andExpect(jsonPath("$.city").value("Tunis"))
                .andExpect(jsonPath("$.profileCompletionPercentage").value(40))
                .andExpect(jsonPath("$.unreadMessages").value(2));
    }

    @Test
    void calculatesFullProfileCompletion() throws Exception {
        DeveloperProfile profile = new DeveloperProfile(developer.getId(), "Développeur Java", "Tunis");
        profile.setBio("Profil complet");
        profile.setGithubUrl("https://github.com/camille");
        profile.setLinkedinUrl("https://linkedin.com/in/camille");
        profile.setExperienceYears(5);
        profile = profiles.save(profile);
        languages.save(new Language(profile, "Java", LanguageLevel.INTERMEDIAIRE));
        skills.save(new Skill(profile, "Spring Boot", SkillType.FRAMEWORK));
        cvs.save(new DeveloperProfileCv(profile.getId(), "cv.pdf", new byte[] {1, 2, 3}));

        mockMvc.perform(get("/api/developer/dashboard")
                        .header(HttpHeaders.AUTHORIZATION, developerBearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.profileCompletionPercentage").value(100))
                .andExpect(jsonPath("$.unreadMessages").value(0));
    }

    @Test
    void requiresDeveloperRole() throws Exception {
        mockMvc.perform(get("/api/developer/dashboard"))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(get("/api/developer/dashboard")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + jwtTokenService.createToken(
                                organisation.getId(), organisation.getEmail(), "ORGANISATION")))
                .andExpect(status().isForbidden());
    }
}
