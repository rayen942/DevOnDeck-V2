package com.devondeck.api.developer;

import static org.hamcrest.Matchers.containsString;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devondeck.api.security.JwtTokenService;
import java.nio.charset.StandardCharsets;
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
class ProfileCvApiTest {
    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private DeveloperRepository developerRepository;

    @Autowired
    private DeveloperProfileRepository profileRepository;

    @Autowired
    private DeveloperProfileCvRepository cvRepository;

    @Autowired
    private JwtTokenService jwtTokenService;

    private Long profileId;
    private String developerToken;
    private String organizationToken;

    @BeforeEach
    void setUp() {
        cvRepository.deleteAll();
        profileRepository.deleteAll();
        developerRepository.deleteAll();

        Developer developer = developerRepository.saveAndFlush(
                new Developer("Ada", "Lovelace", "ada.cv@example.com", "not-a-real-password-hash")
        );
        DeveloperProfile profile = profileRepository.saveAndFlush(
                new DeveloperProfile(developer.getId(), "Développeuse", "Londres")
        );
        profileId = profile.getId();
        developerToken = jwtTokenService.createToken(
                developer.getId(),
                developer.getEmail(),
                "DEVELOPPEUR"
        );
        organizationToken = jwtTokenService.createToken(900L, "recrutement@example.com", "ORGANISATION");
    }

    @Test
    void developerCanUploadAndDownloadOwnCvAndOrganizationCanDownloadIt() throws Exception {
        byte[] pdf = "%PDF-1.4\nprofile".getBytes(StandardCharsets.US_ASCII);

        mockMvc.perform(put("/api/profiles/" + profileId + "/cv")
                        .queryParam("fileName", "CV Ada.pdf")
                        .header("Authorization", "Bearer " + developerToken)
                        .contentType(MediaType.APPLICATION_PDF)
                        .content(pdf))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.fileName").value("CV Ada.pdf"))
                .andExpect(jsonPath("$.sizeBytes").value(pdf.length));

        mockMvc.perform(get("/api/profiles/" + profileId + "/cv")
                        .header("Authorization", "Bearer " + developerToken))
                .andExpect(status().isOk())
                .andExpect(content().contentType(MediaType.APPLICATION_PDF))
                .andExpect(header().string("Content-Disposition", containsString("CV%20Ada.pdf")))
                .andExpect(content().bytes(pdf));

        mockMvc.perform(get("/api/profiles/" + profileId + "/cv")
                        .header("Authorization", "Bearer " + organizationToken))
                .andExpect(status().isOk())
                .andExpect(content().bytes(pdf));
    }

    @Test
    void cvRoutesRequireAuthenticationAndRejectNonPdfContent() throws Exception {
        mockMvc.perform(get("/api/profiles/" + profileId + "/cv"))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(put("/api/profiles/" + profileId + "/cv")
                        .queryParam("fileName", "document.pdf")
                        .header("Authorization", "Bearer " + developerToken)
                        .contentType(MediaType.APPLICATION_PDF)
                        .content("not a pdf"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Le fichier doit être un document PDF valide."));
    }

    @Test
    void uploadRejectsFilesLargerThanFiveMegabytes() throws Exception {
        byte[] pdf = new byte[5 * 1024 * 1024 + 1];
        byte[] signature = "%PDF-1.4".getBytes(StandardCharsets.US_ASCII);
        System.arraycopy(signature, 0, pdf, 0, signature.length);

        mockMvc.perform(put("/api/profiles/" + profileId + "/cv")
                        .queryParam("fileName", "CV.pdf")
                        .header("Authorization", "Bearer " + developerToken)
                        .contentType(MediaType.APPLICATION_PDF)
                        .content(pdf))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Le CV ne doit pas dépasser 5 Mo."));
    }

    @Test
    void developerCannotUploadAnotherUsersCv() throws Exception {
        String otherDeveloperToken = jwtTokenService.createToken(
                999L,
                "other@example.com",
                "DEVELOPPEUR"
        );

        mockMvc.perform(put("/api/profiles/" + profileId + "/cv")
                        .queryParam("fileName", "CV.pdf")
                        .header("Authorization", "Bearer " + otherDeveloperToken)
                        .contentType(MediaType.APPLICATION_PDF)
                        .content("%PDF-1.4\nprofile"))
                .andExpect(status().isForbidden());
    }
}
