package com.devondeck.api.developer;

import java.net.URI;
import java.util.Locale;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class DeveloperProfileService {

    private final DeveloperProfileRepository profileRepository;
    private final DeveloperProfileCvRepository cvRepository;

    public DeveloperProfileService(
            DeveloperProfileRepository profileRepository,
            DeveloperProfileCvRepository cvRepository
    ) {
        this.profileRepository = profileRepository;
        this.cvRepository = cvRepository;
    }

    @Transactional
    public ProfileResponse createProfile(CreateProfileRequest request, Long developerId) {
        if (!request.userId().equals(developerId)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Vous ne pouvez créer que votre propre profil.");
        }
        if (profileRepository.existsByUserId(request.userId())) {
            throw new ProfileAlreadyExistsException("Un profil existe déjà pour cet utilisateur.");
        }

        String cleanedTitle = request.title().trim();
        String cleanedCity = request.city() != null && !request.city().trim().isEmpty()
                ? request.city().trim()
                : null;

        DeveloperProfile profile = new DeveloperProfile(
                request.userId(),
                cleanedTitle,
                cleanedCity
        );
        profile.setGithubUrl(cleanUrl(request.githubUrl(), "GitHub"));
        profile.setLinkedinUrl(cleanUrl(request.linkedinUrl(), "LinkedIn"));
        profile.setExperienceYears(request.experienceYears());

        DeveloperProfile saved = profileRepository.save(profile);
        return toResponse(saved);
    }

    @Transactional(readOnly = true)
    public ProfileResponse getProfile(Long id) {
        DeveloperProfile profile = profileRepository.findById(id)
                .orElseThrow(() -> new ProfileNotFoundException("Profil introuvable pour l'identifiant : " + id));
        return toResponse(profile);
    }

    @Transactional(readOnly = true)
    public DeveloperProfile findEntityById(Long id) {
        return profileRepository.findById(id)
                .orElseThrow(() -> new ProfileNotFoundException("Profil introuvable pour l'identifiant : " + id));
    }

    public DeveloperProfile findOwnedEntityById(Long id, Long developerId) {
        DeveloperProfile profile = findEntityById(id);
        if (!profile.getUserId().equals(developerId)) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "Vous ne pouvez modifier que votre propre profil."
            );
        }
        return profile;
    }

    @Transactional
    public ProfileResponse updateProfile(Long id, UpdateProfileRequest request, Long developerId) {
        DeveloperProfile profile = findEntityById(id);
        if (!profile.getUserId().equals(developerId)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Vous ne pouvez modifier que votre propre profil.");
        }

        profile.setTitle(request.title().trim());
        profile.setCity(
                request.city() != null && !request.city().trim().isEmpty()
                        ? request.city().trim()
                        : null
        );
        profile.setGithubUrl(cleanUrl(request.githubUrl(), "GitHub"));
        profile.setLinkedinUrl(cleanUrl(request.linkedinUrl(), "LinkedIn"));
        profile.setExperienceYears(request.experienceYears());

        DeveloperProfile saved = profileRepository.save(profile);
        return toResponse(saved);
    }

    private ProfileResponse toResponse(DeveloperProfile profile) {
        return ProfileResponse.fromEntity(
                profile,
                cvRepository.existsByProfileId(profile.getId())
        );
    }

    private String cleanUrl(String value, String serviceName) {
        if (value == null || value.trim().isEmpty()) return null;

        String cleaned = value.trim();
        try {
            URI uri = URI.create(cleaned);
            String scheme = uri.getScheme();
            String host = uri.getHost();
            String expectedHost = serviceName.equals("GitHub") ? "github.com" : "linkedin.com";
            if (scheme == null || uri.getHost() == null
                    || !(scheme.toLowerCase(Locale.ROOT).equals("http")
                    || scheme.toLowerCase(Locale.ROOT).equals("https"))) {
                throw new IllegalArgumentException();
            }
            String normalizedHost = host.toLowerCase(Locale.ROOT);
            if (!normalizedHost.equals(expectedHost) && !normalizedHost.endsWith("." + expectedHost)) {
                throw new IllegalArgumentException();
            }
        } catch (IllegalArgumentException exception) {
            throw new InvalidProfileDataException(
                    "L'adresse " + serviceName + " doit être une URL complète commençant par http:// ou https://."
            );
        }
        return cleaned;
    }
}
