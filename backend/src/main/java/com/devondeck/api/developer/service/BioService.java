package com.devondeck.api.developer.service;

import com.devondeck.api.developer.DeveloperProfile;
import com.devondeck.api.developer.DeveloperProfileRepository;
import com.devondeck.api.developer.DeveloperProfileService;
import com.devondeck.api.developer.InvalidProfileDataException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

// [US-10 | T2] Lit et valide la biographie sans réécrire le profil
@Service
public class BioService {

    private final DeveloperProfileService profileService;
    private final DeveloperProfileRepository profileRepository;

    public BioService(
            DeveloperProfileService profileService,
            DeveloperProfileRepository profileRepository
    ) {
        this.profileService = profileService;
        this.profileRepository = profileRepository;
    }

    @Transactional(readOnly = true)
    public String getBio(Long profileId) {
        DeveloperProfile profile = profileService.findEntityById(profileId);
        return profile.getBio() != null ? profile.getBio() : "";
    }

    @Transactional
    public String updateBio(Long profileId, String bio, Long developerId) {
        DeveloperProfile profile = profileService.findOwnedEntityById(profileId, developerId);

        String cleanedBio = (bio != null && !bio.trim().isEmpty()) ? bio.trim() : null;

        if (cleanedBio != null && cleanedBio.length() > 500) {
            throw new InvalidProfileDataException("La biographie ne doit pas dépasser 500 caractères.");
        }

        profile.setBio(cleanedBio);
        profileRepository.save(profile);
        return cleanedBio != null ? cleanedBio : "";
    }
}
