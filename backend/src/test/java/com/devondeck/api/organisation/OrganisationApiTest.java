package com.devondeck.api.organisation;

import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.emptyOrNullString;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.devondeck.api.security.JwtTokenService;
import com.devondeck.api.security.RevokedTokenRepository;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import java.time.Instant;
import java.util.Base64;
import java.util.Date;
import java.util.Map;
import java.util.UUID;
import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class OrganisationApiTest {
    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private OrganisationRepository organisationRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private JwtTokenService jwtTokenService;

    @Autowired
    private RevokedTokenRepository revokedTokenRepository;

    @Value("${app.jwt.secret}")
    private String jwtSecret;

    @BeforeEach
    void cleanDatabase() {
        organisationRepository.deleteAll();
        revokedTokenRepository.deleteAll();
    }

    @Test
    // ST-27 à ST-34 : couvre la connexion organisation et la création du JWT.
    void registersOrganisationAndAuthenticatesWithBearerToken() throws Exception {
        mockMvc.perform(post("/api/organisations/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registrationJson("contact@example.com", "StrongPass1!")))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.raisonSociale").value("DevOnDeck"))
                .andExpect(jsonPath("$.email").value("contact@example.com"))
                .andExpect(jsonPath("$.role").value("ORGANISATION"))
                .andExpect(jsonPath("$.passwordHash").doesNotExist());

        Organisation saved = organisationRepository.findByEmailIgnoreCase("contact@example.com").orElseThrow();
        assertTrue(passwordEncoder.matches("StrongPass1!", saved.getPasswordHash()));
        assertNotEquals("StrongPass1!", saved.getPasswordHash());

        String loginResponse = mockMvc.perform(post("/api/organisations/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "CONTACT@example.com",
                                "password", "StrongPass1!"
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(saved.getId()))
                .andExpect(jsonPath("$.role").value("ORGANISATION"))
                .andExpect(jsonPath("$.tokenType").value("Bearer"))
                .andExpect(jsonPath("$.token").isNotEmpty())
                .andReturn()
                .getResponse()
                .getContentAsString();
        String token = objectMapper.readTree(loginResponse).get("token").asText();
        var claims = jwtTokenService.parseToken(token).getPayload();
        assertEquals(saved.getId().toString(), claims.getSubject());
        assertEquals("ORGANISATION", claims.get("role", String.class));

        mockMvc.perform(get("/api/organisation/session")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(saved.getId()))
                .andExpect(jsonPath("$.raisonSociale").value("DevOnDeck"))
                .andExpect(jsonPath("$.secteur").value("Technologie"))
                .andExpect(jsonPath("$.ville").value("Paris"))
                .andExpect(jsonPath("$.email").value("contact@example.com"))
                .andExpect(jsonPath("$.role").value("ORGANISATION"));
    }

    @Test
    void updatesCurrentOrganisationProfileAndKeepsEmailReadOnly() throws Exception {
        Organisation saved = organisationRepository.save(new Organisation(
                "DevOnDeck",
                "Technologie",
                "Paris",
                "https://devondeck.tn",
                "contact@example.com",
                passwordEncoder.encode("StrongPass1!")
        ));
        String token = jwtTokenService.createToken(
                saved.getId(),
                saved.getEmail(),
                "ORGANISATION"
        );

        mockMvc.perform(put("/api/organisation/session")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "raisonSociale", "DevOnDeck Labs",
                                "secteur", "Développement logiciel",
                                "ville", "Tunis",
                                "siteWeb", "https://devondeck.example"
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.raisonSociale").value("DevOnDeck Labs"))
                .andExpect(jsonPath("$.secteur").value("Développement logiciel"))
                .andExpect(jsonPath("$.ville").value("Tunis"))
                .andExpect(jsonPath("$.siteWeb").value("https://devondeck.example"))
                .andExpect(jsonPath("$.email").value("contact@example.com"));

        Organisation updated = organisationRepository.findById(saved.getId()).orElseThrow();
        assertEquals("DevOnDeck Labs", updated.getRaisonSociale());
        assertEquals("contact@example.com", updated.getEmail());
    }

    @Test
    void rejectsOrganisationProfileUpdateWithoutAuthenticationOrWithInvalidWebsite() throws Exception {
        String body = objectMapper.writeValueAsString(Map.of(
                "raisonSociale", "DevOnDeck Labs",
                "secteur", "Technologie",
                "ville", "Tunis",
                "siteWeb", "javascript:alert(1)"
        ));

        mockMvc.perform(put("/api/organisation/session")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isUnauthorized());

        Organisation saved = organisationRepository.save(new Organisation(
                "DevOnDeck",
                "Technologie",
                "Paris",
                null,
                "contact@example.com",
                passwordEncoder.encode("StrongPass1!")
        ));
        String token = jwtTokenService.createToken(
                saved.getId(),
                saved.getEmail(),
                "ORGANISATION"
        );
        mockMvc.perform(put("/api/organisation/session")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value(
                        "Le site web doit être une URL complète commençant par http:// ou https://."
                ));
    }

    @Test
    // ST-27 à ST-34 : vérifie le rejet des identifiants incorrects ou invalides.
    void rejectsIncorrectCredentialsAndInvalidLoginInput() throws Exception {
        organisationRepository.save(new Organisation(
                "DevOnDeck",
                "Technologie",
                "Paris",
                null,
                "contact@example.com",
                passwordEncoder.encode("StrongPass1!")
        ));

        mockMvc.perform(post("/api/organisations/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "contact@example.com",
                                "password", "WrongPass1!"
                        ))))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.message").value("E-mail ou mot de passe incorrect."));

        mockMvc.perform(post("/api/organisations/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "invalid-email",
                                "password", ""
                        ))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fields.email").exists())
                .andExpect(jsonPath("$.fields.password").exists());

        mockMvc.perform(post("/api/organisations/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "contact@example.com",
                                "password", "a".repeat(73)
                        ))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message")
                        .value("Le mot de passe ne doit pas dépasser 72 octets."));
    }

    @Test
    // ST-27 à ST-34 : les routes publiques d’organisation ignorent un Bearer invalide.
    void publicOrganisationEndpointsIgnoreInvalidBearerTokens() throws Exception {
        mockMvc.perform(post("/api/organisations/register")
                        .header("Authorization", "Bearer invalid.token.value")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registrationJson("contact@example.com", "StrongPass1!")))
                .andExpect(status().isCreated());

        mockMvc.perform(post("/api/organisations/login")
                        .header("Authorization", "Bearer invalid.token.value")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "contact@example.com",
                                "password", "StrongPass1!"
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.role").value("ORGANISATION"));
    }

    @Test
    void rejectsUnreadableLoginRequestBody() throws Exception {
        mockMvc.perform(post("/api/organisations/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Le corps de la requête est invalide."));
    }

    @Test
    void rejectsDuplicateOrganisationEmailWithoutCaseSensitivity() throws Exception {
        mockMvc.perform(post("/api/organisations/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registrationJson("contact@example.com", "StrongPass1!")))
                .andExpect(status().isCreated());

        mockMvc.perform(post("/api/organisations/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registrationJson("CONTACT@example.com", "AnotherPass2!")))
                .andExpect(status().isConflict());
    }

    @Test
    void registersOrganisationWithoutCity() throws Exception {
        ObjectNode request = (ObjectNode) objectMapper.readTree(
                registrationJson("contact@example.com", "StrongPass1!")
        );
        request.remove("ville");

        mockMvc.perform(post("/api/organisations/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated());

        Organisation saved = organisationRepository.findByEmailIgnoreCase("contact@example.com").orElseThrow();
        assertNull(saved.getVille());
    }

    @Test
    // ST-35 à ST-45 : vérifie le rejet des jetons absents, invalides, expirés ou mal attribués.
    void rejectsMissingInvalidExpiredAndWrongRoleTokens() throws Exception {
        Organisation saved = organisationRepository.save(new Organisation(
                "DevOnDeck",
                "Technologie",
                "Paris",
                null,
                "contact@example.com",
                passwordEncoder.encode("StrongPass1!")
        ));
        String expiredToken = Jwts.builder()
                .id(UUID.randomUUID().toString())
                .subject(saved.getId().toString())
                .claim("email", saved.getEmail())
                .claim("role", "ORGANISATION")
                .issuedAt(Date.from(Instant.now().minusSeconds(120)))
                .expiration(Date.from(Instant.now().minusSeconds(60)))
                .signWith(Keys.hmacShaKeyFor(Base64.getDecoder().decode(jwtSecret)))
                .compact();

        mockMvc.perform(get("/api/organisation/session"))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(get("/api/organisation/session")
                        .header("Authorization", "Bearer invalid.token.value"))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(get("/api/organisation/session")
                        .header("Authorization", "Bearer " + expiredToken))
                .andExpect(status().isUnauthorized());

        String developerToken = jwtTokenService
                .createToken(saved.getId(), saved.getEmail(), "DEVELOPPEUR");
        mockMvc.perform(get("/api/organisation/session")
                        .header("Authorization", "Bearer " + developerToken))
                .andExpect(status().isForbidden());

        mockMvc.perform(put("/api/organisation/session")
                        .header("Authorization", "Bearer " + developerToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "raisonSociale", "DevOnDeck",
                                "secteur", "Technologie",
                                "ville", "Paris",
                                "siteWeb", ""
                        ))))
                .andExpect(status().isForbidden());
    }

    @Test
    // ST-46 à ST-52 : confirme la révocation du jeton après déconnexion.
    void logoutRevokesOrganizationToken() throws Exception {
        organisationRepository.save(new Organisation(
                "DevOnDeck",
                "Technologie",
                "Paris",
                null,
                "contact@example.com",
                passwordEncoder.encode("StrongPass1!")
        ));

        String loginResponse = mockMvc.perform(post("/api/organisations/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "contact@example.com",
                                "password", "StrongPass1!"
                        ))))
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString();
        String token = objectMapper.readTree(loginResponse).get("token").asText();

        mockMvc.perform(get("/api/organisation/session")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());

        mockMvc.perform(post("/api/auth/logout")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/organisation/session")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(post("/api/auth/logout"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    // ST-35 à ST-45 : le renouvellement crée un nouveau jeton pour une session valide.
    void refreshesAnAuthenticatedOrganisationSession() throws Exception {
        Organisation saved = organisationRepository.save(new Organisation(
                "DevOnDeck",
                "Technologie",
                "Paris",
                null,
                "contact@example.com",
                passwordEncoder.encode("StrongPass1!")
        ));
        String oldToken = jwtTokenService.createToken(
                saved.getId(), saved.getEmail(), "ORGANISATION");

        String response = mockMvc.perform(post("/api/auth/refresh")
                        .header("Authorization", "Bearer " + oldToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.role").value("ORGANISATION"))
                .andExpect(jsonPath("$.tokenType").value("Bearer"))
                .andReturn()
                .getResponse()
                .getContentAsString();
        String renewedToken = objectMapper.readTree(response).get("token").asText();

        assertNotEquals(oldToken, renewedToken);
        mockMvc.perform(get("/api/organisation/session")
                        .header("Authorization", "Bearer " + renewedToken))
                .andExpect(status().isOk());
    }

    @Test
    void refreshingSessionRequiresAuthentication() throws Exception {
        mockMvc.perform(post("/api/auth/refresh"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void rejectsOrganisationRegistrationWithoutTermsAcceptance() throws Exception {
        String request = registrationJson("contact@example.com", "StrongPass1!")
                .replace("\"terms\":true", "\"terms\":false");

        mockMvc.perform(post("/api/organisations/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(request))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fields.terms", not(emptyOrNullString())));
    }

    private String registrationJson(String email, String password) throws Exception {
        return objectMapper.writeValueAsString(Map.of(
                "raisonSociale", "DevOnDeck",
                "secteur", "Technologie",
                "ville", "Paris",
                "siteWeb", "",
                "email", email,
                "password", password,
                "confirmation", password,
                "terms", true
        ));
    }
}
