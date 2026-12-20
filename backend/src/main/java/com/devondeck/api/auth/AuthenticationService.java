package com.devondeck.api.auth;

import com.devondeck.api.developer.Developer;
import com.devondeck.api.developer.DeveloperRepository;
import com.devondeck.api.developer.InvalidRegistrationException;
import com.devondeck.api.organisation.Organisation;
import com.devondeck.api.organisation.OrganisationRepository;
import com.devondeck.api.security.JwtTokenService;
import java.nio.charset.StandardCharsets;
import java.util.Locale;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuthenticationService {
    private final DeveloperRepository developerRepository;
    private final OrganisationRepository organisationRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenService jwtTokenService;

    public AuthenticationService(
            DeveloperRepository developerRepository,
            OrganisationRepository organisationRepository,
            PasswordEncoder passwordEncoder,
            JwtTokenService jwtTokenService
    ) {
        this.developerRepository = developerRepository;
        this.organisationRepository = organisationRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtTokenService = jwtTokenService;
    }

    @Transactional(readOnly = true)
    public AuthenticationResponse authenticateDeveloper(LoginRequest request) {
        ensureBcryptPasswordLength(request.password());
        String email = normalizeEmail(request.email());
        Developer developer = developerRepository.findByEmail(email)
                .orElseThrow(InvalidCredentialsException::new);
        if (!passwordEncoder.matches(request.password(), developer.getPasswordHash())) {
            throw new InvalidCredentialsException();
        }
        return createResponse(developer.getId(), email, "DEVELOPPEUR");
    }

    // ST-33 : compare le mot de passe fourni avec le hash BCrypt enregistré.
    @Transactional(readOnly = true)
    public AuthenticationResponse authenticateOrganisation(LoginRequest request) {
        ensureBcryptPasswordLength(request.password());
        String email = normalizeEmail(request.email());
        Organisation organisation = organisationRepository.findByEmailIgnoreCase(email)
                .orElseThrow(InvalidCredentialsException::new);
        if (!passwordEncoder.matches(request.password(), organisation.getPasswordHash())) {
            throw new InvalidCredentialsException();
        }
        return createResponse(organisation.getId(), email, "ORGANISATION");
    }

    private AuthenticationResponse createResponse(Long id, String email, String role) {
        return AuthenticationResponse.bearer(
                id,
                email,
                role,
                jwtTokenService.createToken(id, email, role),
                jwtTokenService.getExpirationSeconds()
        );
    }

    private String normalizeEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }

    private void ensureBcryptPasswordLength(String password) {
        // BCrypt ne traite que les 72 premiers octets; on rejette le surplus plutôt que de le tronquer.
        if (password.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new InvalidRegistrationException("Le mot de passe ne doit pas dépasser 72 octets.");
        }
    }
}
