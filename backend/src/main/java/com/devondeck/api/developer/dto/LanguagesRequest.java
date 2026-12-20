package com.devondeck.api.developer.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import java.util.List;

// [US-08 | T3] Liste des langages envoyée par le profil
public record LanguagesRequest(
        @NotNull(message = "La liste des langages est obligatoire.")
        List<@NotNull @Valid LanguageRequest> languages
) {}
