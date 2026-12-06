package com.devondeck.api.developer;

import com.devondeck.api.security.JwtPrincipal;
import jakarta.validation.Valid;
import java.util.List;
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
@RequestMapping("/api/profiles/{id}/languages")
public class ProfileLanguageController {

    private final ProfileLanguageService languageService;

    public ProfileLanguageController(ProfileLanguageService languageService) {
        this.languageService = languageService;
    }

    @GetMapping
    public ResponseEntity<Map<String, List<String>>> getLanguages(@PathVariable Long id) {
        List<String> languages = languageService.getLanguages(id);
        return ResponseEntity.ok(Map.of("languages", languages));
    }

    @PutMapping
    public ResponseEntity<Map<String, List<String>>> updateLanguages(
            @PathVariable Long id,
            @AuthenticationPrincipal JwtPrincipal principal,
            @Valid @RequestBody LanguagesRequest request
    ) {
        List<String> updated = languageService.updateLanguages(id, request.languages(), principal.id());
        return ResponseEntity.ok(Map.of("languages", updated));
    }
}
