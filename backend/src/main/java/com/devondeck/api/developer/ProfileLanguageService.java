package com.devondeck.api.developer;

import java.util.List;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ProfileLanguageService {

    private static final int MAX_LANGUAGES = 5;

    private final ProfileLanguageRepository languageRepository;
    private final DeveloperProfileService profileService;

    public ProfileLanguageService(
            ProfileLanguageRepository languageRepository,
            DeveloperProfileService profileService
    ) {
        this.languageRepository = languageRepository;
        this.profileService = profileService;
    }

    @Transactional(readOnly = true)
    public List<String> getLanguages(Long profileId) {
        // vérifie que le profil existe, lève 404 sinon
        profileService.findEntityById(profileId);
        return languageRepository.findByProfileId(profileId)
                .stream()
                .map(language -> language.getLanguage())
                .collect(Collectors.toList());
    }

    @Transactional
    public List<String> updateLanguages(Long profileId, List<String> languages, Long developerId) {
        DeveloperProfile profile = profileService.findOwnedEntityById(profileId, developerId);

        if (languages == null) {
            throw new InvalidProfileDataException("La liste des langages est obligatoire.");
        }

        // Valider les entrées
        for (String lang : languages) {
            if (lang == null || lang.trim().isEmpty()) {
                throw new InvalidProfileDataException("Un langage ne peut pas être vide.");
            }
        }

        if (languages.size() > MAX_LANGUAGES) {
            throw new InvalidProfileDataException(
                    "Vous ne pouvez pas ajouter plus de " + MAX_LANGUAGES + " langages."
            );
        }

        // Détecter les doublons (insensible à la casse)
        long distinctCount = languages.stream()
                .map(l -> l.trim().toLowerCase())
                .distinct()
                .count();
        if (distinctCount < languages.size()) {
            throw new InvalidProfileDataException("La liste contient des langages en double.");
        }

        // Remplacer les langages existants
        languageRepository.deleteByProfileId(profileId);
        List<ProfileLanguage> entities = languages.stream()
                .map(l -> new ProfileLanguage(profile, l.trim()))
                .collect(Collectors.toList());
        languageRepository.saveAll(entities);

        return languages.stream().map(language -> language.trim()).collect(Collectors.toList());
    }
}
