package com.devondeck.api.developer;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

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
class DeveloperAccountApiTest {
    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private DeveloperRepository developerRepository;

    @Autowired
    private ObjectMapper objectMapper;

    @BeforeEach
    void cleanDatabase() {
        developerRepository.deleteAll();
    }

    @Test
    void accountEndpointRequiresAuthentication() throws Exception {
        mockMvc.perform(get("/api/developers/me"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void readsAndUpdatesCurrentDeveloperPersonalInformation() throws Exception {
        String token = registerAndLogin();

        mockMvc.perform(get("/api/developers/me")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.prenom").value("Ada"))
                .andExpect(jsonPath("$.nom").value("Lovelace"))
                .andExpect(jsonPath("$.email").value("ada.profile@example.com"))
                .andExpect(jsonPath("$.profileId").isNumber())
                .andExpect(jsonPath("$.passwordHash").doesNotExist());

        mockMvc.perform(put("/api/developers/me")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "prenom", " Grace ",
                                "nom", " Hopper "
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.prenom").value("Grace"))
                .andExpect(jsonPath("$.nom").value("Hopper"))
                .andExpect(jsonPath("$.email").value("ada.profile@example.com"))
                .andExpect(jsonPath("$.profileId").isNumber());
    }

    @Test
    void updateRejectsBlankNames() throws Exception {
        String token = registerAndLogin();

        mockMvc.perform(put("/api/developers/me")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"prenom\":\" \",\"nom\":\"Lovelace\"}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fields.prenom").exists());
    }

    private String registerAndLogin() throws Exception {
        mockMvc.perform(post("/api/developers/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "prenom", "Ada",
                                "nom", "Lovelace",
                                "title", "Ingénieur logiciel",
                                "city", "Tunis",
                                "email", "ada.profile@example.com",
                                "password", "StrongPass1!",
                                "terms", true
                        ))))
                .andExpect(status().isCreated());

        String loginResponse = mockMvc.perform(post("/api/developers/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "ada.profile@example.com",
                                "password", "StrongPass1!"
                        ))))
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString();
        return objectMapper.readTree(loginResponse).get("token").asText();
    }
}
