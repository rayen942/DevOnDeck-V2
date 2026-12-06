package com.devondeck.api.developer;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.security.JwtTokenService;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.List;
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
class ProfileLanguageApiTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private DeveloperProfileRepository profileRepository;

    @Autowired
    private ProfileLanguageRepository languageRepository;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private JwtTokenService jwtTokenService;

    private Long profileId;

    @BeforeEach
    void setUp() throws Exception {
        languageRepository.deleteAll();
        profileRepository.deleteAll();

        // Créer un profil de test via POST
        Map<String, Object> body = Map.of("userId", 100, "title", "Dev Test", "city", "Paris");
        String result = mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(100L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andReturn().getResponse().getContentAsString();
        profileId = objectMapper.readTree(result).get("id").asLong();
    }

    @Test
    void getLanguages_returnsEmptyListInitially() throws Exception {
        mockMvc.perform(get("/api/profiles/" + profileId + "/languages"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.languages").isArray())
                .andExpect(jsonPath("$.languages.length()").value(0));
    }

    @Test
    void updateLanguages_withValidList_returns200() throws Exception {
        Map<String, Object> body = Map.of("languages", List.of("Java", "Python", "TypeScript"));

        mockMvc.perform(put("/api/profiles/" + profileId + "/languages")
                        .header("Authorization", "Bearer " + tokenFor(100L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.languages.length()").value(3));
    }

    @Test
    void updateLanguages_withSixLanguages_returns400() throws Exception {
        Map<String, Object> body = Map.of(
                "languages", List.of("Java", "Python", "TypeScript", "Go", "Kotlin", "Rust")
        );

        mockMvc.perform(put("/api/profiles/" + profileId + "/languages")
                        .header("Authorization", "Bearer " + tokenFor(100L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").exists());
    }

    @Test
    void updateLanguages_withDuplicates_returns400() throws Exception {
        Map<String, Object> body = Map.of("languages", List.of("Java", "java", "Python"));

        mockMvc.perform(put("/api/profiles/" + profileId + "/languages")
                        .header("Authorization", "Bearer " + tokenFor(100L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").exists());
    }

    @Test
    void getLanguages_forNonExistentProfile_returns404() throws Exception {
        mockMvc.perform(get("/api/profiles/99999/languages"))
                .andExpect(status().isNotFound());
    }

    @Test
    void updateLanguages_requiresDeveloperAuthenticationAndProfileOwnership() throws Exception {
        String body = objectMapper.writeValueAsString(Map.of("languages", List.of("Java")));

        mockMvc.perform(put("/api/profiles/" + profileId + "/languages")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(put("/api/profiles/" + profileId + "/languages")
                        .header("Authorization", "Bearer " + tokenFor(101L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isForbidden());
        mockMvc.perform(put("/api/profiles/" + profileId + "/languages")
                        .header("Authorization", "Bearer " + jwtTokenService.createToken(
                                100L, "org@example.com", "ORGANISATION"))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isForbidden());
    }

    private String tokenFor(Long userId) {
        return jwtTokenService.createToken(userId, "developer" + userId + "@example.com", "DEVELOPPEUR");
    }
}
