package com.devondeck.api.developer;

import com.devondeck.api.security.JwtPrincipal;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** Réservé au rôle ORGANISATION (SecurityConfig : /api/organisation/**). */
@RestController
@RequestMapping("/api/organisation/offres")
public class DeveloperMatchingController {
    private final MatchingService matchingService;

    public DeveloperMatchingController(MatchingService matchingService) {
        this.matchingService = matchingService;
    }

    @GetMapping("/{id}/matching")
    public DeveloperMatchesPageResponse matchDevelopers(
            @AuthenticationPrincipal JwtPrincipal principal,
            @PathVariable Long id,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "12") int size
    ) {
        return matchingService.matchOfferDevelopers(id, principal.id(), page, size);
    }
}
