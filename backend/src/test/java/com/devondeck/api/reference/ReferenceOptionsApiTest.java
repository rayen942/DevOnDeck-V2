package com.devondeck.api.reference;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.Locale;
import java.util.Set;
import java.util.stream.Collectors;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ReferenceOptionsApiTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ReferenceOptionsService referenceOptionsService;

    @Test
    void returnsPublicReferenceOptions() throws Exception {
        mockMvc.perform(get("/api/reference-options"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.professionalTitles").isArray())
                .andExpect(jsonPath("$.organisationSectors").isArray())
                .andExpect(jsonPath("$.tunisianCities").isArray())
                .andExpect(jsonPath("$.languages").isArray())
                .andExpect(jsonPath("$.frameworks").isArray())
                .andExpect(jsonPath("$.libraries").isArray())
                .andExpect(jsonPath("$.offerSkillSuggestions").isArray());
    }

    @Test
    void frameworksAndLibrariesHaveNoDuplicatesOrOverlap() {
        ReferenceOptionsResponse options = referenceOptionsService.getOptions();

        Set<String> fwLower = options.frameworks().stream()
                .map(s -> s.toLowerCase(Locale.ROOT))
                .collect(Collectors.toSet());
        Set<String> libLower = options.libraries().stream()
                .map(s -> s.toLowerCase(Locale.ROOT))
                .collect(Collectors.toSet());

        assertThat(fwLower).hasSize(options.frameworks().size());
        assertThat(libLower).hasSize(options.libraries().size());
        assertThat(fwLower).doesNotContainAnyElementsOf(libLower);
        assertThat(options.offerSkillSuggestions())
                .containsAll(options.languages())
                .containsAll(options.frameworks())
                .containsAll(options.libraries());
    }
}
