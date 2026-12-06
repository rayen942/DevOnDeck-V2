package com.devondeck.api.developer;

import java.nio.charset.StandardCharsets;
import java.util.Locale;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class DeveloperService {
    private final DeveloperRepository developerRepository;
    private final DeveloperProfileRepository profileRepository;
    private final PasswordEncoder passwordEncoder;

    public DeveloperService(
            DeveloperRepository developerRepository,
            DeveloperProfileRepository profileRepository,
            PasswordEncoder passwordEncoder
    ) {
        this.developerRepository = developerRepository;
        this.profileRepository = profileRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public Developer register(DeveloperRegistrationRequest request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        if (developerRepository.existsByEmail(email)) {
            throw new EmailAlreadyExistsException();
        }

        if (request.password().getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new InvalidRegistrationException("Le mot de passe ne peut pas dépasser 72 octets.");
        }

        Developer developer = new Developer(
                request.prenom().trim(),
                request.nom().trim(),
                email,
                passwordEncoder.encode(request.password())
        );

        try {
            developer = developerRepository.saveAndFlush(developer);
        } catch (DataIntegrityViolationException exception) {
            throw new EmailAlreadyExistsException();
        }
        profileRepository.save(new DeveloperProfile(
                developer.getId(),
                request.title().trim(),
                request.city() == null || request.city().trim().isEmpty() ? null : request.city().trim()
        ));
        return developer;
    }

    @Transactional(readOnly = true)
    public DeveloperAccountResponse getAccount(Long developerId) {
        Developer developer = developerRepository.findById(developerId)
                .orElseThrow(() -> new DeveloperNotFoundException("Compte développeur introuvable."));
        return toAccountResponse(developer);
    }

    @Transactional
    public DeveloperAccountResponse updateAccount(
            Long developerId,
            UpdateDeveloperAccountRequest request
    ) {
        Developer developer = developerRepository.findById(developerId)
                .orElseThrow(() -> new DeveloperNotFoundException("Compte développeur introuvable."));
        developer.setPrenom(request.prenom().trim());
        developer.setNom(request.nom().trim());
        return toAccountResponse(developerRepository.save(developer));
    }

    private DeveloperAccountResponse toAccountResponse(Developer developer) {
        Long profileId = profileRepository.findByUserId(developer.getId())
                .map(DeveloperProfile::getId)
                .orElse(null);
        return DeveloperAccountResponse.from(developer, profileId);
    }
}
