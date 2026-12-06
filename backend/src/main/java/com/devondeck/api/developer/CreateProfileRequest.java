package com.devondeck.api.developer;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;

public record CreateProfileRequest(
        @NotNull(message = "L'identifiant utilisateur est obligatoire.")
        Long userId,

        @NotBlank(message = "Le titre professionnel est obligatoire.")
        @Size(max = 100, message = "Le titre professionnel ne doit pas dépasser 100 caractères.")
        String title,

        @Size(max = 100, message = "La ville ne doit pas dépasser 100 caractères.")
        String city,

        @Size(max = 2048, message = "L'URL GitHub ne doit pas dépasser 2048 caractères.")
        String githubUrl,

        @Size(max = 2048, message = "L'URL LinkedIn ne doit pas dépasser 2048 caractères.")
        String linkedinUrl,

        @Min(value = 0, message = "Les années d'expérience ne peuvent pas être négatives.")
        @Max(value = 60, message = "Les années d'expérience ne peuvent pas dépasser 60.")
        Integer experienceYears
) {}
