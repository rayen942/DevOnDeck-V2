package com.devondeck.api.developer;

import com.devondeck.api.security.JwtPrincipal;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Locale;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class ProfileCvService {
    private static final int MAX_FILE_SIZE_BYTES = 5 * 1024 * 1024;

    private final DeveloperProfileRepository profileRepository;
    private final DeveloperProfileCvRepository cvRepository;

    public ProfileCvService(
            DeveloperProfileRepository profileRepository,
            DeveloperProfileCvRepository cvRepository
    ) {
        this.profileRepository = profileRepository;
        this.cvRepository = cvRepository;
    }

    @Transactional
    public ProfileCvUploadResponse upload(
            Long profileId,
            Long developerId,
            String fileName,
            InputStream fileStream
    ) throws IOException {
        DeveloperProfile profile = findProfile(profileId);
        requireOwner(profile, developerId);
        String cleanedFileName = cleanFileName(fileName);
        byte[] fileData = fileStream.readNBytes(MAX_FILE_SIZE_BYTES + 1);
        validateFile(fileData);

        cvRepository.save(new DeveloperProfileCv(profileId, cleanedFileName, fileData));
        return new ProfileCvUploadResponse(cleanedFileName, fileData.length);
    }

    @Transactional(readOnly = true)
    public DeveloperProfileCv download(Long profileId, JwtPrincipal principal) {
        DeveloperProfile profile = findProfile(profileId);
        if ("DEVELOPPEUR".equals(principal.role())) {
            requireOwner(profile, principal.id());
        }
        return cvRepository.findByProfileId(profileId)
                .orElseThrow(() -> new ProfileNotFoundException("Aucun CV n'est enregistré pour ce profil."));
    }

    @Transactional
    public void delete(Long profileId, Long developerId) {
        DeveloperProfile profile = findProfile(profileId);
        requireOwner(profile, developerId);
        cvRepository.deleteByProfileId(profileId);
    }

    private DeveloperProfile findProfile(Long profileId) {
        return profileRepository.findById(profileId)
                .orElseThrow(() -> new ProfileNotFoundException(
                        "Profil introuvable pour l'identifiant : " + profileId
                ));
    }

    private void requireOwner(DeveloperProfile profile, Long developerId) {
        if (!profile.getUserId().equals(developerId)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Vous ne pouvez modifier que votre propre CV.");
        }
    }

    private String cleanFileName(String fileName) {
        if (fileName == null || fileName.isBlank()) {
            throw new InvalidProfileDataException("Le nom du fichier CV est obligatoire.");
        }

        String baseName = fileName.trim().replace('\\', '/');
        baseName = baseName.substring(baseName.lastIndexOf('/') + 1)
                .replaceAll("[\\p{Cntrl}]", "_");
        if (baseName.isBlank() || baseName.length() > 255
                || !baseName.toLowerCase(Locale.ROOT).endsWith(".pdf")) {
            throw new InvalidProfileDataException("Le CV doit avoir un nom valide et une extension .pdf.");
        }
        return baseName;
    }

    private void validateFile(byte[] fileData) {
        if (fileData == null || fileData.length == 0) {
            throw new InvalidProfileDataException("Le fichier CV est vide.");
        }
        if (fileData.length > MAX_FILE_SIZE_BYTES) {
            throw new InvalidProfileDataException("Le CV ne doit pas dépasser 5 Mo.");
        }
        String signature = new String(fileData, 0, Math.min(fileData.length, 5), StandardCharsets.US_ASCII);
        if (!signature.startsWith("%PDF-")) {
            throw new InvalidProfileDataException("Le fichier doit être un document PDF valide.");
        }
    }
}
