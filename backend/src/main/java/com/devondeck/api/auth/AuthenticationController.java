package com.devondeck.api.auth;

import com.devondeck.api.security.JwtPrincipal;
import com.devondeck.api.security.JwtTokenService;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
public class AuthenticationController {
    private final JwtTokenService jwtTokenService;

    public AuthenticationController(JwtTokenService jwtTokenService) {
        this.jwtTokenService = jwtTokenService;
    }

    @GetMapping("/me")
    public AuthenticatedUserResponse currentUser(@AuthenticationPrincipal JwtPrincipal principal) {
        return new AuthenticatedUserResponse(principal.email(), principal.role());
    }

    @PostMapping("/refresh")
    public AuthenticationResponse refresh(@AuthenticationPrincipal JwtPrincipal principal) {
        String token = jwtTokenService.createToken(principal.id(), principal.email(), principal.role());
        return AuthenticationResponse.bearer(
                principal.id(),
                principal.email(),
                principal.role(),
                token,
                jwtTokenService.getExpirationSeconds()
        );
    }
}
