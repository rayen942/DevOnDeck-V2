package com.devondeck.api.developer;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.devondeck.api.developer.dto.LanguageRequest;
import com.devondeck.api.developer.entity.LanguageLevel;
import com.devondeck.api.developer.repository.LanguageRepository;
import com.devondeck.api.developer.service.LanguageService;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

// [US-08 | T6] Vérifie les règles métier de la sélection des langages
@ExtendWith(MockitoExtension.class)
class LanguageServiceTest {

    @Mock
    private LanguageRepository languageRepository;

    @Mock
    private DeveloperProfileService profileService;

    @InjectMocks
    private LanguageService languageService;

    private DeveloperProfile profile;

    @BeforeEach
    void setUp() {
        profile = new DeveloperProfile(1L, 100L, "Développeur", "Paris", null, null);
        when(profileService.findOwnedEntityById(1L, 100L)).thenReturn(profile);
    }

    @Test
    void updateLanguages_savesNameAndLevel() {
        when(languageRepository.saveAll(any())).thenAnswer(invocation -> invocation.getArgument(0));
        List<LanguageRequest> request = List.of(
                new LanguageRequest(" Java ", LanguageLevel.AVANCE),
                new LanguageRequest("Python", LanguageLevel.INTERMEDIAIRE)
        );

        var result = languageService.updateLanguages(1L, request, 100L);

        assertEquals(List.of("Java", "Python"), result.stream().map(item -> item.name()).toList());
        assertEquals(LanguageLevel.AVANCE, result.get(0).level());
        verify(languageRepository).deleteByProfileId(1L);
    }

    @Test
    void updateLanguages_rejectsCaseInsensitiveDuplicates() {
        List<LanguageRequest> request = List.of(
                new LanguageRequest("Java", LanguageLevel.AVANCE),
                new LanguageRequest(" java ", LanguageLevel.DEBUTANT)
        );

        assertThrows(
                InvalidProfileDataException.class,
                () -> languageService.updateLanguages(1L, request, 100L)
        );

        verify(languageRepository, never()).deleteByProfileId(1L);
        verify(languageRepository, never()).saveAll(any());
    }
}
