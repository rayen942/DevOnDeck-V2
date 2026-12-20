package com.devondeck.api.developer;

import com.devondeck.api.auth.AuthenticationResponse;
import com.devondeck.api.auth.AuthenticationService;
import com.devondeck.api.auth.LoginRequest;
import com.devondeck.api.security.JwtPrincipal;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/developers")
public class DeveloperRegistrationController {
    private final DeveloperService developerService;
    private final AuthenticationService authenticationService;

    public DeveloperRegistrationController(
            DeveloperService developerService,
            AuthenticationService authenticationService
    ) {
        this.developerService = developerService;
        this.authenticationService = authenticationService;
    }

    @PostMapping("/register")
    public ResponseEntity<DeveloperRegistrationResponse> register(
            @Valid @RequestBody DeveloperRegistrationRequest request
    ) {
        Developer developer = developerService.register(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(DeveloperRegistrationResponse.from(developer));
    }

    @GetMapping
    public AvailableDevelopersPageResponse listDevelopers(
            @AuthenticationPrincipal JwtPrincipal principal,
            @RequestParam(required = false) String q,
            @RequestParam(required = false) List<String> languages,
            @RequestParam(required = false) List<String> frameworks,
            @RequestParam(required = false) Long offerId,
            @RequestParam(required = false) String sort,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size
    ) {
        return developerService.searchDevelopers(
                q,
                languages,
                frameworks,
                offerId,
                sort,
                principal != null ? principal.id() : null,
                page,
                size
        );
    }

    @GetMapping("/me")
    public DeveloperAccountResponse currentAccount(@AuthenticationPrincipal JwtPrincipal principal) {
        return developerService.getAccount(principal.id());
    }

    @PutMapping("/me")
    public DeveloperAccountResponse updateCurrentAccount(
            @AuthenticationPrincipal JwtPrincipal principal,
            @Valid @RequestBody UpdateDeveloperAccountRequest request
    ) {
        return developerService.updateAccount(principal.id(), request);
    }

    @PostMapping("/login")
    public AuthenticationResponse login(@Valid @RequestBody LoginRequest request) {
        return authenticationService.authenticateDeveloper(request);
    }
}
