package com.devondeck.api.developer.dto;

import com.devondeck.api.developer.entity.LanguageLevel;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

// [US-08 | T3] Données validées pour un langage sélectionné
public record LanguageRequest(
        @NotBlank(message = "Le nom du langage est obligatoire.")
        @Size(max = 100, message = "Le nom du langage ne doit pas dépasser 100 caractères.")
        String name,

        @NotNull(message = "Le niveau du langage est obligatoire.")
        LanguageLevel level
) {
}
