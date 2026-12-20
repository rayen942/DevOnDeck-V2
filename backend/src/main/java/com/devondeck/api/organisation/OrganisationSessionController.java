package com.devondeck.api.organisation;

import com.devondeck.api.security.JwtPrincipal;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/organisation")
public class OrganisationSessionController {
    private final OrganisationRepository organisationRepository;
    private final OrganisationService organisationService;

    public OrganisationSessionController(
            OrganisationRepository organisationRepository,
            OrganisationService organisationService
    ) {
        this.organisationRepository = organisationRepository;
        this.organisationService = organisationService;
    }

    // ST-35 à ST-45 : retourne le profil associé à l’identité authentifiée.
    @GetMapping("/session")
    public OrganisationSession currentSession(@AuthenticationPrincipal JwtPrincipal principal) {
        if (!"ORGANISATION".equals(principal.role())) {
            throw new AccessDeniedException("Session organisation requise.");
        }

        Organisation organisation = organisationRepository
                .findById(principal.id())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Organisation introuvable."
                ));
        return OrganisationSession.from(organisation, principal.role());
    }

    @PutMapping("/session")
    public ResponseEntity<OrganisationSession> updateCurrentSession(
            @AuthenticationPrincipal JwtPrincipal principal,
            @Valid @RequestBody UpdateOrganisationProfileRequest request
    ) {
        if (!"ORGANISATION".equals(principal.role())) {
            throw new AccessDeniedException("Session organisation requise.");
        }

        Organisation organisation = organisationService.updateProfile(principal.id(), request);
        return ResponseEntity.ok(OrganisationSession.from(organisation, principal.role()));
    }

    public record OrganisationSession(
            Long id,
            String raisonSociale,
            String secteur,
            String ville,
            String siteWeb,
            String email,
            String role
    ) {
        private static OrganisationSession from(Organisation organisation, String role) {
            return new OrganisationSession(
                    organisation.getId(),
                    organisation.getRaisonSociale(),
                    organisation.getSecteur(),
                    organisation.getVille(),
                    organisation.getSiteWeb(),
                    organisation.getEmail(),
                    role
            );
        }
    }
}
