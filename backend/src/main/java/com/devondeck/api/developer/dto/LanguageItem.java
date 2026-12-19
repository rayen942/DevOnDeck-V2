package com.devondeck.api.developer.dto;

// [US-08 | T2] Vue de langage utilisée pour les résultats développeur
public record LanguageItem(
        Long profileId,
        String language
) {
}
