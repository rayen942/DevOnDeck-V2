package com.devondeck.api.developer;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.developer.repository.SkillRepository;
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
class ProfileSkillApiTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private DeveloperProfileRepository profileRepository;

    @Autowired
    private SkillRepository skillRepository;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private JwtTokenService jwtTokenService;

    private Long profileId;

    @BeforeEach
    void setUp() throws Exception {
        skillRepository.deleteAll();
        profileRepository.deleteAll();

        Map<String, Object> body = Map.of("userId", 200, "title", "Dev Test Skills", "city", "Lyon");
        String result = mockMvc.perform(post("/api/profiles")
                        .header("Authorization", "Bearer " + tokenFor(200L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andReturn().getResponse().getContentAsString();
        profileId = objectMapper.readTree(result).get("id").asLong();
    }

    @Test
    void addSkill_withValidData_returns200() throws Exception {
        Map<String, Object> body = Map.of("name", "Spring Boot", "type", "FRAMEWORK");

        mockMvc.perform(put("/api/profiles/" + profileId + "/skills")
                        .header("Authorization", "Bearer " + tokenFor(200L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").isNumber())
                .andExpect(jsonPath("$.name").value("Spring Boot"))
                .andExpect(jsonPath("$.type").value("FRAMEWORK"));
    }

    @Test
    void postSkill_withValidData_returns200() throws Exception {
        Map<String, Object> body = Map.of("name", "Vite", "type", "FRAMEWORK");

        mockMvc.perform(post("/api/profiles/" + profileId + "/skills")
                        .header("Authorization", "Bearer " + tokenFor(200L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("Vite"));
    }

    @Test
    void addSkill_withDuplicate_returns400() throws Exception {
        Map<String, Object> body = Map.of("name", "Spring Boot", "type", "FRAMEWORK");
        String json = objectMapper.writeValueAsString(body);

        // Premier ajout
        mockMvc.perform(put("/api/profiles/" + profileId + "/skills")
                        .header("Authorization", "Bearer " + tokenFor(200L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(json))
                .andExpect(status().isOk());

        // Doublon (même nom, casse différente)
        Map<String, Object> dupBody = Map.of("name", "spring boot", "type", "FRAMEWORK");
        mockMvc.perform(put("/api/profiles/" + profileId + "/skills")
                        .header("Authorization", "Bearer " + tokenFor(200L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(dupBody)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").exists());
    }

    @Test
    void removeSkill_existingSkill_returns204() throws Exception {
        Map<String, Object> body = Map.of("name", "React", "type", "BIBLIOTHEQUE");
        String createResult = mockMvc.perform(put("/api/profiles/" + profileId + "/skills")
                        .header("Authorization", "Bearer " + tokenFor(200L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andReturn().getResponse().getContentAsString();

        Long skillId = objectMapper.readTree(createResult).get("id").asLong();

        mockMvc.perform(delete("/api/profiles/" + profileId + "/skills/" + skillId)
                        .header("Authorization", "Bearer " + tokenFor(200L)))
                .andExpect(status().isNoContent());
    }

    @Test
    void getSkills_returnsListAfterAdd() throws Exception {
        Map<String, Object> body = Map.of("name", "Docker", "type", "COMPETENCE");
        mockMvc.perform(put("/api/profiles/" + profileId + "/skills")
                        .header("Authorization", "Bearer " + tokenFor(200L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isOk());

        mockMvc.perform(get("/api/profiles/" + profileId + "/skills"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].name").value("Docker"));
    }

    @Test
    void addSkill_toNonExistentProfile_returns404() throws Exception {
        Map<String, Object> body = Map.of("name", "Kubernetes", "type", "COMPETENCE");
        mockMvc.perform(put("/api/profiles/99999/skills")
                        .header("Authorization", "Bearer " + tokenFor(200L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isNotFound());
    }

    @Test
    void skillMutationsRequireDeveloperAuthenticationAndProfileOwnership() throws Exception {
        String body = objectMapper.writeValueAsString(Map.of("name", "React", "type", "FRAMEWORK"));

        mockMvc.perform(put("/api/profiles/" + profileId + "/skills")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(put("/api/profiles/" + profileId + "/skills")
                        .header("Authorization", "Bearer " + tokenFor(201L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isForbidden());
        mockMvc.perform(put("/api/profiles/" + profileId + "/skills")
                        .header("Authorization", "Bearer " + jwtTokenService.createToken(
                                200L, "org@example.com", "ORGANISATION"))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isForbidden());

        String created = mockMvc.perform(put("/api/profiles/" + profileId + "/skills")
                        .header("Authorization", "Bearer " + tokenFor(200L))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andReturn().getResponse().getContentAsString();
        Long skillId = objectMapper.readTree(created).get("id").asLong();
        mockMvc.perform(delete("/api/profiles/" + profileId + "/skills/" + skillId))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(delete("/api/profiles/" + profileId + "/skills/" + skillId)
                        .header("Authorization", "Bearer " + tokenFor(201L)))
                .andExpect(status().isForbidden());
    }

    private String tokenFor(Long userId) {
        return jwtTokenService.createToken(userId, "developer" + userId + "@example.com", "DEVELOPPEUR");
    }
}
