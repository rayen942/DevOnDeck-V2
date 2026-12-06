package com.devondeck.api.developer;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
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
class DeveloperProfileUpdateApiTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private DeveloperProfileRepository profileRepository;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private JwtTokenService jwtTokenService;

    private Long profileId;

    @BeforeEach
    void setUp() throws Exception {
        profileRepository.deleteAll();

        Map<String, Object> body = Map.of("userId", 400, "title", "Dev Initial", "city", "Nantes");
        String result = mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(400L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andReturn().getResponse().getContentAsString();
        profileId = objectMapper.readTree(result).get("id").asLong();
    }

    @Test
    void updateProfile_withValidData_returns200() throws Exception {
        Map<String, Object> body = Map.of("title", "Lead Developer", "city", "Montpellier");

        mockMvc.perform(put("/api/profiles/" + profileId)
                        .header("Authorization", "Bearer " + tokenFor(400L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Lead Developer"))
                .andExpect(jsonPath("$.city").value("Montpellier"));
    }

    @Test
    void updateProfile_withCareerDetails_returnsUpdatedValues() throws Exception {
        Map<String, Object> body = Map.of(
                "title", "Lead Developer",
                "city", "Montpellier",
                "githubUrl", "https://github.com/ada",
                "linkedinUrl", "https://www.linkedin.com/in/ada",
                "experienceYears", 8
        );

        mockMvc.perform(put("/api/profiles/" + profileId)
                        .header("Authorization", "Bearer " + tokenFor(400L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.githubUrl").value("https://github.com/ada"))
                .andExpect(jsonPath("$.linkedinUrl").value("https://www.linkedin.com/in/ada"))
                .andExpect(jsonPath("$.experienceYears").value(8))
                .andExpect(jsonPath("$.hasCv").value(false));
    }

    @Test
    void updateProfile_withInvalidSocialUrl_returns400() throws Exception {
        Map<String, Object> body = Map.of(
                "title", "Lead Developer",
                "city", "Montpellier",
                "githubUrl", "javascript:alert(1)"
        );

        mockMvc.perform(put("/api/profiles/" + profileId)
                        .header("Authorization", "Bearer " + tokenFor(400L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value(
                        "L'adresse GitHub doit être une URL complète commençant par http:// ou https://."
                ));
    }

    @Test
    void updateProfile_withBlankTitle_returns400() throws Exception {
        Map<String, Object> body = Map.of("title", "   ", "city", "Paris");

        mockMvc.perform(put("/api/profiles/" + profileId)
                        .header("Authorization", "Bearer " + tokenFor(400L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").exists());
    }

    @Test
    void updateProfile_withTitleOver100Chars_returns400() throws Exception {
        Map<String, Object> body = Map.of("title", "A".repeat(101), "city", "Paris");

        mockMvc.perform(put("/api/profiles/" + profileId)
                        .header("Authorization", "Bearer " + tokenFor(400L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").exists());
    }

    @Test
    void updateProfile_nonExistentId_returns404() throws Exception {
        Map<String, Object> body = Map.of("title", "Lead Developer", "city", "Lyon");

        mockMvc.perform(put("/api/profiles/99999")
                        .header("Authorization", "Bearer " + tokenFor(400L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").exists());
    }

    private String tokenFor(Long userId) {
        return jwtTokenService.createToken(userId, "developer" + userId + "@example.com", "DEVELOPPEUR");
    }
}
