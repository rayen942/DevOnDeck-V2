package com.devondeck.api.developer;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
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
class ProfileBioApiTest {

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

        Map<String, Object> body = Map.of("userId", 300, "title", "Dev Bio Test", "city", "Rennes");
        String result = mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(300L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andReturn().getResponse().getContentAsString();
        profileId = objectMapper.readTree(result).get("id").asLong();
    }

    @Test
    void getBio_returnsEmptyBioInitially() throws Exception {
        mockMvc.perform(get("/api/profiles/" + profileId + "/bio"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.bio").value(""));
    }

    @Test
    void updateBio_withValidText_returns200() throws Exception {
        String bioText = "Développeur passionné avec 5 ans d'expérience en Java et React.";
        Map<String, Object> body = Map.of("bio", bioText);

        mockMvc.perform(put("/api/profiles/" + profileId + "/bio")
                        .header("Authorization", "Bearer " + tokenFor(300L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.bio").value(bioText));
    }

    @Test
    void updateBio_withEmptyString_returns200WithEmptyBio() throws Exception {
        Map<String, Object> body = Map.of("bio", "");

        mockMvc.perform(put("/api/profiles/" + profileId + "/bio")
                        .header("Authorization", "Bearer " + tokenFor(300L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isOk());
    }

    @Test
    void updateBio_with501Chars_returns400() throws Exception {
        String longBio = "A".repeat(501);
        Map<String, Object> body = Map.of("bio", longBio);

        mockMvc.perform(put("/api/profiles/" + profileId + "/bio")
                        .header("Authorization", "Bearer " + tokenFor(300L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").exists());
    }

    @Test
    void getBio_forNonExistentProfile_returns404() throws Exception {
        mockMvc.perform(get("/api/profiles/99999/bio"))
                .andExpect(status().isNotFound());
    }

    @Test
    void updateBio_requiresDeveloperAuthenticationAndProfileOwnership() throws Exception {
        String body = objectMapper.writeValueAsString(Map.of("bio", "Private update"));

        mockMvc.perform(put("/api/profiles/" + profileId + "/bio")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(put("/api/profiles/" + profileId + "/bio")
                        .header("Authorization", "Bearer " + tokenFor(301L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isForbidden());
        mockMvc.perform(put("/api/profiles/" + profileId + "/bio")
                        .header("Authorization", "Bearer " + jwtTokenService.createToken(
                                300L, "org@example.com", "ORGANISATION"))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isForbidden());
    }

    private String tokenFor(Long userId) {
        return jwtTokenService.createToken(userId, "developer" + userId + "@example.com", "DEVELOPPEUR");
    }
}
