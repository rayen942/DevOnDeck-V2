package com.devondeck.api.organisation;

import com.devondeck.api.developer.EmailAlreadyExistsException;
import com.devondeck.api.developer.InvalidRegistrationException;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.util.Locale;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class OrganisationService {
    private final OrganisationRepository organisationRepository;
    private final PasswordEncoder passwordEncoder;

    public OrganisationService(
            OrganisationRepository organisationRepository,
            PasswordEncoder passwordEncoder
    ) {
        this.organisationRepository = organisationRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public Organisation register(OrganisationRegistrationRequest request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        if (organisationRepository.existsByEmailIgnoreCase(email)) {
            throw new EmailAlreadyExistsException();
        }

        if (request.password().getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new InvalidRegistrationException("Le mot de passe ne peut pas dépasser 72 octets.");
        }

        String siteWeb = cleanWebsite(request.siteWeb());
        Organisation organisation = new Organisation(
                request.raisonSociale().trim(),
                request.secteur().trim(),
                cleanOptionalCity(request.ville()),
                siteWeb,
                email,
                passwordEncoder.encode(request.password())
        );

        try {
            return organisationRepository.saveAndFlush(organisation);
        } catch (DataIntegrityViolationException exception) {
            throw new EmailAlreadyExistsException();
        }
    }

    @Transactional
    public Organisation updateProfile(Long organisationId, UpdateOrganisationProfileRequest request) {
        Organisation organisation = organisationRepository.findById(organisationId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Organisation introuvable."));

        String siteWeb = cleanWebsite(request.siteWeb());
        organisation.setRaisonSociale(request.raisonSociale().trim());
        organisation.setSecteur(request.secteur().trim());
        organisation.setVille(request.ville().trim());
        organisation.setSiteWeb(siteWeb);
        return organisationRepository.save(organisation);
    }

    private String cleanWebsite(String value) {
        if (value == null || value.isBlank()) return null;

        String website = value.trim();
        try {
            URI uri = URI.create(website);
            String scheme = uri.getScheme();
            if (scheme == null || uri.getHost() == null
                    || !(scheme.toLowerCase(Locale.ROOT).equals("http")
                    || scheme.toLowerCase(Locale.ROOT).equals("https"))) {
                throw new IllegalArgumentException();
            }
        } catch (IllegalArgumentException exception) {
            throw new InvalidRegistrationException(
                    "Le site web doit être une URL complète commençant par http:// ou https://."
            );
        }
        return website;
    }

    private String cleanOptionalCity(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
