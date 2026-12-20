package com.devondeck.api.developer.dto;

import com.devondeck.api.developer.entity.Language;
import com.devondeck.api.developer.entity.LanguageLevel;

// [US-08 | T3] Langage et niveau renvoyés au profil
public record LanguageResponse(String name, LanguageLevel level) {
    public static LanguageResponse fromEntity(Language language) {
        return new LanguageResponse(language.getName(), language.getLevel());
    }
}
