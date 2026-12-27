package com.devondeck.api.developer;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record AddSkillRequest(
        @NotBlank(message = "Le nom de la compétence est obligatoire.")
        @Size(max = 100, message = "Le nom de la compétence ne doit pas dépasser 100 caractères.")
        String name,

        @NotNull(message = "Le type de la compétence est obligatoire.")
        SkillType type
) {}
