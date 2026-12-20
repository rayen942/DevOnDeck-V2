package com.devondeck.api.organisation;

import com.devondeck.api.auth.AuthenticationResponse;
import com.devondeck.api.auth.AuthenticationService;
import com.devondeck.api.auth.LoginRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/organisations")
public class OrganisationController {
    private final OrganisationService organisationService;
    private final AuthenticationService authenticationService;

    public OrganisationController(
            OrganisationService organisationService,
            AuthenticationService authenticationService
    ) {
        this.organisationService = organisationService;
        this.authenticationService = authenticationService;
    }

    @PostMapping("/register")
    public ResponseEntity<OrganisationRegistrationResponse> register(
            @Valid @RequestBody OrganisationRegistrationRequest request
    ) {
        Organisation organisation = organisationService.register(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(OrganisationRegistrationResponse.from(organisation));
    }

    // ST-27 à ST-34 : délègue la connexion organisation au service d’authentification.
    @PostMapping("/login")
    public AuthenticationResponse login(@Valid @RequestBody LoginRequest request) {
        return authenticationService.authenticateOrganisation(request);
    }
}
