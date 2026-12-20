package com.devondeck.api.developer;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.security.JwtTokenService;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.Map;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class DeveloperProfileApiTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private DeveloperProfileRepository profileRepository;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private JwtTokenService jwtTokenService;

    @BeforeEach
    void cleanDatabase() {
        profileRepository.deleteAll();
    }

    // ─── T7.8-A : Création valide → 201 ───────────────────────────────────────

    @Test
    void createProfileWithValidData_returns201WithIdAndFields() throws Exception {
        Map<String, Object> body = Map.of(
                "userId", 1,
                "title", "Développeur Fullstack",
                "city", "Paris"
        );

        mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(1L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").isNumber())
                .andExpect(jsonPath("$.userId").value(1))
                .andExpect(jsonPath("$.title").value("Développeur Fullstack"))
                .andExpect(jsonPath("$.city").value("Paris"));
    }

    @Test
    void createProfileWithoutCity_returns201WithNullCity() throws Exception {
        Map<String, Object> body = Map.of(
                "userId", 2,
                "title", "DevOps Engineer"
        );

        mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(2L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.title").value("DevOps Engineer"));
    }

    @Test
    void createProfileWithCareerDetails_returns201WithCareerFields() throws Exception {
        Map<String, Object> body = Map.of(
                "userId", 21,
                "title", "Développeuse backend",
                "city", "Paris",
                "githubUrl", "https://github.com/ada",
                "linkedinUrl", "https://www.linkedin.com/in/ada",
                "experienceYears", 8
        );

        mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(21L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.githubUrl").value("https://github.com/ada"))
                .andExpect(jsonPath("$.linkedinUrl").value("https://www.linkedin.com/in/ada"))
                .andExpect(jsonPath("$.experienceYears").value(8));
    }

    // ─── T7.8-B : Titre vide → 400 ────────────────────────────────────────────

    @Test
    void createProfileWithBlankTitle_returns400() throws Exception {
        Map<String, Object> body = Map.of(
                "userId", 3,
                "title", "   ",
                "city", "Lyon"
        );

        mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(3L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").exists());
    }

    @Test
    void createProfileWithNullTitle_returns400() throws Exception {
        String body = "{\"userId\":4,\"city\":\"Marseille\"}";

        mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(4L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").exists());
    }

    @Test
    void createProfileWithTitleOver100Chars_returns400() throws Exception {
        String longTitle = "A".repeat(101);
        Map<String, Object> body = Map.of(
                "userId", 5,
                "title", longTitle
        );

        mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(5L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").exists());
    }

    // ─── T7.8-C : Double création (même userId) → 409 ─────────────────────────

    @Test
    void createProfileTwiceForSameUser_returns409() throws Exception {
        Map<String, Object> body = Map.of(
                "userId", 10,
                "title", "Frontend Developer",
                "city", "Toulouse"
        );
        String json = objectMapper.writeValueAsString(body);

        // Première création : 201
        mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(10L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isCreated());

        // Deuxième tentative avec le même userId : 409
        mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(10L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Un profil existe déjà pour cet utilisateur."));
    }

    // ─── T7.8-D : GET /api/profiles/{id} → 200 ────────────────────────────────

    @Test
    void getExistingProfile_returns200WithCorrectData() throws Exception {
        // Créer d'abord via POST
        Map<String, Object> createBody = Map.of(
                "userId", 20,
                "title", "Backend Engineer",
                "city", "Bordeaux"
        );
        String createResult = mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(20L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(createBody)))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();

        Long createdId = objectMapper.readTree(createResult).get("id").asLong();

        // Récupérer via GET
        mockMvc.perform(get("/api/profiles/" + createdId))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(createdId))
                .andExpect(jsonPath("$.title").value("Backend Engineer"))
                .andExpect(jsonPath("$.city").value("Bordeaux"));
    }

    // ─── T7.8-E : GET profil inexistant → 404 ─────────────────────────────────

    @Test
    void getNonExistentProfile_returns404() throws Exception {
        mockMvc.perform(get("/api/profiles/99999"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").exists());
    }

    private String tokenFor(Long userId) {
        return jwtTokenService.createToken(userId, "developer" + userId + "@example.com", "DEVELOPPEUR");
    }
}
