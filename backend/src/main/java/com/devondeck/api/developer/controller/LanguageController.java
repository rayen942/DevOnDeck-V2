package com.devondeck.api.developer.controller;

import com.devondeck.api.developer.dto.LanguageResponse;
import com.devondeck.api.developer.dto.LanguagesRequest;
import com.devondeck.api.security.JwtPrincipal;
import com.devondeck.api.developer.service.LanguageService;
import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

// [US-08 | T3] API de lecture et de mise à jour des langages du profil
@RestController
@RequestMapping("/api/profiles/{id}/languages")
public class LanguageController {

    private final LanguageService languageService;

    public LanguageController(LanguageService languageService) {
        this.languageService = languageService;
    }

    @GetMapping
    public ResponseEntity<Map<String, List<LanguageResponse>>> getLanguages(@PathVariable Long id) {
        List<LanguageResponse> languages = languageService.getLanguages(id);
        return ResponseEntity.ok(Map.of("languages", languages));
    }

    @org.springframework.web.bind.annotation.RequestMapping(
            method = {RequestMethod.POST, RequestMethod.PUT}
    )
    public ResponseEntity<Map<String, List<LanguageResponse>>> updateLanguages(
            @PathVariable Long id,
            @AuthenticationPrincipal JwtPrincipal principal,
            @Valid @RequestBody LanguagesRequest request
    ) {
        List<LanguageResponse> updated = languageService.updateLanguages(
                id,
                request.languages(),
                principal.id()
        );
        return ResponseEntity.ok(Map.of("languages", updated));
    }
}
