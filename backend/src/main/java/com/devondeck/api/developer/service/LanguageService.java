package com.devondeck.api.developer.service;

import com.devondeck.api.developer.DeveloperProfile;
import com.devondeck.api.developer.DeveloperProfileService;
import com.devondeck.api.developer.InvalidProfileDataException;
import com.devondeck.api.developer.dto.LanguageRequest;
import com.devondeck.api.developer.dto.LanguageResponse;
import com.devondeck.api.developer.entity.Language;
import com.devondeck.api.developer.repository.LanguageRepository;
import java.util.List;
import java.util.Locale;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

// [US-08 | T3] Valide et enregistre jusqu'à cinq langages sans doublon
@Service
public class LanguageService {

    private static final int MAX_LANGUAGES = 5;

    private final LanguageRepository languageRepository;
    private final DeveloperProfileService profileService;

    public LanguageService(
            LanguageRepository languageRepository,
            DeveloperProfileService profileService
    ) {
        this.languageRepository = languageRepository;
        this.profileService = profileService;
    }

    @Transactional(readOnly = true)
    public List<LanguageResponse> getLanguages(Long profileId) {
        profileService.findEntityById(profileId);
        return languageRepository.findByProfileId(profileId)
                .stream()
                .map(LanguageResponse::fromEntity)
                .toList();
    }

    @Transactional
    public List<LanguageResponse> updateLanguages(
            Long profileId,
            List<LanguageRequest> languages,
            Long developerId
    ) {
        DeveloperProfile profile = profileService.findOwnedEntityById(profileId, developerId);

        if (languages == null) {
            throw new InvalidProfileDataException("La liste des langages est obligatoire.");
        }

        if (languages.size() > MAX_LANGUAGES) {
            throw new InvalidProfileDataException(
                    "Vous ne pouvez pas ajouter plus de " + MAX_LANGUAGES + " langages."
            );
        }

        for (LanguageRequest language : languages) {
            if (language == null || language.name() == null || language.name().trim().isEmpty()) {
                throw new InvalidProfileDataException("Un langage ne peut pas être vide.");
            }
            if (language.level() == null) {
                throw new InvalidProfileDataException("Le niveau du langage est obligatoire.");
            }
        }

        long distinctCount = languages.stream()
                .map(language -> language.name().trim().toLowerCase(Locale.ROOT))
                .distinct()
                .count();
        if (distinctCount < languages.size()) {
            throw new InvalidProfileDataException("La liste contient des langages en double.");
        }

        languageRepository.deleteByProfileId(profileId);
        List<Language> entities = languages.stream()
                .map(language -> new Language(
                        profile,
                        language.name().trim(),
                        language.level()
                ))
                .toList();
        return languageRepository.saveAll(entities).stream()
                .map(LanguageResponse::fromEntity)
                .toList();
    }
}
