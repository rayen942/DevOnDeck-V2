package com.devondeck.api.developer;

import com.devondeck.api.security.JwtPrincipal;
import jakarta.validation.Valid;
import java.util.Map;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/profiles/{id}/bio")
public class ProfileBioController {

    private final ProfileBioService bioService;

    public ProfileBioController(ProfileBioService bioService) {
        this.bioService = bioService;
    }

    @GetMapping
    public ResponseEntity<Map<String, String>> getBio(@PathVariable Long id) {
        String bio = bioService.getBio(id);
        return ResponseEntity.ok(Map.of("bio", bio));
    }

    @PutMapping
    public ResponseEntity<Map<String, String>> updateBio(
            @PathVariable Long id,
            @AuthenticationPrincipal JwtPrincipal principal,
            @Valid @RequestBody BioRequest request
    ) {
        String updated = bioService.updateBio(id, request.bio(), principal.id());
        return ResponseEntity.ok(Map.of("bio", updated));
    }
}
