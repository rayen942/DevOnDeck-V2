package com.devondeck.api.developer;

import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.emptyOrNullString;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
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
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class DeveloperRegistrationApiTest {
    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private DeveloperRepository developerRepository;

    @Autowired
    private DeveloperProfileRepository profileRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private ObjectMapper objectMapper;

    @BeforeEach
    void cleanDatabase() {
        profileRepository.deleteAll();
        developerRepository.deleteAll();
    }

    @Test
    void createsDeveloperAndStoresOnlyBcryptPasswordHash() throws Exception {
        mockMvc.perform(post("/api/developers/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registrationJson("Ada@Example.com", "StrongPass1!")))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").exists())
                .andExpect(jsonPath("$.email").value("ada@example.com"))
                .andExpect(jsonPath("$.role").value("DEVELOPPEUR"))
                .andExpect(jsonPath("$.password").doesNotExist())
                .andExpect(jsonPath("$.passwordHash").doesNotExist());

        Developer saved = developerRepository.findByEmail("ada@example.com").orElseThrow();
        assertTrue(passwordEncoder.matches("StrongPass1!", saved.getPasswordHash()));
        assertNotEquals("StrongPass1!", saved.getPasswordHash());
        DeveloperProfile profile = profileRepository.findByUserId(saved.getId()).orElseThrow();
        assertEquals("Ingénieur logiciel", profile.getTitle());
        assertEquals("Tunis", profile.getCity());
    }

    @Test
    void rejectsDuplicateEmailWithoutCaseSensitivity() throws Exception {
        mockMvc.perform(post("/api/developers/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registrationJson("ada@example.com", "StrongPass1!")))
                .andExpect(status().isCreated());

        mockMvc.perform(post("/api/developers/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registrationJson("ADA@EXAMPLE.COM", "AnotherPass2!")))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Un compte existe déjà avec cet e-mail."));
    }

    @Test
    void rejectsInvalidEmailAndShortPassword() throws Exception {
        mockMvc.perform(post("/api/developers/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registrationJson("not-an-email", "short")))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fields.email", not(emptyOrNullString())))
                .andExpect(jsonPath("$.fields.password", not(emptyOrNullString())));
    }

    @Test
    void requiresAcceptedTermsForDeveloperRegistration() throws Exception {
        String request = registrationJson("ada@example.com", "StrongPass1!")
                .replace("\"terms\":true", "\"terms\":false");

        mockMvc.perform(post("/api/developers/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(request))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fields.terms", not(emptyOrNullString())));
    }

    @Test
    void authenticatesRegisteredDeveloperAndReturnsBearerToken() throws Exception {
        mockMvc.perform(post("/api/developers/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registrationJson("ada@example.com", "StrongPass1!")))
                .andExpect(status().isCreated());

        var loginResult = mockMvc.perform(post("/api/developers/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "ADA@example.com",
                                "password", "StrongPass1!"
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.role").value("DEVELOPPEUR"))
                .andExpect(jsonPath("$.tokenType").value("Bearer"))
                .andExpect(jsonPath("$.token").isNotEmpty())
                .andReturn();

        String token = objectMapper.readTree(loginResult.getResponse().getContentAsString())
                .get("token")
                .asText();
        mockMvc.perform(get("/api/auth/me")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.email").value("ada@example.com"))
                .andExpect(jsonPath("$.role").value("DEVELOPPEUR"));

        mockMvc.perform(post("/api/auth/logout")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/auth/me")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(post("/api/developers/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "ada@example.com",
                                "password", "WrongPass1!"
                        ))))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void requiresBearerTokenForAuthenticatedUserEndpoint() throws Exception {
        mockMvc.perform(get("/api/auth/me"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void rejectsIncorrectDeveloperCredentials() throws Exception {
        mockMvc.perform(post("/api/developers/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "unknown@example.com",
                                "password", "WrongPass1!"
                        ))))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.message").value("E-mail ou mot de passe incorrect."));
    }

    private String registrationJson(String email, String password) throws Exception {
        return objectMapper.writeValueAsString(Map.of(
                "prenom", "Ada",
                "nom", "Lovelace",
                "title", "Ingénieur logiciel",
                "city", "Tunis",
                "email", email,
                "password", password,
                "terms", true
        ));
    }
}
