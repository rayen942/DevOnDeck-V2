package com.devondeck.api.developer;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ProfileBioService {

    private final DeveloperProfileService profileService;
    private final DeveloperProfileRepository profileRepository;

    public ProfileBioService(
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
